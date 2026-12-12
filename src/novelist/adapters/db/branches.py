"""Branches in PostgreSQL: a fork shares its parent's revisions and copies only pointers.

Revisions are immutable, so two branches can point at the same one. A fork copies the heads (which
revision each scene is at), the passage index for those heads (with their embeddings, so nothing is
embedded twice) and the chapter summaries; the canon is copied by the caller from
:func:`novelist.domain.branching.fork_canon`, with new ids.
"""

from __future__ import annotations

from sqlalchemy import select, text
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession

from novelist.adapters.db.models import BranchRow, BranchSummaryRow, ChapterRow
from novelist.application.ports import NotFoundError
from novelist.domain.ids import new_id
from novelist.domain.manuscript import Branch


def _branch(row: BranchRow) -> Branch:
    return Branch(
        id=row.id,
        novel_id=row.novel_id,
        name=row.name,
        parent_id=row.parent_id,
        forked_at=row.forked_at,
    )


class SqlBranches:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def for_novel(self, novel_id: str) -> list[Branch]:
        rows = (
            await self._s.execute(
                select(BranchRow)
                .where(BranchRow.novel_id == novel_id)
                .order_by(BranchRow.created_at, BranchRow.id)
            )
        ).scalars()
        return [_branch(r) for r in rows]

    async def by_name(self, novel_id: str, name: str) -> Branch | None:
        row = (
            await self._s.execute(
                select(BranchRow).where(BranchRow.novel_id == novel_id, BranchRow.name == name)
            )
        ).scalar_one_or_none()
        return _branch(row) if row else None

    async def get(self, branch_id: str) -> Branch | None:
        row = await self._s.get(BranchRow, branch_id)
        return _branch(row) if row else None

    async def fork(
        self, novel_id: str, parent: Branch, name: str, *, at_ordinal: int | None
    ) -> Branch:
        """A new branch holding the parent's text up to and including scene ``at_ordinal``."""
        branch = Branch(
            id=new_id(), novel_id=novel_id, name=name, parent_id=parent.id, forked_at=at_ordinal
        )
        self._s.add(
            BranchRow(
                id=branch.id,
                novel_id=novel_id,
                name=name,
                parent_id=parent.id,
                forked_at=at_ordinal,
            )
        )
        await self._s.flush()
        params = {"parent": parent.id, "new": branch.id, "at": at_ordinal}
        await self._s.execute(
            text(
                """
                INSERT INTO branch_heads (branch_id, scene_id, revision_id)
                SELECT CAST(:new AS uuid), h.scene_id, h.revision_id
                FROM branch_heads h JOIN scenes s ON s.id = h.scene_id
                WHERE h.branch_id = CAST(:parent AS uuid)
                  AND (CAST(:at AS integer) IS NULL OR s.ordinal <= CAST(:at AS integer))
                """
            ),
            params,
        )
        await self._s.execute(
            text(
                """
                INSERT INTO passages (id, novel_id, branch_id, scene_id, revision_id, scene_ordinal,
                                      start_offset, end_offset, text, language, embedding,
                                      embedding_model)
                SELECT uuidv7(), p.novel_id, CAST(:new AS uuid), p.scene_id, p.revision_id,
                       p.scene_ordinal, p.start_offset, p.end_offset, p.text, p.language,
                       p.embedding, p.embedding_model
                FROM passages p
                JOIN branch_heads h ON h.branch_id = CAST(:new AS uuid)
                 AND h.scene_id = p.scene_id AND h.revision_id = p.revision_id
                WHERE p.branch_id = CAST(:parent AS uuid)
                """
            ),
            params,
        )
        kept = await self._kept_chapters(novel_id, at_ordinal)
        for chapter_id, summary in (await self.summaries(parent.id)).items():
            if chapter_id in kept and summary:
                await self._s.execute(
                    pg_insert(BranchSummaryRow)
                    .values(branch_id=branch.id, chapter_id=chapter_id, summary=summary)
                    .on_conflict_do_nothing()
                )
        return branch

    async def _kept_chapters(self, novel_id: str, at_ordinal: int | None) -> set[str]:
        """Chapters whose scenes all lie at or before the fork point."""
        rows = await self._s.execute(
            text(
                """
                SELECT c.id FROM chapters c
                WHERE c.novel_id = CAST(:novel AS uuid)
                  AND (CAST(:at AS integer) IS NULL OR NOT EXISTS (
                        SELECT 1 FROM scenes s
                        WHERE s.chapter_id = c.id AND s.ordinal > CAST(:at AS integer)))
                """
            ),
            {"novel": novel_id, "at": at_ordinal},
        )
        return {str(r[0]) for r in rows}

    async def summaries(self, branch_id: str) -> dict[str, str]:
        """Chapter id to its summary on this branch. Main's live on the chapters themselves."""
        branch = await self.get(branch_id)
        if branch is None:
            raise NotFoundError(f"branch {branch_id} not found")
        if branch.parent_id is None:
            rows = await self._s.execute(
                select(ChapterRow.id, ChapterRow.summary).where(
                    ChapterRow.novel_id == branch.novel_id
                )
            )
            return {str(i): s for i, s in rows}
        rows = await self._s.execute(
            select(BranchSummaryRow.chapter_id, BranchSummaryRow.summary).where(
                BranchSummaryRow.branch_id == branch_id
            )
        )
        return {str(i): s for i, s in rows}

    async def set_summary(self, branch_id: str, chapter_id: str, summary: str) -> None:
        branch = await self.get(branch_id)
        if branch is None:
            raise NotFoundError(f"branch {branch_id} not found")
        if branch.parent_id is None:
            return  # main's summary is written through the chapter, which also bumps its version
        statement = pg_insert(BranchSummaryRow).values(
            branch_id=branch_id, chapter_id=chapter_id, summary=summary
        )
        await self._s.execute(
            statement.on_conflict_do_update(
                index_elements=["branch_id", "chapter_id"], set_={"summary": summary}
            )
        )
