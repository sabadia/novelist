"""The real server and the real operator commands, as an operator would run them."""

import asyncio
import json
import os
import socket
import subprocess
import sys
from pathlib import Path

import httpx2
import pytest

from tests.integration.test_cli_slice import novelist

pytestmark = pytest.mark.integration
ROOT = Path(__file__).resolve().parents[2]


def free_port() -> int:
    with socket.socket() as sock:
        sock.bind(("127.0.0.1", 0))
        return sock.getsockname()[1]


async def test_the_operator_makes_a_token_and_the_served_api_accepts_then_refuses_it(
    database_url: str, engine
) -> None:
    env = {"NOVELIST_DATABASE_URL": database_url}
    code, owner = await novelist(env, "admin", "token", "create", "ops", "--role", "owner")
    assert code == 0 and owner.strip().startswith("nvl_"), owner
    owner = owner.strip()

    port = free_port()
    server = subprocess.Popen(  # noqa: ASYNC220, S603 - our own interpreter and arguments
        [sys.executable, "-c", "from novelist.cli import app; app()", "serve", "--port", str(port)],
        cwd=ROOT,
        env={**os.environ, "PYDANTIC_AI_NO_BANNER": "1", **env},
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    base = f"http://127.0.0.1:{port}"
    try:
        async with httpx2.AsyncClient(base_url=base, timeout=10) as http:
            for _ in range(60):  # wait for the server to listen
                try:
                    if (await http.get("/healthz")).status_code == 200:
                        break
                except httpx2.TransportError:
                    await asyncio.sleep(0.5)
            else:
                raise AssertionError("the server never came up")
            assert (await http.get("/readyz")).json() == {"status": "ready"}
            made = await http.post(
                "/v1/novels",
                json={"title": "Tide", "language": "en"},
                headers={"Authorization": f"Bearer {owner}"},
            )
            novel_id = made.json()["id"]
            code, out = await novelist(
                env, "admin", "token", "create", "app", "--role", "editor",
                "--novel", f"{novel_id}:viewer", "--json",
            )  # fmt: skip
            assert code == 0, out
            editor = json.loads(out)
            me = await http.get("/v1/me", headers={"Authorization": f"Bearer {owner}"})
            assert me.json()["role"] == "owner" and me.json()["adult_content"] is False
            code, out = await novelist(
                env, "admin", "token", "create", "adult", "--role", "owner", "--adult-content",
                "--json",
            )  # fmt: skip
            assert code == 0, out
            allowed = await http.get(
                "/v1/me", headers={"Authorization": f"Bearer {json.loads(out)['token']}"}
            )
            assert allowed.json()["adult_content"] is True  # no self-grant needed
            other = await http.get("/v1/me", headers={"Authorization": f"Bearer {editor['token']}"})
            assert other.json()["grants"] == {novel_id: "viewer"}

            code, listing = await novelist(env, "admin", "token", "list")
            assert code == 0 and "ops" in listing and "app" in listing and "nvl_" not in listing
            code, out = await novelist(env, "admin", "token", "revoke", editor["id"])
            assert code == 0, out
            gone = await http.get("/v1/me", headers={"Authorization": f"Bearer {editor['token']}"})
            assert gone.status_code == 401  # revoked in the database, refused by the running server
    finally:
        server.terminate()
        server.wait(15)


async def test_the_token_command_refuses_a_bad_grant_or_a_missing_novel(
    database_url: str, engine
) -> None:
    env = {"NOVELIST_DATABASE_URL": database_url}
    code, out = await novelist(env, "admin", "token", "create", "x", "--novel", "not-an-id")
    assert code == 2, out
    code, out = await novelist(
        env, "admin", "token", "create", "x", "--novel", "6ba7b810-9dad-11d1-80b4-00c04fd430c8"
    )
    assert code == 1 and "not found" in out
    code, out = await novelist(
        env, "admin", "token", "revoke", "6ba7b810-9dad-11d1-80b4-00c04fd430c8"
    )
    assert code == 1
    code, out = await novelist(env, "admin", "token", "revoke", "nope")
    assert code == 2
