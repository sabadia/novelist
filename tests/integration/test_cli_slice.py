"""The command line as a person uses it: every step a separate `novelist` process talking to a real
server, which hands work to a real worker (with scripted models)."""

import asyncio
import json
import os
import socket
import subprocess
import sys
import uuid
from pathlib import Path

import httpx2
import pytest

from tests.integration.test_durable_pipeline import start_worker

pytestmark = pytest.mark.integration
ROOT = Path(__file__).resolve().parents[2]


async def novelist(env: dict[str, str], *args: str, stdin: str | None = None) -> tuple[int, str]:
    process = await asyncio.create_subprocess_exec(
        sys.executable,
        "-c",
        "from novelist.cli import app; app()",
        *args,
        cwd=ROOT,
        env={**os.environ, "PYDANTIC_AI_NO_BANNER": "1", **env},
        stdin=asyncio.subprocess.PIPE if stdin is not None else asyncio.subprocess.DEVNULL,
        stdout=asyncio.subprocess.PIPE,
        stderr=asyncio.subprocess.STDOUT,
    )
    out, _ = await asyncio.wait_for(
        process.communicate(stdin.encode() if stdin is not None else None), 180
    )
    return process.returncode or 0, out.decode()


def free_port() -> int:
    with socket.socket() as sock:
        sock.bind(("127.0.0.1", 0))
        return sock.getsockname()[1]


async def test_the_whole_cli_against_a_served_api_and_a_worker(
    database_url: str, engine, tmp_path
) -> None:
    plain = database_url.replace("postgresql+asyncpg://", "postgresql://")
    dbos_db = f"{plain.rsplit('/', 1)[0]}/dbos_{uuid.uuid4().hex[:8]}"
    server_env = {
        "NOVELIST_DATABASE_URL": database_url,
        "NOVELIST_DBOS_DATABASE_URL": dbos_db,
        "WORKER_LEDGER_URL": database_url,
        "WORKER_DBOS_URL": dbos_db,
        "NOVELIST_CONFIG_DIR": str(tmp_path / "cfg"),  # never the real user's credentials
    }
    worker = start_worker(server_env)
    code, owner = await novelist(server_env, "admin", "token", "create", "ops", "--role", "owner")
    assert code == 0 and owner.strip().startswith("nvl_"), owner
    owner = owner.strip()
    port = free_port()
    server = subprocess.Popen(  # noqa: ASYNC220, S603 - our own interpreter and arguments
        [sys.executable, "-c", "from novelist.cli import app; app()", "serve", "--port", str(port)],
        cwd=ROOT,
        env={**os.environ, "PYDANTIC_AI_NO_BANNER": "1", **server_env},
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    base = f"http://127.0.0.1:{port}"
    client_env = {"NOVELIST_CONFIG_DIR": str(tmp_path / "cfg"), "NOVELIST_API_URL": base}
    as_owner = {**client_env, "NOVELIST_API_TOKEN": owner}

    async def cli(*args: str, env: dict[str, str] | None = None, stdin: str | None = None):
        return await novelist(env or as_owner, *args, stdin=stdin)

    try:
        async with httpx2.AsyncClient(timeout=5) as http:
            for _ in range(60):
                try:
                    if (await http.get(f"{base}/healthz")).status_code == 200:
                        break
                except httpx2.TransportError:
                    await asyncio.sleep(0.5)
            else:
                raise AssertionError("the server never came up")

        # No token, then a token that is saved with `login` and never shown.
        code, out = await cli("whoami", env=client_env)
        assert code == 3 and "novelist login" in out
        code, out = await cli("health", "ready", env=client_env)  # health needs no token
        assert code == 0 and "ready" in out
        code, out = await cli("login", "--url", base, env=client_env, stdin=owner + "\n")
        assert code == 0 and owner not in out
        code, out = await cli("whoami", "--json", env=client_env)
        assert code == 0 and json.loads(out)["role"] == "owner" and owner not in out

        # Create, set up, generate, and follow the jobs.
        code, out = await cli("novel", "create", "--title", "Tide", "--language", "en", "--json")
        assert code == 0, out
        novel_id = json.loads(out)["id"]
        code, out = await cli("novel", "setup", novel_id, "--brief", "A ferry clerk.")
        assert code == 0, out
        setup_job = out.splitlines()[0]
        code, out = await cli("job", "watch", setup_job, "--timeout", "90")
        assert code == 0 and "status: succeeded" in out, out

        code, out = await cli("novel", "generate", novel_id)
        assert code == 0, out
        generate_job = out.splitlines()[0]
        code, out = await cli("job", "watch", generate_job, "--timeout", "120")
        assert code == 0 and out.count("scene.committed") == 4, out
        code, out = await cli("job", "stream", generate_job)  # the same events, over SSE
        assert code == 0 and out.count("scene.committed") == 4 and "status: succeeded" in out, out
        code, out = await cli("job", "events", generate_job, "--json")
        assert code == 0 and json.loads(out)["status"] == "succeeded"

        code, out = await cli("novel", "export", novel_id)
        assert code == 0 and out.startswith("# Tide") and "Mara walked to the harbor" in out
        assert "## 1. Chapter 1" in out and "## 2. Chapter 2" in out
        epub, docx = tmp_path / "t.epub", tmp_path / "t.docx"
        code, out = await cli("novel", "export", novel_id, "--format", "epub", "--out", str(epub))
        assert code == 0 and epub.read_bytes()[:2] == b"PK", out
        code, out = await cli("novel", "export", novel_id, "--format", "docx", "--out", str(docx))
        assert code == 0 and docx.read_bytes()[:2] == b"PK", out
        assert (await cli("novel", "export", novel_id, "--format", "epub"))[0] == 2  # needs --out
        code, out = await cli("export", "list", novel_id, "--json")
        assert code == 0 and {e["format"] for e in json.loads(out)["items"]} >= {"epub", "docx"}
        code, out = await cli("novel", "usage", novel_id, "--json")
        assert code == 0, out
        usage = json.loads(out)
        assert any(r["calls"] == 4 for r in usage["roles"]) and usage["words"] > 0
        code, out = await cli("job", "show", generate_job, "--json")
        assert code == 0 and json.loads(out)["status"] == "succeeded"

        # Exit codes: 1 not found, 2 bad input, 3 access, 4 conflict.
        assert (await cli("job", "show", str(uuid.uuid4())))[0] == 1
        code, out = await cli("job", "show", "not-an-id")
        assert code == 2 and "SELECT" not in out
        assert (await cli("novel", "create", "--title", "X", "--language", "fr"))[0] == 2

        # The story bible, with versions: a stale edit is a conflict.
        code, out = await cli(
            "entity", "add", novel_id, "--kind", "character", "--name", "Mara", "--json"
        )
        entity = json.loads(out)["id"]
        code, out = await cli(
            "entity", "edit", novel_id, entity, "--description", "A keeper", "--json"
        )
        assert code == 0 and json.loads(out)["version"] == 2
        code, out = await cli(
            "entity", "edit", novel_id, entity, "--description", "stale", "--if-match", "1"
        )
        assert code == 4 and "current version: 2" in out
        code, out = await cli("rules", "set", novel_id, "--item", "The ferry stops at dusk.")
        assert code == 0
        assert "The ferry stops at dusk." in (await cli("rules", "show", novel_id))[1]
        code, out = await cli("thread", "add", novel_id, "--text", "Who wrote it?", "--json")
        thread = json.loads(out)["id"]
        assert (await cli("thread", "resolve", novel_id, thread, "--at", "3"))[0] == 0
        assert (await cli("thread", "delete", novel_id, thread))[0] == 0
        assert (await cli("entity", "delete", novel_id, entity))[0] == 0

        # The manuscript: write prose by hand as a revision, diff it, search canon.
        code, out = await cli("novel", "outline", novel_id, "--json")
        scene_id = json.loads(out)["chapters"][0]["scenes"][0]["id"]
        code, out = await cli(
            "text", "write", novel_id, scene_id, "--file", "-", "--json", stdin="Mara rowed home.\n"
        )
        assert code == 0, out
        first_revision = json.loads(out)["id"]
        code, out = await cli(
            "text",
            "write",
            novel_id,
            scene_id,
            "--file",
            "-",
            "--json",
            stdin="Mara rowed home at dawn.\n",
        )
        assert code == 0
        second_revision = json.loads(out)["id"]
        assert (await cli("text", "show", novel_id, scene_id))[
            1
        ].strip() == "Mara rowed home at dawn."
        code, out = await cli("revision", "diff", novel_id, scene_id, second_revision, "--json")
        assert code == 0 and json.loads(out)["words_added"] >= 1
        assert first_revision != second_revision
        assert (await cli("canon", "search", novel_id, "--limit", "5"))[0] == 0

        # Settings and a read-only token.
        code, out = await cli(
            "novel", "set", novel_id, "--budget", "5", "--tier", "novelist=economy", "--json"
        )
        assert code == 0 and json.loads(out)["role_tiers"] == {"novelist": "economy"}
        code, out = await cli(
            "token",
            "create",
            "reader",
            "--role",
            "viewer",
            "--novel",
            f"{novel_id}:viewer",
            "--json",
        )
        assert code == 0, out
        viewer = json.loads(out)["token"]
        as_viewer = {**client_env, "NOVELIST_API_TOKEN": viewer}
        assert (await cli("novel", "show", novel_id, env=as_viewer))[0] == 0
        code, out = await cli("novel", "edit", novel_id, "--title", "No", env=as_viewer)
        assert code == 3 and viewer not in out
        assert (await cli("models", env=as_viewer))[0] == 3

        # A retried submission with the same key is the same job.
        code, out = await cli("novel", "create", "--title", "Twin", "--json")
        twin = json.loads(out)["id"]
        args = ("novel", "setup", twin, "--brief", "x", "--idempotency-key", "same-1", "--json")
        first, second = await cli(*args), await cli(*args)
        assert (
            first[0] == second[0] == 0 and json.loads(first[1])["id"] == json.loads(second[1])["id"]
        )
        # (Deleting a novel whose job is still running is a conflict; the API tests cover that.)
        assert (await cli("job", "watch", json.loads(first[1])["id"], "--timeout", "60"))[0] == 0
        assert (await cli("novel", "delete", twin, "--yes"))[0] == 0
    finally:
        server.terminate()
        server.wait(15)
        worker.terminate()
        worker.wait(10)
