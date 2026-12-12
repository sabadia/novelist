"""SQLAlchemy implementations of the storage ports."""

from __future__ import annotations

from collections.abc import Sequence
from types import TracebackType
from typing import Any, Self, cast

from pydantic import TypeAdapter
from sqlalchemy import CursorResult, insert, select, update
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from novelist.adapters.db.models import (
    AssertionRow,
    BranchHeadRow,
    BranchRow,
    CanonEventRow,
    ChapterRow,
    EntityRow,
    NovelRow,
    SceneRevisionRow,
    SceneRow,
)
from novelist.application.ports import NotFoundError, StaleRevisionError
from novelist.domain.canon import (
    Asserted,
    Assertion,
    CanonError,
    CanonErrorCode,
    CanonEvent,
    apply_event,
)
from novelist.domain.ids import new_id
from novelist.domain.manuscript import (
    Author,
    Branch,
    Chapter,
    Entity,
    EntityKind,
    Novel,
    Scene,
    SceneRevision,
)

_EVENT = TypeAdapter(CanonEvent)


class SqlManuscript:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def create_novel(self, novel: Novel) -> Branch:
        self._s.add(
            NovelRow(id=novel.id, title=novel.title, language=novel.language, premise=novel.premise)
        )
        await self._s.flush()  # the branch row references the novel
        branch = Branch(id=new_id(), novel_id=novel.id, name="main")
        self._s.add(BranchRow(id=branch.id, novel_id=novel.id, name=branch.name))
        await self._s.flush()
        return branch

    async def get_novel(self, novel_id: str) -> Novel | None:
        row = await self._s.get(NovelRow, novel_id)
        if row is None:
            return None
        return Novel.model_validate(
            {"id": row.id, "title": row.title, "language": row.language, "premise": row.premise}
        )

    async def main_branch(self, novel_id: str) -> Branch:
        row = (
            await self._s.execute(
                select(BranchRow).where(BranchRow.novel_id == novel_id, BranchRow.name == "main")
            )
        ).scalar_one_or_none()
        if row is None:
            raise NotFoundError(f"novel {novel_id} has no main branch")
        return Branch(id=row.id, novel_id=row.novel_id, name=row.name, parent_id=row.parent_id)

    async def add_entity(self, entity: Entity) -> None:
        self._s.add(
            EntityRow(
                id=entity.id,
                novel_id=entity.novel_id,
                kind=entity.kind.value,
                name=entity.name,
                aliases=list(entity.aliases),
                description=entity.description,
            )
        )
        await self._s.flush()

    async def entities(self, novel_id: str) -> list[Entity]:
        rows = (
            await self._s.execute(
                select(EntityRow).where(EntityRow.novel_id == novel_id).order_by(EntityRow.id)
            )
        ).scalars()
        return [
            Entity(
                id=r.id,
                novel_id=r.novel_id,
                kind=EntityKind(r.kind),
                name=r.name,
                aliases=tuple(r.aliases),
                description=r.description,
            )
            for r in rows
        ]

    async def add_chapter(self, chapter: Chapter) -> None:
        self._s.add(ChapterRow(**chapter.model_dump()))
        await self._s.flush()

    async def add_scene(self, scene: Scene) -> None:
        self._s.add(SceneRow(**scene.model_dump()))
        await self._s.flush()

    async def scenes(self, novel_id: str) -> list[Scene]:
        rows = (
            await self._s.execute(
                select(SceneRow).where(SceneRow.novel_id == novel_id).order_by(SceneRow.ordinal)
            )
        ).scalars()
        return [
            Scene(id=r.id, novel_id=r.novel_id, chapter_id=r.chapter_id, ordinal=r.ordinal)
            for r in rows
        ]

    async def add_revision(self, revision: SceneRevision) -> None:
        # A savepoint, so a stale write undoes only itself and the caller's transaction survives.
        async with self._s.begin_nested():
            await self._s.execute(
                insert(SceneRevisionRow).values(
                    id=revision.id,
                    scene_id=revision.scene_id,
                    branch_id=revision.branch_id,
                    parent_id=revision.parent_id,
                    text=revision.text,
                    language=revision.language,
                    author=revision.author.value,
                )
            )
            if revision.parent_id is None:
                claimed = await self._s.execute(
                    pg_insert(BranchHeadRow)
                    .values(
                        branch_id=revision.branch_id,
                        scene_id=revision.scene_id,
                        revision_id=revision.id,
                    )
                    .on_conflict_do_nothing()
                )
            else:
                # Compare-and-swap: move the head only if it is still the revision we built on.
                claimed = await self._s.execute(
                    update(BranchHeadRow)
                    .where(
                        BranchHeadRow.branch_id == revision.branch_id,
                        BranchHeadRow.scene_id == revision.scene_id,
                        BranchHeadRow.revision_id == revision.parent_id,
                    )
                    .values(revision_id=revision.id)
                )
            if cast("CursorResult[Any]", claimed).rowcount != 1:
                raise StaleRevisionError(
                    f"scene {revision.scene_id} moved on since revision {revision.parent_id}"
                )

    async def head_revision(self, branch_id: str, scene_id: str) -> SceneRevision | None:
        row = (
            await self._s.execute(
                select(SceneRevisionRow)
                .join(BranchHeadRow, BranchHeadRow.revision_id == SceneRevisionRow.id)
                .where(BranchHeadRow.branch_id == branch_id, BranchHeadRow.scene_id == scene_id)
            )
        ).scalar_one_or_none()
        return _revision(row) if row else None

    async def revision(self, revision_id: str) -> SceneRevision | None:
        row = await self._s.get(SceneRevisionRow, revision_id)
        return _revision(row) if row else None


def _revision(row: SceneRevisionRow) -> SceneRevision:
    return SceneRevision.model_validate(
        {
            "id": row.id,
            "scene_id": row.scene_id,
            "branch_id": row.branch_id,
            "parent_id": row.parent_id,
            "text": row.text,
            "language": row.language,
            "author": Author(row.author),
        }
    )


class SqlCanon:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def append(self, novel_id: str, branch_id: str, events: Sequence[CanonEvent]) -> None:
        if not events:
            return
        touched = {e.assertion.id if isinstance(e, Asserted) else e.assertion_id for e in events}
        rows = (
            (await self._s.execute(select(AssertionRow).where(AssertionRow.id.in_(touched))))
            .scalars()
            .all()
        )
        canon: dict[str, Assertion] = {}
        for row in rows:
            if (row.novel_id, row.branch_id) == (novel_id, branch_id):
                canon[row.id] = _assertion(row)
            elif any(isinstance(e, Asserted) and e.assertion.id == row.id for e in events):
                raise CanonError(
                    CanonErrorCode.DUPLICATE_ASSERTION,
                    f"assertion {row.id!r} already belongs to another branch or novel",
                )
        async with self._s.begin_nested():  # all or none
            for event in events:
                seq = (
                    await self._s.execute(
                        insert(CanonEventRow)
                        .values(
                            novel_id=novel_id,
                            branch_id=branch_id,
                            type=event.type,
                            assertion_id=(
                                event.assertion.id
                                if isinstance(event, Asserted)
                                else event.assertion_id
                            ),
                            payload=event.model_dump(mode="json"),
                        )
                        .returning(CanonEventRow.seq)
                    )
                ).scalar_one()
                apply_event(canon, event, seq)
            for assertion_id in touched:
                await self._s.execute(_upsert(novel_id, branch_id, canon[assertion_id]))

    async def events(self, novel_id: str, branch_id: str) -> list[CanonEvent]:
        rows = await self._s.execute(
            select(CanonEventRow.payload)
            .where(CanonEventRow.novel_id == novel_id, CanonEventRow.branch_id == branch_id)
            .order_by(CanonEventRow.seq)
        )
        return [_EVENT.validate_python(payload) for (payload,) in rows]

    async def assertions(
        self,
        novel_id: str,
        branch_id: str,
        *,
        subject: str | None = None,
        predicate: str | None = None,
    ) -> list[Assertion]:
        query = select(AssertionRow).where(
            AssertionRow.novel_id == novel_id, AssertionRow.branch_id == branch_id
        )
        if subject is not None:
            query = query.where(AssertionRow.subject == subject)
        if predicate is not None:
            query = query.where(AssertionRow.predicate == predicate)
        rows = (await self._s.execute(query.order_by(AssertionRow.seq))).scalars()
        return [_assertion(r) for r in rows]


def _assertion(row: AssertionRow) -> Assertion:
    return Assertion.model_validate(
        {
            "id": row.id,
            "subject": row.subject,
            "predicate": row.predicate,
            "object_entity": row.object_entity,
            "object_value": row.object_value,
            "kind": row.kind,
            "valid_from": row.valid_from,
            "valid_to": row.valid_to,
            "story_time": row.story_time,
            "known_to": None if row.known_to is None else tuple(row.known_to),
            "status": row.status,
            "origin": row.origin,
            "evidence": row.evidence,
            "seq": row.seq,
        }
    )


def _upsert(novel_id: str, branch_id: str, a: Assertion):
    values = {
        "id": a.id,
        "novel_id": novel_id,
        "branch_id": branch_id,
        "subject": a.subject,
        "predicate": a.predicate,
        "object_entity": a.object_entity,
        "object_value": a.object_value,
        "kind": a.kind.value,
        "valid_from": a.valid_from,
        "valid_to": a.valid_to,
        "story_time": a.story_time,
        "known_to": None if a.known_to is None else list(a.known_to),
        "status": a.status.value,
        "origin": a.origin.value,
        "evidence": [e.model_dump() for e in a.evidence],
        "seq": a.seq,
    }
    changeable = {k: values[k] for k in ("valid_to", "status", "evidence")}
    return (
        pg_insert(AssertionRow)
        .values(**values)
        .on_conflict_do_update(index_elements=[AssertionRow.id], set_=changeable)
    )


class SqlUnitOfWork:
    """One transaction over both repositories. Nothing is saved unless ``commit()`` is called."""

    manuscript: SqlManuscript
    canon: SqlCanon

    def __init__(self, factory: async_sessionmaker[AsyncSession]) -> None:
        self._factory = factory
        self._session: AsyncSession | None = None

    async def __aenter__(self) -> Self:
        self._session = self._factory()
        self.manuscript = SqlManuscript(self._session)
        self.canon = SqlCanon(self._session)
        return self

    async def __aexit__(
        self,
        exc_type: type[BaseException] | None,
        exc: BaseException | None,
        tb: TracebackType | None,
    ) -> None:
        if self._session is not None:
            await self._session.close()  # rolls back anything not committed

    async def commit(self) -> None:
        if self._session is None:
            raise RuntimeError("commit() outside the unit of work")
        await self._session.commit()
