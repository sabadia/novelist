"""Worker status: a worker says it is alive; the API tells an owner whether jobs will run."""

import asyncio
import datetime as dt
import threading

import httpx2
import pytest
from sqlalchemy import text

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.durable import runtime
from novelist.api.app import create_app
from novelist.config import Settings
from novelist.domain.auth import Role
from tests.integration.test_api_auth import auth, make_token

pytestmark = pytest.mark.integration


@pytest.fixture
async def client(engine):
    app = create_app(engine=engine)
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as c:
        yield c


async def beat(sessions, name, *, ago=0):
    async with SqlUnitOfWork(sessions) as uow:
        now = dt.datetime.now(dt.UTC) - dt.timedelta(seconds=ago)
        await uow.workers.beat(name, "1.2.3", now=now)
        await uow.commit()


async def test_with_no_heartbeat_there_is_no_worker(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    body = (await client.get("/v1/admin/worker", headers=auth(owner))).json()
    assert body["alive"] is False and body["workers"] == []
    assert body["alive_within_seconds"] == 30


async def test_a_recent_heartbeat_means_a_worker_is_running(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    await beat(sessions, "host-a1")
    body = (await client.get("/v1/admin/worker", headers=auth(owner))).json()
    assert body["alive"] is True
    assert [w["id"] for w in body["workers"]] == ["host-a1"]
    assert body["workers"][0]["version"] == "1.2.3"


async def test_a_silent_worker_is_not_alive_and_a_new_beat_revives_it(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    await beat(sessions, "host-a1", ago=120)
    assert (await client.get("/v1/admin/worker", headers=auth(owner))).json()["alive"] is False
    await beat(sessions, "host-a1")
    body = (await client.get("/v1/admin/worker", headers=auth(owner))).json()
    assert body["alive"] is True and len(body["workers"]) == 1  # one row per worker, updated


async def test_two_workers_are_both_listed(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    await beat(sessions, "host-a1")
    await beat(sessions, "host-b2", ago=5)
    body = (await client.get("/v1/admin/worker", headers=auth(owner))).json()
    assert [w["id"] for w in body["workers"]] == ["host-a1", "host-b2"]


async def test_only_an_owner_may_ask(client, sessions) -> None:
    editor, _ = await make_token(sessions, Role.EDITOR)
    assert (await client.get("/v1/admin/worker", headers=auth(editor))).status_code == 403
    assert (await client.get("/v1/admin/worker")).status_code == 401


async def test_queue_depth_counts_queued_and_running_jobs(client, sessions, engine) -> None:
    from tests.integration.test_database import seed

    owner, _ = await make_token(sessions)
    novel_id, _branch, _scene = await seed(sessions)
    async with engine.begin() as conn:
        for status in ["queued", "queued", "running", "succeeded", "failed"]:
            await conn.execute(
                text(
                    "insert into jobs (id, novel_id, kind, status) "
                    "values (gen_random_uuid(), :n, 'generate', :s)"
                ),
                {"n": novel_id, "s": status},
            )
    body = (await client.get("/v1/admin/worker", headers=auth(owner))).json()
    assert body["queued_jobs"] == 2 and body["running_jobs"] == 1


async def test_info_says_the_feature_exists(client) -> None:
    assert (await client.get("/v1/info")).json()["features"]["worker_status"] is True


async def test_old_heartbeats_are_forgotten(sessions, engine) -> None:
    await beat(sessions, "ancient", ago=3 * 86400)
    await beat(sessions, "fresh")
    async with engine.begin() as conn:
        ids = (await conn.execute(text("select id from worker_heartbeats"))).scalars().all()
    assert ids == ["fresh"]


async def test_the_worker_process_writes_heartbeats_until_stopped(database_url, sessions) -> None:
    stop = threading.Event()
    thread = runtime.start_heartbeat(Settings(database_url=database_url), stop, interval=0.1)
    recent = []

    for _ in range(50):
        await asyncio.sleep(0.1)
        async with SqlUnitOfWork(sessions) as uow:
            recent = await uow.workers.recent(
                since=dt.datetime.now(dt.UTC) - dt.timedelta(seconds=5)
            )
        if recent:
            break
    stop.set()
    thread.join(timeout=5)
    assert recent and recent[0].version
    assert not thread.is_alive()


def test_a_worker_has_a_readable_unique_name() -> None:
    a, b = runtime.worker_id(), runtime.worker_id()
    assert a != b and len(a) <= 50
