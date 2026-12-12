"""Read-side reports for people: the manuscript as Markdown, and what a novel cost."""

from __future__ import annotations

from dataclasses import dataclass
from decimal import Decimal

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from novelist.adapters.db.models import UsageEntryRow
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.application.ports import NotFoundError


async def export_markdown(sessions: async_sessionmaker[AsyncSession], novel_id: str) -> str:
    """Title, then each chapter's heading and the head text of its scenes, in manuscript order."""
    async with SqlUnitOfWork(sessions) as uow:
        novel = await uow.manuscript.get_novel(novel_id)
        if novel is None:
            raise NotFoundError(f"novel {novel_id} not found")
        branch = await uow.manuscript.main_branch(novel_id)
        chapters = await uow.manuscript.chapters(novel_id)
        scenes = await uow.manuscript.scenes(novel_id)
        parts = [f"# {novel.title}\n"]
        for chapter in chapters:
            parts.append(f"\n## {chapter.ordinal}. {chapter.title}\n".rstrip() + "\n")
            for scene in (s for s in scenes if s.chapter_id == chapter.id):
                head = await uow.manuscript.head_revision(branch.id, scene.id)
                if head is not None:
                    parts.append(f"\n{head.text.strip()}\n")
        return "".join(parts)


@dataclass(frozen=True)
class RoleCost:
    role: str
    calls: int
    settled_usd: Decimal
    reserved_unsettled_usd: Decimal
    input_tokens: int
    output_tokens: int


@dataclass(frozen=True)
class CostReport:
    roles: tuple[RoleCost, ...]
    words: int

    @property
    def total_usd(self) -> Decimal:
        return sum((r.settled_usd + r.reserved_unsettled_usd for r in self.roles), Decimal(0))

    @property
    def usd_per_thousand_words(self) -> Decimal | None:
        return (self.total_usd * 1000 / self.words) if self.words else None


async def cost_report(sessions: async_sessionmaker[AsyncSession], novel_id: str) -> CostReport:
    """Settled spend plus reservations that never settled (an attempt that may still be billed)."""
    async with sessions() as session:
        rows = (
            await session.execute(
                select(
                    UsageEntryRow.role,
                    func.count(),
                    func.coalesce(func.sum(UsageEntryRow.usd_settled), 0),
                    func.coalesce(
                        func.sum(UsageEntryRow.usd_reserved).filter(
                            UsageEntryRow.usd_settled.is_(None)
                        ),
                        0,
                    ),
                    func.coalesce(func.sum(UsageEntryRow.input_tokens), 0),
                    func.coalesce(func.sum(UsageEntryRow.output_tokens), 0),
                )
                .where(UsageEntryRow.novel_id == novel_id)
                .group_by(UsageEntryRow.role)
                .order_by(UsageEntryRow.role)
            )
        ).all()
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        words = 0
        for scene in await uow.manuscript.scenes(novel_id):
            head = await uow.manuscript.head_revision(branch.id, scene.id)
            words += len(head.text.split()) if head else 0
    return CostReport(
        roles=tuple(RoleCost(r[0], r[1], r[2], r[3], int(r[4]), int(r[5])) for r in rows),
        words=words,
    )
