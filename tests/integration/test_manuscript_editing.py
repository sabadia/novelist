"""Editing the bible and the outline: versions, stale writes, paging and safe deletes."""

import asyncio

import pytest
from sqlalchemy import text

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.application.ports import EntityInUseError, NotFoundError, StaleVersionError
from novelist.domain.canon import Asserted
from novelist.domain.ids import new_id
from novelist.domain.manuscript import (
    Author,
    Entity,
    EntityKind,
    Novel,
    SceneRevision,
)
from tests.integration.test_database import assertion, seed

pytestmark = pytest.mark.integration


async def test_editing_a_novel_bumps_its_version_and_changes_only_the_given_fields(
    sessions,
) -> None:
    novel_id, _, _ = await seed(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        before = await uow.manuscript.get_novel(novel_id)
        assert before is not None and before.version == 1
        after = await uow.manuscript.update_novel(
            novel_id, expected_version=1, title="New", world_rules=["The ferry stops at dusk."]
        )
        await uow.commit()
    assert (after.title, after.premise, after.version) == ("New", "A signal bell.", 2)
    assert after.world_rules == ("The ferry stops at dusk.",)


async def test_a_stale_edit_is_refused_with_the_current_version_and_changes_nothing(
    sessions,
) -> None:
    novel_id, _, _ = await seed(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.update_novel(novel_id, expected_version=1, title="Mine")
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        with pytest.raises(StaleVersionError) as stale:
            await uow.manuscript.update_novel(novel_id, expected_version=1, title="Yours")
        assert stale.value.current == 2
    async with SqlUnitOfWork(sessions) as uow:
        novel = await uow.manuscript.get_novel(novel_id)
        assert novel is not None and novel.title == "Mine"


async def test_two_editors_with_the_same_version_cannot_both_win(sessions) -> None:
    novel_id, _, _ = await seed(sessions)

    async def edit(title: str) -> str:
        async with SqlUnitOfWork(sessions) as uow:
            try:
                await uow.manuscript.update_novel(novel_id, expected_version=1, title=title)
                await uow.commit()
                return "won"
            except StaleVersionError:
                return "lost"

    assert sorted(await asyncio.gather(edit("A"), edit("B"))) == ["lost", "won"]


async def test_an_unknown_object_is_not_found_rather_than_stale(sessions) -> None:
    async with SqlUnitOfWork(sessions) as uow:
        with pytest.raises(NotFoundError):
            await uow.manuscript.update_novel(new_id(), expected_version=1, title="x")
        with pytest.raises(NotFoundError):
            await uow.manuscript.update_entity(new_id(), expected_version=1, name="x")
        with pytest.raises(NotFoundError):
            await uow.manuscript.delete_novel(new_id())


async def test_chapters_scenes_and_entities_are_versioned_the_same_way(sessions) -> None:
    novel_id, _, scene_id = await seed(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        chapter = (await uow.manuscript.chapters(novel_id))[0]
        entity = Entity(id=new_id(), novel_id=novel_id, kind=EntityKind.CHARACTER, name="Mara")
        await uow.manuscript.add_entity(entity)
        edited_chapter = await uow.manuscript.update_chapter(
            chapter.id, expected_version=1, outline="Mara arrives."
        )
        edited_scene = await uow.manuscript.update_scene(
            scene_id, expected_version=1, brief="Mara meets the keeper."
        )
        edited_entity = await uow.manuscript.update_entity(
            entity.id, expected_version=1, aliases=["the clerk"], description="A ferry clerk."
        )
        await uow.commit()
    assert (edited_chapter.version, edited_chapter.title) == (2, "One")  # title untouched
    assert (edited_scene.version, edited_scene.brief) == (2, "Mara meets the keeper.")
    assert edited_entity.aliases == ("the clerk",) and edited_entity.name == "Mara"
    async with SqlUnitOfWork(sessions) as uow:
        for edit in (
            uow.manuscript.update_chapter(chapter.id, expected_version=1, title="x"),
            uow.manuscript.update_scene(scene_id, expected_version=1, brief="x"),
            uow.manuscript.update_entity(entity.id, expected_version=1, name="x"),
        ):
            with pytest.raises(StaleVersionError) as stale:
                await edit
            assert stale.value.current == 2


async def test_system_writes_bump_the_version_so_an_old_etag_stops_matching(sessions) -> None:
    novel_id, _, _ = await seed(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        chapter = (await uow.manuscript.chapters(novel_id))[0]
        await uow.manuscript.set_bible(
            novel_id, premise="p", style_guide="s", world_rules=[], arcs=[]
        )
        await uow.manuscript.set_chapter_summary(chapter.id, "It rained.")
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        novel = await uow.manuscript.get_novel(novel_id)
        again = await uow.manuscript.get_chapter(chapter.id)
    assert novel is not None and novel.version == 2
    assert again is not None and (again.version, again.summary) == (2, "It rained.")


async def test_novels_page_by_cursor_in_a_stable_order(sessions) -> None:
    ids = []
    for n in range(5):
        async with SqlUnitOfWork(sessions) as uow:
            novel = Novel(id=new_id(), title=f"Novel {n}", language="en")
            await uow.manuscript.create_novel(novel)
            await uow.commit()
        ids.append(novel.id)
    async with SqlUnitOfWork(sessions) as uow:
        first = await uow.manuscript.list_novels(limit=2)
        second = await uow.manuscript.list_novels(after=first[-1].id, limit=2)
        rest = await uow.manuscript.list_novels(after=second[-1].id, limit=2)
    assert [n.id for n in first + second + rest] == sorted(ids) and len(rest) == 1


async def test_an_entity_that_canon_still_uses_cannot_be_deleted(sessions) -> None:
    novel_id, branch_id, _ = await seed(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        used = Entity(id=new_id(), novel_id=novel_id, kind=EntityKind.CHARACTER, name="Mara")
        free = Entity(id=new_id(), novel_id=novel_id, kind=EntityKind.LOCATION, name="Pier")
        await uow.manuscript.add_entity(used)
        await uow.manuscript.add_entity(free)
        await uow.canon.append(
            novel_id, branch_id, [Asserted(assertion=assertion(subject=used.id))]
        )
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        with pytest.raises(EntityInUseError):
            await uow.manuscript.delete_entity(used.id, expected_version=1)
        with pytest.raises(StaleVersionError):
            await uow.manuscript.delete_entity(free.id, expected_version=7)
        await uow.manuscript.delete_entity(free.id, expected_version=1)
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        assert [e.id for e in await uow.manuscript.entities(novel_id)] == [used.id]
        assert await uow.manuscript.get_entity(free.id) is None


async def test_a_scenes_revisions_page_oldest_first(sessions) -> None:
    _, branch_id, scene_id = await seed(sessions)
    parent = None
    async with SqlUnitOfWork(sessions) as uow:
        for n in range(4):
            revision = SceneRevision(
                id=new_id(),
                scene_id=scene_id,
                branch_id=branch_id,
                parent_id=parent,
                text=f"Draft {n}",
                language="en",
                author=Author.HUMAN,
            )
            await uow.manuscript.add_revision(revision)
            parent = revision.id
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        page = await uow.manuscript.revisions(branch_id, scene_id, limit=3)
        rest = await uow.manuscript.revisions(branch_id, scene_id, after=page[-1].id, limit=3)
    assert [r.text for r in page + rest] == ["Draft 0", "Draft 1", "Draft 2", "Draft 3"]


async def test_deleting_a_novel_takes_its_jobs_usage_and_chapters_with_it(sessions) -> None:
    novel_id, _, _ = await seed(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.delete_novel(novel_id)
        await uow.commit()
    async with sessions() as session:
        for table in ("chapters", "scenes", "branches", "entities", "jobs", "usage_entries"):
            count = await session.scalar(
                text(f"select count(*) from {table} where novel_id = :n"),  # noqa: S608 - fixed names
                {"n": novel_id},
            )
            assert count == 0, table
