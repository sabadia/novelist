import asyncio

import pytest
from sqlalchemy import text

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.domain.idempotency import Conflict, Fresh, InProgress, Replay, request_hash
from novelist.domain.ids import new_id
from novelist.domain.jobs import Job, JobKind, JobStatus
from tests.integration.test_database import seed

pytestmark = pytest.mark.integration
BODY = request_hash("POST", "/v1/novels/n/jobs", {"kind": "generate"})
OTHER = request_hash("POST", "/v1/novels/n/jobs", {"kind": "setup"})


async def begin(sessions, key="k1", body=BODY, principal="tok", **kw):
    async with SqlUnitOfWork(sessions) as uow:
        outcome = await uow.idempotency.begin(principal, key, body, **kw)
        await uow.commit()
    return outcome


async def complete(sessions, key="k1", principal="tok", code=202, response=None):
    async with SqlUnitOfWork(sessions) as uow:
        await uow.idempotency.complete(
            principal, key, status_code=code, response=response or {"job_id": "j1"}
        )
        await uow.commit()


async def test_a_first_request_is_fresh_and_its_repeat_replays_the_answer(sessions) -> None:
    assert await begin(sessions) == Fresh()
    assert await begin(sessions) == InProgress()  # repeated before the first one finished
    await complete(sessions, response={"job_id": "j1", "location": "/v1/jobs/j1"})
    assert await begin(sessions) == Replay(202, {"job_id": "j1", "location": "/v1/jobs/j1"})


async def test_the_same_key_with_another_request_is_a_conflict(sessions) -> None:
    await begin(sessions)
    assert await begin(sessions, body=OTHER) == Conflict()
    await complete(sessions)
    assert await begin(sessions, body=OTHER) == Conflict()  # also after it finished


async def test_keys_do_not_cross_principals(sessions) -> None:
    assert await begin(sessions, principal="alice") == Fresh()
    assert await begin(sessions, principal="bob") == Fresh()


async def test_an_abandoned_claim_is_taken_over_but_a_live_one_is_not(sessions) -> None:
    await begin(sessions)
    async with sessions.begin() as session:
        await session.execute(
            text("update idempotency_keys set created_at = now() - interval '10 minutes'")
        )
    assert await begin(sessions, abandoned_after_seconds=60) == Fresh()  # it never finished
    assert (
        await begin(sessions, abandoned_after_seconds=60) == InProgress()
    )  # now it is fresh again


async def test_two_simultaneous_first_requests_only_one_does_the_work(sessions) -> None:
    results = await asyncio.gather(*[begin(sessions) for _ in range(5)])
    assert results.count(Fresh()) == 1 and results.count(InProgress()) == 4


async def test_old_keys_are_purged_and_recent_ones_kept(sessions) -> None:
    await begin(sessions, key="old")
    await begin(sessions, key="new")
    async with sessions.begin() as session:
        await session.execute(
            text(
                "update idempotency_keys set created_at = now() - interval '2 days' "
                "where key = 'old'"
            )
        )
    async with SqlUnitOfWork(sessions) as uow:
        assert await uow.idempotency.purge(older_than_seconds=86_400) == 1
        await uow.commit()
    assert await begin(sessions, key="old") == Fresh()  # forgotten
    assert await begin(sessions, key="new") == InProgress()  # kept


async def test_a_novels_jobs_list_newest_first_by_cursor_and_by_status(sessions) -> None:
    novel_id, _, _ = await seed(sessions)
    ids = []
    async with SqlUnitOfWork(sessions) as uow:
        for kind in (JobKind.SETUP, JobKind.GENERATE, JobKind.GENERATE, JobKind.GENERATE):
            job = Job(id=new_id(), novel_id=novel_id, kind=kind, status=JobStatus.QUEUED)
            await uow.jobs.create(job)
            ids.append(job.id)
        await uow.jobs.transition(ids[0], JobStatus.RUNNING)
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        first = await uow.jobs.by_novel(novel_id, limit=3)
        rest = await uow.jobs.by_novel(novel_id, after=first[-1].id, limit=3)
        running = await uow.jobs.by_novel(novel_id, status=JobStatus.RUNNING)
        other = await uow.jobs.by_novel(new_id())
    # The order is by id, descending. Ids made in the same millisecond have no creation order, so
    # the test states the contract (id order) rather than the order the jobs happened to be made in.
    assert [j.id for j in first + rest] == sorted(ids, reverse=True) and len(rest) == 1
    assert [j.id for j in running] == [ids[0]] and other == []
