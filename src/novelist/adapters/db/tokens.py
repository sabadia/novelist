"""API tokens and their per-novel grants. Only digests are stored, never a token."""

from __future__ import annotations

import datetime as dt
from typing import Any, cast

from sqlalchemy import CursorResult, delete, select, update
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession

from novelist.adapters.db.models import ApiTokenRow, MembershipRow
from novelist.application.ports import NotFoundError
from novelist.domain.auth import Role, TokenRecord


class SqlTokens:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def create(self, record: TokenRecord, digest: bytes) -> None:
        self._s.add(
            ApiTokenRow(
                id=record.id,
                name=record.name,
                digest=digest,
                role=record.role.value,
                expires_at=record.expires_at,
                adult_content_at=record.adult_content_at,
                agent=record.agent,
            )
        )
        await self._s.flush()
        for novel_id, role in record.grants.items():
            await self.grant(record.id, novel_id, role)

    async def _grants(self, token_ids: list[str]) -> dict[str, dict[str, Role]]:
        found: dict[str, dict[str, Role]] = {t: {} for t in token_ids}
        rows = await self._s.execute(
            select(MembershipRow.token_id, MembershipRow.novel_id, MembershipRow.role).where(
                MembershipRow.token_id.in_(token_ids)
            )
        )
        for token_id, novel_id, role in rows:
            found[token_id][novel_id] = Role(role)
        return found

    async def _records(self, rows: list[ApiTokenRow]) -> list[TokenRecord]:
        grants = await self._grants([r.id for r in rows]) if rows else {}
        return [
            TokenRecord(
                id=r.id,
                name=r.name,
                role=Role(r.role),
                revoked=r.revoked,
                created_at=r.created_at,
                expires_at=r.expires_at,
                grants=grants[r.id],
                adult_content_at=r.adult_content_at,
                agent=r.agent,
            )
            for r in rows
        ]

    async def find(self, digest: bytes) -> TokenRecord | None:
        row = await self._s.scalar(select(ApiTokenRow).where(ApiTokenRow.digest == digest))
        return (await self._records([row]))[0] if row else None

    async def get(self, token_id: str) -> TokenRecord | None:
        row = await self._s.get(ApiTokenRow, token_id)
        return (await self._records([row]))[0] if row else None

    async def page(
        self, *, after: str | None = None, limit: int = 50, agent_only: bool = False
    ) -> list[TokenRecord]:
        query = select(ApiTokenRow).order_by(ApiTokenRow.id).limit(limit)
        if agent_only:
            query = query.where(ApiTokenRow.agent.is_(True))
        if after is not None:
            query = query.where(ApiTokenRow.id > after)
        rows = list((await self._s.execute(query)).scalars())
        return await self._records(rows)

    async def revoke(self, token_id: str) -> None:
        result = await self._s.execute(
            update(ApiTokenRow).where(ApiTokenRow.id == token_id).values(revoked=True)
        )
        if cast("CursorResult[Any]", result).rowcount != 1:
            raise NotFoundError(f"token {token_id} not found")

    async def set_adult_content(self, token_id: str, at: dt.datetime | None) -> None:
        """Record when the owner allowed this token explicit novels, or ``None`` to take it back."""
        result = await self._s.execute(
            update(ApiTokenRow).where(ApiTokenRow.id == token_id).values(adult_content_at=at)
        )
        if cast("CursorResult[Any]", result).rowcount != 1:
            raise NotFoundError(f"token {token_id} not found")

    async def grant(self, token_id: str, novel_id: str, role: Role) -> None:
        await self._s.execute(
            pg_insert(MembershipRow)
            .values(token_id=token_id, novel_id=novel_id, role=role.value)
            .on_conflict_do_update(
                index_elements=["token_id", "novel_id"], set_={"role": role.value}
            )
        )

    async def ungrant(self, token_id: str, novel_id: str) -> None:
        await self._s.execute(
            delete(MembershipRow).where(
                MembershipRow.token_id == token_id, MembershipRow.novel_id == novel_id
            )
        )
