"""Idempotency keys in PostgreSQL."""

from __future__ import annotations

from typing import Any, cast

from sqlalchemy import CursorResult, delete, func, select, text, update
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession

from novelist.adapters.db.models import IdempotencyKeyRow
from novelist.domain.idempotency import Conflict, Fresh, InProgress, Outcome, Replay


class SqlIdempotency:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def begin(
        self,
        principal: str,
        key: str,
        request_hash: bytes,
        *,
        abandoned_after_seconds: int = 300,
    ) -> Outcome:
        claimed = await self._s.execute(
            pg_insert(IdempotencyKeyRow)
            .values(principal=principal, key=key, request_hash=request_hash)
            .on_conflict_do_nothing()
        )
        if cast("CursorResult[Any]", claimed).rowcount == 1:
            return Fresh()
        row = await self._s.scalar(
            select(IdempotencyKeyRow)
            .where(IdempotencyKeyRow.principal == principal, IdempotencyKeyRow.key == key)
            .with_for_update()
        )
        if row is None:  # purged between the insert and the read: claim it again
            return await self.begin(
                principal, key, request_hash, abandoned_after_seconds=abandoned_after_seconds
            )
        if row.request_hash != request_hash:
            return Conflict()
        if row.status_code is not None and row.response is not None:
            return Replay(row.status_code, dict(row.response))
        abandoned = await self._s.scalar(
            select(
                IdempotencyKeyRow.created_at
                < func.now() - text(f"interval '{int(abandoned_after_seconds)} seconds'")
            ).where(IdempotencyKeyRow.principal == principal, IdempotencyKeyRow.key == key)
        )
        if abandoned:  # whoever claimed it never finished: take it over
            await self._s.execute(
                update(IdempotencyKeyRow)
                .where(IdempotencyKeyRow.principal == principal, IdempotencyKeyRow.key == key)
                .values(created_at=func.now())
            )
            return Fresh()
        return InProgress()

    async def complete(
        self, principal: str, key: str, *, status_code: int, response: dict[str, Any]
    ) -> None:
        await self._s.execute(
            update(IdempotencyKeyRow)
            .where(IdempotencyKeyRow.principal == principal, IdempotencyKeyRow.key == key)
            .values(status_code=status_code, response=response)
        )

    async def purge(self, *, older_than_seconds: int) -> int:
        result = await self._s.execute(
            delete(IdempotencyKeyRow).where(
                IdempotencyKeyRow.created_at
                < func.now() - text(f"interval '{int(older_than_seconds)} seconds'")
            )
        )
        return cast("CursorResult[Any]", result).rowcount
