"""Production wiring: settings and environment to a running worker, and a client for the CLI."""

from __future__ import annotations

import asyncio
import datetime as dt
import logging
import os
import socket
import threading
import uuid
from collections.abc import Mapping
from pathlib import Path

from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from novelist import __version__
from novelist.adapters.db.engine import create_engine, session_factory
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.durable.app import Durability, DurableApp
from novelist.adapters.durable.client import JobClient
from novelist.adapters.model_config import load_classifier, load_embedder, load_registry
from novelist.adapters.runtime import build_role_runner, job_is_adult, job_role_tiers
from novelist.adapters.telemetry import configure_telemetry
from novelist.agents.genres import PackLibrary
from novelist.config import Settings, dbos_url
from novelist.workflows.services import PipelineConfig, Services


def sessions_for(settings: Settings) -> async_sessionmaker[AsyncSession]:
    return session_factory(create_engine(url=settings.database_url.get_secret_value()))


def real_names(settings: Settings) -> frozenset[str]:
    """The names in the floor's names file, or none when no file is set."""
    if settings.floor_names_file is None:
        return frozenset()
    lines = Path(settings.floor_names_file).read_text(encoding="utf-8").splitlines()
    return frozenset(
        line.strip() for line in lines if line.strip() and not line.lstrip().startswith("#")
    )


def services_for(
    settings: Settings,
    sessions: async_sessionmaker[AsyncSession],
    durability: Durability | None,
    environ: Mapping[str, str],
) -> Services:
    if settings.models_file is None:
        raise RuntimeError("Set NOVELIST_MODELS_FILE to a models file (see models.example.toml).")
    path = Path(settings.models_file)
    registry = load_registry(path, environ)
    ledger = UsageLedger(sessions)
    return Services(
        uow=lambda: SqlUnitOfWork(sessions),
        runner=build_role_runner(
            registry,
            ledger,
            durability=durability,
            tiers_for=job_role_tiers(sessions),
            adult_for=job_is_adult(sessions),
        ),
        embedder=load_embedder(path, environ),
        config=PipelineConfig(),
        classifier=load_classifier(path, environ, ledger),
        real_names=real_names(settings),
        packs=PackLibrary(settings.genre_packs_dir),
    )


def client_for(settings: Settings) -> JobClient:
    return JobClient(sessions_for(settings), dbos_url(settings))


HEARTBEAT_SECONDS = 10.0
"""How often a running worker says so. The API calls a worker alive for three times this."""

_log = logging.getLogger("novelist.worker")


def worker_id() -> str:
    """Names this worker process: the host (a container id under Compose) and a random suffix."""
    return f"{socket.gethostname()[:40]}-{uuid.uuid4().hex[:8]}"


async def _heartbeat_forever(
    settings: Settings, name: str, stop: threading.Event, interval: float
) -> None:
    """Write a heartbeat row every ``interval`` seconds until ``stop`` is set.

    It has its own engine because an async engine is tied to the event loop that first used it,
    and this runs in a thread of its own. A failed beat is logged and tried again: a database
    that is briefly away must not stop the worker.
    """
    engine = create_engine(url=settings.database_url.get_secret_value())
    sessions = session_factory(engine)
    try:
        while not stop.is_set():
            try:
                async with SqlUnitOfWork(sessions) as uow:
                    await uow.workers.beat(name, __version__, now=dt.datetime.now(dt.UTC))
                    await uow.commit()
            except Exception:
                _log.warning("worker heartbeat failed; will retry", exc_info=False)
            await asyncio.to_thread(stop.wait, interval)
    finally:
        await engine.dispose()


def start_heartbeat(
    settings: Settings, stop: threading.Event, *, interval: float = HEARTBEAT_SECONDS
) -> threading.Thread:
    thread = threading.Thread(
        target=lambda: asyncio.run(_heartbeat_forever(settings, worker_id(), stop, interval)),
        name="novelist-heartbeat",
        daemon=True,
    )
    thread.start()
    return thread


def run_worker(settings: Settings, environ: Mapping[str, str] | None = None) -> None:
    """Start the worker and block until interrupted."""
    env = environ if environ is not None else os.environ
    configure_telemetry("novelist-worker")
    sessions = sessions_for(settings)
    app = DurableApp(
        lambda durability: services_for(settings, sessions, durability, env),
        database_url=dbos_url(settings),
        version=__version__,
    )
    app.launch()
    stop = threading.Event()
    start_heartbeat(settings, stop)
    try:
        stop.wait()
    except KeyboardInterrupt:
        pass
    finally:
        stop.set()
        app.shutdown()
