"""Stale marks in PostgreSQL."""

from __future__ import annotations

from collections.abc import Sequence
from typing import cast

from sqlalchemy import CursorResult, func, select, update
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession

from novelist.adapters.db.models import RepairProposalRow, SceneRow, StaleMarkRow
from novelist.domain.impact import Reason, StaleMark
from novelist.domain.repairs import RepairProposal, RepairStatus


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


class SqlRepairs:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def propose(self, branch_id: str, proposal: RepairProposal) -> bool:
        """Store a proposal. False when one is already open for the same scene revision."""
        result = await self._s.execute(
            pg_insert(RepairProposalRow)
            .values(
                id=proposal.id,
                novel_id=proposal.novel_id,
                branch_id=branch_id,
                scene_id=proposal.scene_id,
                base_revision_id=proposal.base_revision_id,
                text=proposal.text,
                unresolved=proposal.unresolved,
                status=RepairStatus.PROPOSED.value,
                job_id=proposal.job_id,
            )
            .on_conflict_do_nothing()
        )
        return cast(CursorResult[tuple[()]], result).rowcount == 1

    async def get(self, proposal_id: str) -> RepairProposal | None:
        row = await self._s.get(RepairProposalRow, proposal_id)
        return _proposal(row) if row else None

    async def proposals(
        self,
        novel_id: str,
        branch_id: str,
        *,
        status: RepairStatus | None = None,
        scene_id: str | None = None,
    ) -> list[RepairProposal]:
        query = select(RepairProposalRow).where(
            RepairProposalRow.novel_id == novel_id, RepairProposalRow.branch_id == branch_id
        )
        if status is not None:
            query = query.where(RepairProposalRow.status == status.value)
        if scene_id is not None:
            query = query.where(RepairProposalRow.scene_id == scene_id)
        rows = (await self._s.execute(query.order_by(RepairProposalRow.id.desc()))).scalars()
        return [_proposal(r) for r in rows]

    async def decide(
        self,
        proposal_id: str,
        status: RepairStatus,
        *,
        published_revision_id: str | None = None,
    ) -> bool:
        """Move a proposed repair to its final status. False when it was not proposed any more."""
        result = await self._s.execute(
            update(RepairProposalRow)
            .where(
                RepairProposalRow.id == proposal_id,
                RepairProposalRow.status == RepairStatus.PROPOSED.value,
            )
            .values(
                status=status.value,
                published_revision_id=published_revision_id,
                decided_at=func.now(),
            )
        )
        return cast(CursorResult[tuple[()]], result).rowcount == 1

    async def supersede(self, branch_id: str, scene_id: str) -> int:
        """The scene changed: its open proposals were written against text that is gone."""
        result = await self._s.execute(
            update(RepairProposalRow)
            .where(
                RepairProposalRow.branch_id == branch_id,
                RepairProposalRow.scene_id == scene_id,
                RepairProposalRow.status == RepairStatus.PROPOSED.value,
            )
            .values(status=RepairStatus.SUPERSEDED.value, decided_at=func.now())
        )
        return cast(CursorResult[tuple[()]], result).rowcount


def _proposal(row: RepairProposalRow) -> RepairProposal:
    return RepairProposal(
        id=row.id,
        novel_id=row.novel_id,
        scene_id=row.scene_id,
        base_revision_id=row.base_revision_id,
        text=row.text,
        unresolved=row.unresolved,
        status=RepairStatus(row.status),
        job_id=row.job_id,
        published_revision_id=row.published_revision_id,
        created_at=row.created_at,
        decided_at=row.decided_at,
    )
