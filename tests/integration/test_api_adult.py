"""Explicit novels over HTTP: the server switch, the owner's consent per token, and hiding."""

from __future__ import annotations

import datetime as dt

import httpx2
import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.api.app import create_app
from novelist.config import Settings
from novelist.domain.auth import Role, TokenRecord, new_token
from novelist.domain.ids import new_id

pytestmark = pytest.mark.integration

EXPLICIT = {"genre": "erotica", "rating": "explicit", "lanes": ["swap"]}


class Quiet:
    async def enqueue(self, job) -> None: ...
    async def set_budget(self, job_id, usd_budget) -> None: ...
    async def approve(self, job_id, gate, *, approved=True) -> None: ...
    async def resume(self, job_id) -> str:
        return ""

    async def cancel(self, job_id) -> None: ...


def make_client(engine, *, adult: bool) -> httpx2.AsyncClient:
    app = create_app(Settings(adult_content=adult), engine=engine, jobs=Quiet())
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    return httpx2.AsyncClient(transport=transport, base_url="http://test")


async def token(sessions, role: Role, *, adult: bool = False, grants=None) -> dict[str, str]:
    secret, digest = new_token()
    record = TokenRecord(
        id=new_id(),
        name="t",
        role=role,
        grants=grants or {},
        adult_content_at=dt.datetime.now(dt.UTC) if adult else None,
    )
    async with SqlUnitOfWork(sessions) as uow:
        await uow.tokens.create(record, digest)
        await uow.commit()
    return {"Authorization": f"Bearer {secret}"}


@pytest.fixture
async def on(engine):
    async with make_client(engine, adult=True) as c:
        yield c


@pytest.fixture
async def off(engine):
    async with make_client(engine, adult=False) as c:
        yield c


async def create(client, headers, content=None, language="en") -> httpx2.Response:
    body = {"title": "T", "language": language, "content": content or {}}
    return await client.post("/v1/novels", json=body, headers=headers)


async def test_a_new_novel_is_ordinary_and_shows_its_profile(on, sessions) -> None:
    owner = await token(sessions, Role.OWNER)
    r = await create(on, owner)
    assert r.status_code == 201
    assert r.json()["content"]["genre"] == "literary" and r.json()["content"]["lanes"] == []


async def test_a_server_with_the_switch_off_refuses_an_explicit_novel(off, sessions) -> None:
    owner = await token(sessions, Role.OWNER, adult=True)
    r = await create(off, owner, EXPLICIT)
    assert r.status_code == 403 and r.json()["code"] == "content.adult_disabled"
    assert (await create(off, owner)).status_code == 201  # an ordinary novel is still fine


async def test_a_token_the_owner_has_not_allowed_is_refused(on, sessions) -> None:
    plain = await token(sessions, Role.OWNER)
    r = await create(on, plain, EXPLICIT)
    assert r.status_code == 403 and r.json()["code"] == "content.consent_required"
    allowed = await token(sessions, Role.OWNER, adult=True)
    made = await create(on, allowed, EXPLICIT)
    assert made.status_code == 201 and made.json()["content"]["rating"] == "explicit"


async def test_an_explicit_novel_is_hidden_from_a_token_without_consent(on, sessions) -> None:
    allowed = await token(sessions, Role.OWNER, adult=True)
    novel = (await create(on, allowed, EXPLICIT)).json()["id"]
    other = (await create(on, allowed)).json()["id"]
    plain = await token(sessions, Role.OWNER)
    listed = await on.get("/v1/novels", headers=plain)
    assert [n["id"] for n in listed.json()["items"]] == [other]
    for path in (f"/v1/novels/{novel}", f"/v1/novels/{novel}/outline"):
        r = await on.get(path, headers=plain)
        assert r.status_code == 404 and r.json()["code"] == "storage.not_found"
    start = await on.post(
        f"/v1/novels/{novel}/jobs/setup",
        json={"brief": "x", "chapters": 1, "scenes_per_chapter": 1},
        headers=plain,
    )
    assert start.status_code == 404
    seen = await on.get("/v1/novels", headers=allowed)
    assert {n["id"] for n in seen.json()["items"]} == {novel, other}


async def test_a_granted_token_without_consent_still_cannot_reach_it(on, sessions) -> None:
    allowed = await token(sessions, Role.OWNER, adult=True)
    novel = (await create(on, allowed, EXPLICIT)).json()["id"]
    grants = {novel: Role.EDITOR}
    without = await token(sessions, Role.EDITOR, grants=grants)
    with_consent = await token(sessions, Role.EDITOR, adult=True, grants=grants)
    assert (await on.get(f"/v1/novels/{novel}", headers=without)).status_code == 404
    assert (await on.get(f"/v1/novels/{novel}", headers=with_consent)).status_code == 200


async def test_the_owner_allows_and_withdraws_consent_per_token(on, sessions) -> None:
    owner = await token(sessions, Role.OWNER, adult=True)
    novel = (await create(on, owner, EXPLICIT)).json()["id"]
    made = (
        await on.post(
            "/v1/tokens",
            json={"name": "reader", "role": "owner", "grants": []},
            headers=owner,
        )
    ).json()
    assert made["adult_content"] is False and made["adult_content_at"] is None
    reader = {"Authorization": f"Bearer {made['token']}"}
    assert (await on.get(f"/v1/novels/{novel}", headers=reader)).status_code == 404
    assert (await on.get("/v1/me", headers=reader)).json()["adult_content"] is False

    allowed = await on.put(
        f"/v1/tokens/{made['id']}/adult-content", json={"allowed": True}, headers=owner
    )
    assert allowed.status_code == 200 and allowed.json()["adult_content"] is True
    assert allowed.json()["adult_content_at"] is not None
    assert (await on.get(f"/v1/novels/{novel}", headers=reader)).status_code == 200
    assert (await on.get("/v1/me", headers=reader)).json()["adult_content"] is True

    withdrawn = await on.put(
        f"/v1/tokens/{made['id']}/adult-content", json={"allowed": False}, headers=owner
    )
    assert withdrawn.json()["adult_content"] is False
    assert (await on.get(f"/v1/novels/{novel}", headers=reader)).status_code == 404  # at once


async def test_only_an_owner_can_set_consent_and_the_token_must_exist(on, sessions) -> None:
    owner = await token(sessions, Role.OWNER)
    editor = await token(sessions, Role.EDITOR)
    made = (await on.post("/v1/tokens", json={"name": "x", "role": "editor"}, headers=owner)).json()
    body = {"allowed": True}
    assert (
        await on.put(f"/v1/tokens/{made['id']}/adult-content", json=body, headers=editor)
    ).status_code == 403
    missing = await on.put(f"/v1/tokens/{new_id()}/adult-content", json=body, headers=owner)
    assert missing.status_code == 404


async def test_a_token_made_with_consent_and_a_pairing_code_can_carry_it(on, sessions) -> None:
    owner = await token(sessions, Role.OWNER)
    direct = (
        await on.post(
            "/v1/tokens",
            json={"name": "a", "role": "editor", "adult_content": True},
            headers=owner,
        )
    ).json()
    assert direct["adult_content"] is True
    code = (
        await on.post(
            "/v1/pairing-codes",
            json={"name": "phone", "role": "editor", "adult_content": True},
            headers=owner,
        )
    ).json()["code"]
    redeemed = await on.post("/v1/pair/redeem", json={"code": code})
    assert redeemed.status_code == 201 and redeemed.json()["adult_content"] is True
    plain_code = (
        await on.post("/v1/pairing-codes", json={"name": "tablet", "role": "editor"}, headers=owner)
    ).json()["code"]
    assert (await on.post("/v1/pair/redeem", json={"code": plain_code})).json()[
        "adult_content"
    ] is False


async def test_the_info_page_reports_the_switch(on, off) -> None:
    assert (await on.get("/v1/info")).json()["features"]["adult_content"] is True
    assert (await off.get("/v1/info")).json()["features"]["adult_content"] is False


async def test_a_dialect_of_the_other_language_is_dropped_not_refused(on, sessions) -> None:
    owner = await token(sessions, Role.OWNER, adult=True)
    english = await create(on, owner, {**EXPLICIT, "dialect": "bn_bd"}, language="en")
    assert english.status_code == 201 and english.json()["content"]["dialect"] is None
    bangla = await create(on, owner, {**EXPLICIT, "dialect": "bn_bd"}, language="bn")
    assert bangla.json()["content"]["dialect"] == "bn_bd"


async def test_the_minimum_age_cannot_be_set_below_eighteen(on, sessions) -> None:
    owner = await token(sessions, Role.OWNER, adult=True)
    assert (await create(on, owner, {"min_age": 16})).status_code == 422
    assert (await create(on, owner, {"min_age": 18})).status_code == 201


async def test_a_word_range_in_the_wrong_order_is_put_right(on, sessions) -> None:
    owner = await token(sessions, Role.OWNER)
    r = await create(on, owner, {"chapter_words": {"low": 3200, "high": 2800}})
    assert r.json()["content"]["chapter_words"] == {"low": 2800, "high": 3200}


async def test_a_flag_that_is_not_a_boolean_is_refused(on, sessions) -> None:
    owner = await token(sessions, Role.OWNER)
    made = await on.post(
        "/v1/tokens", json={"name": "x", "role": "editor", "adult_content": 0}, headers=owner
    )
    assert made.status_code == 422


async def patch(client, headers, novel_id: str, body: dict) -> httpx2.Response:
    current = await client.get(f"/v1/novels/{novel_id}", headers=headers)
    etag = current.headers["etag"]
    return await client.patch(
        f"/v1/novels/{novel_id}", json=body, headers=headers | {"If-Match": etag}
    )


async def test_lanes_change_freely_and_the_floor_of_the_profile_does_not(on, sessions) -> None:
    owner = await token(sessions, Role.OWNER, adult=True)
    novel = (await create(on, owner, {**EXPLICIT, "min_age": 21})).json()["id"]
    wider = {**EXPLICIT, "min_age": 21, "lanes": ["swap", "group"]}
    ok = await patch(on, owner, novel, {"content": wider})
    assert ok.status_code == 200 and sorted(ok.json()["content"]["lanes"]) == ["group", "swap"]
    lowered = await patch(on, owner, novel, {"content": {**wider, "min_age": 19}})
    assert lowered.status_code == 409 and lowered.json()["code"] == "novel.content_locked"
    raised = await patch(on, owner, novel, {"content": {**wider, "min_age": 25}})
    assert raised.status_code == 200


async def test_genre_and_rating_are_fixed_once_the_story_is_set_up(on, sessions) -> None:
    from novelist.domain.manuscript import Chapter

    owner = await token(sessions, Role.OWNER, adult=True)
    novel = (await create(on, owner, EXPLICIT)).json()["id"]
    to_mature = {"genre": "erotica", "rating": "mature"}
    before = await patch(on, owner, novel, {"content": to_mature})
    assert before.status_code == 200  # nothing is written yet: free to change
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.add_chapter(Chapter(id=new_id(), novel_id=novel, ordinal=0, title="x"))
        await uow.commit()
    after = await patch(on, owner, novel, {"content": EXPLICIT})
    assert after.status_code == 409 and after.json()["code"] == "novel.content_locked"
    assert (await patch(on, owner, novel, {"content": to_mature})).status_code == 200


async def test_going_explicit_later_needs_what_creating_one_needs(on, off, sessions) -> None:
    owner = await token(sessions, Role.OWNER, adult=True)
    plain = await token(sessions, Role.OWNER)
    novel = (await create(on, owner, {"genre": "erotica", "rating": "mature"})).json()["id"]
    refused = await patch(on, plain, novel, {"content": EXPLICIT})
    assert refused.status_code == 403 and refused.json()["code"] == "content.consent_required"
    assert (await patch(on, owner, novel, {"content": EXPLICIT})).status_code == 200


async def test_a_job_on_a_hidden_novel_does_not_exist_for_a_token_without_consent(
    on, sessions
) -> None:
    from novelist.domain.jobs import Job, JobKind, JobStatus

    allowed = await token(sessions, Role.OWNER, adult=True)
    novel = (await create(on, allowed, EXPLICIT)).json()["id"]
    job = Job(id=new_id(), novel_id=novel, kind=JobKind.SETUP, status=JobStatus.RUNNING)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.jobs.create(job)
        await uow.commit()
    plain = await token(sessions, Role.OWNER)
    for path in (
        f"/v1/jobs/{job.id}",
        f"/v1/jobs/{job.id}/events",
        f"/v1/jobs/{job.id}/events/stream",
        f"/v1/jobs/{job.id}/usage",
    ):
        r = await on.get(path, headers=plain)
        assert r.status_code == 404, path
    assert (await on.get(f"/v1/jobs/{job.id}", headers=allowed)).status_code == 200
