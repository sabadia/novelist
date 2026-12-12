"""Rendered exports in PostgreSQL, with an expiry."""

from __future__ import annotations

import datetime as dt
from typing import cast

from sqlalchemy import CursorResult, delete, func, select
from sqlalchemy.ext.asyncio import AsyncSession

from novelist.adapters.db.models import ExportRow
from novelist.domain.documents import ExportFile, ExportFormat


def _file(row: ExportRow) -> ExportFile:
    return ExportFile(
        id=row.id,
        novel_id=row.novel_id,
        branch_id=row.branch_id,
        format=ExportFormat(row.format),
        filename=row.filename,
        words=row.words,
        size_bytes=row.size_bytes,
        job_id=row.job_id,
        created_at=row.created_at,
        expires_at=row.expires_at,
    )


class SqlExports:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def add(self, export: ExportFile, content: bytes, *, ttl_seconds: int) -> None:
        self._s.add(
            ExportRow(
                id=export.id,
                novel_id=export.novel_id,
                branch_id=export.branch_id,
                format=export.format.value,
                filename=export.filename,
                words=export.words,
                size_bytes=len(content),
                content=content,
                job_id=export.job_id,
                expires_at=dt.datetime.now(dt.UTC) + dt.timedelta(seconds=ttl_seconds),
            )
        )
        await self._s.flush()

    async def get(self, export_id: str) -> ExportFile | None:
        row = await self._s.get(ExportRow, export_id)
        return _file(row) if row else None

    async def content(self, export_id: str) -> bytes | None:
        return await self._s.scalar(select(ExportRow.content).where(ExportRow.id == export_id))

    async def for_novel(
        self, novel_id: str, *, after: str | None = None, limit: int = 50
    ) -> list[ExportFile]:
        query = select(ExportRow).where(ExportRow.novel_id == novel_id)
        if after is not None:
            query = query.where(ExportRow.id < after)
        rows = (await self._s.execute(query.order_by(ExportRow.id.desc()).limit(limit))).scalars()
        return [_file(r) for r in rows]

    async def purge_expired(self) -> int:
        """Delete every export past its expiry. Returns how many went."""
        result = await self._s.execute(delete(ExportRow).where(ExportRow.expires_at <= func.now()))
        return cast(CursorResult[tuple[()]], result).rowcount
