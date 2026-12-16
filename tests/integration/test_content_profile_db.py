"""A novel's content profile in the database, and the age rule when a bible is stored."""

from __future__ import annotations

from typing import Any, cast

import pytest
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.agents.roles import CharacterSpec, StoryBible
from novelist.domain.canon import fold
from novelist.domain.content import AGE_PREDICATE, ContentProfile, Genre, Lane, Rating
from novelist.domain.ids import new_id
from novelist.domain.manuscript import Novel
from novelist.workflows.services import Services
from novelist.workflows.setup import BibleRejectedError, persist_bible

pytestmark = pytest.mark.integration

EXPLICIT = ContentProfile(
    genre=Genre.EROTICA, rating=Rating.EXPLICIT, lanes=frozenset({Lane.SWAP}), min_age=21
)


def services(sessions: async_sessionmaker[AsyncSession]) -> Services:
    # persist_bible touches only the unit of work, never the runner.
    return Services(uow=lambda: SqlUnitOfWork(sessions), runner=cast(Any, None))


def bible(*ages: int | None) -> StoryBible:
    return StoryBible(
        premise="p",
        style_guide="s",
        characters=[
            CharacterSpec(name=f"Person {i}", description="d", age=age)
            for i, age in enumerate(ages)
        ],
        locations=[],
        world_rules=[],
        arcs=[],
    )


async def make_novel(
    sessions: async_sessionmaker[AsyncSession], content: ContentProfile | None = None
) -> str:
    novel = Novel(id=new_id(), title="T", language="en", content=content or ContentProfile())
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.create_novel(novel)
        await uow.commit()
    return novel.id


async def test_a_profile_survives_a_round_trip(sessions: async_sessionmaker[AsyncSession]) -> None:
    novel_id = await make_novel(sessions, EXPLICIT)
    async with SqlUnitOfWork(sessions) as uow:
        loaded = await uow.manuscript.get_novel(novel_id)
    assert loaded is not None
    assert loaded.content == EXPLICIT


async def test_a_novel_without_a_stored_profile_reads_as_the_default(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    novel_id = await make_novel(sessions)
    async with sessions() as session:
        await session.execute(
            text("update novels set content = '{}'::jsonb where id = :i"), {"i": novel_id}
        )
        await session.commit()
    async with SqlUnitOfWork(sessions) as uow:
        loaded = await uow.manuscript.get_novel(novel_id)
    assert loaded is not None
    assert loaded.content == ContentProfile()


async def test_editing_a_novel_can_change_its_lanes(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    novel_id = await make_novel(sessions, EXPLICIT)
    wider = EXPLICIT.model_copy(update={"lanes": frozenset({Lane.SWAP, Lane.GROUP})})
    async with SqlUnitOfWork(sessions) as uow:
        edited = await uow.manuscript.update_novel(novel_id, expected_version=1, content=wider)
        await uow.commit()
    assert edited.content.lanes == {Lane.SWAP, Lane.GROUP}
    assert edited.version == 2


async def test_an_explicit_bible_stores_each_age_as_a_fact(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    novel_id = await make_novel(sessions, EXPLICIT)
    assert await persist_bible(services(sessions), novel_id, bible(34, 29)) == 2
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        events = await uow.canon.events(novel_id, branch.id)
    stored = sorted(
        str(a.object_value) for a in fold(events).values() if a.predicate == AGE_PREDICATE
    )
    assert stored == ["29", "34"]


@pytest.mark.parametrize(
    ("ages", "code"),
    [((34, None), "floor.age_missing"), ((34, 19), "floor.minor"), ((34, 17), "floor.minor")],
)
async def test_an_explicit_bible_with_a_missing_or_low_age_is_rejected_and_nothing_is_saved(
    sessions: async_sessionmaker[AsyncSession], ages: tuple[int | None, ...], code: str
) -> None:
    novel_id = await make_novel(sessions, EXPLICIT)
    with pytest.raises(BibleRejectedError) as raised:
        await persist_bible(services(sessions), novel_id, bible(*ages))
    assert raised.value.code == code
    async with SqlUnitOfWork(sessions) as uow:
        assert await uow.manuscript.entities(novel_id) == []


async def test_a_literary_bible_needs_no_ages_but_may_not_state_a_low_one(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    novel_id = await make_novel(sessions)
    assert await persist_bible(services(sessions), novel_id, bible(None, None)) == 0
    other = await make_novel(sessions)
    with pytest.raises(BibleRejectedError):
        await persist_bible(services(sessions), other, bible(None, 16))
