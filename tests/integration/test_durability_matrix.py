"""Break a real worker at every moment that matters, and check what was written and what was spent.

Each scenario runs the same job twice on separate novels: once undisturbed (the baseline) and once
with a failure injected. Afterwards the two must agree on what a reader of the book would see (one
revision per scene, one announcement per scene, no duplicated bible) and on what was paid: the same
number of settled model calls and the same settled USD. Only the call that was in flight when a
worker died may differ, and it must stay reserved, not settled, so the budget never forgets it.
"""

import asyncio
import uuid
from dataclasses import dataclass, field
from decimal import Decimal

import pytest
from sqlalchemy import func, select, text

from novelist.adapters.db.models import (
    ChapterRow,
    EntityRow,
    PassageRow,
    SceneRevisionRow,
    SceneRow,
    UsageEntryRow,
)
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.durable.client import JobClient
from novelist.agents.runner import RoleRunner
from novelist.domain.ids import new_id
from novelist.domain.jobs import Job, JobKind, JobStatus
from novelist.domain.manuscript import Novel
from novelist.workflows.lifecycle import begin, run_setup_job
from novelist.workflows.services import AutoApprove, InlineSteps, PipelineConfig, Services
from novelist.workflows.setup import SetupParams
from tests.integration.test_durable_pipeline import start_worker, wait_for
from tests.support.scripted import Script

pytestmark = pytest.mark.integration
DONE = {JobStatus.SUCCEEDED, JobStatus.FAILED}
KEEP_FOR_RECOVERY = {"FINDING_FIRST", "WITH_EMBEDDER"}
SETUP_PARAMS = {"brief": "x", "chapters": 2, "scenes_per_chapter": 2}


@dataclass
class Facts:
    """What a job left behind."""

    scenes: dict[str, int] = field(default_factory=dict)  # scene id to number of revisions
    announced: int = 0  # scene.committed events
    settled: int = 0
    unsettled: int = 0
    usd: Decimal = Decimal(0)
    roles: dict[str, int] = field(default_factory=dict)  # model calls by role, settled or not
    entities: int = 0
    chapters: int = 0
    planned_scenes: int = 0
    passages: int = 0
    unembedded: int = 0


class Rig:
    def __init__(self, sessions, database_url: str) -> None:
        plain = database_url.replace("postgresql+asyncpg://", "postgresql://")
        self.dbos_db = f"{plain.rsplit('/', 1)[0]}/dbos_{uuid.uuid4().hex[:8]}"
        self.sessions = sessions
        self.env = {"WORKER_LEDGER_URL": database_url, "WORKER_DBOS_URL": self.dbos_db}
        self._client: JobClient | None = None
        self.workers: list = []

    @property
    def client(self) -> JobClient:
        # The DBOS database exists only once a worker has launched, so connect on first use.
        if self._client is None:
            self._client = JobClient(self.sessions, self.dbos_db)
        return self._client

    def worker(self, **env: str):
        process = start_worker({**self.env, **env})
        self.workers.append(process)
        return process

    def stop_all(self) -> None:
        for process in self.workers:
            if process.poll() is None:
                process.kill()
                process.wait(10)

    async def new_novel(self, *, set_up: bool = True) -> str:
        novel_id, setup_job = new_id(), new_id()
        async with SqlUnitOfWork(self.sessions) as uow:
            await uow.manuscript.create_novel(Novel(id=novel_id, title="T", language="en"))
            await uow.jobs.create(
                Job(id=setup_job, novel_id=novel_id, kind=JobKind.SETUP, status=JobStatus.QUEUED)
            )
            await uow.commit()
        if set_up:  # unmetered and in this process: only the scene loop is the subject
            await run_setup_job(
                Services(
                    uow=lambda: SqlUnitOfWork(self.sessions),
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
        return novel_id

    async def submit(self, novel_id: str, kind: JobKind, params: dict, **kw) -> str:
        job_id = new_id()
        await self.client.submit(
            Job(id=job_id, novel_id=novel_id, kind=kind, status=JobStatus.QUEUED, params=params),
            **kw,
        )
        return job_id

    async def generate(self, novel_id: str, **kw) -> str:
        return await self.submit(novel_id, JobKind.GENERATE, {"chapters": [1]}, **kw)

    async def facts(self, job_id: str, novel_id: str) -> Facts:
        out = Facts()
        async with self.sessions() as session:
            for scene_id, count in (
                await session.execute(
                    select(SceneRevisionRow.scene_id, func.count())
                    .where(SceneRevisionRow.job_id == job_id)
                    .group_by(SceneRevisionRow.scene_id)
                )
            ).all():
                out.scenes[scene_id] = count
            out.announced = (
                await session.scalar(
                    text(
                        "select count(*) from job_events "
                        "where job_id = :j and type = 'scene.committed'"
                    ),
                    {"j": job_id},
                )
                or 0
            )
            rows = (
                await session.execute(
                    select(UsageEntryRow.role, UsageEntryRow.usd_settled).where(
                        UsageEntryRow.job_id == job_id
                    )
                )
            ).all()
            for role, usd in rows:
                out.roles[role] = out.roles.get(role, 0) + 1
                if usd is None:
                    out.unsettled += 1
                else:
                    out.settled += 1
                    out.usd += usd
            out.entities = await session.scalar(
                select(func.count()).where(EntityRow.novel_id == novel_id)
            )
            out.chapters = await session.scalar(
                select(func.count()).where(ChapterRow.novel_id == novel_id)
            )
            out.planned_scenes = await session.scalar(
                select(func.count()).where(SceneRow.novel_id == novel_id)
            )
            out.passages = await session.scalar(
                select(func.count()).where(PassageRow.novel_id == novel_id)
            )
            out.unembedded = await session.scalar(
                select(func.count()).where(
                    PassageRow.novel_id == novel_id, PassageRow.embedding.is_(None)
                )
            )
        return out


@pytest.fixture
async def rig(sessions, database_url: str):
    rig = Rig(sessions, database_url)
    yield rig
    rig.stop_all()


_BASELINES: dict[str, Facts] = {}


async def baseline(
    rig: Rig, flavor: str, kind: JobKind = JobKind.GENERATE, env: dict[str, str] | None = None
) -> Facts:
    """The same job with nothing going wrong. Measured once per flavor."""
    if flavor not in _BASELINES:
        novel_id = await rig.new_novel(set_up=kind is JobKind.GENERATE)
        process = rig.worker(**(env or {}))
        params = {"chapters": [1]} if kind is JobKind.GENERATE else SETUP_PARAMS
        job_id = await rig.submit(novel_id, kind, params)
        assert await wait_for(rig.sessions, job_id, DONE) is JobStatus.SUCCEEDED
        process.terminate()
        process.wait(10)
        _BASELINES[flavor] = await rig.facts(job_id, novel_id)
    return _BASELINES[flavor]


def assert_same_book(got: Facts, base: Facts) -> None:
    assert len(got.scenes) == len(base.scenes) == 2
    assert all(count == 1 for count in got.scenes.values())  # one revision per scene, never two
    assert got.announced == base.announced == 2  # no scene announced twice
    assert (got.entities, got.chapters, got.planned_scenes) == (
        base.entities,
        base.chapters,
        base.planned_scenes,
    )


def assert_same_spend(got: Facts, base: Facts, *, in_flight: int) -> None:
    assert got.settled == base.settled  # nothing paid twice, nothing skipped
    assert got.usd == pytest.approx(base.usd, rel=Decimal("0.02"))
    assert got.unsettled == in_flight  # a killed call stays reserved: the budget never forgets it


async def die_and_recover(rig: Rig, submit, crash_env: dict[str, str], *more: dict[str, str]):
    """Start a worker that dies as told, submit the job, then do the same for each following
    worker, and finish with a clean one. Returns the job id."""
    job_id = None
    for env in (crash_env, *more):
        worker = rig.worker(**env)
        if job_id is None:  # the job queue exists only once a worker has launched
            job_id = await submit()
        assert await asyncio.to_thread(worker.wait, 90) == 1  # it died, as it was told to
    # The replacement behaves like the first worker did, except that it does not fail.
    keep = {k: v for k, v in crash_env.items() if k in KEEP_FOR_RECOVERY}
    clean = rig.worker(**keep)
    try:
        assert await wait_for(rig.sessions, job_id, DONE) is JobStatus.SUCCEEDED
    finally:
        clean.terminate()
        clean.wait(10)
    return job_id


@pytest.mark.parametrize(
    ("role", "flavor", "env"),
    [
        ("planner", "plain", {}),
        ("novelist", "plain", {}),
        ("extractor", "plain", {}),
        ("validator", "plain", {}),
        ("summarizer", "plain", {}),
        ("editor", "finding", {"FINDING_FIRST": "1"}),
    ],
)
async def test_a_worker_killed_during_each_scene_role_request_is_replaced_cleanly(
    rig: Rig, role: str, flavor: str, env: dict[str, str]
) -> None:
    base = await baseline(rig, flavor, env=env)
    assert base.roles.get(role, 0) >= 1  # the scenario really reaches this role
    novel_id = await rig.new_novel()
    job_id = await die_and_recover(
        rig, lambda: rig.generate(novel_id), {"CRASH_ROLE": role, "CRASH_NTH": "1", **env}
    )
    got = await rig.facts(job_id, novel_id)
    assert_same_book(got, base)
    assert_same_spend(got, base, in_flight=1)


@pytest.mark.parametrize("role", ["architect", "outliner"])
async def test_a_worker_killed_during_setup_leaves_one_bible_and_one_outline(
    rig: Rig, role: str
) -> None:
    base = await baseline(rig, "setup", JobKind.SETUP)
    novel_id = await rig.new_novel(set_up=False)
    job_id = await die_and_recover(
        rig,
        lambda: rig.submit(novel_id, JobKind.SETUP, SETUP_PARAMS),
        {"CRASH_ROLE": role, "CRASH_NTH": "1"},
    )
    got = await rig.facts(job_id, novel_id)
    assert (got.entities, got.chapters, got.planned_scenes) == (
        base.entities,
        base.chapters,
        base.planned_scenes,
    )
    assert got.entities > 0 and got.chapters == 2
    assert_same_spend(got, base, in_flight=1)


async def test_a_worker_killed_after_a_scene_committed_but_before_its_step_was_recorded(
    rig: Rig,
) -> None:
    base = await baseline(rig, "plain")
    novel_id = await rig.new_novel()
    job_id = await die_and_recover(rig, lambda: rig.generate(novel_id), {"CRASH_AFTER_COMMIT": "1"})
    got = await rig.facts(job_id, novel_id)
    assert_same_book(got, base)
    # Every model call before the commit was recorded, so the replay asks for nothing again.
    assert_same_spend(got, base, in_flight=0)


async def test_two_workers_killed_in_a_row_still_end_with_one_copy_of_everything(
    rig: Rig,
) -> None:
    base = await baseline(rig, "plain")
    novel_id = await rig.new_novel()
    job_id = await die_and_recover(
        rig,
        lambda: rig.generate(novel_id),
        {"CRASH_ROLE": "novelist", "CRASH_NTH": "1"},
        {"CRASH_ROLE": "extractor", "CRASH_NTH": "1"},
    )
    got = await rig.facts(job_id, novel_id)
    assert_same_book(got, base)
    assert_same_spend(got, base, in_flight=2)


async def test_a_worker_killed_while_passages_are_embedded_leaves_every_passage_embedded_once(
    rig: Rig,
) -> None:
    base = await baseline(rig, "embed", env={"WITH_EMBEDDER": "1"})
    assert base.passages > 0 and base.unembedded == 0
    novel_id = await rig.new_novel()
    job_id = await die_and_recover(
        rig, lambda: rig.generate(novel_id), {"WITH_EMBEDDER": "1", "CRASH_EMBED": "1"}
    )
    # The embedder is a fixed list of vectors, so this run needs the embedding worker to finish it.
    got = await rig.facts(job_id, novel_id)
    assert_same_book(got, base)
    assert got.passages == base.passages  # no passage was written twice
    assert_same_spend(got, base, in_flight=0)


async def test_a_gate_survives_the_death_of_the_worker_waiting_at_it(rig: Rig) -> None:
    base = await baseline(rig, "setup", JobKind.SETUP)
    novel_id = await rig.new_novel(set_up=False)
    first = rig.worker()
    job_id = await rig.submit(novel_id, JobKind.SETUP, {**SETUP_PARAMS, "gate_bible": True})
    assert await wait_for(rig.sessions, job_id, {JobStatus.WAITING_FOR_APPROVAL}) is (
        JobStatus.WAITING_FOR_APPROVAL
    )
    first.kill()
    first.wait(10)
    await rig.client.approve(job_id, "bible")  # answered while no worker exists to hear it
    second = rig.worker()
    try:
        assert await wait_for(rig.sessions, job_id, DONE) is JobStatus.SUCCEEDED
    finally:
        second.terminate()
        second.wait(10)
    got = await rig.facts(job_id, novel_id)
    assert (got.entities, got.chapters, got.planned_scenes) == (
        base.entities,
        base.chapters,
        base.planned_scenes,
    )
    assert got.roles["architect"] == 1  # the bible was paid for once, not again after the restart
    assert got.unsettled == 0


async def test_a_budget_pause_survives_a_restart_and_resumes_when_the_cap_is_raised(
    rig: Rig,
) -> None:
    base = await baseline(rig, "plain")
    novel_id = await rig.new_novel()
    first = rig.worker()
    # A cap far below the first request's reservation: the job pauses before spending anything.
    job_id = await rig.generate(novel_id, usd_budget=Decimal("0.000001"))
    assert await wait_for(rig.sessions, job_id, {JobStatus.PAUSED_FOR_BUDGET}) is (
        JobStatus.PAUSED_FOR_BUDGET
    )
    first.kill()
    first.wait(10)
    second = rig.worker()
    try:
        async with SqlUnitOfWork(rig.sessions) as uow:
            workflow_id = (await uow.jobs.get(job_id)).workflow_id
        for _ in range(60):  # the replacement worker recovers the waiting workflow
            if await rig.client._workflow_alive(workflow_id):
                break
            await asyncio.sleep(0.5)
        await rig.client.set_budget(job_id, Decimal(100))
        assert "resumed" in await rig.client.resume(job_id)
        assert await wait_for(rig.sessions, job_id, DONE) is JobStatus.SUCCEEDED
    finally:
        second.terminate()
        second.wait(10)
    got = await rig.facts(job_id, novel_id)
    assert_same_book(got, base)
    assert_same_spend(got, base, in_flight=0)  # the refused request was never sent, so never paid


async def test_cancelling_while_a_model_request_is_in_flight_publishes_nothing(rig: Rig) -> None:
    novel_id = await rig.new_novel()
    worker = rig.worker(HANG_ROLE="novelist", HANG_NTH="1", HANG_SECONDS="8")
    job_id = await rig.generate(novel_id)
    try:
        for _ in range(60):  # wait until the draft request is reserved and stalled
            async with rig.sessions() as session:
                reserved = await session.scalar(
                    select(func.count()).where(
                        UsageEntryRow.job_id == job_id, UsageEntryRow.role == "novelist"
                    )
                )
            if reserved:
                break
            await asyncio.sleep(0.5)
        assert reserved
        await rig.client.cancel(job_id)
        await asyncio.sleep(12)  # long enough for the stalled request to come back
    finally:
        worker.kill()
        worker.wait(10)
    got = await rig.facts(job_id, novel_id)
    async with SqlUnitOfWork(rig.sessions) as uow:
        assert (await uow.jobs.get(job_id)).status is JobStatus.CANCELLED  # and it stayed so
    assert got.scenes == {} and got.announced == 0  # the late answer was not published
    assert got.roles.get("extractor", 0) == 0  # and the cancelled job asked for nothing more


async def test_a_stalled_worker_whose_lease_lapsed_cannot_publish_over_its_replacement(
    sessions,
) -> None:
    """Worker A stalls mid-draft past its lease; B takes over and writes the scene; A wakes."""
    from novelist.application.ports import LeaseLostError
    from novelist.workflows.generate import GenerateParams, run_generate
    from tests.integration.test_pipeline import new_job, run_setup, services_for

    script_b = Script()
    services_b, novel_id = await run_setup(sessions, script_b)
    _, job_id = await new_job(sessions, JobKind.GENERATE, novel_id=novel_id)
    services_b = services_for(sessions, script_b)

    async def a_stalls_and_b_takes_over(n: int) -> None:
        if n != 1:
            return
        async with sessions.begin() as session:  # A's lease runs out while it is stalled
            await session.execute(
                text(
                    "update jobs set lease_expires_at = now() - interval '1 minute' where id = :j"
                ),
                {"j": job_id},
            )
        lease_b = await begin(services_b, job_id, "worker-b")
        await run_generate(
            services_b,
            InlineSteps(),
            AutoApprove(),
            job_id=job_id,
            lease=lease_b,
            novel_id=novel_id,
            params=GenerateParams(chapters=(1,)),
        )

    script_a = Script(on_draft=a_stalls_and_b_takes_over)
    services_a = services_for(sessions, script_a)
    lease_a = await begin(services_a, job_id, "worker-a")
    with pytest.raises(LeaseLostError):
        await run_generate(
            services_a,
            InlineSteps(),
            AutoApprove(),
            job_id=job_id,
            lease=lease_a,
            novel_id=novel_id,
            params=GenerateParams(chapters=(1,)),
        )
    async with sessions() as session:
        revisions = (
            await session.execute(
                select(SceneRevisionRow.scene_id, func.count())
                .where(SceneRevisionRow.job_id == job_id)
                .group_by(SceneRevisionRow.scene_id)
            )
        ).all()
    assert len(revisions) == 2 and all(count == 1 for _, count in revisions)  # B's, never A's


async def test_a_recovered_gate_still_says_waiting_and_then_accepts_the_answer(rig: Rig) -> None:
    novel_id = await rig.new_novel(set_up=False)
    first = rig.worker()
    job_id = await rig.submit(novel_id, JobKind.SETUP, {**SETUP_PARAMS, "gate_bible": True})
    await wait_for(rig.sessions, job_id, {JobStatus.WAITING_FOR_APPROVAL})
    first.kill()
    first.wait(10)
    second = rig.worker()
    try:
        await asyncio.sleep(4)  # the replacement has recovered the workflow by now
        async with SqlUnitOfWork(rig.sessions) as uow:
            assert (await uow.jobs.get(job_id)).status is JobStatus.WAITING_FOR_APPROVAL
        await rig.client.approve(job_id, "bible")
        assert await wait_for(rig.sessions, job_id, DONE) is JobStatus.SUCCEEDED
    finally:
        second.terminate()
        second.wait(10)
