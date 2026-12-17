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
from typing import Any

from pydantic import ValidationError
from pydantic_ai.durable_exec.dbos import DBOSDurability
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from novelist import __version__
from novelist.adapters.config_runtime import classifier_for, embedder_for, registry_for
from novelist.adapters.db.engine import create_engine, session_factory
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.durable.app import Durability, DurableApp
from novelist.adapters.durable.client import JobClient
from novelist.adapters.model_config import (
    load_classifier,
    load_embedder,
    load_registry,
)
from novelist.adapters.model_registry import ModelRegistry
from novelist.adapters.runtime import build_role_runner, job_is_adult, job_role_tiers
from novelist.adapters.secret_box import AesGcmSecretBox
from novelist.adapters.telemetry import configure_telemetry
from novelist.agents.genres import PackLibrary
from novelist.agents.runner import UnconfiguredRunner
from novelist.application.ports import Embedder, SafetyClassifier, SecretBox
from novelist.config import Settings, dbos_url
from novelist.domain.admin import ProviderRecord
from novelist.domain.modelconfig import ModelsConfig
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


def _services(
    settings: Settings,
    sessions: async_sessionmaker[AsyncSession],
    durability: Durability | None,
    registry: ModelRegistry,
    embedder: Embedder | None,
    classifier: SafetyClassifier | None,
    ledger: UsageLedger,
) -> Services:
    return Services(
        uow=lambda: SqlUnitOfWork(sessions),
        runner=build_role_runner(
            registry,
            ledger,
            durability=durability,
            tiers_for=job_role_tiers(sessions),
            adult_for=job_is_adult(sessions),
        ),
        embedder=embedder,
        config=PipelineConfig(),
        classifier=classifier,
        real_names=real_names(settings),
        packs=PackLibrary(settings.genre_packs_dir),
    )


def services_for(
    settings: Settings,
    sessions: async_sessionmaker[AsyncSession],
    durability: Durability | None,
    environ: Mapping[str, str],
) -> Services:
    """The services of a worker that runs from a models file."""
    if settings.models_file is None:
        raise RuntimeError("Set NOVELIST_MODELS_FILE to a models file (see models.example.toml).")
    path = Path(settings.models_file)
    ledger = UsageLedger(sessions)
    return _services(
        settings,
        sessions,
        durability,
        load_registry(path, environ),
        load_embedder(path, environ),
        load_classifier(path, environ, ledger),
        ledger,
    )


_MODELS_DOCUMENT = "models"


class LiveServices:
    """The worker's services, rebuilt when the model configuration saved in the database changes.

    A job asks for ``current()`` as it starts, so a change applies to the next job and never to one
    that is running. With no saved configuration the models file is used, and with neither the
    worker still runs: a job that needs a model fails with ``models.tier_unconfigured`` and works
    once an owner saves one. A saved configuration that cannot be built (its keys cannot be read, a
    connection is gone) is reported by code and the last working services stay in use.
    """

    def __init__(
        self,
        settings: Settings,
        sessions: async_sessionmaker[AsyncSession],
        durability: Durability | None,
        environ: Mapping[str, str],
        box: SecretBox,
    ) -> None:
        self._settings, self._sessions, self._durability = settings, sessions, durability
        self._environ, self._box = environ, box
        self._lock = asyncio.Lock()
        self._version: int | None = None
        self._services: Services | None = None
        self.registry: ModelRegistry = ModelRegistry({})
        """The models of the services in use: for tests and for telling what the worker runs."""

    async def current(self) -> Services:
        async with self._lock:
            try:
                async with SqlUnitOfWork(self._sessions) as uow:
                    version = await uow.config.version()
                    if self._services is not None and version == self._version:
                        return self._services
                    found = await uow.documents.get(_MODELS_DOCUMENT)
                    providers = {r.id: r for r in await uow.providers.all()}
            except Exception:
                if self._services is not None:  # the database is briefly away: keep working
                    _log.warning("the configuration version could not be read", exc_info=False)
                    return self._services
                raise
            built = self._build(found[0] if found else None, providers)
            if built is not None:
                self._services, self.registry = built
            elif self._services is None:
                self._services = self.unconfigured()
            self._version = version
            return self._services

    def _build(
        self, document: dict[str, Any] | None, providers: Mapping[str, ProviderRecord]
    ) -> tuple[Services, ModelRegistry] | None:
        """The services for the saved configuration or the file; ``None`` if it cannot be built."""
        ledger = UsageLedger(self._sessions)
        try:
            if document is not None:
                config = ModelsConfig.model_validate(document)
                registry = registry_for(config, providers, self._box)
                services = _services(
                    self._settings,
                    self._sessions,
                    self._durability,
                    registry,
                    embedder_for(config.embedding, providers, self._box),
                    classifier_for(config.classifier, providers, self._box, ledger),
                    ledger,
                )
                return services, registry
            if self._settings.models_file is not None:
                path = Path(self._settings.models_file)
                registry = load_registry(path, self._environ)
                services = _services(
                    self._settings,
                    self._sessions,
                    self._durability,
                    registry,
                    load_embedder(path, self._environ),
                    load_classifier(path, self._environ, ledger),
                    ledger,
                )
                return services, registry
        except ValueError as error:  # ModelConfigError and ValidationError are both ValueErrors
            code = getattr(error, "code", "config.models_invalid")
            _log.warning("the model configuration cannot be built (%s): %s", code, _safe(error))
        return None

    def unconfigured(self) -> Services:
        """Services with no model at all: what a worker starts with before it has read anything."""
        return Services(
            uow=lambda: SqlUnitOfWork(self._sessions),
            runner=UnconfiguredRunner(),
            config=PipelineConfig(),
            real_names=real_names(self._settings),
            packs=PackLibrary(self._settings.genre_packs_dir),
        )


def _safe(error: Exception) -> str:
    """Text about a configuration problem that is safe to log: our own messages name a connection
    or a place, and a validation error is reduced to the places it names."""
    if isinstance(error, ValidationError):
        return ", ".join(sorted({".".join(str(p) for p in e["loc"]) for e in error.errors()}))
    return str(error)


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
    live = LiveServices(
        settings,
        sessions,
        lambda: DBOSDurability(),
        env,
        AesGcmSecretBox.from_setting(settings.secret_key),
    )
    app = DurableApp(
        lambda durability: live.unconfigured(),
        database_url=dbos_url(settings),
        version=__version__,
        current_services=live.current,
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
