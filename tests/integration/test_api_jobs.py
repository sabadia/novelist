"""Jobs through the API, with a recording stand-in for the durable client."""

import asyncio
import json

import httpx2
import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.api.app import create_app
from novelist.domain.auth import Role, TokenRecord, new_token
from novelist.domain.ids import new_id
from novelist.domain.jobs import JobStatus

pytestmark = pytest.mark.integration
RANK = {"viewer": 0, "editor": 1, "owner": 2}


class Recorder:
    """Stands in for the durable client: records calls, and can be made slow or failing."""

    def __init__(self, sessions) -> None:
        self.sessions = sessions
        self.calls: list[tuple] = []
        self.gate = None  # an asyncio.Event a test can hold enqueue behind
        self.fail_enqueue = False

    async def enqueue(self, job) -> None:
        if self.gate is not None:
            await self.gate.wait()
        if self.fail_enqueue:
            raise ConnectionError("queue down password=secret")
        self.calls.append(("enqueue", job.id))

    async def set_budget(self, job_id, usd_budget) -> None:
        self.calls.append(("budget", job_id, usd_budget))

    async def approve(self, job_id, gate, *, approved=True) -> None:
        self.calls.append(("approve", job_id, gate, approved))

    async def resume(self, job_id) -> str:
        self.calls.append(("resume", job_id))
        return "queued"

    async def cancel(self, job_id) -> None:
        self.calls.append(("cancel", job_id))
        async with SqlUnitOfWork(self.sessions) as uow:
            await uow.jobs.transition(job_id, JobStatus.CANCELLED)
            await uow.commit()

    def enqueued(self) -> list[str]:
        return [c[1] for c in self.calls if c[0] == "enqueue"]


@pytest.fixture
def recorder(sessions) -> Recorder:
    return Recorder(sessions)


@pytest.fixture
async def client(engine, recorder):
    transport = httpx2.ASGITransport(
        app=create_app(engine=engine, jobs=recorder), raise_app_exceptions=False
    )
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as c:
        yield c


async def token(sessions, role, grants=None) -> dict[str, str]:
    secret, digest = new_token()
    async with SqlUnitOfWork(sessions) as uow:
        await uow.tokens.create(
            TokenRecord(id=new_id(), name="t", role=role, grants=grants or {}), digest
        )
        await uow.commit()
    return {"Authorization": f"Bearer {secret}"}


@pytest.fixture
async def world(client, sessions):
    owner = await token(sessions, Role.OWNER)
    novel = (
        await client.post("/v1/novels", json={"title": "T", "language": "en"}, headers=owner)
    ).json()
    other = (
        await client.post("/v1/novels", json={"title": "O", "language": "en"}, headers=owner)
    ).json()
    n = novel["id"]
    return {
        "owner": owner,
        "editor": await token(sessions, Role.EDITOR, {n: Role.EDITOR}),
        "viewer": await token(sessions, Role.VIEWER, {n: Role.VIEWER}),
        "stranger": await token(sessions, Role.EDITOR, {other["id"]: Role.EDITOR}),
        "novel": novel,
        "other": other,
    }


def setup_url(w) -> str:
    return f"/v1/novels/{w['novel']['id']}/jobs/setup"


SETUP = {
    "brief": "A ferry clerk finds the same crossing written twice.",
    "chapters": 2,
    "scenes_per_chapter": 2,
}


async def job_id_of(sessions, w, status=JobStatus.RUNNING, kind="setup") -> str:
    from novelist.domain.jobs import Job, JobKind

    job = Job(id=new_id(), novel_id=w["novel"]["id"], kind=JobKind(kind), status=status)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.jobs.create(job)
        await uow.commit()
    return job.id


async def test_starting_setup_answers_202_with_the_job_location_and_queues_it(
    client, world, recorder
) -> None:
    response = await client.post(
        setup_url(world), json=SETUP | {"budget_usd": "1.50"}, headers=world["editor"]
    )
    body = response.json()
    assert response.status_code == 202 and response.headers["location"] == f"/v1/jobs/{body['id']}"
    assert (
        body["kind"] == "setup"
        and body["status"] == "queued"
        and body["novel_id"] == world["novel"]["id"]
    )
    assert recorder.enqueued() == [body["id"]]
    assert ("budget", body["id"]) == recorder.calls[0][:2] and str(recorder.calls[0][2]) == "1.50"
    shown = await client.get(response.headers["location"], headers=world["viewer"])
    assert shown.json()["id"] == body["id"]


async def test_generate_params_reach_the_job(client, world, sessions) -> None:
    response = await client.post(
        f"/v1/novels/{world['novel']['id']}/jobs/generate",
        json={"chapters": [1, 2], "force_editor": True},
        headers=world["owner"],
    )
    assert response.status_code == 202
    async with SqlUnitOfWork(sessions) as uow:
        job = await uow.jobs.get(response.json()["id"])
    assert job.params == {
        "chapters": [1, 2],
        "force_editor": True,
        "mode": "autonomous",
        "gates": [],
    }


@pytest.mark.parametrize(
    "body",
    [
        {},
        {"brief": ""},
        {"brief": "x", "chapters": 0},
        {"brief": "x", "chapters": 41},
        {"brief": "x", "scenes_per_chapter": 13},
        {"brief": "x", "budget_usd": "-1"},
    ],
)
async def test_a_bad_setup_request_is_refused_and_nothing_is_queued(
    client, world, recorder, body
) -> None:
    response = await client.post(setup_url(world), json=body, headers=world["owner"])
    assert response.status_code == 422 and not recorder.calls


async def test_only_one_job_runs_on_a_novel_at_a_time(client, world, recorder, sessions) -> None:
    await job_id_of(sessions, world, JobStatus.RUNNING)
    response = await client.post(setup_url(world), json=SETUP, headers=world["owner"])
    assert response.status_code == 409 and response.json()["code"] == "novel.has_active_jobs"
    assert not recorder.calls


async def test_a_finished_job_does_not_block_the_next(client, world, recorder, sessions) -> None:
    await job_id_of(sessions, world, JobStatus.SUCCEEDED)
    assert (
        await client.post(setup_url(world), json=SETUP, headers=world["owner"])
    ).status_code == 202


# ---- idempotency -------------------------------------------------------------------------


async def test_the_same_key_and_body_return_the_first_job_and_queue_it_once(
    client, world, recorder
) -> None:
    headers = world["editor"] | {"Idempotency-Key": "submit-1"}
    first = await client.post(setup_url(world), json=SETUP, headers=headers)
    again = await client.post(setup_url(world), json=SETUP, headers=headers)
    assert first.status_code == again.status_code == 202
    assert again.json() == first.json() and again.headers["idempotency-replayed"] == "true"
    assert "idempotency-replayed" not in first.headers
    assert again.headers["location"] == first.headers["location"]
    assert recorder.enqueued() == [first.json()["id"]]


async def test_the_same_key_with_another_body_or_path_is_refused(client, world, recorder) -> None:
    headers = world["editor"] | {"Idempotency-Key": "k-1"}
    await client.post(setup_url(world), json=SETUP, headers=headers)
    other_body = await client.post(setup_url(world), json=SETUP | {"chapters": 3}, headers=headers)
    assert other_body.status_code == 409 and other_body.json()["code"] == "idempotency.key_reused"
    other_path = await client.post(
        f"/v1/novels/{world['novel']['id']}/jobs/generate", json={}, headers=headers
    )
    assert other_path.status_code == 409 and other_path.json()["code"] == "idempotency.key_reused"
    assert len(recorder.enqueued()) == 1


async def test_a_key_belongs_to_the_token_that_used_it(client, world, recorder) -> None:
    key = {"Idempotency-Key": "shared-key"}
    mine = await client.post(setup_url(world), json=SETUP, headers=world["editor"] | key)
    # Another token with the same key is a different request, not a replay of someone else's.
    # Free the novel, so the second submission is judged on its key and not on the busy novel.
    async with SqlUnitOfWork(recorder.sessions) as uow:
        await uow.jobs.transition(mine.json()["id"], JobStatus.CANCELLED)
        await uow.commit()
    theirs = await client.post(setup_url(world), json=SETUP, headers=world["owner"] | key)
    assert theirs.status_code == 202 and theirs.json()["id"] != mine.json()["id"]


@pytest.mark.parametrize("key", ["", "has space", "x" * 129, "a/b"])
async def test_a_malformed_key_is_refused(client, world, recorder, key) -> None:
    response = await client.post(
        setup_url(world), json=SETUP, headers=world["owner"] | {"Idempotency-Key": key}
    )
    assert response.status_code == 422 and not recorder.calls


async def test_a_key_is_not_spent_by_a_request_that_failed_before_it_started_a_job(
    client, world, recorder, sessions
) -> None:
    busy = await job_id_of(sessions, world, JobStatus.RUNNING)
    headers = world["owner"] | {"Idempotency-Key": "retry-me"}
    refused = await client.post(setup_url(world), json=SETUP, headers=headers)
    assert refused.status_code == 409 and refused.json()["code"] == "novel.has_active_jobs"
    async with SqlUnitOfWork(sessions) as uow:
        await uow.jobs.transition(busy, JobStatus.SUCCEEDED)
        await uow.commit()
    retried = await client.post(setup_url(world), json=SETUP, headers=headers)
    assert retried.status_code == 202 and recorder.enqueued() == [retried.json()["id"]]


async def test_concurrent_requests_with_one_key_start_exactly_one_job(
    client, world, recorder, sessions
) -> None:
    headers = world["owner"] | {"Idempotency-Key": "race"}
    results = await asyncio.gather(
        *[client.post(setup_url(world), json=SETUP, headers=headers) for _ in range(8)]
    )
    accepted = [r for r in results if r.status_code == 202]
    others = [r for r in results if r.status_code != 202]
    assert accepted and {r.json()["id"] for r in accepted} == {accepted[0].json()["id"]}
    assert all(
        r.status_code == 409 and r.json()["code"] == "idempotency.in_progress" for r in others
    )
    assert recorder.enqueued() == [accepted[0].json()["id"]]
    async with SqlUnitOfWork(sessions) as uow:
        assert len(await uow.jobs.by_novel(world["novel"]["id"])) == 1


async def test_a_retry_after_a_crash_between_creating_and_queueing_finishes_the_same_job(
    client, world, recorder, sessions, engine
) -> None:
    from sqlalchemy import text

    headers = world["owner"] | {"Idempotency-Key": "crashy"}
    recorder.fail_enqueue = True
    failed = await client.post(setup_url(world), json=SETUP, headers=headers)
    assert failed.status_code == 500 and "secret" not in failed.text
    async with SqlUnitOfWork(sessions) as uow:
        jobs = await uow.jobs.by_novel(world["novel"]["id"])
    assert len(jobs) == 1  # the row was created before the queue failed
    # The first attempt is now abandoned (its owner died); age its claim past the takeover window.
    async with engine.begin() as conn:
        await conn.execute(
            text("update idempotency_keys set created_at = now() - interval '1 hour'")
        )
    recorder.fail_enqueue = False
    retried = await client.post(setup_url(world), json=SETUP, headers=headers)
    assert retried.status_code == 202 and retried.json()["id"] == jobs[0].id
    assert recorder.enqueued() == [jobs[0].id]
    async with SqlUnitOfWork(sessions) as uow:
        assert len(await uow.jobs.by_novel(world["novel"]["id"])) == 1


async def test_a_retry_straight_after_a_crash_is_told_to_wait(client, world, recorder) -> None:
    headers = world["owner"] | {"Idempotency-Key": "slow"}
    recorder.fail_enqueue = True
    await client.post(setup_url(world), json=SETUP, headers=headers)
    recorder.fail_enqueue = False
    soon = await client.post(setup_url(world), json=SETUP, headers=headers)
    assert soon.status_code == 409 and soon.json()["code"] == "idempotency.in_progress"
    assert soon.headers["retry-after"] == "1"


# ---- roles ---------------------------------------------------------------------------------


def routes(w, job: str):
    n = w["novel"]["id"]
    return [
        ("POST", f"/v1/novels/{n}/jobs/setup", SETUP, "editor"),
        ("POST", f"/v1/novels/{n}/jobs/generate", {}, "editor"),
        ("GET", f"/v1/novels/{n}/jobs", None, "viewer"),
        ("GET", f"/v1/jobs/{job}", None, "viewer"),
        ("GET", f"/v1/jobs/{job}/events", None, "viewer"),
        ("GET", f"/v1/jobs/{job}/events/stream", None, "viewer"),
        ("POST", f"/v1/jobs/{job}/cancel", None, "editor"),
        ("POST", f"/v1/jobs/{job}/resume", None, "editor"),
        ("POST", f"/v1/jobs/{job}/approve", {"gate": "bible"}, "editor"),
        ("PUT", f"/v1/jobs/{job}/budget", {"usd": "2"}, "editor"),
    ]


@pytest.mark.parametrize("index", range(10))
async def test_every_job_route_obeys_roles_and_hides_jobs_of_other_novels(
    client, world, sessions, index
) -> None:
    job = await job_id_of(sessions, world, JobStatus.SUCCEEDED)  # finished, so streams end at once
    method, path, body, needs = routes(world, job)[index]
    kw = {"json": body} if body is not None else {}

    async def call(who):
        headers = {} if who is None else dict(world[who])
        return await client.request(method, path, headers=headers, **kw)

    assert (await call(None)).status_code == 401
    assert (await call("stranger")).status_code == 404
    for who in ("viewer", "editor", "owner"):
        response = await call(who)
        if RANK[who] < RANK[needs]:
            assert response.status_code == 403, (who, response.text)
        else:
            assert response.status_code not in {401, 403, 404} or index in {6}, (who, response.text)


async def test_steering_a_job_calls_the_client_and_reports_conflicts_plainly(
    client, world, recorder, sessions
) -> None:
    job = await job_id_of(sessions, world, JobStatus.WAITING_FOR_APPROVAL)
    owner = world["editor"]
    assert (
        await client.post(
            f"/v1/jobs/{job}/approve", json={"gate": "outline", "approved": False}, headers=owner
        )
    ).status_code == 202
    assert (
        await client.put(f"/v1/jobs/{job}/budget", json={"usd": "3.25"}, headers=owner)
    ).status_code == 200
    assert (await client.post(f"/v1/jobs/{job}/resume", headers=owner)).status_code == 202
    cancelled = await client.post(f"/v1/jobs/{job}/cancel", headers=owner)
    assert cancelled.json()["status"] == "cancelled"
    assert [c[0] for c in recorder.calls] == ["approve", "budget", "resume", "cancel"]
    assert recorder.calls[0][2:] == ("outline", False) and str(recorder.calls[1][2]) == "3.25"
    again = await client.post(f"/v1/jobs/{job}/cancel", headers=owner)
    assert (
        again.status_code == 200 and again.json()["status"] == "cancelled"
    )  # cancelling is idempotent
    done = await job_id_of(sessions, world, JobStatus.SUCCEEDED)
    too_late = await client.post(f"/v1/jobs/{done}/cancel", headers=owner)
    assert too_late.status_code == 409  # but a finished job cannot be undone
    bad_gate = await client.post(
        f"/v1/jobs/{job}/approve", json={"gate": "everything"}, headers=owner
    )
    assert bad_gate.status_code == 422


async def test_jobs_list_newest_first_with_a_cursor_and_a_status_filter(
    client, world, sessions
) -> None:
    ids = [await job_id_of(sessions, world, JobStatus.SUCCEEDED) for _ in range(4)]
    failed = await job_id_of(sessions, world, JobStatus.FAILED)
    url = f"/v1/novels/{world['novel']['id']}/jobs"
    first = (await client.get(f"{url}?limit=2", headers=world["viewer"])).json()
    second = (
        await client.get(f"{url}?limit=2&cursor={first['next_cursor']}", headers=world["viewer"])
    ).json()
    third = (
        await client.get(f"{url}?limit=2&cursor={second['next_cursor']}", headers=world["viewer"])
    ).json()
    seen = [j["id"] for page in (first, second, third) for j in page["items"]]
    assert seen == sorted([*ids, failed], reverse=True) and third["next_cursor"] is None
    only = (await client.get(f"{url}?status=failed", headers=world["viewer"])).json()["items"]
    assert [j["id"] for j in only] == [failed]


# ---- events: polling and streaming -----------------------------------------------------------


async def add_events(sessions, job_id: str, count: int, start: int = 0) -> list[int]:
    ids = []
    async with SqlUnitOfWork(sessions) as uow:
        for n in range(start, start + count):
            ids.append(
                await uow.jobs.append_event(
                    job_id, "scene.committed", {"ordinal": n, "words": 100 + n}
                )
            )
        await uow.commit()
    return ids


async def test_polling_returns_events_after_a_cursor_and_the_status(
    client, world, sessions
) -> None:
    job = await job_id_of(sessions, world, JobStatus.RUNNING)
    ids = await add_events(sessions, job, 5)
    base = f"/v1/jobs/{job}/events"
    first = (await client.get(f"{base}?limit=2", headers=world["viewer"])).json()
    assert (
        [e["id"] for e in first["items"]] == ids[:2]
        and first["cursor"] == ids[1]
        and first["status"] == "running"
    )
    rest = (await client.get(f"{base}?after={first['cursor']}", headers=world["viewer"])).json()
    assert [e["id"] for e in rest["items"]] == ids[2:] and rest["items"][0]["data"] == {
        "ordinal": 2,
        "words": 102,
    }
    empty = (await client.get(f"{base}?after={rest['cursor']}", headers=world["viewer"])).json()
    assert empty["items"] == [] and empty["cursor"] == rest["cursor"]


def parse_sse(text: str) -> list[dict]:
    events = []
    for block in text.replace("\r\n", "\n").strip().split("\n\n"):
        fields: dict = {}
        for line in block.split("\n"):
            if line.startswith(":"):
                fields.setdefault("comments", []).append(line[1:].strip())
            elif ":" in line:
                key, _, value = line.partition(":")
                fields[key] = value.lstrip()
        events.append(fields)
    return events


async def test_a_finished_jobs_stream_replays_its_events_then_ends(client, world, sessions) -> None:
    job = await job_id_of(sessions, world, JobStatus.SUCCEEDED)
    ids = await add_events(sessions, job, 3)
    response = await client.get(f"/v1/jobs/{job}/events/stream", headers=world["viewer"])
    assert response.status_code == 200 and response.headers["content-type"].startswith(
        "text/event-stream"
    )
    events = parse_sse(response.text)
    assert [e["id"] for e in events[:3]] == [str(i) for i in ids]
    assert [e["event"] for e in events] == ["scene.committed"] * 3 + ["end"]
    assert json.loads(events[0]["data"]) == {"ordinal": 0, "words": 100}
    assert json.loads(events[-1]["data"]) == {"status": "succeeded"}


async def test_a_stream_resumes_from_last_event_id_or_after_and_never_repeats(
    client, world, sessions
) -> None:
    job = await job_id_of(sessions, world, JobStatus.FAILED)
    ids = await add_events(sessions, job, 5)
    headers = world["viewer"]
    by_header = parse_sse(
        (
            await client.get(
                f"/v1/jobs/{job}/events/stream", headers=headers | {"Last-Event-ID": str(ids[2])}
            )
        ).text
    )
    assert [e["id"] for e in by_header if e["event"] == "scene.committed"] == [
        str(i) for i in ids[3:]
    ]
    by_query = parse_sse(
        (await client.get(f"/v1/jobs/{job}/events/stream?after={ids[3]}", headers=headers)).text
    )
    assert [e["id"] for e in by_query if e["event"] == "scene.committed"] == [str(ids[4])]
    both = parse_sse(
        (
            await client.get(
                f"/v1/jobs/{job}/events/stream?after={ids[0]}",
                headers=headers | {"Last-Event-ID": str(ids[3])},
            )
        ).text
    )
    assert [e["id"] for e in both if e["event"] == "scene.committed"] == [
        str(ids[4])
    ]  # the header wins
    assert (
        await client.get(f"/v1/jobs/{job}/events/stream", headers=headers | {"Last-Event-ID": "x"})
    ).status_code == 422


async def test_an_unknown_or_foreign_job_is_refused_before_the_stream_starts(
    client, world, sessions
) -> None:
    job = await job_id_of(sessions, world, JobStatus.SUCCEEDED)
    assert (
        await client.get(f"/v1/jobs/{new_id()}/events/stream", headers=world["owner"])
    ).status_code == 404
    refused = await client.get(f"/v1/jobs/{job}/events/stream", headers=world["stranger"])
    assert (
        refused.status_code == 404 and refused.headers["content-type"] == "application/problem+json"
    )


async def test_event_data_never_carries_prose_in_what_the_api_sends(
    client, world, sessions
) -> None:
    job = await job_id_of(sessions, world, JobStatus.SUCCEEDED)
    await add_events(sessions, job, 2)
    polled = (await client.get(f"/v1/jobs/{job}/events", headers=world["viewer"])).text
    streamed = (await client.get(f"/v1/jobs/{job}/events/stream", headers=world["viewer"])).text
    assert "PROSE_CANARY" not in polled + streamed  # the API adds nothing of its own to an event


async def test_a_waiting_job_says_which_gate_it_waits_at(client, world, sessions) -> None:
    job = await job_id_of(sessions, world, JobStatus.RUNNING, kind="generate")
    async with SqlUnitOfWork(sessions) as uow:
        await uow.jobs.transition(job, JobStatus.WAITING_FOR_APPROVAL, gate="chapter")
        await uow.commit()
    waiting = await client.get(f"/v1/jobs/{job}", headers=world["editor"])
    assert waiting.json()["status"] == "waiting_for_approval"
    assert waiting.json()["waiting_gate"] == "chapter"
    events = (await client.get(f"/v1/jobs/{job}/events", headers=world["editor"])).json()["items"]
    assert events[-1]["data"] == {
        "from": "running",
        "to": "waiting_for_approval",
        "gate": "chapter",
    }

    async with SqlUnitOfWork(sessions) as uow:
        await uow.jobs.transition(job, JobStatus.RUNNING)
        await uow.commit()
    running = await client.get(f"/v1/jobs/{job}", headers=world["editor"])
    assert running.json()["waiting_gate"] is None


async def test_a_gate_is_named_only_for_a_waiting_job(client, world, sessions) -> None:
    job = await job_id_of(sessions, world, JobStatus.RUNNING)
    async with SqlUnitOfWork(sessions) as uow:
        # A gate passed for any other status is not recorded.
        await uow.jobs.transition(job, JobStatus.PAUSED_FOR_BUDGET, gate="budget")
        await uow.commit()
    shown = await client.get(f"/v1/jobs/{job}", headers=world["editor"])
    assert shown.json()["waiting_gate"] is None
    events = (await client.get(f"/v1/jobs/{job}/events", headers=world["editor"])).json()["items"]
    assert "gate" not in events[-1]["data"]


async def test_an_older_waiting_job_without_a_recorded_gate_shows_none(
    client, world, sessions
) -> None:
    job = await job_id_of(sessions, world, JobStatus.RUNNING)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.jobs.transition(job, JobStatus.WAITING_FOR_APPROVAL)
        await uow.commit()
    shown = await client.get(f"/v1/jobs/{job}", headers=world["editor"])
    assert shown.json()["status"] == "waiting_for_approval"
    assert shown.json()["waiting_gate"] is None
