"""Reading a scene a person changed: canon follows the new text, and the text is never rewritten."""

import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.application.ports import LeaseLostError
from novelist.domain.ids import new_id
from novelist.domain.jobs import JobKind, JobStatus
from novelist.domain.manuscript import Author, SceneRevision
from novelist.workflows.lifecycle import begin, run_revise_job
from novelist.workflows.revise import commit_revision
from novelist.workflows.scene import gather
from novelist.workflows.services import AutoApprove, InlineSteps
from tests.integration.test_pipeline import job, new_job, run_generate, run_setup
from tests.support.scripted import SENTENCE, Script

pytestmark = pytest.mark.integration

HUMAN = "The keeper rewrote the ledger by hand, and Mara waited. " * 20
HUMAN_WITH_FACT = f"{SENTENCE} " + HUMAN


async def written_novel(sessions):
    script = Script()
    services, novel_id = await run_setup(sessions, script)
    await run_generate(sessions, services, novel_id)
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        scene = (await uow.manuscript.scenes(novel_id))[0]
    return services, novel_id, branch, scene


async def human_edit(sessions, branch, scene, text: str) -> str:
    async with SqlUnitOfWork(sessions) as uow:
        head = await uow.manuscript.head_revision(branch.id, scene.id)
        assert head is not None
        revision = SceneRevision(
            id=new_id(),
            scene_id=scene.id,
            branch_id=branch.id,
            parent_id=head.id,
            text=text,
            language="en",
            author=Author.HUMAN,
        )
        await uow.manuscript.add_revision(revision)
        await uow.commit()
    return revision.id


async def revise(sessions, services, novel_id, scene_id) -> str:
    _, job_id = await new_job(sessions, JobKind.REVISE, novel_id=novel_id)
    await run_revise_job(
        services,
        InlineSteps(),
        AutoApprove(),
        job_id=job_id,
        novel_id=novel_id,
        owner="wf-revise",
        scene_id=scene_id,
    )
    return job_id


async def located(sessions, novel_id, branch):
    async with SqlUnitOfWork(sessions) as uow:
        return await uow.canon.assertions(novel_id, branch.id, predicate="located_at")


async def test_an_edit_that_drops_a_fact_retracts_it_and_never_rewrites_the_text(sessions) -> None:
    services, novel_id, branch, scene = await written_novel(sessions)
    before = [a for a in await located(sessions, novel_id, branch) if a.status.value == "active"]
    assert before, "the generated scene should have established where Mara is"
    revision_id = await human_edit(sessions, branch, scene, HUMAN)
    job_id = await revise(sessions, services, novel_id, scene.id)

    row, events = await job(sessions, job_id)
    assert row.status is JobStatus.SUCCEEDED
    revised = next(e for e in events if e.type == "scene.revised")
    assert revised.data["retracted"] >= 1 and revised.data["added"] == 0
    async with SqlUnitOfWork(sessions) as uow:
        head = await uow.manuscript.head_revision(branch.id, scene.id)
    assert head is not None and head.id == revision_id and head.text == HUMAN  # untouched
    after = [a for a in await located(sessions, novel_id, branch) if a.status.value == "active"]
    assert not [a for a in after if a.subject == before[0].subject and a.valid_to is None]


async def test_an_edit_that_keeps_a_fact_records_it_against_the_new_revision(sessions) -> None:
    services, novel_id, branch, scene = await written_novel(sessions)
    revision_id = await human_edit(sessions, branch, scene, HUMAN_WITH_FACT)
    await revise(sessions, services, novel_id, scene.id)
    live = [
        a
        for a in await located(sessions, novel_id, branch)
        if a.status.value == "active" and a.valid_to is None
    ]
    assert live and all(s.revision_id == revision_id for a in live for s in a.evidence)


async def test_reading_the_same_revision_twice_changes_nothing(sessions) -> None:
    services, novel_id, branch, scene = await written_novel(sessions)
    await human_edit(sessions, branch, scene, HUMAN_WITH_FACT)
    await revise(sessions, services, novel_id, scene.id)
    snapshot = [(a.id, a.status, a.valid_to) for a in await located(sessions, novel_id, branch)]
    second = await revise(sessions, services, novel_id, scene.id)
    assert [(a.id, a.status, a.valid_to) for a in await located(sessions, novel_id, branch)] == (
        snapshot
    )
    _, events = await job(sessions, second)
    assert [e for e in events if e.type == "scene.revised"] == []


async def test_a_scene_without_prose_fails_with_a_stable_error(sessions) -> None:
    script = Script()
    services, novel_id = await run_setup(sessions, script)
    async with SqlUnitOfWork(sessions) as uow:
        scene = (await uow.manuscript.scenes(novel_id))[0]
    _, job_id = await new_job(sessions, JobKind.REVISE, novel_id=novel_id)
    with pytest.raises(ValueError):
        await run_revise_job(
            services,
            InlineSteps(),
            AutoApprove(),
            job_id=job_id,
            novel_id=novel_id,
            owner="wf",
            scene_id=scene.id,
        )
    row, _ = await job(sessions, job_id)
    assert row.status is JobStatus.FAILED


async def test_a_stale_lease_cannot_publish_a_revision(sessions) -> None:
    services, novel_id, branch, scene = await written_novel(sessions)
    await human_edit(sessions, branch, scene, HUMAN_WITH_FACT)
    _, job_id = await new_job(sessions, JobKind.REVISE, novel_id=novel_id)
    old = await begin(services, job_id, "wf-1")
    await begin(services, job_id, "wf-1")  # the workflow restarted: a newer fence now exists
    inputs = await gather(services, novel_id, scene.id)
    snapshot = [(a.id, a.status) for a in await located(sessions, novel_id, branch)]
    with pytest.raises(LeaseLostError):
        await commit_revision(
            services,
            job_id=job_id,
            lease=old,
            inputs=inputs,
            assertions=(),
            dropped=0,
            unresolved=0,
            advisory=0,
        )
    assert [(a.id, a.status) for a in await located(sessions, novel_id, branch)] == snapshot


# ---- impact analysis through the real workflow ---------------------------------------------------


async def test_a_changed_fact_marks_the_later_scenes_that_name_the_entity(sessions) -> None:
    services, novel_id, branch, scene = await written_novel(sessions)
    await human_edit(sessions, branch, scene, HUMAN)  # the located_at fact of scene 1 disappears
    job_id = await revise(sessions, services, novel_id, scene.id)
    async with SqlUnitOfWork(sessions) as uow:
        marks = await uow.impact.open_marks(novel_id, branch.id)
        scenes = {s.id: s for s in await uow.manuscript.scenes(novel_id)}
    _, events = await job(sessions, job_id)
    revised = next(e for e in events if e.type == "scene.revised")
    assert revised.data["marked_stale"] == len(marks) >= 1
    assert all(scenes[m.scene_id].ordinal > scene.ordinal for m in marks)  # only later scenes
    assert scene.id not in {m.scene_id for m in marks}  # the edited scene is the cause, not stale
    assert {m.cause_scene_id for m in marks} == {scene.id}


async def test_an_edit_that_keeps_the_facts_marks_nothing(sessions) -> None:
    services, novel_id, branch, scene = await written_novel(sessions)
    await human_edit(sessions, branch, scene, HUMAN_WITH_FACT)  # the same located_at fact
    await revise(sessions, services, novel_id, scene.id)
    async with SqlUnitOfWork(sessions) as uow:
        assert await uow.impact.open_marks(novel_id, branch.id) == []


async def test_rewriting_a_stale_scene_clears_its_mark_and_marking_is_idempotent(sessions) -> None:
    services, novel_id, branch, scene = await written_novel(sessions)
    await human_edit(sessions, branch, scene, HUMAN)
    await revise(sessions, services, novel_id, scene.id)
    await revise(sessions, services, novel_id, scene.id)  # a replay marks nothing new
    async with SqlUnitOfWork(sessions) as uow:
        marks = await uow.impact.open_marks(novel_id, branch.id)
    assert marks and len({(m.scene_id, m.cause_revision_id) for m in marks}) == len(marks)
    stale_scene = next(m.scene_id for m in marks)
    async with SqlUnitOfWork(sessions) as uow:
        target = next(s for s in await uow.manuscript.scenes(novel_id) if s.id == stale_scene)
    await human_edit(sessions, branch, target, "A rewritten scene. " * 30)
    async with SqlUnitOfWork(sessions) as uow:
        left = {m.scene_id for m in await uow.impact.open_marks(novel_id, branch.id)}
    assert stale_scene not in left
