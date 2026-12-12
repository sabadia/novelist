"""Stale marks in PostgreSQL."""

from __future__ import annotations

from collections.abc import Sequence
from typing import cast

from sqlalchemy import CursorResult, func, select, update
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession

from novelist.adapters.db.models import SceneRow, StaleMarkRow
from novelist.domain.impact import Reason, StaleMark


class SqlImpact:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def mark(self, novel_id: str, branch_id: str, marks: Sequence[StaleMark]) -> int:
        """Record the marks. One per scene and cause revision; a repeat changes nothing."""
        added = 0
        for m in marks:
            result = await self._s.execute(
                pg_insert(StaleMarkRow)
                .values(
                    id=m.id,
                    novel_id=novel_id,
                    branch_id=branch_id,
                    scene_id=m.scene_id,
                    cause_scene_id=m.cause_scene_id,
                    cause_revision_id=m.cause_revision_id,
                    reasons=[r.model_dump(mode="json") for r in m.reasons],
                )
                .on_conflict_do_nothing()
            )
            added += cast(CursorResult[tuple[()]], result).rowcount
        return added

    async def open_marks(self, novel_id: str, branch_id: str) -> list[StaleMark]:
        rows = (
            await self._s.execute(
                select(StaleMarkRow)
                .join(SceneRow, SceneRow.id == StaleMarkRow.scene_id)
                .where(
                    StaleMarkRow.novel_id == novel_id,
                    StaleMarkRow.branch_id == branch_id,
                    StaleMarkRow.cleared_at.is_(None),
                )
                .order_by(SceneRow.ordinal, StaleMarkRow.created_at, StaleMarkRow.id)
            )
        ).scalars()
        return [_mark(r) for r in rows]

    async def clear(self, branch_id: str, scene_id: str) -> int:
        """The scene was reviewed or rewritten: its open marks are done."""
        result = await self._s.execute(
            update(StaleMarkRow)
            .where(
                StaleMarkRow.branch_id == branch_id,
                StaleMarkRow.scene_id == scene_id,
                StaleMarkRow.cleared_at.is_(None),
            )
            .values(cleared_at=func.now())
        )
        return cast(CursorResult[tuple[()]], result).rowcount


def _mark(row: StaleMarkRow) -> StaleMark:
    return StaleMark(
        id=row.id,
        scene_id=row.scene_id,
        cause_scene_id=row.cause_scene_id,
        cause_revision_id=row.cause_revision_id,
        reasons=tuple(Reason.model_validate(r) for r in row.reasons),
        created_at=row.created_at,
    )
