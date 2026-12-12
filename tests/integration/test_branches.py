"""Branches: a fork shares revisions with its parent until they diverge."""

import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.domain.branching import fork_canon
from novelist.domain.ids import new_id
from novelist.workflows.generate import GenerateParams
from tests.integration.test_pipeline import run_generate, run_setup
from tests.support.scripted import Script

pytestmark = pytest.mark.integration


async def two_chapters(sessions):
    script = Script()
    services, novel_id = await run_setup(sessions, script)
    await run_generate(sessions, services, novel_id)
    return services, novel_id


async def fork(sessions, novel_id, name="alt", at=1):
    async with SqlUnitOfWork(sessions) as uow:
        parent = await uow.manuscript.main_branch(novel_id)
        branch = await uow.branches.fork(novel_id, parent, name, at_ordinal=at)
        events = fork_canon(await uow.canon.assertions(novel_id, parent.id), at, new_id)
        await uow.canon.append(novel_id, branch.id, events)
        await uow.commit()
    return branch


async def test_a_fork_shares_revisions_and_leaves_later_scenes_unwritten(sessions) -> None:
    _, novel_id = await two_chapters(sessions)
    branch = await fork(sessions, novel_id, at=1)
    async with SqlUnitOfWork(sessions) as uow:
        main = await uow.manuscript.main_branch(novel_id)
        main_heads = await uow.manuscript.heads(main.id)
        heads = await uow.manuscript.heads(branch.id)
        scenes = {s.ordinal: s for s in await uow.manuscript.scenes(novel_id)}
    assert len(main_heads) == 4
    assert list(heads) == [scenes[1].id] and heads[scenes[1].id] == main_heads[scenes[1].id]
    assert branch.parent_id == main.id and branch.forked_at == 1


async def test_a_fork_copies_the_index_and_the_canon_up_to_the_fork_point(sessions) -> None:
    _, novel_id = await two_chapters(sessions)
    branch = await fork(sessions, novel_id, at=1)
    async with SqlUnitOfWork(sessions) as uow:
        main = await uow.manuscript.main_branch(novel_id)
        parent_canon = await uow.canon.assertions(novel_id, main.id)
        child_canon = await uow.canon.assertions(novel_id, branch.id)
        found = await uow.passages.by_entity_names(
            novel_id, branch.id, ["Mara"], before_ordinal=99, limit=20
        )
        main_found = await uow.passages.by_entity_names(
            novel_id, main.id, ["Mara"], before_ordinal=99, limit=50
        )
    assert {a.id for a in child_canon}.isdisjoint({a.id for a in parent_canon})  # new ids
    assert all(a.valid_from <= 1 or a.origin.value == "author" for a in child_canon)
    assert found and {p.scene_ordinal for p in found} == {1}  # only the shared scene is indexed
    assert len(main_found) > len(found)


async def test_generating_on_a_branch_writes_new_scenes_and_leaves_main_alone(sessions) -> None:
    services, novel_id = await two_chapters(sessions)
    branch = await fork(sessions, novel_id, at=1)
    async with SqlUnitOfWork(sessions) as uow:
        main = await uow.manuscript.main_branch(novel_id)
        before = await uow.manuscript.heads(main.id)
        summaries_before = await uow.branches.summaries(main.id)
    await run_generate(sessions, services, novel_id, params=GenerateParams(branch_id=branch.id))
    async with SqlUnitOfWork(sessions) as uow:
        after = await uow.manuscript.heads(main.id)
        heads = await uow.manuscript.heads(branch.id)
        scenes = {s.ordinal: s for s in await uow.manuscript.scenes(novel_id)}
        summaries_after = await uow.branches.summaries(main.id)
        branch_summaries = await uow.branches.summaries(branch.id)
    assert after == before and summaries_after == summaries_before  # main did not move
    assert len(heads) == 4 and heads[scenes[1].id] == before[scenes[1].id]  # shared scene one
    assert all(heads[scenes[i].id] != before[scenes[i].id] for i in (2, 3, 4))  # new text
    assert branch_summaries and branch_summaries != {}


async def test_a_named_fork_of_nothing_keeps_no_prose(sessions) -> None:
    _, novel_id = await two_chapters(sessions)
    branch = await fork(sessions, novel_id, name="blank", at=0)
    async with SqlUnitOfWork(sessions) as uow:
        assert await uow.manuscript.heads(branch.id) == {}
