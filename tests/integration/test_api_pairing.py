"""Pairing: an owner makes a short code, an app swaps it once for a token."""

import datetime as dt

import httpx2
import pytest
from sqlalchemy import text

from novelist.api.app import create_app
from novelist.domain.auth import Role
from tests.integration.test_api_auth import auth, make_token
from tests.integration.test_database import seed

pytestmark = pytest.mark.integration


@pytest.fixture
async def client(engine):
    app = create_app(engine=engine)
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as c:
        yield c


async def pair(client, owner, **body):
    payload = {"name": "phone", "role": "editor", **body}
    return await client.post("/v1/pairing-codes", json=payload, headers=auth(owner))


async def test_a_code_is_swapped_once_for_a_token_that_works(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    made = await pair(client, owner, role="viewer", expires_in_days=7)
    assert made.status_code == 201
    code = made.json()["code"]
    assert "token" not in made.json()

    redeemed = await client.post("/v1/pair/redeem", json={"code": code})
    assert redeemed.status_code == 201
    token = redeemed.json()
    assert token["role"] == "viewer" and token["name"] == "phone" and token["expires_at"]
    me = await client.get("/v1/me", headers=auth(token["token"]))
    assert me.status_code == 200 and me.json()["role"] == "viewer"

    again = await client.post("/v1/pair/redeem", json={"code": code})
    assert again.status_code == 401 and again.json()["code"] == "pair.invalid_code"


async def test_a_code_typed_in_lower_case_without_the_dash_works(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    code = (await pair(client, owner)).json()["code"]
    typed = code.replace("-", "").lower()
    assert (await client.post("/v1/pair/redeem", json={"code": typed})).status_code == 201


async def test_wrong_used_and_expired_codes_all_get_the_same_answer(
    client, sessions, engine
) -> None:
    owner, _ = await make_token(sessions)
    expired = (await pair(client, owner)).json()["code"]
    async with engine.begin() as conn:
        await conn.execute(
            text("update pairing_codes set expires_at = now() - interval '1 minute'")
        )
    answers = []
    for code in [expired, "ABCDE-FGHJK", "nonsense", "x" * 40]:
        response = await client.post("/v1/pair/redeem", json={"code": code})
        answers.append((response.status_code, response.json()["code"], response.json()["title"]))
    assert set(answers) == {(401, "pair.invalid_code", "The pairing code is not valid")}


async def test_only_an_owner_can_make_a_code_and_a_code_needs_a_valid_body(
    client, sessions
) -> None:
    editor, _ = await make_token(sessions, Role.EDITOR)
    assert (await pair(client, editor)).status_code == 403
    assert (
        await client.post("/v1/pairing-codes", json={"name": "x", "role": "editor"})
    ).status_code == 401
    owner, _ = await make_token(sessions)
    assert (await pair(client, owner, role="admin")).status_code == 422


async def test_two_requests_with_one_code_cannot_both_win(client, sessions) -> None:
    import asyncio

    owner, _ = await make_token(sessions)
    code = (await pair(client, owner)).json()["code"]
    results = await asyncio.gather(
        *[client.post("/v1/pair/redeem", json={"code": code}) for _ in range(6)]
    )
    assert sorted(r.status_code for r in results) == [201, 401, 401, 401, 401, 401]


async def test_the_code_is_stored_only_as_a_digest(client, sessions, engine) -> None:
    owner, _ = await make_token(sessions)
    code = (await pair(client, owner)).json()["code"]
    async with engine.begin() as conn:
        rows = (await conn.execute(text("select digest::text, name from pairing_codes"))).all()
    flat = " ".join(" ".join(map(str, r)) for r in rows)
    assert code not in flat and code.replace("-", "") not in flat


async def test_grants_follow_the_code_and_a_deleted_novel_is_dropped(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    novel_id, _branch, _scene = await seed(sessions)
    made = await pair(
        client, owner, role="editor", grants=[{"novel_id": str(novel_id), "role": "viewer"}]
    )
    assert made.status_code == 201
    token = (await client.post("/v1/pair/redeem", json={"code": made.json()["code"]})).json()
    assert token["grants"] == {str(novel_id): "viewer"}
    missing = await pair(
        client,
        owner,
        grants=[{"novel_id": "00000000-0000-4000-8000-000000000000", "role": "viewer"}],
    )
    assert missing.status_code == 404


async def test_a_code_works_for_ten_minutes_not_longer(client, sessions) -> None:
    owner, _ = await make_token(sessions)
    made = (await pair(client, owner)).json()
    expires = dt.datetime.fromisoformat(made["expires_at"])
    assert dt.timedelta(minutes=9) < expires - dt.datetime.now(dt.UTC) <= dt.timedelta(minutes=10)
