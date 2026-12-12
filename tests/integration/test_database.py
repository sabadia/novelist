"""The database adapter against a real PostgreSQL 18 with pgvector."""

from __future__ import annotations

import asyncio

import pytest
from alembic.autogenerate import compare_metadata
from alembic.migration import MigrationContext
from sqlalchemy import text
from sqlalchemy.exc import DBAPIError
from sqlalchemy.ext.asyncio import AsyncEngine, AsyncSession, async_sessionmaker

from novelist.adapters.db.models import Base
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.application.ports import StaleRevisionError
from novelist.domain.canon import (
    Asserted,
    Assertion,
    CanonError,
    CanonErrorCode,
    CanonEvent,
    Closed,
    EvidenceSpan,
    MarkedStale,
    Retracted,
    fold,
)
from novelist.domain.ids import new_id
from novelist.domain.manuscript import (
    Chapter,
    Entity,
    EntityKind,
    Novel,
    Scene,
    SceneRevision,
)

pytestmark = pytest.mark.integration


async def seed(sessions: async_sessionmaker[AsyncSession]) -> tuple[str, str, str]:
    """A novel with one chapter and one scene. Returns (novel, branch, scene) ids."""
    novel = Novel(id=new_id(), title="Tide", language="en", premise="A signal bell.")
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.create_novel(novel)
        chapter = Chapter(id=new_id(), novel_id=novel.id, ordinal=0, title="One")
        await uow.manuscript.add_chapter(chapter)
        scene = Scene(id=new_id(), novel_id=novel.id, chapter_id=chapter.id, ordinal=0)
        await uow.manuscript.add_scene(scene)
        await uow.commit()
    return novel.id, branch.id, scene.id


def assertion(id_: str | None = None, **overrides: object) -> Assertion:
    fields: dict[str, object] = {
        "id": id_ or new_id(),
        "subject": new_id(),
        "predicate": "injury",
        "object_value": "right_hand:lost",
        "valid_from": 12,
        "known_to": ("b", "a"),
        "story_time": -30,
        "evidence": (EvidenceSpan(revision_id=new_id(), start=3, end=9),),
    }
    fields.update(overrides)
    return Assertion.model_validate(fields)


async def test_the_database_runs_postgres_18_with_the_extensions(engine: AsyncEngine) -> None:
    async with engine.connect() as conn:
        version = (await conn.execute(text("show server_version_num"))).scalar_one()
        names = (await conn.execute(text("select extname from pg_extension"))).scalars().all()
    assert int(version) // 10000 == 18
    assert {"vector", "pg_trgm"} <= set(names)


async def test_migrations_match_the_models(engine: AsyncEngine) -> None:
    def diff(connection):  # type: ignore[no-untyped-def]
        return compare_metadata(MigrationContext.configure(connection), Base.metadata)

    async with engine.connect() as conn:
        assert await conn.run_sync(diff) == []


async def test_a_novel_round_trips_with_a_main_branch(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    novel_id, branch_id, _ = await seed(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        assert (await uow.manuscript.get_novel(novel_id)) == Novel(
            id=novel_id, title="Tide", language="en", premise="A signal bell."
        )
        main = await uow.manuscript.main_branch(novel_id)
        assert (main.id, main.name) == (branch_id, "main")
        assert await uow.manuscript.get_novel(new_id()) is None


async def test_entities_and_scenes_come_back_in_order(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    novel_id, _, first = await seed(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        chapter_id = (await uow.manuscript.scenes(novel_id))[0].chapter_id
        later = Scene(id=new_id(), novel_id=novel_id, chapter_id=chapter_id, ordinal=1)
        await uow.manuscript.add_scene(later)
        mara = Entity(
            id=new_id(), novel_id=novel_id, kind=EntityKind.CHARACTER, name="মারা", aliases=("M",)
        )
        await uow.manuscript.add_entity(mara)
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        assert [s.id for s in await uow.manuscript.scenes(novel_id)] == [first, later.id]
        assert await uow.manuscript.entities(novel_id) == [mara]


async def test_revisions_chain_and_keep_bangla_text_intact(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    _, branch_id, scene_id = await seed(sessions)
    text_bn = "ক্ষ্ণ আলো ছায়া"
    first = SceneRevision(
        id=new_id(), scene_id=scene_id, branch_id=branch_id, text=text_bn, language="bn"
    )
    second = SceneRevision(
        id=new_id(), scene_id=scene_id, branch_id=branch_id, parent_id=first.id,
        text=text_bn + "!", language="bn",
    )  # fmt: skip
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.add_revision(first)
        await uow.manuscript.add_revision(second)
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        head = await uow.manuscript.head_revision(branch_id, scene_id)
        assert head == second
        original = await uow.manuscript.revision(first.id)
        assert original is not None and original.text == text_bn


async def test_a_stale_revision_is_refused_and_changes_nothing(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    _, branch_id, scene_id = await seed(sessions)
    base = SceneRevision(
        id=new_id(), scene_id=scene_id, branch_id=branch_id, text="v1", language="en"
    )
    mine = SceneRevision(
        id=new_id(),
        scene_id=scene_id,
        branch_id=branch_id,
        parent_id=base.id,
        text="mine",
        language="en",
    )
    theirs = SceneRevision(
        id=new_id(),
        scene_id=scene_id,
        branch_id=branch_id,
        parent_id=base.id,
        text="theirs",
        language="en",
    )
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.add_revision(base)
        await uow.manuscript.add_revision(mine)
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        with pytest.raises(StaleRevisionError) as err:
            await uow.manuscript.add_revision(theirs)
        assert err.value.code == "manuscript.stale_revision"
        assert await uow.manuscript.revision(theirs.id) is None, "the savepoint undid the insert"
        head = await uow.manuscript.head_revision(branch_id, scene_id)
        assert head is not None and head.id == mine.id


async def test_two_first_revisions_cannot_both_win(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    _, branch_id, scene_id = await seed(sessions)

    async def write(text_: str) -> bool:
        rev = SceneRevision(
            id=new_id(), scene_id=scene_id, branch_id=branch_id, text=text_, language="en"
        )
        try:
            async with SqlUnitOfWork(sessions) as uow:
                await uow.manuscript.add_revision(rev)
                await uow.commit()
        except StaleRevisionError:
            return False
        return True

    results = await asyncio.gather(*(write(f"draft {i}") for i in range(4)))
    assert results.count(True) == 1


async def test_revisions_and_the_canon_log_are_append_only(
    sessions: async_sessionmaker[AsyncSession], engine: AsyncEngine
) -> None:
    novel_id, branch_id, scene_id = await seed(sessions)
    rev = SceneRevision(
        id=new_id(), scene_id=scene_id, branch_id=branch_id, text="v1", language="en"
    )
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.add_revision(rev)
        await uow.canon.append(novel_id, branch_id, [Asserted(assertion=assertion())])
        await uow.commit()
    for statement in (
        "update scene_revisions set text = 'changed'",
        "update canon_events set type = 'retracted'",
    ):
        async with engine.begin() as conn:
            with pytest.raises(DBAPIError, match="append-only"):
                await conn.execute(text(statement))


async def test_deleting_a_novel_removes_everything_under_it(
    sessions: async_sessionmaker[AsyncSession], engine: AsyncEngine
) -> None:
    novel_id, branch_id, scene_id = await seed(sessions)
    rev = SceneRevision(
        id=new_id(), scene_id=scene_id, branch_id=branch_id, text="v", language="en"
    )
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.add_revision(rev)
        await uow.canon.append(novel_id, branch_id, [Asserted(assertion=assertion())])
        await uow.commit()
    async with engine.begin() as conn:
        await conn.execute(text("delete from novels"))
        for table in (
            "branches",
            "scenes",
            "scene_revisions",
            "branch_heads",
            "assertions",
            "canon_events",
        ):
            count = await conn.execute(text(f"select count(*) from {table}"))  # noqa: S608 - fixed names
            assert count.scalar_one() == 0


async def test_canon_round_trips_and_matches_a_fold_of_its_log(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    novel_id, branch_id, _ = await seed(sessions)
    a, b = assertion(), assertion(predicate="status", object_value="dead", known_to=None)
    log: list[CanonEvent] = [
        Asserted(assertion=a),
        Asserted(assertion=b),
        Closed(assertion_id=a.id, valid_to=40),
        MarkedStale(assertion_id=b.id),
        Retracted(assertion_id=b.id),
    ]
    async with SqlUnitOfWork(sessions) as uow:
        await uow.canon.append(novel_id, branch_id, log[:2])
        await uow.canon.append(novel_id, branch_id, log[2:])
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        assert await uow.canon.events(novel_id, branch_id) == log
        stored = await uow.canon.assertions(novel_id, branch_id)
    folded = list(fold(log).values())
    strip = lambda items: [x.model_copy(update={"seq": 0}) for x in items]  # noqa: E731
    assert strip(stored) == strip(folded)
    assert [x.seq for x in stored] == sorted(x.seq for x in stored)
    assert stored[0].known_to == ("a", "b"), "sorted, and None stays None"
    assert stored[1].known_to is None


async def test_canon_can_be_narrowed_by_subject_and_predicate(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    novel_id, branch_id, _ = await seed(sessions)
    mara = new_id()
    items = [
        assertion(subject=mara),
        assertion(subject=mara, predicate="status", object_value="alive"),
        assertion(),
    ]
    async with SqlUnitOfWork(sessions) as uow:
        await uow.canon.append(novel_id, branch_id, [Asserted(assertion=i) for i in items])
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        assert len(await uow.canon.assertions(novel_id, branch_id, subject=mara)) == 2
        only = await uow.canon.assertions(novel_id, branch_id, subject=mara, predicate="status")
        assert [x.id for x in only] == [items[1].id]


async def test_a_refused_event_writes_nothing_from_its_batch(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    novel_id, branch_id, _ = await seed(sessions)
    good = assertion()
    async with SqlUnitOfWork(sessions) as uow:
        with pytest.raises(CanonError) as err:
            await uow.canon.append(
                novel_id,
                branch_id,
                [Asserted(assertion=good), Closed(assertion_id=new_id(), valid_to=5)],
            )
        assert err.value.code is CanonErrorCode.UNKNOWN_ASSERTION
        assert await uow.canon.assertions(novel_id, branch_id) == []
        assert await uow.canon.events(novel_id, branch_id) == []


async def test_duplicates_are_refused_within_and_across_batches(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    novel_id, branch_id, _ = await seed(sessions)
    a = assertion()
    async with SqlUnitOfWork(sessions) as uow:
        await uow.canon.append(novel_id, branch_id, [Asserted(assertion=a)])
        with pytest.raises(CanonError) as again:
            await uow.canon.append(novel_id, branch_id, [Asserted(assertion=a)])
        assert again.value.code is CanonErrorCode.DUPLICATE_ASSERTION
        with pytest.raises(CanonError) as same_batch:
            await uow.canon.append(
                novel_id,
                branch_id,
                [Asserted(assertion=assertion("0197d7a0-0000-7000-8000-000000000001"))] * 2,
            )
        assert same_batch.value.code is CanonErrorCode.DUPLICATE_ASSERTION


async def test_uncommitted_work_is_discarded(sessions: async_sessionmaker[AsyncSession]) -> None:
    novel = Novel(id=new_id(), title="Ghost", language="bn")
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.create_novel(novel)
    async with SqlUnitOfWork(sessions) as uow:
        assert await uow.manuscript.get_novel(novel.id) is None
