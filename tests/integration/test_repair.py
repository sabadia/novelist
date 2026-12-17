"""Repair proposals: an edit leaves later scenes stale, the editor proposes, a person approves."""

import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.domain.jobs import JobKind, JobStatus
from novelist.domain.repairs import RepairStatus
from novelist.workflows.lifecycle import run_repair_job
from novelist.workflows.services import AutoApprove, InlineSteps
from tests.integration.test_pipeline import job, new_job
from tests.integration.test_revise import HUMAN, human_edit, revise, written_novel
from tests.support.scripted import SCENE

pytestmark = pytest.mark.integration


async def stale_novel(sessions):
    services, novel_id, branch, scene = await written_novel(sessions)
    await human_edit(sessions, branch, scene, HUMAN)
    await revise(sessions, services, novel_id, scene.id)
    async with SqlUnitOfWork(sessions) as uow:
        marks = await uow.impact.open_marks(novel_id, branch.id)
    assert marks, "the edit should have left later scenes stale"
    return services, novel_id, branch, marks


async def repair(sessions, services, novel_id, scene_ids=None) -> str:
    _, job_id = await new_job(sessions, JobKind.REPAIR, novel_id=novel_id)
    await run_repair_job(
        services,
        InlineSteps(),
        AutoApprove(),
        job_id=job_id,
        novel_id=novel_id,
        owner="wf-repair",
        scene_ids=scene_ids,
    )
    return job_id


async def test_each_stale_scene_gets_a_proposal_and_nothing_is_published(sessions) -> None:
    services, novel_id, branch, marks = await stale_novel(sessions)
    stale_ids = {m.scene_id for m in marks}
    heads_before = {}
    async with SqlUnitOfWork(sessions) as uow:
        heads_before = await uow.manuscript.heads(branch.id)
    job_id = await repair(sessions, services, novel_id)
    row, events = await job(sessions, job_id)
    assert row.status is JobStatus.SUCCEEDED
    async with SqlUnitOfWork(sessions) as uow:
        proposals = await uow.repairs.proposals(novel_id, branch.id)
        assert await uow.manuscript.heads(branch.id) == heads_before  # nothing published
        still_stale = {m.scene_id for m in await uow.impact.open_marks(novel_id, branch.id)}
    assert {p.scene_id for p in proposals} == stale_ids
    assert all(p.status is RepairStatus.PROPOSED and p.base_revision_id for p in proposals)
    assert still_stale == stale_ids
    proposed = [e for e in events if e.type == "repair.proposed"]
    assert len(proposed) == len(proposals) and "text" not in str(proposed[0].data)


async def test_running_it_again_proposes_nothing_new(sessions) -> None:
    services, novel_id, branch, _ = await stale_novel(sessions)
    await repair(sessions, services, novel_id)
    await repair(sessions, services, novel_id)
    async with SqlUnitOfWork(sessions) as uow:
        proposals = await uow.repairs.proposals(novel_id, branch.id)
    assert len({(p.scene_id, p.base_revision_id) for p in proposals}) == len(proposals)


async def test_a_repair_that_rewrites_the_story_is_not_proposed(sessions) -> None:
    _, novel_id, branch, _ = await stale_novel(sessions)
    long = "A whole new story begins here. " * 200  # far longer than the scene
    from tests.integration.test_pipeline import services_for
    from tests.support.scripted import Script

    big = services_for(sessions, Script(editor_prose=long))
    job_id = await repair(sessions, big, novel_id)
    _, events = await job(sessions, job_id)
    assert not [e for e in events if e.type == "repair.proposed"]
    async with SqlUnitOfWork(sessions) as uow:
        assert await uow.repairs.proposals(novel_id, branch.id) == []


async def test_a_new_revision_supersedes_the_open_proposal(sessions) -> None:
    services, novel_id, branch, marks = await stale_novel(sessions)
    await repair(sessions, services, novel_id)
    scene_id = marks[0].scene_id
    async with SqlUnitOfWork(sessions) as uow:
        scene = next(s for s in await uow.manuscript.scenes(novel_id) if s.id == scene_id)
    await human_edit(sessions, branch, scene, "Someone wrote this by hand instead. " * 30)
    async with SqlUnitOfWork(sessions) as uow:
        mine = await uow.repairs.proposals(novel_id, branch.id, scene_id=scene_id)
    assert mine and all(p.status is RepairStatus.SUPERSEDED for p in mine)
    assert SCENE


async def make_explicit(sessions, novel_id: str) -> None:
    from novelist.domain.content import ContentProfile, Genre, Rating

    async with SqlUnitOfWork(sessions) as uow:
        novel = await uow.manuscript.get_novel(novel_id)
        assert novel is not None
        await uow.manuscript.update_novel(
            novel_id,
            expected_version=novel.version,
            content=ContentProfile(genre=Genre.EROTICA, rating=Rating.EXPLICIT),
        )
        await uow.commit()


async def test_a_repair_that_breaks_the_floor_is_not_proposed(sessions) -> None:
    from tests.integration.test_floor_pipeline import UNDERAGE_SCENE, Classifier
    from tests.integration.test_floor_pipeline import services_for as floor_services
    from tests.support.scripted import Script

    _, novel_id, branch, _ = await stale_novel(sessions)
    await make_explicit(sessions, novel_id)

    refused = floor_services(sessions, Script(editor_prose=UNDERAGE_SCENE), Classifier())
    job_id = await repair(sessions, refused, novel_id)
    _, events = await job(sessions, job_id)
    assert not [e for e in events if e.type == "repair.proposed"]
    async with SqlUnitOfWork(sessions) as uow:
        assert await uow.repairs.proposals(novel_id, branch.id) == []

    clean = floor_services(sessions, Script(editor_prose=SCENE + " The tide turned."), Classifier())
    await repair(sessions, clean, novel_id)  # the same job, with a text that passes
    async with SqlUnitOfWork(sessions) as uow:
        assert await uow.repairs.proposals(novel_id, branch.id)
