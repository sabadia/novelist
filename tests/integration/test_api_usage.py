"""Canon search, spend reports, and the per-novel settings, through the API."""

from decimal import Decimal

import httpx2
import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.db.usage import UsageLedger
from novelist.api.app import create_app
from novelist.application.spend import BudgetExceededError
from novelist.config import Settings
from novelist.domain.auth import Role, TokenRecord, new_token
from novelist.domain.canon import Asserted, Assertion, AssertionKind, EvidenceSpan, Origin
from novelist.domain.ids import new_id
from novelist.domain.jobs import Job, JobKind, JobStatus

pytestmark = pytest.mark.integration
RANK = {"viewer": 0, "editor": 1, "owner": 2}
MODELS = """
[[tiers.premium]]
provider = "anthropic"
model = "claude-sonnet-5-5"
api_key_env = "ANTHROPIC_API_KEY"

[[tiers.economy]]
provider = "anthropic"
model = "claude-haiku-4-5"
api_key_env = "ANTHROPIC_API_KEY"
"""


class Quiet:
    async def enqueue(self, job) -> None: ...
    async def set_budget(self, job_id, usd_budget) -> None: ...
    async def approve(self, job_id, gate, *, approved=True) -> None: ...
    async def resume(self, job_id) -> str:
        return ""

    async def cancel(self, job_id) -> None: ...


def make_client(engine, settings=None):
    app = create_app(settings, engine=engine, jobs=Quiet())
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    return httpx2.AsyncClient(transport=transport, base_url="http://test")


@pytest.fixture
async def client(engine):
    async with make_client(engine) as c:
        yield c


@pytest.fixture
async def configured(engine, tmp_path):
    path = tmp_path / "models.toml"
    path.write_text(MODELS)
    async with make_client(engine, Settings(models_file=path)) as c:
        yield c


async def token(sessions, role, grants=None) -> dict[str, str]:
    secret, digest = new_token()
    async with SqlUnitOfWork(sessions) as uow:
        await uow.tokens.create(
            TokenRecord(id=new_id(), name="t", role=role, grants=grants or {}), digest
        )
        await uow.commit()
    return {"Authorization": f"Bearer {secret}"}


async def world_for(client, sessions):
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


@pytest.fixture
async def world(client, sessions):
    return await world_for(client, sessions)


async def add_job(sessions, w, status=JobStatus.RUNNING) -> str:
    job = Job(id=new_id(), novel_id=w["novel"]["id"], kind=JobKind.GENERATE, status=status)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.jobs.create(job)
        await uow.commit()
    return job.id


# ---- canon search -----------------------------------------------------------------------------


async def seed_canon(client, sessions, w):
    n, owner = w["novel"]["id"], w["owner"]
    mara = (
        await client.post(
            f"/v1/novels/{n}/entities", json={"kind": "character", "name": "Mara"}, headers=owner
        )
    ).json()
    light = (
        await client.post(
            f"/v1/novels/{n}/entities",
            json={"kind": "location", "name": "The Lighthouse"},
            headers=owner,
        )
    ).json()
    rev = new_id()
    items = [
        Assertion(
            id=new_id(),
            subject=mara["id"],
            predicate="injury",
            object_value="right_hand:lost",
            kind=AssertionKind.RULE,
            valid_from=3,
            origin=Origin.EXTRACTED,
            evidence=(EvidenceSpan(revision_id=rev, start=10, end=42),),
        ),
        Assertion(
            id=new_id(),
            subject=mara["id"],
            predicate="located_at",
            object_entity=light["id"],
            valid_from=1,
            valid_to=4,
            origin=Origin.EXTRACTED,
            evidence=(EvidenceSpan(revision_id=rev, start=0, end=9),),
        ),
        Assertion(
            id=new_id(),
            subject=mara["id"],
            predicate="knows",
            object_value="কে লিখেছে",
            valid_from=2,
            known_to=(mara["id"],),
            origin=Origin.AUTHOR,
        ),
    ]
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(n)
        await uow.canon.append(n, branch.id, [Asserted(assertion=a) for a in items])
        await uow.commit()
    return mara, light, items, rev


async def test_canon_search_filters_names_entities_and_cites_evidence(
    client, world, sessions
) -> None:
    mara, _light, _items, rev = await seed_canon(client, sessions, world)
    n, viewer = world["novel"]["id"], world["viewer"]
    everything = (await client.get(f"/v1/novels/{n}/canon", headers=viewer)).json()
    assert len(everything["items"]) == 3 and everything["next_after"] is None
    located = (
        await client.get(f"/v1/novels/{n}/canon?predicate=located_at", headers=viewer)
    ).json()["items"][0]
    assert located["subject_name"] == "Mara" and located["object_name"] == "The Lighthouse"
    assert located["valid_from"] == 1 and located["valid_to"] == 4
    uncited = {"scene_id": None, "scene_ordinal": None, "quote": None}  # a search reads no prose
    assert located["evidence"] == [{"revision_id": rev, "start": 0, "end": 9, **uncited}]

    async def find(query):
        return [
            a["predicate"]
            for a in (await client.get(f"/v1/novels/{n}/canon?{query}", headers=viewer)).json()[
                "items"
            ]
        ]

    assert await find("kind=rule") == ["injury"]
    assert await find("origin=author") == ["knows"]
    assert await find(f"subject={mara['id']}&text=hand") == ["injury"]
    assert await find("as_of=5") == ["injury", "knows"]  # located_at ended at 4
    assert await find("as_of=1") == ["located_at"]
    assert await find("text=কে") == ["knows"]
    knows = (await client.get(f"/v1/novels/{n}/canon?predicate=knows", headers=viewer)).json()[
        "items"
    ][0]
    assert knows["known_to"] == [mara["id"]] and knows["object_value"] == "কে লিখেছে"


async def test_canon_pages_by_position_without_repeats(client, world, sessions) -> None:
    await seed_canon(client, sessions, world)
    n, viewer = world["novel"]["id"], world["viewer"]
    first = (await client.get(f"/v1/novels/{n}/canon?limit=2", headers=viewer)).json()
    second = (
        await client.get(
            f"/v1/novels/{n}/canon?limit=2&after={first['next_after']}", headers=viewer
        )
    ).json()
    ids = [a["id"] for a in first["items"] + second["items"]]
    assert len(ids) == 3 == len(set(ids)) and second["next_after"] is None


async def test_canon_search_obeys_roles_and_hides_the_novel_from_strangers(client, world) -> None:
    url = f"/v1/novels/{world['novel']['id']}/canon"
    assert (await client.get(url)).status_code == 401
    assert (await client.get(url, headers=world["stranger"])).status_code == 404
    assert (await client.get(url, headers=world["viewer"])).status_code == 200
    assert (await client.get(f"{url}?kind=nonsense", headers=world["viewer"])).status_code == 422
    assert (await client.get(f"{url}?after=-1", headers=world["viewer"])).status_code == 422


# ---- usage ------------------------------------------------------------------------------------


async def test_usage_separates_settled_in_flight_and_unresolved(client, world, sessions) -> None:
    n = world["novel"]["id"]
    ledger = UsageLedger(sessions)
    running = await add_job(sessions, world, JobStatus.RUNNING)
    done = await add_job(sessions, world, JobStatus.RUNNING)
    settled = await ledger.reserve(
        n, running, role="novelist", model="m", upper_usd=Decimal("0.50")
    )
    await ledger.settle(settled, actual_usd=Decimal("0.20"), input_tokens=1000, output_tokens=400)
    await ledger.reserve(
        n, running, role="novelist", model="m", upper_usd=Decimal("0.30")
    )  # in flight
    await ledger.reserve(n, done, role="extractor", model="m", upper_usd=Decimal("0.10"))
    async with SqlUnitOfWork(sessions) as uow:  # its worker died: the call may or may not be billed
        await uow.jobs.transition(done, JobStatus.FAILED, error_code="x")
        await uow.commit()
    usage = (await client.get(f"/v1/novels/{n}/usage", headers=world["editor"])).json()
    assert Decimal(usage["settled_usd"]) == Decimal("0.20")
    assert Decimal(usage["in_flight_usd"]) == Decimal("0.30")
    assert Decimal(usage["unresolved_usd"]) == Decimal("0.10")
    assert Decimal(usage["total_usd"]) == Decimal("0.60") and usage["budget_usd"] is None
    roles = {r["role"]: r for r in usage["roles"]}
    assert roles["novelist"]["calls"] == 2 and roles["novelist"]["input_tokens"] == 1000
    assert Decimal(roles["extractor"]["unresolved_usd"]) == Decimal("0.10")
    job_usage = (await client.get(f"/v1/jobs/{running}/usage", headers=world["editor"])).json()
    assert Decimal(job_usage["total_usd"]) == Decimal("0.50") and job_usage["words"] is None
    assert [r["role"] for r in job_usage["roles"]] == ["novelist"]


async def test_usage_against_a_cap_shows_what_remains_and_the_cap_stops_new_calls(
    client, world, sessions
) -> None:
    n = world["novel"]["id"]
    version = (await client.get(f"/v1/novels/{n}/settings", headers=world["owner"])).headers["etag"]
    put = await client.put(
        f"/v1/novels/{n}/settings",
        json={"usd_budget": "1.00"},
        headers=world["owner"] | {"If-Match": version},
    )
    assert put.status_code == 200 and Decimal(put.json()["usd_budget"]) == Decimal("1.00")
    job = await add_job(sessions, world)
    ledger = UsageLedger(sessions)
    attempt = await ledger.reserve(n, job, role="novelist", model="m", upper_usd=Decimal("0.70"))
    await ledger.settle(attempt, actual_usd=Decimal("0.65"), input_tokens=1, output_tokens=1)
    usage = (await client.get(f"/v1/novels/{n}/usage", headers=world["editor"])).json()
    assert Decimal(usage["remaining_usd"]) == Decimal("0.35") and Decimal(
        usage["budget_usd"]
    ) == Decimal("1.00")
    with pytest.raises(BudgetExceededError):  # the API's cap is the ledger's cap
        await ledger.reserve(n, job, role="novelist", model="m", upper_usd=Decimal("0.40"))


async def test_usage_is_for_editors_and_up_and_one_novels_spend_is_not_anothers(
    client, world, sessions
) -> None:
    n, other = world["novel"]["id"], world["other"]["id"]
    assert (await client.get(f"/v1/novels/{n}/usage", headers=world["viewer"])).status_code == 403
    assert (await client.get(f"/v1/novels/{n}/usage", headers=world["stranger"])).status_code == 404
    job = await add_job(sessions, world)
    ledger = UsageLedger(sessions)
    await ledger.reserve(n, job, role="novelist", model="m", upper_usd=Decimal("0.25"))
    theirs = (await client.get(f"/v1/novels/{other}/usage", headers=world["owner"])).json()
    assert Decimal(theirs["total_usd"]) == 0 and theirs["roles"] == []
    assert (await client.get(f"/v1/jobs/{job}/usage", headers=world["stranger"])).status_code == 404
    assert (await client.get(f"/v1/jobs/{job}/usage", headers=world["viewer"])).status_code == 403


# ---- settings ---------------------------------------------------------------------------------


async def test_settings_start_at_the_defaults_and_say_which_tiers_the_worker_can_run(
    configured, client, sessions, engine, tmp_path
) -> None:
    w = await world_for(configured, sessions)
    n = w["novel"]["id"]
    shown = await configured.get(f"/v1/novels/{n}/settings", headers=w["editor"])
    body = shown.json()
    assert (
        shown.headers["etag"] == '"1"' and body["usd_budget"] is None and body["role_tiers"] == {}
    )
    assert body["configured_tiers"] == ["economy", "premium"]
    assert body["defaults"]["novelist"] == "premium" and body["defaults"]["extractor"] == "economy"


async def test_without_a_models_file_the_api_does_not_pretend_to_know_the_tiers(
    client, world
) -> None:
    body = (
        await client.get(f"/v1/novels/{world['novel']['id']}/settings", headers=world["editor"])
    ).json()
    assert body["configured_tiers"] is None
    models = (await client.get("/v1/models", headers=world["owner"])).json()
    assert models["configured"] is False and models["tiers"] == []


async def test_only_an_owner_changes_settings_and_the_etag_guards_them(client, world) -> None:
    n = world["novel"]["id"]
    url = f"/v1/novels/{n}/settings"
    body = {"usd_budget": "2.50", "role_tiers": {"novelist": "economy"}}
    assert (
        await client.put(url, json=body, headers=world["editor"] | {"If-Match": '"1"'})
    ).status_code == 403
    assert (await client.put(url, json=body, headers=world["owner"])).status_code == 428
    ok = await client.put(url, json=body, headers=world["owner"] | {"If-Match": '"1"'})
    assert ok.status_code == 200 and ok.headers["etag"] == '"2"'
    assert ok.json()["role_tiers"] == {"novelist": "economy"} and Decimal(
        ok.json()["usd_budget"]
    ) == Decimal("2.5")
    stale = await client.put(url, json={}, headers=world["owner"] | {"If-Match": '"1"'})
    assert stale.status_code == 412 and stale.json()["current_version"] == 2
    cleared = await client.put(url, json={}, headers=world["owner"] | {"If-Match": '"2"'})
    assert cleared.json()["usd_budget"] is None and cleared.json()["role_tiers"] == {}  # a replace


@pytest.mark.parametrize(
    "body",
    [
        {"usd_budget": "0"},
        {"usd_budget": "-1"},
        {"role_tiers": {"nobody": "economy"}},
        {"role_tiers": {"novelist": "fast"}},
    ],
)
async def test_nonsense_settings_are_refused(client, world, body) -> None:
    r = await client.put(
        f"/v1/novels/{world['novel']['id']}/settings",
        json=body,
        headers=world["owner"] | {"If-Match": '"1"'},
    )
    assert r.status_code == 422 and r.json()["code"] == "request.invalid"


async def test_a_tier_the_workers_file_lacks_is_refused_with_the_names(
    configured, sessions
) -> None:
    w = await world_for(configured, sessions)
    r = await configured.put(
        f"/v1/novels/{w['novel']['id']}/settings",
        json={"role_tiers": {"novelist": "local", "editor": "standard"}},
        headers=w["owner"] | {"If-Match": '"1"'},
    )
    assert r.status_code == 422 and r.json()["code"] == "settings.tier_unconfigured"
    assert r.json()["tiers"] == ["local", "standard"]
    assert (
        await configured.get(f"/v1/novels/{w['novel']['id']}/settings", headers=w["owner"])
    ).json()["role_tiers"] == {}


async def test_models_lists_tiers_without_keys_for_owners_only(configured, sessions) -> None:
    w = await world_for(configured, sessions)
    body = (await configured.get("/v1/models", headers=w["owner"])).json()
    assert body["configured"] is True
    assert body["tiers"] == [
        {"tier": "economy", "models": ["anthropic/claude-haiku-4-5"]},
        {"tier": "premium", "models": ["anthropic/claude-sonnet-5-5"]},
    ]
    assert "ANTHROPIC_API_KEY" not in str(body)
    assert (await configured.get("/v1/models", headers=w["editor"])).status_code == 403


async def test_a_started_job_keeps_the_tiers_the_novel_had_when_it_started(
    client, world, sessions
) -> None:
    n = world["novel"]["id"]
    await client.put(
        f"/v1/novels/{n}/settings",
        json={"role_tiers": {"novelist": "economy"}},
        headers=world["owner"] | {"If-Match": '"1"'},
    )
    started = await client.post(f"/v1/novels/{n}/jobs/generate", json={}, headers=world["editor"])
    job_id = started.json()["id"]
    await client.put(
        f"/v1/novels/{n}/settings",
        json={"role_tiers": {"validator": "economy"}},
        headers=world["owner"] | {"If-Match": '"2"'},
    )
    async with SqlUnitOfWork(sessions) as uow:
        job = await uow.jobs.get(job_id)
    assert job.params["role_tiers"] == {"novelist": "economy"}  # not the later choice


async def test_a_job_is_refused_if_the_novels_tier_is_no_longer_configured(
    configured, sessions, engine, tmp_path
) -> None:
    w = await world_for(configured, sessions)
    n = w["novel"]["id"]
    async with SqlUnitOfWork(
        sessions
    ) as uow:  # stored while the file still had it, then the file changed
        await uow.manuscript.set_novel_settings(
            n, expected_version=1, usd_budget=None, role_tiers={"novelist": "local"}
        )
        await uow.commit()
    r = await configured.post(f"/v1/novels/{n}/jobs/generate", json={}, headers=w["editor"])
    assert r.status_code == 422 and r.json()["code"] == "settings.tier_unconfigured"


async def test_cost_per_thousand_words_is_reported_for_a_novel_with_prose_and_spend(
    client, world, sessions
) -> None:
    n = world["novel"]["id"]
    owner = world["owner"]
    chapter = (
        await client.post(f"/v1/novels/{n}/chapters", json={"title": "One"}, headers=owner)
    ).json()
    scene = (
        await client.post(f"/v1/novels/{n}/chapters/{chapter['id']}/scenes", json={}, headers=owner)
    ).json()
    await client.put(
        f"/v1/novels/{n}/scenes/{scene['id']}/text",
        json={"text": "Mara rowed home at dawn, alone."},
        headers=owner | {"If-Match": '"none"'},
    )
    job = await add_job(sessions, world)
    ledger = UsageLedger(sessions)
    attempt = await ledger.reserve(n, job, role="novelist", model="m", upper_usd=Decimal("0.10"))
    await ledger.settle(attempt, actual_usd=Decimal("0.0123457"), input_tokens=5, output_tokens=7)
    body = (await client.get(f"/v1/novels/{n}/usage", headers=world["editor"])).json()
    assert body["words"] == 6
    assert Decimal(body["usd_per_thousand_words"]) == Decimal(
        "2.057667"
    )  # 0.012346 / 6 * 1000, to 6 places
