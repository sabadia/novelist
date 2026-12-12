"""Kill a real worker mid-scene, start another, and check nothing was written twice."""

import asyncio
import os
import subprocess
import sys
import uuid
from pathlib import Path

import pytest
from sqlalchemy import func, select, text

from novelist.adapters.db.models import SceneRevisionRow, UsageEntryRow
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.durable.client import JobClient
from novelist.agents.runner import RoleRunner
from novelist.domain.ids import new_id
from novelist.domain.jobs import Job, JobKind, JobStatus
from novelist.domain.manuscript import Novel
from novelist.workflows.lifecycle import run_setup_job
from novelist.workflows.services import AutoApprove, InlineSteps, PipelineConfig, Services
from novelist.workflows.setup import SetupParams
from tests.support.scripted import Script

pytestmark = pytest.mark.integration
ROOT = Path(__file__).resolve().parents[2]


def start_worker(env: dict[str, str]) -> subprocess.Popen[str]:
    process = subprocess.Popen(
        [sys.executable, "-m", "tests.support.pipeline_worker"],
        cwd=ROOT,
        env={**os.environ, "PYDANTIC_AI_NO_BANNER": "1", **env},
        stdout=subprocess.PIPE,
        stderr=subprocess.DEVNULL,
        text=True,
    )
    assert process.stdout is not None
    for line in process.stdout:  # blocks until the worker has launched
        if line.startswith("READY"):
            return process
    raise AssertionError("the worker exited before it was ready")


async def wait_for(
    sessions, job_id: str, statuses: set[JobStatus], seconds: float = 90
) -> JobStatus:
    deadline = asyncio.get_event_loop().time() + seconds
    while asyncio.get_event_loop().time() < deadline:
        async with SqlUnitOfWork(sessions) as uow:
            status = (await uow.jobs.get(job_id)).status
        if status in statuses:
            return status
        await asyncio.sleep(0.5)
    raise AssertionError(f"job did not reach {statuses}; last status {status}")


async def test_a_worker_killed_mid_scene_is_replaced_without_duplicates(
    sessions, database_url: str
) -> None:
    plain = database_url.replace("postgresql+asyncpg://", "postgresql://")
    dbos_db = f"{plain.rsplit('/', 1)[0]}/dbos_{uuid.uuid4().hex[:8]}"
    env = {"WORKER_LEDGER_URL": database_url, "WORKER_DBOS_URL": dbos_db}

    # Setup runs here, unmetered; only the scene loop is the subject.
    novel_id, setup_job, job_id = new_id(), new_id(), new_id()
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.create_novel(Novel(id=novel_id, title="T", language="en"))
        await uow.jobs.create(
            Job(id=setup_job, novel_id=novel_id, kind=JobKind.SETUP, status=JobStatus.QUEUED)
        )
        await uow.commit()
    await run_setup_job(
        Services(
            uow=lambda: SqlUnitOfWork(sessions),
            runner=RoleRunner(Script().model_for),
            config=PipelineConfig(),
        ),
        InlineSteps(),
        AutoApprove(),
        job_id=setup_job,
        novel_id=novel_id,
        owner="setup",
        params=SetupParams(brief="x"),
    )

    first = start_worker({**env, "CRASH_AT_DRAFT": "2"})
    client = JobClient(sessions, dbos_db)
    await client.submit(
        Job(id=job_id, novel_id=novel_id, kind=JobKind.GENERATE, status=JobStatus.QUEUED, params={})
    )
    assert await asyncio.to_thread(first.wait, 90) == 1  # it died in its second scene's draft

    second = start_worker(env)
    try:
        assert await wait_for(sessions, job_id, {JobStatus.SUCCEEDED, JobStatus.FAILED}) is (
            JobStatus.SUCCEEDED
        )
    finally:
        second.terminate()
        second.wait(10)

    async with sessions() as session:
        revisions = (
            await session.execute(
                select(SceneRevisionRow.scene_id, func.count())
                .where(SceneRevisionRow.job_id == job_id)
                .group_by(SceneRevisionRow.scene_id)
            )
        ).all()
        settled = await session.scalar(
            select(func.count()).where(
                UsageEntryRow.job_id == job_id, UsageEntryRow.usd_settled.is_not(None)
            )
        )
        unsettled = await session.scalar(
            select(func.count()).where(
                UsageEntryRow.job_id == job_id, UsageEntryRow.usd_settled.is_(None)
            )
        )
        committed = await session.scalar(
            text("select count(*) from job_events where job_id = :j and type = 'scene.committed'"),
            {"j": job_id},
        )
    assert len(revisions) == 4 and all(count == 1 for _, count in revisions)  # one per scene
    assert committed == 4  # no scene was announced twice
    # Four scenes of planner, novelist, extractor and validator calls, and two chapter summaries,
    # each settled once. The call that was in flight when the worker died stays reserved.
    assert settled == 18 and unsettled == 1


@pytest.mark.parametrize(
    ("approve", "final"), [(True, JobStatus.SUCCEEDED), (False, JobStatus.CANCELLED)]
)
async def test_a_gate_waits_for_a_message_through_the_worker(
    sessions, database_url: str, approve: bool, final: JobStatus
) -> None:
    plain = database_url.replace("postgresql+asyncpg://", "postgresql://")
    dbos_db = f"{plain.rsplit('/', 1)[0]}/dbos_{uuid.uuid4().hex[:8]}"
    novel_id, job_id = new_id(), new_id()
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.create_novel(Novel(id=novel_id, title="T", language="en"))
        await uow.commit()
    worker = start_worker({"WORKER_LEDGER_URL": database_url, "WORKER_DBOS_URL": dbos_db})
    try:
        client = JobClient(sessions, dbos_db)
        await client.submit(
            Job(
                id=job_id,
                novel_id=novel_id,
                kind=JobKind.SETUP,
                status=JobStatus.QUEUED,
                params={"brief": "x", "gate_bible": True},
            )
        )
        await wait_for(sessions, job_id, {JobStatus.WAITING_FOR_APPROVAL})
        await client.approve(job_id, "bible", approved=approve)
        assert await wait_for(sessions, job_id, {JobStatus.SUCCEEDED, JobStatus.CANCELLED}) is final
    finally:
        worker.terminate()
        worker.wait(10)


async def test_a_failed_job_is_queued_again_and_runs_despite_its_old_lease(
    sessions, database_url: str
) -> None:
    plain = database_url.replace("postgresql+asyncpg://", "postgresql://")
    dbos_db = f"{plain.rsplit('/', 1)[0]}/dbos_{uuid.uuid4().hex[:8]}"
    novel_id, job_id = new_id(), new_id()
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.create_novel(Novel(id=novel_id, title="T", language="en"))
        await uow.jobs.create(
            Job(
                id=job_id,
                novel_id=novel_id,
                kind=JobKind.SETUP,
                status=JobStatus.QUEUED,
                params={"brief": "x"},
            )
        )
        await uow.jobs.transition(job_id, JobStatus.RUNNING)
        await uow.jobs.acquire_lease(job_id, "a-dead-worker", ttl_seconds=900)
        await uow.jobs.transition(job_id, JobStatus.FAILED, error_code="llm.budget_exceeded")
        await uow.commit()
    worker = start_worker({"WORKER_LEDGER_URL": database_url, "WORKER_DBOS_URL": dbos_db})
    try:
        client = JobClient(sessions, dbos_db)
        assert "queued a new workflow" in await client.resume(job_id)
        async with SqlUnitOfWork(sessions) as uow:
            assert (await uow.jobs.get(job_id)).status in {JobStatus.QUEUED, JobStatus.RUNNING}
        assert await wait_for(sessions, job_id, {JobStatus.SUCCEEDED, JobStatus.FAILED}) is (
            JobStatus.SUCCEEDED
        )
    finally:
        worker.terminate()
        worker.wait(10)
