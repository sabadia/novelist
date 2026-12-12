"""The vertical slice through the real CLI and a real worker, with scripted models.

Every step is a separate ``novelist`` process, as a person would run them.
"""

import asyncio
import os
import sys
import uuid
from pathlib import Path

import pytest

from tests.integration.test_durable_pipeline import start_worker

pytestmark = pytest.mark.integration
ROOT = Path(__file__).resolve().parents[2]


async def novelist(env: dict[str, str], *args: str) -> tuple[int, str]:
    process = await asyncio.create_subprocess_exec(
        sys.executable,
        "-c",
        "from novelist.cli import app; app()",
        *args,
        cwd=ROOT,
        env={**os.environ, "PYDANTIC_AI_NO_BANNER": "1", **env},
        stdout=asyncio.subprocess.PIPE,
        stderr=asyncio.subprocess.PIPE,
    )
    out, err = await asyncio.wait_for(process.communicate(), 180)
    return process.returncode or 0, (out + err).decode()


async def test_create_setup_generate_export_and_cost_through_the_cli(database_url: str) -> None:
    plain = database_url.replace("postgresql+asyncpg://", "postgresql://")
    dbos_db = f"{plain.rsplit('/', 1)[0]}/dbos_{uuid.uuid4().hex[:8]}"
    env = {
        "NOVELIST_DATABASE_URL": database_url,
        "NOVELIST_DBOS_DATABASE_URL": dbos_db,
        "WORKER_LEDGER_URL": database_url,
        "WORKER_DBOS_URL": dbos_db,
    }
    worker = start_worker(env)
    try:
        code, out = await novelist(env, "novel", "create", "--title", "Tide", "--language", "en")
        assert code == 0, out
        novel_id = out.strip().splitlines()[-1]

        code, out = await novelist(env, "novel", "setup", novel_id, "--brief", "A ferry clerk.")
        assert code == 0, out
        setup_job = out.splitlines()[0]
        code, out = await novelist(env, "job", "watch", setup_job, "--timeout", "90")
        assert code == 0 and "status: succeeded" in out, out

        code, out = await novelist(env, "novel", "generate", novel_id)
        assert code == 0, out
        generate_job = out.splitlines()[0]
        code, out = await novelist(env, "job", "watch", generate_job, "--timeout", "120")
        assert code == 0 and out.count("scene.committed") == 4, out

        code, out = await novelist(env, "novel", "export", novel_id)
        assert code == 0 and out.startswith("# Tide") and "Mara walked to the harbor" in out
        assert "## 1. Chapter 1" in out and "## 2. Chapter 2" in out

        code, out = await novelist(env, "novel", "cost", novel_id, "--json")
        assert code == 0 and '"words"' in out and '"calls": 4' in out, out

        code, out = await novelist(env, "job", "show", generate_job, "--json")
        assert code == 0 and '"status": "succeeded"' in out
        code, out = await novelist(env, "job", "show", str(uuid.uuid4()))
        assert code == 1  # an unknown job is a failure, not a crash
        code, out = await novelist(env, "job", "show", "not-an-id")
        assert code == 2 and "SELECT" not in out  # a bad id is rejected before any query
        code, out = await novelist(env, "novel", "create", "--title", "X", "--language", "fr")
        assert code == 2  # input validation
    finally:
        worker.terminate()
        worker.wait(10)
