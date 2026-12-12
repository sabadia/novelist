"""Production wiring: settings and environment to a running worker, and a client for the CLI."""

from __future__ import annotations

import os
import threading
from collections.abc import Mapping
from pathlib import Path

from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from novelist import __version__
from novelist.adapters.db.engine import create_engine, session_factory
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.durable.app import Durability, DurableApp
from novelist.adapters.durable.client import JobClient
from novelist.adapters.model_config import load_embedder, load_registry
from novelist.adapters.runtime import build_role_runner, job_role_tiers
from novelist.adapters.telemetry import configure_telemetry
from novelist.config import Settings, dbos_url
from novelist.workflows.services import PipelineConfig, Services


def sessions_for(settings: Settings) -> async_sessionmaker[AsyncSession]:
    return session_factory(create_engine(url=settings.database_url.get_secret_value()))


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
    return Services(
        uow=lambda: SqlUnitOfWork(sessions),
        runner=build_role_runner(
            registry,
            UsageLedger(sessions),
            durability=durability,
            tiers_for=job_role_tiers(sessions),
        ),
        embedder=load_embedder(path, environ),
        config=PipelineConfig(),
    )


def client_for(settings: Settings) -> JobClient:
    return JobClient(sessions_for(settings), dbos_url(settings))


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
    try:
        threading.Event().wait()
    except KeyboardInterrupt:
        pass
    finally:
        app.shutdown()
