"""The storage of OAuth sign-ins: registered clients and the short-lived grants of a sign-in.

A grant is kept by the digest of its secret, so a database read gives nobody a code or a refresh
token. ``take`` uses a grant once: one statement checks that it is fresh and marks it used, so two
requests with the same code cannot both succeed.
"""

from __future__ import annotations

import datetime as dt
import hashlib
from typing import Any

from sqlalchemy import func, select, update
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from novelist.adapters.db.models import OAuthClientRow, OAuthGrantRow
from novelist.domain.ids import new_id


def digest(kind: str, secret: str) -> bytes:
    return hashlib.sha256(f"oauth:{kind}:{secret}".encode()).digest()


class OAuthStore:
    def __init__(self, sessions: async_sessionmaker[AsyncSession]) -> None:
        self._sessions = sessions

    async def client(self, client_id: str) -> dict[str, Any] | None:
        async with self._sessions() as session:
            row = await session.get(OAuthClientRow, client_id)
            return None if row is None else dict(row.info)

    async def count_clients(self) -> int:
        async with self._sessions() as session:
            return int(await session.scalar(select(func.count()).select_from(OAuthClientRow)) or 0)

    async def save_client(self, client_id: str, info: dict[str, Any]) -> None:
        async with self._sessions.begin() as session:
            await session.execute(
                pg_insert(OAuthClientRow)
                .values(client_id=client_id, info=info)
                .on_conflict_do_update(index_elements=["client_id"], set_={"info": info})
            )

    async def put(
        self,
        kind: str,
        secret: str,
        *,
        client_id: str,
        data: dict[str, Any],
        expires_at: dt.datetime,
    ) -> None:
        async with self._sessions.begin() as session:
            session.add(
                OAuthGrantRow(
                    id=new_id(),
                    kind=kind,
                    digest=digest(kind, secret),
                    client_id=client_id,
                    data=data,
                    expires_at=expires_at,
                )
            )

    async def peek(
        self, kind: str, secret: str, *, now: dt.datetime
    ) -> tuple[str, dict[str, Any]] | None:
        """The client and data of a fresh, unused grant, without using it."""
        async with self._sessions() as session:
            row = await session.scalar(
                select(OAuthGrantRow).where(
                    OAuthGrantRow.digest == digest(kind, secret),
                    OAuthGrantRow.kind == kind,
                    OAuthGrantRow.used_at.is_(None),
                    OAuthGrantRow.expires_at > now,
                )
            )
            return None if row is None else (row.client_id, dict(row.data))

    async def take(
        self, kind: str, secret: str, *, now: dt.datetime
    ) -> tuple[str, dict[str, Any]] | None:
        """Use a fresh grant once. ``None`` if it is unknown, used or expired."""
        async with self._sessions.begin() as session:
            row = (
                await session.execute(
                    update(OAuthGrantRow)
                    .where(
                        OAuthGrantRow.digest == digest(kind, secret),
                        OAuthGrantRow.kind == kind,
                        OAuthGrantRow.used_at.is_(None),
                        OAuthGrantRow.expires_at > now,
                    )
                    .values(used_at=now)
                    .returning(OAuthGrantRow.client_id, OAuthGrantRow.data)
                )
            ).first()
            return None if row is None else (row[0], dict(row[1]))

    async def client_of_token(self, token_id: str) -> str | None:
        """The client an access token was issued to (its refresh grant remembers the token)."""
        async with self._sessions() as session:
            return await session.scalar(
                select(OAuthGrantRow.client_id).where(
                    OAuthGrantRow.kind == "refresh",
                    OAuthGrantRow.data["token_id"].astext == token_id,
                )
            )
