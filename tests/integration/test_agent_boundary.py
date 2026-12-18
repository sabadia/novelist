"""The line between an outside LLM agent and Novelist's own agents (ADR 0013).

An agent token can do everything a person can, except start or steer Novelist's own agents or set
the models they run on. Anything an agent token makes is itself an agent token, so it cannot make
its way past the line.
"""

import datetime as dt
import importlib
import pkgutil

import httpx2
import pytest
from fastapi.routing import APIRoute

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.api import routers
from novelist.api.app import create_app
from novelist.api.deps import NOT_AGENT
from novelist.domain.auth import Role, TokenRecord, new_token
from novelist.domain.ids import new_id
from tests.integration.test_api_jobs import Recorder
from tests.integration.test_database import seed

pytestmark = pytest.mark.integration

NOVEL, SCENE, JOB = "{novel_id}", "{scene_id}", "{job_id}"
# Every route an agent token is refused, by method and path. Adding a route that starts or steers
# an internal agent, or sets the models they use, means adding it here too.
DENIED = {
    ("POST", f"/v1/novels/{NOVEL}/jobs/setup"),
    ("POST", f"/v1/novels/{NOVEL}/jobs/generate"),
    ("POST", f"/v1/novels/{NOVEL}/jobs/repair"),
    ("POST", f"/v1/novels/{NOVEL}/scenes/{SCENE}/revise"),
    ("PUT", f"/v1/novels/{NOVEL}/settings"),
    ("GET", "/v1/admin/providers"),
    ("POST", "/v1/admin/providers"),
    ("GET", "/v1/admin/providers/{provider_id}"),
    ("PATCH", "/v1/admin/providers/{provider_id}"),
    ("DELETE", "/v1/admin/providers/{provider_id}"),
    ("PUT", "/v1/admin/providers/{provider_id}/key"),
    ("DELETE", "/v1/admin/providers/{provider_id}/key"),
    ("GET", "/v1/admin/models"),
    ("PUT", "/v1/admin/models"),
    ("DELETE", "/v1/admin/models"),
    ("POST", "/v1/admin/models/import"),
    ("POST", "/v1/admin/config/validate"),
}
# Routes that steer a job. An agent token may steer an export (it calls no model) and nothing else.
STEERING = [
    ("POST", f"/v1/jobs/{JOB}/cancel", None),
    ("POST", f"/v1/jobs/{JOB}/resume", None),
    ("POST", f"/v1/jobs/{JOB}/approve", {"gate": "bible", "approved": True}),
    ("PUT", f"/v1/jobs/{JOB}/budget", {"usd": "1"}),
]


@pytest.fixture
def recorder(sessions) -> Recorder:
    return Recorder(sessions)


@pytest.fixture
async def app(engine, recorder):
    return create_app(engine=engine, jobs=recorder)


@pytest.fixture
async def client(app):
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as c:
        yield c


async def make_token(sessions, *, agent: bool, role: Role = Role.OWNER, adult: bool = False):
    secret, digest = new_token()
    record = TokenRecord(
        id=new_id(),
        name="agent" if agent else "person",
        role=role,
        agent=agent,
        adult_content_at=dt.datetime.now(dt.UTC) if adult else None,
    )
    async with SqlUnitOfWork(sessions) as uow:
        await uow.tokens.create(record, digest)
        await uow.commit()
    return {"Authorization": f"Bearer {secret}"}, record.id


def _routers():
    from fastapi import APIRouter

    for info in pkgutil.iter_modules(routers.__path__):
        module = importlib.import_module(f"{routers.__name__}.{info.name}")
        for value in vars(module).values():
            if isinstance(value, APIRouter):
                yield value


def test_the_routes_an_agent_token_is_refused_are_exactly_the_listed_ones() -> None:
    marked = {
        (method, route.path)
        for router in _routers()
        for route in router.routes
        if isinstance(route, APIRoute)
        for method in route.methods
        if any(d.dependency is NOT_AGENT.dependency for d in route.dependencies)
    }
    assert marked == DENIED


def test_the_contract_says_which_operations_an_agent_token_is_refused(app) -> None:
    paths = app.openapi()["paths"]
    said = {
        (method.upper(), path)
        for path, item in paths.items()
        for method, op in item.items()
        if op.get("x-novelist-agent") == "denied"
    }
    steering = {
        (method.upper(), path)
        for path, item in paths.items()
        for method, op in item.items()
        if op.get("x-novelist-agent") == "exports-only"
    }
    assert said == DENIED
    assert steering == {(m, t.replace("{job_id}", "{job_id}")) for m, t, _ in STEERING}


async def test_an_agent_token_is_refused_on_every_denied_route(client, sessions) -> None:
    agent, _ = await make_token(sessions, agent=True)
    for method, template in sorted(DENIED):
        path = template.format(novel_id=new_id(), scene_id=new_id(), provider_id=new_id())
        r = await client.request(method, path, headers=agent, json={})
        assert r.status_code == 403 and r.json()["code"] == "auth.agent_forbidden", (method, path)


async def test_a_person_token_is_not_refused_by_the_boundary(client, sessions) -> None:
    person, _ = await make_token(sessions, agent=False)
    novel_id, _, _ = await seed(sessions)
    r = await client.post(
        f"/v1/novels/{novel_id}/jobs/setup",
        json={"brief": "A clerk and a keeper.", "chapters": 1, "scenes_per_chapter": 1},
        headers=person,
    )
    assert r.status_code == 202
    assert (await client.get("/v1/admin/models", headers=person)).status_code == 200


async def test_an_agent_token_steers_only_exports(client, sessions, recorder) -> None:
    person, _ = await make_token(sessions, agent=False)
    agent, _ = await make_token(sessions, agent=True)
    novel_id, _, _ = await seed(sessions)
    export = await client.post(
        f"/v1/novels/{novel_id}/jobs/export", json={"format": "markdown"}, headers=agent
    )
    assert export.status_code == 202
    export_job = export.json()["id"]
    cancelled = await client.post(f"/v1/jobs/{export_job}/cancel", headers=agent)
    assert cancelled.status_code == 200
    made = await client.post(
        f"/v1/novels/{novel_id}/jobs/setup",
        json={"brief": "A clerk and a keeper.", "chapters": 1, "scenes_per_chapter": 1},
        headers=person,
    )
    setup_job = made.json()["id"]
    for method, template, body in STEERING:
        path = template.format(job_id=setup_job)
        r = await client.request(method, path, headers=agent, json=body)
        assert r.status_code == 403 and r.json()["code"] == "auth.agent_forbidden", path
        assert not any(call[1] == setup_job for call in recorder.calls if call[0] != "enqueue")


async def test_what_an_agent_token_makes_is_an_agent_token(client, sessions) -> None:
    agent, _ = await make_token(sessions, agent=True)
    made = await client.post(
        "/v1/tokens", json={"name": "child", "role": "owner", "agent": False}, headers=agent
    )
    assert made.status_code == 201 and made.json()["agent"] is True
    child = {"Authorization": f"Bearer {made.json()['token']}"}
    assert (await client.get("/v1/me", headers=child)).json()["agent"] is True
    novel_id, _, _ = await seed(sessions)
    r = await client.post(f"/v1/novels/{novel_id}/jobs/generate", json={}, headers=child)
    assert r.status_code == 403 and r.json()["code"] == "auth.agent_forbidden"


async def test_a_pairing_code_made_by_an_agent_token_gives_an_agent_token(client, sessions) -> None:
    agent, _ = await make_token(sessions, agent=True)
    code = (
        await client.post(
            "/v1/pairing-codes", json={"name": "web", "role": "editor"}, headers=agent
        )
    ).json()["code"]
    token = (await client.post("/v1/pair/redeem", json={"code": code})).json()
    assert token["agent"] is True


async def test_a_person_can_make_an_agent_token_and_an_ordinary_one(client, sessions) -> None:
    person, _ = await make_token(sessions, agent=False)
    plain = await client.post("/v1/tokens", json={"name": "a", "role": "editor"}, headers=person)
    agentic = await client.post(
        "/v1/tokens", json={"name": "b", "role": "editor", "agent": True}, headers=person
    )
    assert plain.json()["agent"] is False and agentic.json()["agent"] is True


async def test_an_agent_token_manages_agent_tokens_only(client, sessions) -> None:
    person, person_id = await make_token(sessions, agent=False)
    agent, agent_id = await make_token(sessions, agent=True)
    listed = await client.get("/v1/tokens", headers=agent)
    ids = {t["id"] for t in listed.json()["items"]}
    assert agent_id in ids and person_id not in ids
    assert (await client.get(f"/v1/tokens/{person_id}", headers=agent)).status_code == 404
    assert (await client.delete(f"/v1/tokens/{person_id}", headers=agent)).status_code == 404
    novel_id, _, _ = await seed(sessions)
    grant = await client.put(
        f"/v1/tokens/{person_id}/grants/{novel_id}", json={"role": "editor"}, headers=agent
    )
    assert grant.status_code == 404
    assert (await client.get("/v1/me", headers=person)).status_code == 200  # still works


async def test_an_agent_token_cannot_allow_explicit_novels_the_person_did_not(
    client, sessions
) -> None:
    plain, _ = await make_token(sessions, agent=True)
    cleared, _ = await make_token(sessions, agent=True, adult=True)
    refused = await client.post(
        "/v1/tokens", json={"name": "x", "role": "editor", "adult_content": True}, headers=plain
    )
    assert refused.status_code == 403 and refused.json()["code"] == "auth.agent_forbidden"
    passed = await client.post(
        "/v1/tokens", json={"name": "x", "role": "editor", "adult_content": True}, headers=cleared
    )
    assert passed.status_code == 201 and passed.json()["adult_content"] is True
