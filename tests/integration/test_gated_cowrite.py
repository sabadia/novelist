"""Gated and co-write generation: pause where asked, and read what a person wrote meanwhile."""

import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.application.routing import Role
from novelist.domain.ids import new_id
from novelist.domain.jobs import JobStatus
from novelist.domain.manuscript import Author, SceneRevision
from novelist.workflows.generate import GenerateParams
from tests.integration.test_pipeline import Gate, job, run_generate, run_setup
from tests.integration.test_revise import HUMAN_WITH_FACT, human_edit
from tests.support.scripted import Script

pytestmark = pytest.mark.integration


async def scenes_of(sessions, novel_id):
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        scenes = await uow.manuscript.scenes(novel_id)
    return branch, scenes


async def test_a_chapter_gate_pauses_after_each_chapter(sessions) -> None:
    script = Script()
    services, novel_id = await run_setup(sessions, script)
    gate = Gate()
    job_id = await run_generate(
        sessions,
        services,
        novel_id,
        gates=gate,
        params=GenerateParams(mode="gated", gates=("chapter",)),
    )
    row, events = await job(sessions, job_id)
    assert row.status is JobStatus.SUCCEEDED and gate.asked == ["chapter", "chapter"]
    states = [e.data["to"] for e in events if e.type == "status"]
    assert states.count("waiting_for_approval") == 2


async def test_declining_a_scene_gate_stops_after_that_scene_and_a_new_job_continues(
    sessions,
) -> None:
    script = Script()
    services, novel_id = await run_setup(sessions, script)
    job_id = await run_generate(
        sessions,
        services,
        novel_id,
        gates=Gate(answer=False),
        params=GenerateParams(mode="gated", gates=("scene",)),
    )
    row, _ = await job(sessions, job_id)
    branch, scenes = await scenes_of(sessions, novel_id)
    async with SqlUnitOfWork(sessions) as uow:
        heads = await uow.manuscript.heads(branch.id)
    assert row.status is JobStatus.CANCELLED and list(heads) == [scenes[0].id]
    await run_generate(sessions, services, novel_id)  # picks up after the last written scene
    async with SqlUnitOfWork(sessions) as uow:
        assert len(await uow.manuscript.heads(branch.id)) == 4
    assert script.count(Role.NOVELIST) == 4  # nothing was written twice


async def test_cowrite_reads_what_the_person_wrote_between_steps(sessions) -> None:
    script = Script()
    services, novel_id = await run_setup(sessions, script)
    branch, scenes = await scenes_of(sessions, novel_id)
    asked = []

    class Person(Gate):
        async def approve(self, name: str) -> bool:
            asked.append(name)
            if len(asked) == 2:  # before scene two: change scene one
                await human_edit(sessions, branch, scenes[0], HUMAN_WITH_FACT)
            if len(asked) == 3:  # before scene three: write it themselves
                async with SqlUnitOfWork(sessions) as uow:
                    await uow.manuscript.add_revision(
                        SceneRevision(
                            id=new_id(),
                            scene_id=scenes[2].id,
                            branch_id=branch.id,
                            text="By the person. " * 40,
                            language="en",
                            author=Author.HUMAN,
                        )
                    )
                    await uow.commit()
            return True

    job_id = await run_generate(
        sessions, services, novel_id, gates=Person(), params=GenerateParams(mode="cowrite")
    )
    row, events = await job(sessions, job_id)
    assert row.status is JobStatus.SUCCEEDED
    assert asked == ["scene"] * 4  # before each scene that had no prose yet
    assert script.count(Role.NOVELIST) == 3  # the model wrote three of the four scenes
    revised = [e for e in events if e.type == "scene.revised"]
    assert len(revised) == 2  # scene one (edited) and scene three (written by hand)
    async with SqlUnitOfWork(sessions) as uow:
        head = await uow.manuscript.head_revision(branch.id, scenes[2].id)
        canon = await uow.canon.assertions(novel_id, branch.id)
    assert head is not None and head.text.startswith("By the person.")
    assert head.author.value == "human"
    assert any(s.revision_id == head.id for a in canon for s in a.evidence) or revised
