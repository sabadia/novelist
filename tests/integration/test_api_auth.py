"""The API's front door: problems, request ids, tokens, roles and health."""

import datetime as dt

import httpx2
import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.api.app import create_app
from novelist.domain.auth import Role, TokenRecord, new_token
from novelist.domain.ids import new_id
from tests.integration.test_database import seed

pytestmark = pytest.mark.integration
CANARY = "PROSE_CANARY Mara walked to the harbor"


@pytest.fixture
async def client(engine):
    app = create_app(engine=engine)
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as c:
        yield c


async def make_token(sessions, role=Role.OWNER, *, grants=None, expires=None, revoked=False):
    secret, digest = new_token()
    record = TokenRecord(id=new_id(), name="t", role=role, expires_at=expires, grants=grants or {})
    async with SqlUnitOfWork(sessions) as uow:
        await uow.tokens.create(record, digest)
        if revoked:
            await uow.tokens.revoke(record.id)
        await uow.commit()
    return secret, record.id


def auth(secret: str) -> dict[str, str]:
    return {"Authorization": f"Bearer {secret}"}


async def test_liveness_needs_no_token_and_readiness_checks_the_schema(client) -> None:
    assert (await client.get("/healthz")).json() == {"status": "ok"}
    assert (await client.get("/readyz")).json() == {"status": "ready"}


async def test_a_database_that_is_down_is_not_ready_and_says_nothing_more(
    client, monkeypatch
) -> None:
    async def down(_engine):
        raise ConnectionError("password=secret host=10.0.0.5")

    monkeypatch.setattr("novelist.api.routers.health.is_current", down)
    response = await client.get("/readyz")
    body = response.json()
    assert response.status_code == 503 and body["code"] == "service.not_ready"
    assert body["checks"] == ["database is not reachable"]
    assert "secret" not in response.text and "10.0.0.5" not in response.text


async def test_every_error_is_a_problem_with_a_code_and_a_request_id(client) -> None:
    response = await client.get("/v1/me")
    body = response.json()
    assert response.status_code == 401
    assert response.headers["content-type"] == "application/problem+json"
    assert response.headers["www-authenticate"] == "Bearer"
    assert body["code"] == "auth.missing_token" and body["status"] == 401
    assert body["type"] == "urn:novelist:problem:auth.missing_token"
    assert body["request_id"] == response.headers["x-request-id"]


async def test_a_plain_request_id_from_the_caller_is_kept_and_a_bad_one_replaced(client) -> None:
    kept = await client.get("/healthz", headers={"X-Request-ID": "client-req-0001"})
    assert kept.headers["x-request-id"] == "client-req-0001"
    for bad in ("short", "has spaces in it!", "x" * 200, "<script>alert(1)</script>"):
        replaced = await client.get("/healthz", headers={"X-Request-ID": bad})
        assert (
            replaced.headers["x-request-id"] != bad and len(replaced.headers["x-request-id"]) == 36
        )


@pytest.mark.parametrize(
    "header",
    [
        "Bearer",
        "Bearer nvl_short",
        "Bearer not-a-token",
        "Basic dXNlcjpwdw==",
        "Bearer nvl_" + "x" * 60,
    ],
)
async def test_a_malformed_or_unknown_token_is_one_plain_401(client, header) -> None:
    response = await client.get("/v1/me", headers={"Authorization": header})
    assert response.status_code == 401
    assert response.json()["code"] in {"auth.invalid_token", "auth.missing_token"}


async def test_revoked_and_expired_tokens_are_refused_like_unknown_ones(client, sessions) -> None:
    revoked, _ = await make_token(sessions, revoked=True)
    expired, _ = await make_token(
        sessions, expires=dt.datetime.now(dt.UTC) - dt.timedelta(seconds=1)
    )
    for secret in (revoked, expired):
        response = await client.get("/v1/me", headers=auth(secret))
        assert response.status_code == 401 and response.json()["code"] == "auth.invalid_token"


async def test_a_valid_token_says_who_it_is(client, sessions) -> None:
    novel_id, _, _ = await seed(sessions)
    secret, token_id = await make_token(sessions, Role.EDITOR, grants={novel_id: Role.VIEWER})
    body = (await client.get("/v1/me", headers=auth(secret))).json()
    assert body == {
        "token_id": token_id,
        "name": "t",
        "role": "editor",
        "grants": {novel_id: "viewer"},
        "adult_content": False,
        "agent": False,
    }


@pytest.mark.parametrize("role", [Role.EDITOR, Role.VIEWER])
async def test_only_an_owner_manages_tokens(client, sessions, role) -> None:
    secret, token_id = await make_token(sessions, role)
    for call in (
        client.get("/v1/tokens", headers=auth(secret)),
        client.post("/v1/tokens", json={"name": "x", "role": "viewer"}, headers=auth(secret)),
        client.delete(f"/v1/tokens/{token_id}", headers=auth(secret)),
    ):
        response = await call
        assert response.status_code == 403 and response.json()["code"] == "auth.forbidden"


async def test_an_owner_creates_a_token_that_works_once_and_is_never_shown_again(
    client, sessions
) -> None:
    novel_id, _, _ = await seed(sessions)
    owner, _ = await make_token(sessions)
    created = await client.post(
        "/v1/tokens",
        json={
            "name": "flutter",
            "role": "editor",
            "expires_in_days": 30,
            "grants": [{"novel_id": novel_id, "role": "editor"}],
        },
        headers=auth(owner),
    )
    body = created.json()
    assert created.status_code == 201 and body["token"].startswith("nvl_")
    assert created.headers["location"] == f"/v1/tokens/{body['id']}"
    assert body["grants"] == {novel_id: "editor"} and body["expires_at"] is not None
    assert (await client.get("/v1/me", headers=auth(body["token"]))).json()["role"] == "editor"
    listed = (await client.get("/v1/tokens", headers=auth(owner))).json()
    assert body["token"] not in str(listed) and "digest" not in str(listed)
    assert "token" not in (await client.get(f"/v1/tokens/{body['id']}", headers=auth(owner))).json()


async def test_revoking_ends_a_token_at_once(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    victim, victim_id = await make_token(sessions, Role.EDITOR)
    assert (await client.get("/v1/me", headers=auth(victim))).status_code == 200
    assert (await client.delete(f"/v1/tokens/{victim_id}", headers=auth(owner))).status_code == 204
    assert (await client.get("/v1/me", headers=auth(victim))).status_code == 401
    assert (await client.delete(f"/v1/tokens/{victim_id}", headers=auth(owner))).status_code == 204
    missing = await client.delete(f"/v1/tokens/{new_id()}", headers=auth(owner))
    assert missing.status_code == 404 and missing.json()["code"] == "storage.not_found"


async def test_grants_are_added_changed_and_removed(client, sessions) -> None:
    novel_id, _, _ = await seed(sessions)
    owner, _ = await make_token(sessions)
    holder, holder_id = await make_token(sessions, Role.EDITOR)
    url = f"/v1/tokens/{holder_id}/grants/{novel_id}"
    assert (await client.put(url, json={"role": "viewer"}, headers=auth(owner))).json()[
        "grants"
    ] == {novel_id: "viewer"}
    assert (await client.put(url, json={"role": "editor"}, headers=auth(owner))).json()[
        "grants"
    ] == {novel_id: "editor"}
    assert (await client.get("/v1/me", headers=auth(holder))).json()["grants"] == {
        novel_id: "editor"
    }
    assert (await client.delete(url, headers=auth(owner))).status_code == 204
    assert (await client.get("/v1/me", headers=auth(holder))).json()["grants"] == {}
    unknown = await client.put(
        f"/v1/tokens/{holder_id}/grants/{new_id()}", json={"role": "viewer"}, headers=auth(owner)
    )
    assert unknown.status_code == 404


async def test_a_grant_to_a_novel_that_does_not_exist_is_refused_and_nothing_is_stored(
    client, sessions
) -> None:
    owner, _ = await make_token(sessions)
    response = await client.post(
        "/v1/tokens",
        json={"name": "x", "role": "viewer", "grants": [{"novel_id": new_id(), "role": "viewer"}]},
        headers=auth(owner),
    )
    assert response.status_code == 404
    assert len((await client.get("/v1/tokens", headers=auth(owner))).json()["items"]) == 1


async def test_tokens_page_with_a_cursor(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    for _ in range(4):
        await make_token(sessions, Role.VIEWER)
    first = (await client.get("/v1/tokens?limit=2", headers=auth(owner))).json()
    second = (
        await client.get(f"/v1/tokens?limit=2&cursor={first['next_cursor']}", headers=auth(owner))
    ).json()
    last = (
        await client.get(f"/v1/tokens?limit=2&cursor={second['next_cursor']}", headers=auth(owner))
    ).json()
    ids = [t["id"] for page in (first, second, last) for t in page["items"]]
    assert len(ids) == 5 == len(set(ids)) and last["next_cursor"] is None and ids == sorted(ids)


async def test_a_validation_error_names_the_field_but_never_echoes_the_value(
    client, sessions
) -> None:
    owner, _ = await make_token(sessions)
    response = await client.post(
        "/v1/tokens", json={"name": CANARY * 20, "role": CANARY}, headers=auth(owner)
    )
    body = response.json()
    assert response.status_code == 422 and body["code"] == "request.invalid"
    assert {"location": ["body", "role"], "type": "enum"} in body["errors"]
    assert "PROSE_CANARY" not in response.text


async def test_unknown_routes_and_methods_are_problems_too(client) -> None:
    missing = await client.get("/v1/nothing-here")
    assert missing.status_code == 404 and missing.json()["code"] == "http.not_found"
    wrong = await client.put("/healthz")
    assert wrong.status_code == 405 and wrong.json()["code"] == "http.method_not_allowed"


async def test_an_unexpected_failure_says_nothing_about_itself(
    sessions, engine, monkeypatch
) -> None:
    app = create_app(engine=engine)
    secret, _ = await make_token(sessions)

    async def boom(self, token_id):
        raise RuntimeError(f"boom with {CANARY}")

    monkeypatch.setattr("novelist.adapters.db.tokens.SqlTokens.get", boom)
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as c:
        response = await c.get(f"/v1/tokens/{new_id()}", headers=auth(secret))
    assert response.status_code == 500 and response.json()["code"] == "internal.error"
    assert "PROSE_CANARY" not in response.text and "boom" not in response.text


async def test_the_openapi_document_names_every_operation_and_the_problem_shape(client) -> None:
    spec = (await client.get("/openapi.json")).json()
    ids = {op["operationId"] for path in spec["paths"].values() for op in path.values()}
    assert {"tokens.create_token", "tokens.list_tokens", "health.readyz", "tokens.me"} <= ids
    assert "Problem" in spec["components"]["schemas"]
    assert spec["components"]["securitySchemes"]
