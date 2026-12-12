import pytest
from sqlalchemy import text

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.application.ports import (
    JobStateError,
    LeaseHeldError,
    LeaseLostError,
    NotFoundError,
    StaleRevisionError,
)
from novelist.domain.ids import new_id
from novelist.domain.jobs import Job, JobKind, JobStatus
from novelist.domain.manuscript import Chapter, Novel, Scene, SceneRevision

pytestmark = pytest.mark.integration


async def make_job(sessions, status: JobStatus = JobStatus.QUEUED) -> tuple[str, str]:
    novel_id, job_id = new_id(), new_id()
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.create_novel(Novel(id=novel_id, title="T", language="en"))
        await uow.jobs.create(
            Job(id=job_id, novel_id=novel_id, kind=JobKind.GENERATE, status=status)
        )
        await uow.commit()
    return novel_id, job_id


async def move(sessions, job_id: str, target: JobStatus, **kwargs):
    async with SqlUnitOfWork(sessions) as uow:
        job = await uow.jobs.transition(job_id, target, **kwargs)
        await uow.commit()
        return job


async def test_status_machine_logs_each_move_and_refuses_illegal_ones(sessions) -> None:
    _, job_id = await make_job(sessions)
    assert (await move(sessions, job_id, JobStatus.RUNNING)).status is JobStatus.RUNNING
    done = await move(sessions, job_id, JobStatus.SUCCEEDED)
    assert done.finished_at is not None
    with pytest.raises(JobStateError):
        await move(sessions, job_id, JobStatus.RUNNING)  # a finished job stays finished
    async with SqlUnitOfWork(sessions) as uow:
        log = await uow.jobs.events(job_id)
    assert [(e.type, e.data["to"]) for e in log] == [
        ("status", "running"),
        ("status", "succeeded"),
    ]
    assert [e.id for e in log] == sorted(e.id for e in log)


async def test_a_failed_job_can_be_retried_and_keeps_only_an_error_code(sessions) -> None:
    _, job_id = await make_job(sessions)
    await move(sessions, job_id, JobStatus.RUNNING)
    failed = await move(sessions, job_id, JobStatus.FAILED, error_code="llm.request_failed")
    assert failed.error_code == "llm.request_failed"
    retried = await move(sessions, job_id, JobStatus.RUNNING)
    assert retried.status is JobStatus.RUNNING and retried.error_code is None


async def test_event_cursor_resumes_after_a_known_id(sessions) -> None:
    _, job_id = await make_job(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        ids = [await uow.jobs.append_event(job_id, "scene.done", {"ordinal": i}) for i in range(3)]
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        later = await uow.jobs.events(job_id, after=ids[0])
    assert [e.data["ordinal"] for e in later] == [1, 2]


async def test_events_refuse_prose_so_the_log_is_metadata_only(sessions) -> None:
    _, job_id = await make_job(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        with pytest.raises(ValueError, match="metadata"):
            await uow.jobs.append_event(job_id, "scene.done", {"text": "word " * 100})
        with pytest.raises(ValueError, match="metadata"):
            await uow.jobs.append_event(job_id, "scene.done", {"nested": {"a": 1}})


async def test_each_acquisition_raises_the_fence_and_an_old_lease_is_refused(sessions) -> None:
    _, job_id = await make_job(sessions)
    await move(sessions, job_id, JobStatus.RUNNING)
    async with SqlUnitOfWork(sessions) as uow:
        first = await uow.jobs.acquire_lease(job_id, "wf-1", ttl_seconds=60)
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        again = await uow.jobs.acquire_lease(job_id, "wf-1", ttl_seconds=60)  # same owner: takeover
        await uow.commit()
    assert again.fence == first.fence + 1
    async with SqlUnitOfWork(sessions) as uow:
        await uow.jobs.assert_lease(again)
        with pytest.raises(LeaseLostError):
            await uow.jobs.assert_lease(first)


async def test_another_owner_cannot_take_a_live_lease_but_can_take_an_expired_one(sessions) -> None:
    _, job_id = await make_job(sessions)
    await move(sessions, job_id, JobStatus.RUNNING)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.jobs.acquire_lease(job_id, "wf-1", ttl_seconds=60)
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        with pytest.raises(LeaseHeldError):
            await uow.jobs.acquire_lease(job_id, "wf-2", ttl_seconds=60)
    async with sessions.begin() as session:
        await session.execute(
            text("update jobs set lease_expires_at = now() - interval '1 second' where id = :i"),
            {"i": job_id},
        )
    async with SqlUnitOfWork(sessions) as uow:
        taken = await uow.jobs.acquire_lease(job_id, "wf-2", ttl_seconds=60)
        await uow.commit()
    assert taken.owner == "wf-2"


async def test_a_lease_is_lost_when_the_job_is_cancelled_or_paused(sessions) -> None:
    _, job_id = await make_job(sessions)
    await move(sessions, job_id, JobStatus.RUNNING)
    async with SqlUnitOfWork(sessions) as uow:
        lease = await uow.jobs.acquire_lease(job_id, "wf-1", ttl_seconds=60)
        await uow.commit()
    await move(sessions, job_id, JobStatus.CANCELLED)
    async with SqlUnitOfWork(sessions) as uow:
        with pytest.raises(LeaseLostError):
            await uow.jobs.assert_lease(lease)
        with pytest.raises(JobStateError):
            await uow.jobs.acquire_lease(job_id, "wf-1", ttl_seconds=60)


async def test_acquiring_a_lease_for_an_unknown_job_is_not_found(sessions) -> None:
    async with SqlUnitOfWork(sessions) as uow:
        with pytest.raises(NotFoundError):
            await uow.jobs.acquire_lease(new_id(), "wf", ttl_seconds=60)


async def test_one_revision_per_job_and_scene(sessions) -> None:
    novel_id, job_id = await make_job(sessions)
    chapter, scene = new_id(), new_id()
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        await uow.manuscript.add_chapter(Chapter(id=chapter, novel_id=novel_id, ordinal=0))
        await uow.manuscript.add_scene(
            Scene(id=scene, novel_id=novel_id, chapter_id=chapter, ordinal=0, brief="A bell rings.")
        )
        first = SceneRevision(
            id=new_id(),
            scene_id=scene,
            branch_id=branch.id,
            text="One.",
            language="en",
            job_id=job_id,
        )
        await uow.manuscript.add_revision(first)
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        again = SceneRevision(
            id=new_id(),
            scene_id=scene,
            branch_id=branch.id,
            parent_id=first.id,
            text="Two.",
            language="en",
            job_id=job_id,
        )
        with pytest.raises(Exception) as error:  # the unique index refuses a second revision
            await uow.manuscript.add_revision(again)
        assert not isinstance(error.value, StaleRevisionError)
        scenes = await uow.manuscript.scenes(novel_id)
    assert scenes[0].brief == "A bell rings."


async def test_bible_and_chapter_summary_round_trip(sessions) -> None:
    novel_id, _ = await make_job(sessions)
    chapter = new_id()
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.set_bible(
            novel_id, premise="P", style_guide="Plain.", world_rules=["No ghosts."], arcs=["Loss"]
        )
        await uow.manuscript.add_chapter(
            Chapter(id=chapter, novel_id=novel_id, ordinal=0, title="One", outline="Rain.")
        )
        await uow.manuscript.set_chapter_summary(chapter, "It rained.")
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        novel = await uow.manuscript.get_novel(novel_id)
        chapters = await uow.manuscript.chapters(novel_id)
        with pytest.raises(NotFoundError):
            await uow.manuscript.set_bible(
                new_id(), premise="", style_guide="", world_rules=[], arcs=[]
            )
    assert novel is not None and (novel.premise, novel.world_rules, novel.arcs) == (
        "P",
        ("No ghosts.",),
        ("Loss",),
    )
    assert [(c.title, c.summary) for c in chapters] == [("One", "It rained.")]


async def test_job_params_may_hold_the_authors_long_brief_but_events_may_not(sessions) -> None:
    novel_id, job_id = new_id(), new_id()
    brief = "A ferry clerk and a keeper. " * 40
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.create_novel(Novel(id=novel_id, title="T", language="en"))
        await uow.jobs.create(
            Job(
                id=job_id,
                novel_id=novel_id,
                kind=JobKind.SETUP,
                status=JobStatus.QUEUED,
                params={"brief": brief},
            )
        )
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        assert (await uow.jobs.get(job_id)).params["brief"] == brief
        with pytest.raises(ValueError, match="metadata"):
            await uow.jobs.append_event(job_id, "setup.started", {"brief": brief})


async def test_a_job_that_stops_running_releases_its_lease_so_a_resume_can_start(sessions) -> None:
    _, job_id = await make_job(sessions)
    await move(sessions, job_id, JobStatus.RUNNING)
    async with SqlUnitOfWork(sessions) as uow:
        first = await uow.jobs.acquire_lease(job_id, "wf-1", ttl_seconds=900)
        await uow.commit()
    await move(sessions, job_id, JobStatus.FAILED, error_code="llm.budget_exceeded")
    await move(sessions, job_id, JobStatus.QUEUED)  # a resume says so before it enqueues
    await move(sessions, job_id, JobStatus.RUNNING)
    async with SqlUnitOfWork(sessions) as uow:
        second = await uow.jobs.acquire_lease(job_id, "wf-2", ttl_seconds=900)  # no wait for expiry
        await uow.commit()
        assert second.fence > first.fence
        with pytest.raises(LeaseLostError):
            await uow.jobs.assert_lease(first)


async def test_a_lease_check_accepts_a_waiting_job_only_when_told_to(sessions) -> None:
    _, job_id = await make_job(sessions)
    await move(sessions, job_id, JobStatus.RUNNING)
    async with SqlUnitOfWork(sessions) as uow:
        lease = await uow.jobs.acquire_lease(job_id, "wf", ttl_seconds=900)
        await uow.commit()
    await move(sessions, job_id, JobStatus.PAUSED_FOR_BUDGET)
    async with SqlUnitOfWork(sessions) as uow:
        lease = await uow.jobs.acquire_lease(job_id, "wf", ttl_seconds=900)  # replayed start
        with pytest.raises(LeaseLostError):
            await uow.jobs.assert_lease(lease)  # a commit still needs a running job
        await uow.jobs.assert_lease(lease, waiting_ok=True)
        await uow.commit()
    await move(sessions, job_id, JobStatus.CANCELLED)
    async with SqlUnitOfWork(sessions) as uow:
        with pytest.raises(LeaseLostError):
            await uow.jobs.assert_lease(lease, waiting_ok=True)  # but a cancelled job never passes
