"""The whole API against a real server and a real worker: start jobs over HTTP, stream their
events, reconnect, retry a submission, and end a stream by revoking its token."""

import asyncio
import json
import os
import socket
import subprocess
import sys
import uuid
from pathlib import Path

import httpx2
import pytest

from tests.integration.test_cli_slice import novelist
from tests.integration.test_durable_pipeline import start_worker

pytestmark = pytest.mark.integration
ROOT = Path(__file__).resolve().parents[2]


def free_port() -> int:
    with socket.socket() as sock:
        sock.bind(("127.0.0.1", 0))
        return sock.getsockname()[1]


async def read_stream(response, limit: int | None = None) -> list[dict]:
    """Parse server-sent events from a live response; stop after ``limit`` events or at the end."""
    events: list[dict] = []
    block: list[str] = []
    async for line in response.aiter_lines():
        if line:
            block.append(line)
            continue
        if block:
            fields: dict = {}
            for item in block:
                if item.startswith(":"):
                    fields["comment"] = item[1:].strip()
                else:
                    key, _, value = item.partition(":")
                    fields[key] = value.lstrip()
            events.append(fields)
            block = []
            if limit is not None and len(events) >= limit:
                return events
    return events


async def test_start_stream_resume_retry_and_revoke_over_real_http(
    database_url: str, engine
) -> None:
    plain = database_url.replace("postgresql+asyncpg://", "postgresql://")
    dbos_db = f"{plain.rsplit('/', 1)[0]}/dbos_{uuid.uuid4().hex[:8]}"
    env = {
        "NOVELIST_DATABASE_URL": database_url,
        "NOVELIST_DBOS_DATABASE_URL": dbos_db,
        "WORKER_LEDGER_URL": database_url,
        "WORKER_DBOS_URL": dbos_db,
    }
    worker = start_worker(env)
    code, owner = await novelist(env, "admin", "token", "create", "ops", "--role", "owner")
    assert code == 0, owner
    owner = owner.strip()
    code, out = await novelist(
        env, "admin", "token", "create", "watcher", "--role", "editor", "--json"
    )
    watcher = json.loads(out)  # an editor with no novel yet
    port = free_port()
    server = subprocess.Popen(  # noqa: ASYNC220, S603 - our own interpreter and arguments
        [sys.executable, "-c", "from novelist.cli import app; app()", "serve", "--port", str(port)],
        cwd=ROOT,
        env={**os.environ, "PYDANTIC_AI_NO_BANNER": "1", **env},
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    base = f"http://127.0.0.1:{port}"
    auth = {"Authorization": f"Bearer {owner}"}
    try:
        async with httpx2.AsyncClient(base_url=base, timeout=60) as http:
            for _ in range(60):
                try:
                    if (await http.get("/healthz")).status_code == 200:
                        break
                except httpx2.TransportError:
                    await asyncio.sleep(0.5)
            else:
                raise AssertionError("the server never came up")

            novel = (
                await http.post(
                    "/v1/novels", json={"title": "Tide", "language": "en"}, headers=auth
                )
            ).json()
            nid = novel["id"]
            await http.put(
                f"/v1/tokens/{watcher['id']}/grants/{nid}", json={"role": "viewer"}, headers=auth
            )
            wauth = {"Authorization": f"Bearer {watcher['token']}"}

            # Setup, submitted twice with one key: one job.
            key = {"Idempotency-Key": "setup-tide-1"}
            first = await http.post(
                f"/v1/novels/{nid}/jobs/setup", json={"brief": "A ferry clerk."}, headers=auth | key
            )
            again = await http.post(
                f"/v1/novels/{nid}/jobs/setup", json={"brief": "A ferry clerk."}, headers=auth | key
            )
            assert first.status_code == again.status_code == 202 and again.json() == first.json()
            setup_id = first.json()["id"]
            async with http.stream(
                "GET", f"/v1/jobs/{setup_id}/events/stream", headers=auth
            ) as stream:
                assert (
                    stream.status_code == 200
                    and "text/event-stream" in stream.headers["content-type"]
                )
                events = await read_stream(stream)
            assert events[-1]["event"] == "end" and json.loads(events[-1]["data"]) == {
                "status": "succeeded"
            }
            listed = (await http.get(f"/v1/novels/{nid}/jobs", headers=auth)).json()["items"]
            assert [j["id"] for j in listed] == [setup_id]  # the retry did not make a second job

            # Generation: stream part of it, drop, reconnect with Last-Event-ID, see the rest once.
            generate = await http.post(f"/v1/novels/{nid}/jobs/generate", json={}, headers=auth)
            assert generate.status_code == 202
            gid = generate.json()["id"]
            async with http.stream("GET", f"/v1/jobs/{gid}/events/stream", headers=auth) as stream:
                head = await read_stream(stream, limit=2)  # then the client goes away
            assert len(head) == 2 and all(e["id"].isdigit() for e in head)
            last = head[-1]["id"]
            async with http.stream(
                "GET", f"/v1/jobs/{gid}/events/stream", headers=auth | {"Last-Event-ID": last}
            ) as stream:
                tail = await read_stream(stream)
            seen = [e for e in head + tail if "id" in e and e.get("event") != "end"]
            ids = [int(e["id"]) for e in seen]
            assert ids == sorted(set(ids)), "an event was repeated or out of order"
            assert [e["event"] for e in seen].count("scene.committed") == 4
            assert tail[-1]["event"] == "end"
            polled = (
                await http.get(f"/v1/jobs/{gid}/events", headers=wauth)
            ).json()  # a viewer may poll
            assert [e["id"] for e in polled["items"]] == ids and polled["status"] == "succeeded"
            assert (await http.post(f"/v1/jobs/{gid}/cancel", headers=wauth)).status_code == 403

            # A job waiting at a gate keeps its stream open; revoking the viewer's token ends it.
            gated = await http.post(
                f"/v1/novels/{nid}/jobs/setup",
                json={"brief": "Another.", "gate_bible": True},
                headers=auth,
            )
            assert gated.status_code == 202
            gated_id = gated.json()["id"]
            for _ in range(60):  # wait until the worker has reached the gate
                status = (await http.get(f"/v1/jobs/{gated_id}", headers=auth)).json()["status"]
                if status == "waiting_for_approval":
                    break
                await asyncio.sleep(0.5)
            assert status == "waiting_for_approval"
            loop = asyncio.get_running_loop()
            async with http.stream(
                "GET", f"/v1/jobs/{gated_id}/events/stream", headers=wauth
            ) as stream:
                assert stream.status_code == 200
                lines = stream.aiter_lines()

                async def drain() -> None:
                    async for _ in lines:
                        pass

                task = asyncio.create_task(drain())
                await asyncio.sleep(3)
                assert not task.done(), "the stream ended while the job was still waiting"
                await http.delete(f"/v1/tokens/{watcher['id']}", headers=auth)
                started = loop.time()
                await asyncio.wait_for(task, 20)  # raises if the stream outlives its revoked token
                assert loop.time() - started < 20
            await http.post(f"/v1/jobs/{gated_id}/cancel", headers=auth)
    finally:
        server.terminate()
        server.wait(15)
        worker.terminate()
        worker.wait(10)


async def test_a_novels_tier_choice_decides_which_model_each_call_uses(
    database_url: str, engine
) -> None:
    """Settings made over HTTP reach the worker: the chosen role runs on the other tier's model."""
    from sqlalchemy import text

    plain = database_url.replace("postgresql+asyncpg://", "postgresql://")
    dbos_db = f"{plain.rsplit('/', 1)[0]}/dbos_{uuid.uuid4().hex[:8]}"
    env = {
        "NOVELIST_DATABASE_URL": database_url,
        "NOVELIST_DBOS_DATABASE_URL": dbos_db,
        "WORKER_LEDGER_URL": database_url,
        "WORKER_DBOS_URL": dbos_db,
        "TIERED": "1",
    }
    worker = start_worker(env)
    code, owner = await novelist(env, "admin", "token", "create", "ops", "--role", "owner")
    assert code == 0, owner
    auth = {"Authorization": f"Bearer {owner.strip()}"}
    port = free_port()
    server = subprocess.Popen(  # noqa: ASYNC220, S603 - our own interpreter and arguments
        [sys.executable, "-c", "from novelist.cli import app; app()", "serve", "--port", str(port)],
        cwd=ROOT,
        env={**os.environ, "PYDANTIC_AI_NO_BANNER": "1", **env},
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    try:
        async with httpx2.AsyncClient(base_url=f"http://127.0.0.1:{port}", timeout=60) as http:
            for _ in range(60):
                try:
                    if (await http.get("/healthz")).status_code == 200:
                        break
                except httpx2.TransportError:
                    await asyncio.sleep(0.5)
            novel = (
                await http.post(
                    "/v1/novels", json={"title": "Tide", "language": "en"}, headers=auth
                )
            ).json()
            nid = novel["id"]
            put = await http.put(
                f"/v1/novels/{nid}/settings",
                json={"role_tiers": {"novelist": "economy", "extractor": "premium"}},
                headers=auth | {"If-Match": '"1"'},
            )
            assert put.status_code == 200
            for kind, body in (("setup", {"brief": "A ferry clerk."}), ("generate", {})):
                job = (
                    await http.post(f"/v1/novels/{nid}/jobs/{kind}", json=body, headers=auth)
                ).json()
                async with http.stream(
                    "GET", f"/v1/jobs/{job['id']}/events/stream", headers=auth
                ) as stream:
                    events = await read_stream(stream)
                assert json.loads(events[-1]["data"]) == {"status": "succeeded"}, events[-1]
        async with engine.connect() as conn:
            rows = (
                await conn.execute(
                    text("select role, model, count(*) from usage_entries group by role, model")
                )
            ).all()
        models = {}
        for role, model, _count in rows:
            models.setdefault(role, set()).add(model)
        assert models["novelist"] == {"novelist-economy"}  # asked for economy; premium by default
        assert models["extractor"] == {"extractor-premium"}  # asked for premium; economy by default
        assert models["validator"] == {"validator"}  # not named: the role's own default
        assert models["summarizer"] == {"summarizer"}
    finally:
        server.terminate()
        server.wait(15)
        worker.terminate()
        worker.wait(10)
