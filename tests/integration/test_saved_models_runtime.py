"""The saved model configuration is what the API checks against and what the worker runs."""

import base64
import datetime as dt
import logging
from pathlib import Path

import httpx2
import pytest
from pydantic import SecretStr

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.durable.runtime import LiveServices
from novelist.adapters.secret_box import AesGcmSecretBox
from novelist.api.app import create_app
from novelist.application.ports import SecretUnreadableError
from novelist.application.routing import Role as ModelRole
from novelist.application.routing import Tier
from novelist.config import Settings
from novelist.domain.auth import Role, TokenRecord, new_token
from novelist.domain.content import ContentProfile, Genre, Rating
from novelist.domain.ids import new_id
from novelist.domain.manuscript import Novel

pytestmark = pytest.mark.integration

KEY = SecretStr(base64.b64encode(bytes(range(32))).decode())
SECRET = "sk-live-0123456789abcdefXYZ"  # noqa: S105
GATEWAY = "https://gateway.example/v1"
PRICED = {"price_ref": "anthropic:claude-haiku-5-5"}
EXPLICIT = ContentProfile(genre=Genre.EROTICA, rating=Rating.EXPLICIT)
SETUP = {"brief": "A clerk and a keeper.", "chapters": 1, "scenes_per_chapter": 1}
FILE = "".join(
    f'[[tiers.{tier}]]\nprovider = "openai-compatible"\nmodel = "from-file"\n'
    f'base_url = "{GATEWAY}"\napi_key_env = "K"\n'
    'input_usd_per_mtok = "1"\noutput_usd_per_mtok = "2"\n'
    for tier in ("premium", "economy")
)


class Recorder:
    def __init__(self) -> None:
        self.enqueued: list[str] = []

    async def enqueue(self, job) -> None:
        self.enqueued.append(job.id)

    async def set_budget(self, job_id, usd_budget) -> None: ...
    async def approve(self, job_id, gate, *, approved=True) -> None: ...
    async def resume(self, job_id) -> str:
        return ""

    async def cancel(self, job_id) -> None: ...


def settings_for(models_file: Path | None = None) -> Settings:
    return Settings(_env_file=None, secret_key=KEY, models_file=models_file)


async def owner(sessions) -> dict[str, str]:
    secret, digest = new_token()
    async with SqlUnitOfWork(sessions) as uow:
        await uow.tokens.create(
            TokenRecord(
                id=new_id(),
                name="t",
                role=Role.OWNER,
                grants={},
                adult_content_at=dt.datetime.now(dt.UTC),
            ),
            digest,
        )
        await uow.commit()
    return {"Authorization": f"Bearer {secret}"}


async def served(engine, sessions, models_file: Path | None = None):
    recorder = Recorder()
    app = create_app(settings_for(models_file), engine=engine, jobs=recorder)
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    client = httpx2.AsyncClient(transport=transport, base_url="http://test")
    return client, await owner(sessions), recorder


async def connection(client, headers, name="main") -> str:
    made = await client.post(
        "/v1/admin/providers",
        json={
            "name": name,
            "provider": "openai-compatible",
            "base_url": GATEWAY,
            "api_key": SECRET,
        },
        headers=headers,
    )
    assert made.status_code == 201, made.text
    return made.json()["id"]


USED = ("premium", "economy")  # the tiers the default roles use: a configuration needs both


def body(pid: str, tiers=USED, **flags) -> dict:
    entry = lambda t: {"provider_id": pid, "model": f"m-{t}", **PRICED, **flags}  # noqa: E731
    return {"tiers": {t: [entry(t)] for t in tiers}}


async def save(client, headers, config, version="0"):
    r = await client.put(
        "/v1/admin/models", json=config, headers={**headers, "If-Match": f'"{version}"'}
    )
    assert r.status_code == 200, r.text
    return r


async def explicit_novel(sessions) -> str:
    novel = Novel(id=new_id(), title="T", language="en", content=EXPLICIT)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.create_novel(novel)
        await uow.commit()
    return novel.id


# ---- the API reads the saved configuration -------------------------------------------------


async def test_the_models_and_the_info_follow_the_saved_configuration(engine, sessions) -> None:
    client, headers, _ = await served(engine, sessions)
    async with client:
        before = (await client.get("/v1/info")).json()
        assert before["models_configured"] is None
        pid = await connection(client, headers)
        await save(client, headers, body(pid, USED))
        listed = (await client.get("/v1/models", headers=headers)).json()
        assert listed["configured"] is True
        assert {t["tier"]: t["models"] for t in listed["tiers"]} == {
            "premium": ["openai-compatible/m-premium"],
            "economy": ["openai-compatible/m-economy"],
        }
        after = (await client.get("/v1/info")).json()
        assert after["models_configured"] is True
        assert after["config_version"] > before["config_version"]


async def test_the_saved_configuration_wins_over_the_file_and_deleting_it_gives_the_file_back(
    engine, sessions, tmp_path
) -> None:
    path = tmp_path / "models.toml"
    path.write_text(FILE, encoding="utf-8")
    client, headers, _ = await served(engine, sessions, path)
    async with client:

        async def models() -> set[str]:
            r = await client.get("/v1/models", headers=headers)
            return {m for t in r.json()["tiers"] for m in t["models"]}

        assert await models() == {"openai-compatible/from-file"}
        pid = await connection(client, headers)
        await save(client, headers, body(pid, USED))
        assert await models() == {"openai-compatible/m-premium", "openai-compatible/m-economy"}
        gone = await client.delete("/v1/admin/models", headers={**headers, "If-Match": '"1"'})
        assert gone.status_code in (200, 204), gone.text
        assert await models() == {"openai-compatible/from-file"}


async def test_a_tier_that_is_not_saved_is_refused_for_a_novel_and_one_that_is_is_not(
    engine, sessions
) -> None:
    client, headers, _ = await served(engine, sessions)
    async with client:
        pid = await connection(client, headers)
        await save(client, headers, body(pid))
        novel = (
            await client.post("/v1/novels", json={"title": "T", "language": "en"}, headers=headers)
        ).json()
        url = f"/v1/novels/{novel['id']}/settings"
        etag = (await client.get(url, headers=headers)).headers["ETag"]
        put = lambda tier: client.put(  # noqa: E731
            url,
            json={"usd_budget": None, "role_tiers": {"novelist": tier}},
            headers={**headers, "If-Match": etag},
        )
        refused = await put("standard")
        assert refused.status_code == 422 and refused.json()["code"] == "settings.tier_unconfigured"
        assert (await put("premium")).status_code == 200


@pytest.mark.parametrize(("flag", "status"), [(False, 409), (True, 202)])
async def test_an_explicit_novel_needs_a_saved_entry_marked_uncensored(
    engine, sessions, flag, status
) -> None:
    client, headers, recorder = await served(engine, sessions)
    async with client:
        pid = await connection(client, headers)
        tiers = ("premium", "standard", "economy", "local")
        await save(client, headers, body(pid, tiers, uncensored=flag))
        novel = await explicit_novel(sessions)
        r = await client.post(f"/v1/novels/{novel}/jobs/setup", json=SETUP, headers=headers)
    assert r.status_code == status, r.text
    if not flag:
        assert r.json()["code"] == "model.no_uncensored_route" and recorder.enqueued == []


async def test_a_saved_configuration_that_cannot_be_read_is_not_guessed_at(
    engine, sessions
) -> None:
    client, headers, _ = await served(engine, sessions)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.documents.put("models", {"tiers": {"premium": "nonsense"}}, version=0)
        await uow.commit()
    async with client:
        assert (await client.get("/v1/info")).json()["models_configured"] is False
        novel = await explicit_novel(sessions)
        r = await client.post(f"/v1/novels/{novel}/jobs/setup", json=SETUP, headers=headers)
    assert r.status_code == 202  # cannot tell, so the worker is left to refuse, as with no file


# ---- the worker rebuilds between jobs ------------------------------------------------------


class FlakyBox:
    """The real box until told otherwise, then one whose keys no longer open."""

    def __init__(self) -> None:
        self.real = AesGcmSecretBox.from_setting(KEY)
        self.broken = False

    @property
    def configured(self) -> bool:
        return self.real.configured

    def seal(self, plaintext: str, context: str) -> bytes:
        return self.real.seal(plaintext, context)

    def open(self, blob: bytes, context: str) -> str:
        if self.broken:
            raise SecretUnreadableError
        return self.real.open(blob, context)


async def worker(sessions, box=None, models_file: Path | None = None) -> LiveServices:
    return LiveServices(
        settings_for(models_file), sessions, None, {"K": "file-key"}, box or FlakyBox()
    )


def tiers_of(live: LiveServices) -> set[Tier]:
    return set(live.registry.tiers)


async def test_a_worker_with_nothing_configured_runs_and_has_no_tier(engine, sessions) -> None:
    live = await worker(sessions)
    services = await live.current()
    assert tiers_of(live) == set() and await live.current() is services


async def test_a_change_applies_to_the_next_job_and_an_unchanged_one_is_not_rebuilt(
    engine, sessions
) -> None:
    client, headers, _ = await served(engine, sessions)
    live = await worker(sessions)
    async with client:
        pid = await connection(client, headers)
        await save(client, headers, body(pid))
        first = await live.current()
        assert tiers_of(live) == {Tier.PREMIUM, Tier.ECONOMY} and await live.current() is first
        await save(client, headers, body(pid, (*USED, "standard")), version="1")
        second = await live.current()
        assert second is not first
        assert tiers_of(live) == {Tier.PREMIUM, Tier.ECONOMY, Tier.STANDARD}
        assert await live.current() is second


def first_model(live: LiveServices) -> str:
    return live.registry.candidates(ModelRole.NOVELIST, "en")[0].model


async def test_the_saved_configuration_beats_the_file_and_deleting_it_returns_to_the_file(
    engine, sessions, tmp_path
) -> None:
    path = tmp_path / "models.toml"
    path.write_text(FILE, encoding="utf-8")
    client, headers, _ = await served(engine, sessions, path)
    live = await worker(sessions, models_file=path)
    async with client:
        await live.current()
        assert first_model(live) == "from-file"
        pid = await connection(client, headers)
        await save(client, headers, body(pid, USED))
        await live.current()
        assert first_model(live) == "m-premium"
        await client.delete("/v1/admin/models", headers={**headers, "If-Match": '"1"'})
        await live.current()
        assert first_model(live) == "from-file"


async def test_keys_that_stop_opening_keep_the_last_working_models_and_leak_nothing(
    engine, sessions, caplog
) -> None:
    client, headers, _ = await served(engine, sessions)
    box = FlakyBox()
    live = await worker(sessions, box)
    async with client:
        pid = await connection(client, headers)
        await save(client, headers, body(pid))
        working = await live.current()
        box.broken = True
        await save(client, headers, body(pid, (*USED, "standard")), version="1")
        with caplog.at_level(logging.WARNING, logger="novelist.worker"):
            assert await live.current() is working
    assert tiers_of(live) == {Tier.PREMIUM, Tier.ECONOMY}
    assert "config.models_invalid" in caplog.text and SECRET not in caplog.text


async def test_a_first_build_that_fails_leaves_a_worker_with_no_models_not_a_crash(
    engine, sessions
) -> None:
    client, headers, _ = await served(engine, sessions)
    box = FlakyBox()
    box.broken = True
    live = await worker(sessions, box)
    async with client:
        pid = await connection(client, headers)
        await save(client, headers, body(pid))
        await live.current()
    assert tiers_of(live) == set()


# ---- the system limits are in force again when the API starts ------------------------------


async def test_saved_limits_are_applied_when_the_api_starts(engine, sessions) -> None:
    from novelist.api.routers.admin_models import apply_saved_limits

    client, headers, _ = await served(engine, sessions)
    async with client:
        put = await client.put(
            "/v1/admin/system",
            json={"rate_limit_per_minute": 77, "auth_failures_per_minute": 9},
            headers={**headers, "If-Match": '"0"'},
        )
        assert put.status_code == 200, put.text
    restarted = create_app(settings_for(), engine=engine, jobs=Recorder())
    assert restarted.state.rate_limits.per_minute == settings_for().rate_limit_per_minute
    assert restarted.state.rate_limits.per_minute != 77  # the environment's value, until started
    await apply_saved_limits(restarted)
    assert (
        restarted.state.rate_limits.per_minute,
        restarted.state.rate_limits.failures_per_minute,
    ) == (
        77,
        9,
    )


async def test_with_no_saved_limits_the_environments_values_stay(engine, sessions) -> None:
    from novelist.api.routers.admin_models import apply_saved_limits

    app = create_app(settings_for(), engine=engine, jobs=Recorder())
    before = settings_for().rate_limit_per_minute
    await apply_saved_limits(app)
    assert app.state.rate_limits.per_minute == before
