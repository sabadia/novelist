"""Shared fixtures. Integration tests need PostgreSQL 18 with pgvector.

Set ``NOVELIST_TEST_DATABASE_URL`` (a ``postgresql+asyncpg://`` URL to an empty, disposable
database) to use your own server, as CI does. Otherwise a throwaway container is started with
``podman`` or ``docker``, and the tests are skipped if neither is installed.
"""

from __future__ import annotations

import asyncio
import os
import shutil
import subprocess
import time
from collections.abc import AsyncIterator, Iterator

import asyncpg
import pytest
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncEngine, AsyncSession, async_sessionmaker

from novelist.adapters.db.engine import create_engine, session_factory
from novelist.adapters.db.migrate import upgrade
from novelist.adapters.db.models import Base

# The suite sends thousands of requests, many of them deliberately unauthenticated; the limiter has
# its own tests with explicit settings.
os.environ.setdefault("NOVELIST_RATE_LIMIT_PER_MINUTE", "0")
os.environ.setdefault("NOVELIST_AUTH_FAILURES_PER_MINUTE", "0")

IMAGE = "docker.io/pgvector/pgvector:pg18"
# A throwaway test-only credential for a container bound to the loopback interface.
CONTAINER_PASSWORD = "novelist-test"  # noqa: S105


def _run(*args: str) -> str:
    return subprocess.run(args, check=True, capture_output=True, text=True, timeout=120).stdout


async def _wait_until_ready(url: str, limit: float = 60) -> None:
    dsn = url.replace("postgresql+asyncpg://", "postgresql://")
    deadline = time.monotonic() + limit
    while True:
        try:
            await (await asyncpg.connect(dsn, timeout=2)).close()
            return
        except (OSError, asyncpg.PostgresError):
            if time.monotonic() > deadline:
                raise
            await asyncio.sleep(0.5)


@pytest.fixture(scope="session")
def database_url() -> Iterator[str]:
    url = os.environ.get("NOVELIST_TEST_DATABASE_URL")
    container: tuple[str, str] | None = None
    if url is None:
        runtime = shutil.which("podman") or shutil.which("docker")
        if runtime is None:
            pytest.skip("no PostgreSQL: set NOVELIST_TEST_DATABASE_URL or install podman or docker")
        container_id = _run(
            runtime, "run", "-d", "--rm", "-p", "127.0.0.1::5432",
            "-e", f"POSTGRES_PASSWORD={CONTAINER_PASSWORD}", "-e", "POSTGRES_DB=novelist_test",
            IMAGE,
        ).strip()  # fmt: skip
        container = (runtime, container_id)
        port = _run(runtime, "port", container_id, "5432/tcp").split(":")[-1].strip()
        url = f"postgresql+asyncpg://postgres:{CONTAINER_PASSWORD}@127.0.0.1:{port}/novelist_test"
    try:
        asyncio.run(_wait_until_ready(url))

        async def prepare() -> None:
            engine = create_engine(url=url)
            try:
                await upgrade(engine)
            finally:
                await engine.dispose()

        asyncio.run(prepare())
        yield url
    finally:
        if container is not None:
            subprocess.run(
                [container[0], "rm", "-f", container[1]], check=False, capture_output=True
            )


@pytest.fixture
async def engine(database_url: str) -> AsyncIterator[AsyncEngine]:
    """An engine on a migrated database that is emptied before each test."""
    eng = create_engine(url=database_url)
    tables = ", ".join(f'"{t.name}"' for t in Base.metadata.sorted_tables)
    async with eng.begin() as conn:
        await conn.execute(text(f"TRUNCATE {tables} RESTART IDENTITY CASCADE"))
    try:
        yield eng
    finally:
        await eng.dispose()


@pytest.fixture
def sessions(engine: AsyncEngine) -> async_sessionmaker[AsyncSession]:
    return session_factory(engine)
