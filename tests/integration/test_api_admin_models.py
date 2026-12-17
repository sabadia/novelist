"""The model configuration, its check, the import from a models file, and the system limits."""

import base64

import httpx2
import pytest
from pydantic import SecretStr

from novelist.api.app import create_app
from novelist.config import Settings
from novelist.domain.auth import Role
from tests.integration.test_api_auth import auth, make_token

pytestmark = pytest.mark.integration

KEY = base64.b64encode(bytes(range(32))).decode()
SECRET = "sk-live-0123456789abcdefXYZ"  # noqa: S105
GATEWAY = "https://gateway.example/v1"
PRICED = {"price_ref": "anthropic:claude-haiku-5-5"}


def make_app(engine, models_file=None):
    settings = Settings(_env_file=None, secret_key=SecretStr(KEY), models_file=models_file)
    return create_app(settings, engine=engine)


def client_for(app):
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    return httpx2.AsyncClient(transport=transport, base_url="http://test")


@pytest.fixture
async def app(engine):
    return make_app(engine)


@pytest.fixture
async def client(app):
    async with client_for(app) as c:
        yield c


async def provider(client, owner, name="main", **more):
    body = {
        "name": name,
        "provider": "openai-compatible",
        "base_url": GATEWAY,
        "api_key": SECRET,
        **more,
    }
    made = await client.post("/v1/admin/providers", json=body, headers=auth(owner))
    assert made.status_code == 201, made.text
    return made.json()["id"]


def models_body(premium, economy=None, **more):
    entry = lambda pid, model="m": {"provider_id": pid, "model": model, **PRICED}  # noqa: E731
    return {
        "tiers": {"premium": [entry(premium)], "economy": [entry(economy or premium, "m2")]},
        **more,
    }


async def save(client, owner, body, version="0"):
    return await client.put(
        "/v1/admin/models", json=body, headers={**auth(owner), "If-Match": f'"{version}"'}
    )


async def test_nothing_is_saved_at_first_and_the_source_says_so(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    shown = await client.get("/v1/admin/models", headers=auth(owner))
    assert shown.json() == {"source": "none", "version": 0, "models": None}
    assert shown.headers["ETag"] == '"0"'


async def test_a_working_configuration_is_saved_with_a_version(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    pid = await provider(client, owner)
    saved = await save(client, owner, models_body(pid))
    assert saved.status_code == 200 and saved.json()["source"] == "database"
    assert saved.headers["ETag"] == '"1"'
    shown = (await client.get("/v1/admin/models", headers=auth(owner))).json()
    assert shown["models"]["tiers"]["premium"][0]["provider_id"] == pid and shown["version"] == 1
    again = await save(client, owner, models_body(pid), version="1")
    assert again.headers["ETag"] == '"2"'
    stale = await save(client, owner, models_body(pid), version="1")
    assert stale.status_code == 412
    assert (
        await client.put("/v1/admin/models", json=models_body(pid), headers=auth(owner))
    ).status_code == 428


async def test_a_configuration_that_cannot_work_is_refused_and_not_saved(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    pid = await provider(client, owner)
    ghost = "cccccccc-cccc-4ccc-8ccc-cccccccccccc"
    refused = await save(client, owner, models_body(pid, ghost))
    problem = refused.json()
    assert refused.status_code == 409 and problem["code"] == "config.invalid"
    assert {i["code"] for i in problem["issues"]} == {"provider.unknown"}
    assert all(i["severity"] == "error" for i in problem["issues"])
    assert (await client.get("/v1/admin/models", headers=auth(owner))).json()["source"] == "none"


async def test_a_malformed_body_is_a_plain_422_that_echoes_nothing(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    pid = await provider(client, owner)
    for tiers in (
        {"premium": [{"provider_id": "not-an-id", "model": "m"}]},
        {"premium": [{"provider_id": pid, "model": "has space"}]},
        {"premium": [{"provider_id": pid, "model": "m", "input_usd_per_mtok": "-1"}]},
        {"premium": [{"provider_id": pid, "model": "m", "batch_cost_factor": "0"}]},
        {"mythic": []},
    ):
        bad = await save(client, owner, {"tiers": tiers})
        assert bad.status_code == 422 and bad.json()["code"] == "request.invalid", tiers
        # It says where the mistake is, never the value that was wrong.
        assert "has space" not in bad.text and "not-an-id" not in bad.text


async def test_check_reports_findings_for_a_body_or_for_what_is_saved(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    pid = await provider(client, owner)
    nothing = await client.post("/v1/admin/config/validate", headers=auth(owner))
    assert nothing.status_code == 200 and nothing.json() == {"ok": True, "issues": []}
    only_premium = {
        "models": {"tiers": {"premium": [{"provider_id": pid, "model": "m", **PRICED}]}}
    }
    found = (
        await client.post("/v1/admin/config/validate", json=only_premium, headers=auth(owner))
    ).json()
    assert found["ok"] is False and "tier.unconfigured" in {i["code"] for i in found["issues"]}
    assert SECRET not in str(found) and "gateway.example" not in str(found)
    await save(client, owner, models_body(pid))
    saved = (await client.post("/v1/admin/config/validate", json={}, headers=auth(owner))).json()
    assert saved["ok"] is True
    limit = await client.post(
        "/v1/admin/config/validate",
        json={"system": {"rate_limit_per_minute": 3}},
        headers=auth(owner),
    )
    assert "system.rate_limit_low" in {i["code"] for i in limit.json()["issues"]}


async def test_a_connection_the_configuration_uses_cannot_be_deleted(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    pid = await provider(client, owner)
    await save(client, owner, models_body(pid))
    held = await client.delete(f"/v1/admin/providers/{pid}", headers=auth(owner))
    assert held.status_code == 409 and held.json()["code"] == "provider.in_use"
    assert (await client.delete("/v1/admin/models", headers=auth(owner))).status_code == 204
    assert (await client.get("/v1/admin/models", headers=auth(owner))).json()["source"] == "none"
    assert (await client.delete("/v1/admin/models", headers=auth(owner))).status_code == 404
    assert (
        await client.delete(f"/v1/admin/providers/{pid}", headers=auth(owner))
    ).status_code == 204


async def test_only_an_owner_may_reach_any_of_it(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    pid = await provider(client, owner)
    for role in (Role.EDITOR, Role.VIEWER):
        other, _ = await make_token(sessions, role)
        h = {**auth(other), "If-Match": '"0"'}
        calls = [
            client.get("/v1/admin/models", headers=h),
            client.put("/v1/admin/models", json=models_body(pid), headers=h),
            client.delete("/v1/admin/models", headers=h),
            client.post("/v1/admin/config/validate", json={}, headers=h),
            client.post("/v1/admin/models/import", json={}, headers=h),
            client.get("/v1/admin/system", headers=h),
            client.put("/v1/admin/system", json={"rate_limit_per_minute": 5}, headers=h),
        ]
        for call in calls:
            assert (await call).status_code == 403


async def test_every_change_is_audited_by_field_name(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    pid = await provider(client, owner)
    await save(client, owner, models_body(pid))
    await client.put(
        "/v1/admin/system",
        json={"rate_limit_per_minute": 50, "auth_failures_per_minute": 5},
        headers={**auth(owner), "If-Match": '"0"'},
    )
    items = (await client.get("/v1/admin/audit", headers=auth(owner))).json()["items"]
    by_action = {e["action"]: e for e in items}
    assert by_action["models.update"]["fields"] == ["tiers.premium", "tiers.economy"]
    assert by_action["system.update"]["fields"] == [
        "rate_limit_per_minute",
        "auth_failures_per_minute",
    ]
    # Only the names of what changed are kept: not a value, and not a key.
    assert not any(str(n) in "".join(e["fields"]) for e in items for n in (50, 5))
    assert SECRET not in str(items)


async def test_system_limits_apply_at_once_and_are_versioned(app, client, sessions) -> None:
    owner, _ = await make_token(sessions)
    first = (await client.get("/v1/admin/system", headers=auth(owner))).json()
    assert first["source"] == "default" and first["version"] == 0
    saved = await client.put(
        "/v1/admin/system",
        json={"rate_limit_per_minute": 77, "auth_failures_per_minute": 9},
        headers={**auth(owner), "If-Match": '"0"'},
    )
    assert saved.status_code == 200 and saved.headers["ETag"] == '"1"'
    assert (app.state.rate_limits.per_minute, app.state.rate_limits.failures_per_minute) == (77, 9)
    stale = await client.put(
        "/v1/admin/system", json={}, headers={**auth(owner), "If-Match": '"0"'}
    )
    assert stale.status_code == 412
    shown = (await client.get("/v1/admin/system", headers=auth(owner))).json()
    assert shown["settings"]["rate_limit_per_minute"] == 77 and shown["source"] == "database"


FILE = """
[[tiers.premium]]
provider = "openai-compatible"
model = "big"
base_url = "https://gateway.example/v1"
api_key_env = "IMPORT_TEST_KEY"
price_ref = "anthropic:claude-sonnet-5-5"
uncensored = true

[[tiers.economy]]
provider = "openai-compatible"
model = "small"
base_url = "https://gateway.example/v1"
api_key_env = "IMPORT_TEST_KEY"
price_ref = "anthropic:claude-haiku-5-5"

[[tiers.economy]]
provider = "ollama"
model = "local-small"
"""


async def test_the_models_file_is_brought_into_the_database(
    engine, sessions, tmp_path, monkeypatch
) -> None:
    path = tmp_path / "models.toml"
    path.write_text(FILE)
    monkeypatch.setenv("IMPORT_TEST_KEY", SECRET)
    async with client_for(make_app(engine, path)) as client:
        owner, _ = await make_token(sessions)
        assert (await client.get("/v1/admin/models", headers=auth(owner))).json()[
            "source"
        ] == "file"
        done = await client.post("/v1/admin/models/import", json={}, headers=auth(owner))
        assert done.status_code == 200, done.text
        result = done.json()
        assert result["connections_created"] == 2 and result["keys_stored"] == 1
        assert result["connections_reused"] == 1  # the second entry shares the first one's endpoint
        assert result["notes"] == [] and SECRET not in done.text
        assert [len(c) for c in result["models"]["tiers"].values()] == [1, 2]
        listed = (await client.get("/v1/admin/providers", headers=auth(owner))).json()["items"]
        keyed = next(p for p in listed if p["provider"] == "openai-compatible")
        assert keyed["has_key"] and keyed["key_readable"] and SECRET not in str(listed)
        assert (await client.get("/v1/admin/models", headers=auth(owner))).json()[
            "source"
        ] == "database"
        again = await client.post("/v1/admin/models/import", json={}, headers=auth(owner))
        assert again.status_code == 409 and again.json()["code"] == "config.exists"
        replaced = await client.post(
            "/v1/admin/models/import", json={"overwrite": True}, headers=auth(owner)
        )
        assert replaced.status_code == 200 and replaced.json()["connections_created"] == 0


async def test_an_import_says_which_variable_it_could_not_read_and_stores_no_key(
    engine, sessions, tmp_path, monkeypatch
) -> None:
    path = tmp_path / "models.toml"
    path.write_text(FILE)
    monkeypatch.delenv("IMPORT_TEST_KEY", raising=False)
    async with client_for(make_app(engine, path)) as client:
        owner, _ = await make_token(sessions)
        done = await client.post("/v1/admin/models/import", json={}, headers=auth(owner))
        # No key means the configuration cannot work yet, so it is refused, not half-saved.
        assert done.status_code == 409 and done.json()["code"] == "config.invalid"
        assert "provider.no_key" in {i["code"] for i in done.json()["issues"]}
        assert (await client.get("/v1/admin/models", headers=auth(owner))).json()[
            "source"
        ] == "file"


async def test_an_import_needs_a_models_file_that_reads(engine, sessions, tmp_path) -> None:
    async with client_for(make_app(engine)) as client:
        owner, _ = await make_token(sessions)
        none = await client.post("/v1/admin/models/import", json={}, headers=auth(owner))
        assert none.status_code == 409 and none.json()["code"] == "config.no_models_file"
    broken = tmp_path / "models.toml"
    broken.write_text("this is [not toml")
    async with client_for(make_app(engine, broken)) as client:
        bad = await client.post("/v1/admin/models/import", json={}, headers=auth(owner))
        assert bad.status_code == 409 and bad.json()["code"] == "config.models_invalid"


async def test_an_import_on_a_server_without_a_secret_key_stores_no_key(
    engine, sessions, tmp_path, monkeypatch
) -> None:
    path = tmp_path / "models.toml"
    path.write_text(FILE)
    monkeypatch.setenv("IMPORT_TEST_KEY", SECRET)
    settings = Settings(_env_file=None, models_file=path)  # no secret key
    async with client_for(create_app(settings, engine=engine)) as client:
        owner, _ = await make_token(sessions)
        done = await client.post("/v1/admin/models/import", json={}, headers=auth(owner))
        assert done.status_code == 409 and done.json()["code"] == "config.invalid"
        assert "provider.no_key" in {i["code"] for i in done.json()["issues"]}
        assert SECRET not in done.text
        assert (await client.get("/v1/admin/providers", headers=auth(owner))).json()["items"] == []
