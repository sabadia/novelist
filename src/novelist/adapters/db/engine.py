"""Engine and session construction."""

from __future__ import annotations

from sqlalchemy.ext.asyncio import (
    AsyncEngine,
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)

from novelist.config import Settings


def create_engine(settings: Settings | None = None, *, url: str | None = None) -> AsyncEngine:
    """An async engine for the configured database. ``url`` overrides the settings."""
    target = url or (settings or Settings()).database_url.get_secret_value()
    return create_async_engine(target, pool_pre_ping=True)


def session_factory(engine: AsyncEngine) -> async_sessionmaker[AsyncSession]:
    # expire_on_commit=False: objects stay readable after commit, as asyncio code expects.
    return async_sessionmaker(engine, expire_on_commit=False)
