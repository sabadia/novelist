"""SQLAlchemy implementations of the storage ports."""

from __future__ import annotations

from collections.abc import Collection, Mapping, Sequence
from decimal import Decimal
from types import TracebackType
from typing import Any, Self, cast

from pydantic import TypeAdapter
from sqlalchemy import (
    ARRAY,
    CursorResult,
    Text,
    bindparam,
    delete,
    func,
    insert,
    select,
    text,
    update,
)
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from novelist.adapters.db.branches import SqlBranches
from novelist.adapters.db.exports import SqlExports
from novelist.adapters.db.idempotency import SqlIdempotency
from novelist.adapters.db.impact import SqlImpact, SqlRepairs
from novelist.adapters.db.jobs import SqlJobs
from novelist.adapters.db.models import (
    AssertionRow,
    BranchHeadRow,
    BranchRow,
    CanonEventRow,
    ChapterRow,
    EntityRow,
    NovelRow,
    PassageRow,
    RepairProposalRow,
    SceneRevisionRow,
    SceneRow,
    StaleMarkRow,
)
from novelist.adapters.db.pairing import SqlPairing
from novelist.adapters.db.providers import (
    SqlAudit,
    SqlConfigDocuments,
    SqlConfigState,
    SqlProviders,
)
from novelist.adapters.db.tokens import SqlTokens
from novelist.adapters.db.vector import to_literal
from novelist.adapters.db.workers import SqlWorkers
from novelist.application.ports import (
    UNSET,
    EntityInUseError,
    NotFoundError,
    StaleRevisionError,
    StaleVersionError,
    Unset,
)
from novelist.domain.canon import (
    Asserted,
    Assertion,
    AssertionKind,
    AssertionStatus,
    CanonError,
    CanonErrorCode,
    CanonEvent,
    Origin,
    apply_event,
)
from novelist.domain.content import ContentProfile
from novelist.domain.ids import new_id
from novelist.domain.manuscript import (
    EMBEDDING_DIMENSIONS,
    Author,
    Branch,
    Chapter,
    Entity,
    EntityKind,
    Novel,
    Passage,
    Scene,
    SceneRevision,
)

_EVENT = TypeAdapter(CanonEvent)


class SqlManuscript:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def create_novel(self, novel: Novel) -> Branch:
        self._s.add(
            NovelRow(
                id=novel.id,
                title=novel.title,
                language=novel.language,
                premise=novel.premise,
                style_guide=novel.style_guide,
                world_rules=list(novel.world_rules),
                arcs=list(novel.arcs),
                content=novel.content.model_dump(mode="json"),
            )
        )
        await self._s.flush()  # the branch row references the novel
        branch = Branch(id=new_id(), novel_id=novel.id, name="main")
        self._s.add(BranchRow(id=branch.id, novel_id=novel.id, name=branch.name))
        await self._s.flush()
        return branch

    async def get_novel(self, novel_id: str) -> Novel | None:
        row = await self._s.get(NovelRow, novel_id)
        return _novel(row) if row else None

    async def explicit_novels(self) -> list[str]:
        """The ids of the novels rated explicit."""
        rows = await self._s.execute(
            select(NovelRow.id).where(NovelRow.content["rating"].astext == "explicit")
        )
        return list(rows.scalars())

    async def list_novels(
        self,
        *,
        after: str | None = None,
        limit: int = 50,
        only: Collection[str] | None = None,
        exclude: Collection[str] = (),
    ) -> list[Novel]:
        query = select(NovelRow).order_by(NovelRow.id).limit(limit)
        if exclude:
            query = query.where(NovelRow.id.not_in(list(exclude)))
        if after is not None:
            query = query.where(NovelRow.id > after)
        if only is not None:
            query = query.where(NovelRow.id.in_(list(only)))
        return [_novel(r) for r in (await self._s.execute(query)).scalars()]

    async def _edit(
        self, table: Any, object_id: str, expected_version: int, values: dict[str, Any], what: str
    ) -> Any:
        """Apply ``values`` only if the object is still at ``expected_version``, and bump it."""
        row = (
            await self._s.execute(
                update(table)
                .where(table.id == object_id, table.version == expected_version)
                .values(**values, version=table.version + 1)
                .returning(table)
            )
        ).scalar_one_or_none()
        if row is not None:
            return row
        current = await self._s.scalar(select(table.version).where(table.id == object_id))
        if current is None:
            raise NotFoundError(f"{what} {object_id} not found")
        raise StaleVersionError(current)

    async def update_novel(
        self,
        novel_id: str,
        *,
        expected_version: int,
        title: str | None = None,
        premise: str | None = None,
        style_guide: str | None = None,
        world_rules: Sequence[str] | None = None,
        arcs: Sequence[str] | None = None,
        content: ContentProfile | None = None,
    ) -> Novel:
        values: dict[str, Any] = {
            "title": title,
            "premise": premise,
            "style_guide": style_guide,
            "world_rules": None if world_rules is None else list(world_rules),
            "arcs": None if arcs is None else list(arcs),
            "content": None if content is None else content.model_dump(mode="json"),
        }
        row = await self._edit(
            NovelRow,
            novel_id,
            expected_version,
            {k: v for k, v in values.items() if v is not None},
            "novel",
        )
        return _novel(row)

    async def set_novel_settings(
        self,
        novel_id: str,
        *,
        expected_version: int,
        usd_budget: Decimal | None,
        role_tiers: Mapping[str, str],
    ) -> Novel:
        """Replace the novel's spending cap and tier choices together. Raises
        :class:`StaleVersionError` or :class:`NotFoundError`."""
        row = await self._edit(
            NovelRow,
            novel_id,
            expected_version,
            {"usd_budget": usd_budget, "role_tiers": dict(role_tiers)},
            "novel",
        )
        return _novel(row)

    async def delete_novel(self, novel_id: str) -> None:
        result = await self._s.execute(delete(NovelRow).where(NovelRow.id == novel_id))
        if cast("CursorResult[Any]", result).rowcount != 1:
            raise NotFoundError(f"novel {novel_id} not found")

    async def set_bible(
        self,
        novel_id: str,
        *,
        premise: str,
        style_guide: str,
        world_rules: Sequence[str],
        arcs: Sequence[str],
    ) -> None:
        result = await self._s.execute(
            update(NovelRow)
            .where(NovelRow.id == novel_id)
            .values(
                premise=premise,
                style_guide=style_guide,
                world_rules=list(world_rules),
                arcs=list(arcs),
                version=NovelRow.version + 1,
            )
        )
        if cast("CursorResult[Any]", result).rowcount != 1:
            raise NotFoundError(f"novel {novel_id} not found")

    async def chapters(self, novel_id: str) -> list[Chapter]:
        rows = (
            await self._s.execute(
                select(ChapterRow)
                .where(ChapterRow.novel_id == novel_id)
                .order_by(ChapterRow.ordinal)
            )
        ).scalars()
        return [_chapter(r) for r in rows]

    async def get_chapter(self, chapter_id: str) -> Chapter | None:
        row = await self._s.get(ChapterRow, chapter_id)
        return _chapter(row) if row else None

    async def update_chapter(
        self,
        chapter_id: str,
        *,
        expected_version: int,
        title: str | None = None,
        outline: str | None = None,
    ) -> Chapter:
        values = {k: v for k, v in {"title": title, "outline": outline}.items() if v is not None}
        return _chapter(
            await self._edit(ChapterRow, chapter_id, expected_version, values, "chapter")
        )

    async def set_chapter_summary(self, chapter_id: str, summary: str) -> None:
        await self._s.execute(
            update(ChapterRow)
            .where(ChapterRow.id == chapter_id)
            .values(summary=summary, version=ChapterRow.version + 1)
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
        return [_entity(r) for r in rows]

    async def get_entity(self, entity_id: str) -> Entity | None:
        row = await self._s.get(EntityRow, entity_id)
        return _entity(row) if row else None

    async def update_entity(
        self,
        entity_id: str,
        *,
        expected_version: int,
        name: str | None = None,
        aliases: Sequence[str] | None = None,
        description: str | None = None,
    ) -> Entity:
        values: dict[str, Any] = {
            "name": name,
            "aliases": None if aliases is None else list(aliases),
            "description": description,
        }
        row = await self._edit(
            EntityRow,
            entity_id,
            expected_version,
            {k: v for k, v in values.items() if v is not None},
            "entity",
        )
        return _entity(row)

    async def delete_entity(self, entity_id: str, *, expected_version: int) -> None:
        row = await self._s.get(EntityRow, entity_id)
        if row is None:
            raise NotFoundError(f"entity {entity_id} not found")
        if row.version != expected_version:
            raise StaleVersionError(row.version)
        used = await self._s.scalar(
            select(AssertionRow.id)
            .where(
                AssertionRow.novel_id == row.novel_id,
                (AssertionRow.subject == entity_id) | (AssertionRow.object_entity == entity_id),
            )
            .limit(1)
        )
        if used is not None:
            raise EntityInUseError(f"entity {entity_id} is still used by canon")
        await self._s.execute(delete(EntityRow).where(EntityRow.id == entity_id))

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
        return [_scene(r) for r in rows]

    async def get_scene(self, scene_id: str) -> Scene | None:
        row = await self._s.get(SceneRow, scene_id)
        return _scene(row) if row else None

    async def update_scene(
        self,
        scene_id: str,
        *,
        expected_version: int,
        brief: str | None = None,
        heat: int | Unset | None = UNSET,
    ) -> Scene:
        values: dict[str, Any] = {} if brief is None else {"brief": brief}
        if not isinstance(heat, Unset):
            values["heat"] = heat
        return _scene(await self._edit(SceneRow, scene_id, expected_version, values, "scene"))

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
                    job_id=revision.job_id,
                    token_id=revision.token_id,
                    step=revision.step,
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
            # Repairs written against the old text no longer apply to the new one.
            await self._s.execute(
                update(RepairProposalRow)
                .where(
                    RepairProposalRow.branch_id == revision.branch_id,
                    RepairProposalRow.scene_id == revision.scene_id,
                    RepairProposalRow.status == "proposed",
                )
                .values(status="superseded", decided_at=func.now())
            )
            # A rewritten scene has been looked at: whatever made it stale is dealt with.
            await self._s.execute(
                update(StaleMarkRow)
                .where(
                    StaleMarkRow.branch_id == revision.branch_id,
                    StaleMarkRow.scene_id == revision.scene_id,
                    StaleMarkRow.cleared_at.is_(None),
                )
                .values(cleared_at=func.now())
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

    async def heads(self, branch_id: str) -> dict[str, str]:
        rows = await self._s.execute(
            select(BranchHeadRow.scene_id, BranchHeadRow.revision_id).where(
                BranchHeadRow.branch_id == branch_id
            )
        )
        return {scene_id: revision_id for scene_id, revision_id in rows}

    async def revision(self, revision_id: str) -> SceneRevision | None:
        row = await self._s.get(SceneRevisionRow, revision_id)
        return _revision(row) if row else None

    async def revisions(
        self, branch_id: str, scene_id: str, *, after: str | None = None, limit: int = 50
    ) -> list[SceneRevision]:
        query = (
            select(SceneRevisionRow)
            .where(SceneRevisionRow.branch_id == branch_id, SceneRevisionRow.scene_id == scene_id)
            .order_by(SceneRevisionRow.id)
            .limit(limit)
        )
        if after is not None:
            query = query.where(SceneRevisionRow.id > after)
        return [_revision(r) for r in (await self._s.execute(query)).scalars()]


def _novel(row: NovelRow) -> Novel:
    return Novel.model_validate(
        {
            "id": row.id,
            "title": row.title,
            "language": row.language,
            "premise": row.premise,
            "style_guide": row.style_guide,
            "world_rules": tuple(row.world_rules),
            "arcs": tuple(row.arcs),
            "version": row.version,
            "usd_budget": row.usd_budget,
            "role_tiers": dict(row.role_tiers or {}),
            "content": dict(row.content or {}),
        }
    )


def _entity(row: EntityRow) -> Entity:
    return Entity(
        id=row.id,
        novel_id=row.novel_id,
        kind=EntityKind(row.kind),
        name=row.name,
        aliases=tuple(row.aliases),
        description=row.description,
        version=row.version,
    )


def _chapter(row: ChapterRow) -> Chapter:
    return Chapter(
        id=row.id,
        novel_id=row.novel_id,
        ordinal=row.ordinal,
        title=row.title,
        outline=row.outline,
        summary=row.summary,
        version=row.version,
    )


def _scene(row: SceneRow) -> Scene:
    return Scene(
        id=row.id,
        novel_id=row.novel_id,
        chapter_id=row.chapter_id,
        ordinal=row.ordinal,
        brief=row.brief,
        heat=row.heat,
        version=row.version,
    )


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
            "job_id": row.job_id,
            "token_id": row.token_id,
            "step": row.step,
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

    async def search(
        self,
        novel_id: str,
        branch_id: str,
        *,
        text: str | None = None,
        subject: str | None = None,
        predicate: str | None = None,
        kind: AssertionKind | None = None,
        status: AssertionStatus | None = None,
        origin: Origin | None = None,
        as_of: int | None = None,
        after_seq: int | None = None,
        limit: int = 50,
    ) -> list[Assertion]:
        query = select(AssertionRow).where(
            AssertionRow.novel_id == novel_id, AssertionRow.branch_id == branch_id
        )
        if text:
            pattern = "%" + text.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_") + "%"
            query = query.where(
                AssertionRow.predicate.ilike(pattern, escape="\\")
                | AssertionRow.object_value.ilike(pattern, escape="\\")
            )
        for column, value in (
            (AssertionRow.subject, subject),
            (AssertionRow.predicate, predicate),
            (AssertionRow.kind, kind.value if kind else None),
            (AssertionRow.status, status.value if status else None),
            (AssertionRow.origin, origin.value if origin else None),
        ):
            if value is not None:
                query = query.where(column == value)
        if as_of is not None:
            query = query.where(
                AssertionRow.valid_from <= as_of,
                (AssertionRow.valid_to.is_(None)) | (AssertionRow.valid_to > as_of),
            )
        if after_seq is not None:
            query = query.where(AssertionRow.seq > after_seq)
        rows = (await self._s.execute(query.order_by(AssertionRow.seq).limit(limit))).scalars()
        return [_assertion(r) for r in rows]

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


_FROM = """
    FROM passages p
    JOIN branch_heads h
      ON h.branch_id = p.branch_id AND h.scene_id = p.scene_id AND h.revision_id = p.revision_id
"""
_WHERE = (
    "WHERE p.novel_id = CAST(:novel AS uuid) AND p.branch_id = CAST(:branch AS uuid) "
    "AND p.scene_ordinal < :before"
)
_SCOPE = f"{_FROM} {_WHERE}"
SIMILARITY_FLOOR = 0.6  # pg_trgm's own default for word similarity
_COLUMNS = (
    "p.id, p.novel_id, p.branch_id, p.scene_id, p.revision_id, p.scene_ordinal, "
    "p.start_offset, p.end_offset, p.text, p.language"
)
_TEXT_ARRAY = ARRAY(Text())


def _to_passage(r: Any) -> Passage:
    return Passage.model_validate(
        {
            "id": str(r.id),
            "novel_id": str(r.novel_id),
            "branch_id": str(r.branch_id),
            "scene_id": str(r.scene_id),
            "revision_id": str(r.revision_id),
            "scene_ordinal": r.scene_ordinal,
            "start": r.start_offset,
            "end": r.end_offset,
            "text": r.text,
            "language": r.language,
        }
    )


def _like_pattern(name: str) -> str:
    escaped = name.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    return f"%{escaped}%"


class SqlPassages:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def index(self, passages: Sequence[Passage]) -> None:
        if not passages:
            return
        rows = [
            {
                "id": p.id,
                "novel_id": p.novel_id,
                "branch_id": p.branch_id,
                "scene_id": p.scene_id,
                "revision_id": p.revision_id,
                "scene_ordinal": p.scene_ordinal,
                "start_offset": p.start,
                "end_offset": p.end,
                "text": p.text,
                "language": p.language,
            }
            for p in passages
        ]
        await self._s.execute(pg_insert(PassageRow).values(rows).on_conflict_do_nothing())

    async def _fetch(
        self,
        sql: str,
        novel_id: str,
        branch_id: str,
        before_ordinal: int,
        limit: int,
        **params: object,
    ) -> list[Passage]:
        statement = text(sql)
        for name, value in params.items():
            if isinstance(value, list):
                statement = statement.bindparams(bindparam(name, value, type_=_TEXT_ARRAY))
            else:
                statement = statement.bindparams(**{name: value})
        rows = await self._s.execute(
            statement.bindparams(
                novel=novel_id, branch=branch_id, before=before_ordinal, limit=limit
            )
        )
        return [_to_passage(r) for r in rows]

    async def by_entity_names(
        self,
        novel_id: str,
        branch_id: str,
        names: Sequence[str],
        *,
        before_ordinal: int,
        limit: int,
    ) -> list[Passage]:
        patterns = [_like_pattern(n) for n in dict.fromkeys(names) if n.strip()]
        if not patterns:
            return []
        sql = f"""
            SELECT {_COLUMNS},
                   (SELECT count(*) FROM unnest(CAST(:patterns AS text[])) pat
                    WHERE p.text ILIKE pat) AS hits
            {_SCOPE} AND p.text ILIKE ANY (CAST(:patterns AS text[]))
            ORDER BY hits DESC, p.scene_ordinal DESC, p.start_offset, p.id
            LIMIT :limit
        """  # noqa: S608 - the only interpolated parts are module constants
        return await self._fetch(sql, novel_id, branch_id, before_ordinal, limit, patterns=patterns)

    async def by_fulltext(
        self,
        novel_id: str,
        branch_id: str,
        terms: Sequence[str],
        *,
        before_ordinal: int,
        limit: int,
    ) -> list[Passage]:
        if not terms:
            return []
        query = " | ".join(f"'{t}'" for t in terms)  # terms are letters, marks and digits only
        sql = f"""
            SELECT {_COLUMNS}, ts_rank_cd(p.fts, to_tsquery('simple', :query)) AS rank
            {_SCOPE} AND p.fts @@ to_tsquery('simple', :query)
            ORDER BY rank DESC, p.scene_ordinal DESC, p.start_offset, p.id
            LIMIT :limit
        """
        return await self._fetch(sql, novel_id, branch_id, before_ordinal, limit, query=query)

    async def by_similar_words(
        self,
        novel_id: str,
        branch_id: str,
        terms: Sequence[str],
        *,
        before_ordinal: int,
        limit: int,
    ) -> list[Passage]:
        if not terms:
            return []
        sql = f"""
            SELECT {_COLUMNS}, sim.score
            {_FROM}
            CROSS JOIN LATERAL (
                SELECT max(word_similarity(t, p.text)) AS score
                FROM unnest(CAST(:terms AS text[])) t
            ) sim
            {_WHERE} AND sim.score >= :floor
            ORDER BY sim.score DESC, p.scene_ordinal DESC, p.start_offset, p.id
            LIMIT :limit
        """  # noqa: S608
        return await self._fetch(
            sql,
            novel_id,
            branch_id,
            before_ordinal,
            limit,
            terms=list(terms),
            floor=SIMILARITY_FLOOR,
        )

    async def unembedded(self, novel_id: str, model: str, *, limit: int) -> list[Passage]:
        sql = f"""
            SELECT {_COLUMNS}
            {_FROM}
            WHERE p.novel_id = CAST(:novel AS uuid)
              AND (p.embedding_model IS DISTINCT FROM :model)
            ORDER BY p.scene_ordinal, p.start_offset, p.id
            LIMIT :limit
        """  # noqa: S608
        rows = await self._s.execute(text(sql).bindparams(novel=novel_id, model=model, limit=limit))
        return [_to_passage(r) for r in rows]

    async def store_embeddings(self, model: str, vectors: Mapping[str, Sequence[float]]) -> None:
        for vector in vectors.values():
            if len(vector) != EMBEDDING_DIMENSIONS:
                raise ValueError(
                    f"embedding has {len(vector)} numbers, the column holds {EMBEDDING_DIMENSIONS}"
                )
        if not vectors:
            return
        await self._s.execute(
            text(
                "UPDATE passages SET embedding = CAST(CAST(:vec AS text) AS vector), "
                "embedding_model = :model WHERE id = CAST(:id AS uuid)"
            ),
            [{"id": pid, "vec": to_literal(vec), "model": model} for pid, vec in vectors.items()],
        )

    async def by_vector(
        self,
        novel_id: str,
        branch_id: str,
        model: str,
        vector: Sequence[float],
        *,
        before_ordinal: int,
        limit: int,
    ) -> list[Passage]:
        if len(vector) != EMBEDDING_DIMENSIONS:
            raise ValueError(
                f"query vector has {len(vector)} numbers, the column holds {EMBEDDING_DIMENSIONS}"
            )
        # An exact scan of the branch's own passages, not an approximate index: see ADR 0008.
        sql = f"""
            SELECT {_COLUMNS}, p.embedding <=> CAST(CAST(:vec AS text) AS vector) AS distance
            {_SCOPE} AND p.embedding_model = :model
            ORDER BY distance, p.scene_ordinal DESC, p.start_offset, p.id
            LIMIT :limit
        """
        return await self._fetch(
            sql,
            novel_id,
            branch_id,
            before_ordinal,
            limit,
            vec=to_literal(vector),
            model=model,
        )


class SqlUnitOfWork:
    """One transaction over both repositories. Nothing is saved unless ``commit()`` is called."""

    manuscript: SqlManuscript
    canon: SqlCanon
    passages: SqlPassages
    jobs: SqlJobs
    idempotency: SqlIdempotency
    impact: SqlImpact
    repairs: SqlRepairs
    branches: SqlBranches
    exports: SqlExports
    tokens: SqlTokens
    pairing: SqlPairing
    workers: SqlWorkers
    providers: SqlProviders
    audit: SqlAudit
    config: SqlConfigState
    documents: SqlConfigDocuments

    def __init__(self, factory: async_sessionmaker[AsyncSession]) -> None:
        self._factory = factory
        self._session: AsyncSession | None = None

    async def __aenter__(self) -> Self:
        self._session = self._factory()
        self.manuscript = SqlManuscript(self._session)
        self.canon = SqlCanon(self._session)
        self.passages = SqlPassages(self._session)
        self.jobs = SqlJobs(self._session)
        self.idempotency = SqlIdempotency(self._session)
        self.impact = SqlImpact(self._session)
        self.repairs = SqlRepairs(self._session)
        self.branches = SqlBranches(self._session)
        self.exports = SqlExports(self._session)
        self.tokens = SqlTokens(self._session)
        self.pairing = SqlPairing(self._session)
        self.workers = SqlWorkers(self._session)
        self.providers = SqlProviders(self._session)
        self.audit = SqlAudit(self._session)
        self.config = SqlConfigState(self._session)
        self.documents = SqlConfigDocuments(self._session)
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
