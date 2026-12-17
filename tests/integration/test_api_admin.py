"""Provider connections: owner only, keys sealed and write-only, every change audited."""

import base64
import json
import logging

import httpx2
import pytest
from pydantic import SecretStr
from sqlalchemy import text

from novelist.api.app import create_app
from novelist.config import Settings
from novelist.domain.auth import Role
from tests.integration.test_api_auth import auth, make_token

pytestmark = pytest.mark.integration

KEY = base64.b64encode(bytes(range(32))).decode()
OTHER_KEY = base64.b64encode(bytes(range(1, 33))).decode()
SECRET = "sk-live-0123456789abcdefXYZ"  # noqa: S105
GATEWAY = "https://gateway.example/v1"


def make_client(engine, secret_key: str | None = KEY):
    settings = Settings(_env_file=None, secret_key=SecretStr(secret_key) if secret_key else None)
    app = create_app(settings, engine=engine)
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    return httpx2.AsyncClient(transport=transport, base_url="http://test")


@pytest.fixture
async def client(engine):
    async with make_client(engine) as c:
        yield c


async def add(client, owner, **body):
    payload = {"name": "main", "provider": "openai-compatible", "base_url": GATEWAY, **body}
    return await client.post("/v1/admin/providers", json=payload, headers=auth(owner))


async def test_a_key_is_sealed_and_never_comes_back(client, sessions, engine) -> None:
    owner, _ = await make_token(sessions)
    made = await add(client, owner, api_key=SECRET)
    assert made.status_code == 201
    view = made.json()
    assert view["has_key"] and view["key_last4"] == SECRET[-4:]
    assert view["key_readable"] is True and made.headers["ETag"] == '"2"'

    for url in (
        "/v1/admin/providers",
        f"/v1/admin/providers/{view['id']}",
        "/v1/admin/secret-store",
    ):
        got = await client.get(url, headers=auth(owner))
        assert got.status_code == 200 and SECRET not in got.text, url
    assert SECRET not in made.text

    async with engine.connect() as conn:
        blob = (await conn.execute(text("select key_blob from provider_connections"))).scalar_one()
    assert bytes(blob) != SECRET.encode() and SECRET.encode() not in bytes(blob)


async def test_only_an_owner_may_reach_any_of_it(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    pid = (await add(client, owner)).json()["id"]
    for role in (Role.EDITOR, Role.VIEWER):
        other, _ = await make_token(sessions, role)
        base = f"/v1/admin/providers/{pid}"
        calls = [
            client.get("/v1/admin/providers", headers=auth(other)),
            client.post(
                "/v1/admin/providers", json={"name": "x", "provider": "ollama"}, headers=auth(other)
            ),
            client.get(base, headers=auth(other)),
            client.patch(base, json={"name": "y"}, headers={**auth(other), "If-Match": '"1"'}),
            client.delete(base, headers=auth(other)),
            client.put(f"{base}/key", json={"api_key": SECRET}, headers=auth(other)),
            client.delete(f"{base}/key", headers=auth(other)),
            client.get("/v1/admin/secret-store", headers=auth(other)),
            client.get("/v1/admin/audit", headers=auth(other)),
        ]
        for call in calls:
            response = await call
            assert response.status_code == 403 and SECRET not in response.text
    assert (await client.get("/v1/admin/providers")).status_code == 401


async def test_without_a_secret_key_a_key_is_refused_and_nothing_is_stored(
    engine, sessions
) -> None:
    async with make_client(engine, secret_key=None) as client:
        owner, _ = await make_token(sessions)
        refused = await add(client, owner, api_key=SECRET)
        assert (
            refused.status_code == 409 and refused.json()["code"] == "secret_store.not_configured"
        )
        assert SECRET not in refused.text
        assert (await client.get("/v1/admin/providers", headers=auth(owner))).json()["items"] == []
        # A connection without a key is fine; the key can come later.
        made = (await add(client, owner)).json()
        assert made["has_key"] is False and made["key_readable"] is None
        put = await client.put(
            f"/v1/admin/providers/{made['id']}/key", json={"api_key": SECRET}, headers=auth(owner)
        )
        assert put.status_code == 409
        status = (await client.get("/v1/admin/secret-store", headers=auth(owner))).json()
        assert status == {"configured": False, "stored_keys": 0, "unreadable_keys": 0}


async def test_a_changed_secret_key_makes_stored_keys_unreadable_not_fatal(
    engine, sessions
) -> None:
    async with make_client(engine) as first:
        owner, _ = await make_token(sessions)
        pid = (await add(first, owner, api_key=SECRET)).json()["id"]
    async with make_client(engine, secret_key=OTHER_KEY) as second:
        listed = (await second.get("/v1/admin/providers", headers=auth(owner))).json()["items"]
        assert listed[0]["has_key"] is True and listed[0]["key_readable"] is False
        status = (await second.get("/v1/admin/secret-store", headers=auth(owner))).json()
        assert status == {"configured": True, "stored_keys": 1, "unreadable_keys": 1}
        fixed = await second.put(
            f"/v1/admin/providers/{pid}/key", json={"api_key": SECRET}, headers=auth(owner)
        )
        assert fixed.json()["key_readable"] is True


async def test_a_sealed_key_copied_to_another_row_does_not_open(client, sessions, engine) -> None:
    owner, _ = await make_token(sessions)
    a = (await add(client, owner, name="a", api_key=SECRET)).json()["id"]
    b = (await add(client, owner, name="b")).json()["id"]
    async with engine.begin() as conn:
        await conn.execute(
            text(
                "update provider_connections set key_blob = (select key_blob from "
                "provider_connections where id = :a), key_last4 = 'abcd' where id = :b"
            ),
            {"a": a, "b": b},
        )
    copied = (await client.get(f"/v1/admin/providers/{b}", headers=auth(owner))).json()
    assert copied["has_key"] is True and copied["key_readable"] is False


async def test_a_name_is_unique_whatever_its_case(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    assert (await add(client, owner, name="Main")).status_code == 201
    again = await add(client, owner, name="main")
    assert again.status_code == 409 and again.json()["code"] == "provider.name_taken"


@pytest.mark.parametrize(
    "base_url",
    [
        "http://remote.example/v1",
        "https://user:hunter2@gateway.example/v1",
        "https://gateway.example/v1?key=hunter2",
        "https://gateway.example/v1#hunter2",
        "ftp://gateway.example",
        "https://[bad",
        "https://",
    ],
)
async def test_a_base_url_that_could_not_work_is_refused_without_echoing_it(
    client, sessions, base_url
) -> None:
    owner, _ = await make_token(sessions)
    refused = await client.post(
        "/v1/admin/providers",
        json={"name": "x", "provider": "openai-compatible", "base_url": base_url},
        headers=auth(owner),
    )
    assert refused.status_code == 422 and refused.json()["code"] == "request.invalid"
    assert "hunter2" not in refused.text and base_url not in refused.text


async def test_what_the_pattern_admits_is_what_the_endpoint_check_admits(client, sessions) -> None:
    from novelist.adapters.endpoint import check_endpoint

    owner, _ = await make_token(sessions)
    for n, url in enumerate(
        [
            "https://gateway.example/v1",
            "https://gateway.example:8443",
            "http://localhost:11434/v1",
            "http://127.0.0.1:8000",
            "http://[::1]:8000/v1",
        ]
    ):
        check_endpoint(url)  # the models file would take it too
        made = await client.post(
            "/v1/admin/providers",
            json={"name": f"u{n}", "provider": "openai-compatible", "base_url": url},
            headers=auth(owner),
        )
        assert made.status_code == 201, url


async def test_local_http_is_allowed_and_a_bad_body_never_echoes_the_key(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    local = await client.post(
        "/v1/admin/providers",
        json={"name": "local", "provider": "ollama", "base_url": "http://localhost:11434/v1"},
        headers=auth(owner),
    )
    assert local.status_code == 201
    bad = await client.post(
        "/v1/admin/providers",
        json={"name": "", "provider": "ollama", "api_key": SECRET},
        headers=auth(owner),
    )
    assert bad.status_code == 422 and SECRET not in bad.text
    nul = await client.post(
        "/v1/admin/providers",
        json={"name": "x", "provider": "anthropic", "api_key": SECRET + "\u0000"},
        headers=auth(owner),
    )
    assert nul.status_code == 422 and SECRET not in nul.text


async def test_an_edit_needs_the_version_it_was_based_on(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    made = await add(client, owner)
    pid, tag = made.json()["id"], made.headers["ETag"]
    url = f"/v1/admin/providers/{pid}"
    assert (await client.patch(url, json={"name": "b"}, headers=auth(owner))).status_code == 428
    ok = await client.patch(url, json={"name": "renamed"}, headers={**auth(owner), "If-Match": tag})
    assert ok.status_code == 200 and ok.json()["name"] == "renamed" and ok.headers["ETag"] != tag
    stale = await client.patch(url, json={"name": "c"}, headers={**auth(owner), "If-Match": tag})
    assert stale.status_code == 412
    bad_url = await client.patch(
        url,
        json={"base_url": "http://remote.example"},
        headers={**auth(owner), "If-Match": ok.headers["ETag"]},
    )
    assert bad_url.status_code == 422 and "remote.example" not in bad_url.text


async def test_a_key_can_be_removed_and_a_connection_deleted(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    pid = (await add(client, owner, api_key=SECRET)).json()["id"]
    cleared = await client.delete(f"/v1/admin/providers/{pid}/key", headers=auth(owner))
    assert cleared.json()["has_key"] is False and cleared.json()["key_last4"] is None
    assert (
        await client.delete(f"/v1/admin/providers/{pid}", headers=auth(owner))
    ).status_code == 204
    gone = await client.get(f"/v1/admin/providers/{pid}", headers=auth(owner))
    assert gone.status_code == 404
    assert (
        await client.delete(f"/v1/admin/providers/{pid}", headers=auth(owner))
    ).status_code == 404


async def test_every_change_is_audited_by_field_name_and_moves_the_config_version(
    client, sessions
) -> None:
    owner, _ = await make_token(sessions)
    async with sessions() as session:
        from novelist.adapters.db.providers import SqlConfigState

        before = await SqlConfigState(session).version()
    pid = (await add(client, owner, api_key=SECRET)).json()["id"]
    await client.put(
        f"/v1/admin/providers/{pid}/key", json={"api_key": SECRET + "2"}, headers=auth(owner)
    )
    await client.delete(f"/v1/admin/providers/{pid}", headers=auth(owner))
    page = await client.get("/v1/admin/audit", headers=auth(owner))
    entries = page.json()["items"]
    assert [e["action"] for e in entries] == [
        "provider.delete",
        "provider.key_set",
        "provider.create",
    ]
    assert entries[2]["fields"] == ["name", "provider", "base_url", "api_key"]
    assert entries[0]["token_name"] and entries[0]["target_id"] == pid
    assert SECRET not in page.text and GATEWAY not in page.text
    async with sessions() as session:
        assert await SqlConfigState(session).version() == before + 3


async def test_the_audit_trail_pages_newest_first(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    for n in range(3):
        await add(client, owner, name=f"p{n}")
    first = (await client.get("/v1/admin/audit?limit=2", headers=auth(owner))).json()
    assert len(first["items"]) == 2 and first["next_cursor"]
    rest = (
        await client.get(
            f"/v1/admin/audit?limit=2&cursor={first['next_cursor']}", headers=auth(owner)
        )
    ).json()
    assert len(rest["items"]) == 1 and rest["next_cursor"] is None
    ids = [e["id"] for e in first["items"] + rest["items"]]
    assert ids == sorted(ids, reverse=True)


async def test_the_key_is_never_logged(client, sessions, caplog) -> None:
    owner, _ = await make_token(sessions)
    caplog.set_level(logging.DEBUG)
    pid = (await add(client, owner, api_key=SECRET)).json()["id"]
    await client.put(
        f"/v1/admin/providers/{pid}/key", json={"api_key": SECRET + "2"}, headers=auth(owner)
    )
    await client.post(
        "/v1/admin/providers", json={"name": "", "api_key": SECRET}, headers=auth(owner)
    )
    assert SECRET not in caplog.text and SECRET not in json.dumps(
        [r.getMessage() for r in caplog.records]
    )
