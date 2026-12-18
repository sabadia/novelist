"""OAuth sign-in for the web connectors: a chat signs a person in and gets an agent token.

The test is the chat: it discovers the server, registers itself, sends the person to the consent
page, swaps the code for a token with PKCE, and calls ``/mcp`` with it.
"""

import base64
import hashlib
import re
import secrets
from urllib.parse import parse_qs, urlsplit

import httpx2
import pytest

from novelist.api.app import create_app
from novelist.config import Settings
from novelist.domain.auth import Role
from tests.integration.test_agent_boundary import make_token
from tests.integration.test_database import seed

pytestmark = pytest.mark.integration

PUBLIC = "https://novelist.test"
REDIRECT = "https://chat.example/callback"
MCP_HEADERS = {"Content-Type": "application/json", "Accept": "application/json, text/event-stream"}


@pytest.fixture
async def app(engine):
    return create_app(Settings(public_url=PUBLIC), engine=engine)


@pytest.fixture
async def client(app):
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as c:
        yield c
    await app.state.mcp.aclose()


def challenge_of(verifier: str) -> str:
    digest = hashlib.sha256(verifier.encode()).digest()
    return base64.urlsafe_b64encode(digest).rstrip(b"=").decode()


async def register(client) -> str:
    made = await client.post(
        "/register",
        json={
            "client_name": "Test chat",
            "redirect_uris": [REDIRECT],
            "grant_types": ["authorization_code", "refresh_token"],
            "response_types": ["code"],
            "token_endpoint_auth_method": "none",
        },
    )
    assert made.status_code == 201, made.text
    return made.json()["client_id"]


async def start(client, client_id: str, verifier: str, state: str = "st-1"):
    """The chat sends the person to /authorize, which sends them to the consent page."""
    response = await client.get(
        "/authorize",
        params={
            "response_type": "code",
            "client_id": client_id,
            "redirect_uri": REDIRECT,
            "code_challenge": challenge_of(verifier),
            "code_challenge_method": "S256",
            "state": state,
            "scope": "novelist",
        },
    )
    assert response.status_code == 302, response.text
    where = urlsplit(response.headers["location"])
    assert f"{where.scheme}://{where.netloc}" == PUBLIC and where.path == "/oauth/consent"
    return parse_qs(where.query)["request"][0]


async def sign_in(client, owner_token: str, request: str):
    return await client.post(
        "/oauth/consent", data={"request": request, "owner_token": owner_token}
    )


def field(page: str, name: str) -> str:
    found = re.search(rf"name={name} value='([^']+)'", page)
    assert found, page
    return found.group(1)


async def approve(client, request: str, ticket: str, *, novels=(), decision="allow"):
    return await client.post(
        "/oauth/consent/approve",
        data={"request": request, "ticket": ticket, "novel": list(novels), "decision": decision},
    )


async def get_code(client, owner_token, client_id, verifier, novels=()):
    request = await start(client, client_id, verifier)
    page = await sign_in(client, owner_token, request)
    assert page.status_code == 200, page.text
    done = await approve(client, request, field(page.text, "ticket"), novels=novels)
    assert done.status_code == 302
    back = urlsplit(done.headers["location"])
    assert f"{back.scheme}://{back.netloc}{back.path}" == REDIRECT
    query = parse_qs(back.query)
    assert query["state"] == ["st-1"]
    return query["code"][0]


async def exchange(client, client_id: str, code: str, verifier: str):
    return await client.post(
        "/token",
        data={
            "grant_type": "authorization_code",
            "code": code,
            "redirect_uri": REDIRECT,
            "client_id": client_id,
            "code_verifier": verifier,
        },
    )


async def tool(client, token: str, name: str, arguments: dict | None = None):
    response = await client.post(
        "/mcp",
        json={
            "jsonrpc": "2.0",
            "id": 1,
            "method": "tools/call",
            "params": {"name": name, "arguments": arguments or {}},
        },
        headers={**MCP_HEADERS, "Authorization": f"Bearer {token}"},
    )
    assert response.status_code == 200, response.text
    return response.json()["result"]


async def test_the_server_describes_how_to_sign_in(client) -> None:
    resource = (await client.get("/.well-known/oauth-protected-resource/mcp")).json()
    assert resource["resource"] == f"{PUBLIC}/mcp" and resource["authorization_servers"] == [PUBLIC]
    plain = (await client.get("/.well-known/oauth-protected-resource")).json()
    assert plain == resource
    server = (await client.get("/.well-known/oauth-authorization-server")).json()
    assert server["authorization_endpoint"] == f"{PUBLIC}/authorize"
    assert server["token_endpoint"] == f"{PUBLIC}/token"
    assert server["registration_endpoint"] == f"{PUBLIC}/register"
    assert server["code_challenge_methods_supported"] == ["S256"]
    refused = await client.post("/mcp", json={}, headers=MCP_HEADERS)
    assert refused.status_code == 401
    assert (
        f'resource_metadata="{PUBLIC}/.well-known/oauth-protected-resource/mcp"'
        in (refused.headers["www-authenticate"])
    )


async def test_a_chat_is_signed_in_and_gets_an_agent_token_that_reaches_only_what_was_chosen(
    client, sessions
) -> None:
    owner, _ = await make_token(sessions, agent=False)
    owner_token = owner["Authorization"].removeprefix("Bearer ")
    chosen, _, _ = await seed(sessions)
    other, _, _ = await seed(sessions)
    client_id, verifier = await register(client), secrets.token_urlsafe(48)

    code = await get_code(client, owner_token, client_id, verifier, novels=[chosen])
    token = await exchange(client, client_id, code, verifier)
    assert token.status_code == 200, token.text
    body = token.json()
    assert body["token_type"].lower() == "bearer" and body["expires_in"] == 3600
    access = body["access_token"]

    who = (await tool(client, access, "novelist_whoami"))["structuredContent"]
    assert who["agent"] is True and who["role"] == "editor" and list(who["grants"]) == [chosen]
    listed = (await tool(client, access, "novelist_list_novels"))["structuredContent"]
    assert {n["id"] for n in listed["items"]} == {chosen} and other not in str(listed)

    # The chat holds an agent token: Novelist's own agents are out of its reach.
    refused = await client.post(
        f"/v1/novels/{chosen}/jobs/generate",
        json={},
        headers={"Authorization": f"Bearer {access}"},
    )
    assert refused.status_code == 403 and refused.json()["code"] == "auth.agent_forbidden"

    # A code works once, and only with the verifier the chat started with.
    again = await exchange(client, client_id, code, verifier)
    assert again.status_code == 400 and again.json()["error"] == "invalid_grant"


async def test_a_wrong_verifier_gets_no_token(client, sessions) -> None:
    owner, _ = await make_token(sessions, agent=False)
    client_id, verifier = await register(client), secrets.token_urlsafe(48)
    code = await get_code(
        client, owner["Authorization"].removeprefix("Bearer "), client_id, verifier
    )
    wrong = await exchange(client, client_id, code, secrets.token_urlsafe(48))
    assert wrong.status_code == 400


async def test_only_a_persons_owner_token_can_approve(client, sessions) -> None:
    editor, _ = await make_token(sessions, agent=False, role=Role.EDITOR)
    agent, _ = await make_token(sessions, agent=True)
    client_id, verifier = await register(client), secrets.token_urlsafe(48)
    request = await start(client, client_id, verifier)
    for token in (editor, agent, {"Authorization": "Bearer nvl_" + "x" * 40}):
        page = await sign_in(client, token["Authorization"].removeprefix("Bearer "), request)
        assert page.status_code == 401 and "not an owner token" in page.text
    # a ticket from one request cannot finish another
    owner, _ = await make_token(sessions, agent=False)
    other_request = await start(client, client_id, verifier)
    page = await sign_in(client, owner["Authorization"].removeprefix("Bearer "), request)
    mixed = await approve(client, other_request, field(page.text, "ticket"))
    assert mixed.status_code == 400


async def test_cancelling_sends_the_chat_back_with_an_error(client, sessions) -> None:
    owner, _ = await make_token(sessions, agent=False)
    client_id, verifier = await register(client), secrets.token_urlsafe(48)
    request = await start(client, client_id, verifier)
    page = await sign_in(client, owner["Authorization"].removeprefix("Bearer "), request)
    done = await approve(client, request, field(page.text, "ticket"), decision="deny")
    query = parse_qs(urlsplit(done.headers["location"]).query)
    assert (
        done.status_code == 302
        and query["error"] == ["access_denied"]
        and query["state"] == ["st-1"]
    )


async def test_a_refresh_token_makes_a_new_token_that_keeps_what_the_chat_made(
    client, sessions
) -> None:
    owner, _ = await make_token(sessions, agent=False)
    client_id, verifier = await register(client), secrets.token_urlsafe(48)
    code = await get_code(
        client, owner["Authorization"].removeprefix("Bearer "), client_id, verifier
    )
    first = (await exchange(client, client_id, code, verifier)).json()
    made = (
        await tool(
            client,
            first["access_token"],
            "novelist_create_novel",
            {"title": "Made by the chat", "language": "en"},
        )
    )["structuredContent"]["id"]

    refreshed = await client.post(
        "/token",
        data={
            "grant_type": "refresh_token",
            "refresh_token": first["refresh_token"],
            "client_id": client_id,
        },
    )
    assert refreshed.status_code == 200, refreshed.text
    second = refreshed.json()
    listed = (await tool(client, second["access_token"], "novelist_list_novels"))[
        "structuredContent"
    ]
    assert {n["id"] for n in listed["items"]} == {made}  # the novel it made is still its own

    old = await client.post(
        "/mcp", json={}, headers={**MCP_HEADERS, "Authorization": f"Bearer {first['access_token']}"}
    )
    assert old.status_code == 401  # the old access token was revoked
    reused = await client.post(
        "/token",
        data={
            "grant_type": "refresh_token",
            "refresh_token": first["refresh_token"],
            "client_id": client_id,
        },
    )
    assert reused.status_code == 400  # a refresh token works once

    revoked = await client.post(
        "/revoke",
        data={"token": second["access_token"], "client_id": client_id, "client_secret": ""},
    )
    assert revoked.status_code == 200
    after = await client.post(
        "/mcp",
        json={},
        headers={**MCP_HEADERS, "Authorization": f"Bearer {second['access_token']}"},
    )
    assert after.status_code == 401


async def test_without_a_public_address_there_is_no_sign_in(engine) -> None:
    app = create_app(Settings(), engine=engine)
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as client:
        for path in ("/.well-known/oauth-authorization-server", "/authorize", "/oauth/consent"):
            assert (await client.get(path)).status_code == 404
        assert (await client.post("/register", json={})).status_code == 404
        refused = await client.post("/mcp", json={}, headers=MCP_HEADERS)
        assert refused.headers["www-authenticate"] == "Bearer"
    await app.state.mcp.aclose()


async def test_the_app_starts_when_it_makes_its_own_database_connection() -> None:
    """`novelist serve` builds the app before its database exists; the sign-in must not need it."""
    app = create_app(Settings(public_url=PUBLIC))
    assert any(getattr(r, "path", "") == "/authorize" for r in app.router.routes)
