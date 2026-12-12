"""The M3 foundation claim: a worker killed between two model calls resumes without re-reserving.

A real PostgreSQL holds both the spend ledger and DBOS's workflow state. Two worker processes run
the same workflow: the first is killed after its first model call, the second recovers it.
"""

import os
import subprocess
import sys
import uuid
from pathlib import Path

import pytest
from sqlalchemy import select

from novelist.adapters.db.models import UsageEntryRow
from tests.integration.test_usage_ledger import seed

pytestmark = pytest.mark.integration
ROOT = Path(__file__).resolve().parents[2]


def worker(mode: str, env: dict[str, str]) -> subprocess.CompletedProcess[str]:
    return subprocess.run(  # noqa: S603
        [sys.executable, "-m", "tests.support.durable_worker", mode],
        cwd=ROOT,
        env={**os.environ, "PYDANTIC_AI_NO_BANNER": "1", **env},
        capture_output=True,
        text=True,
        timeout=120,
        check=False,
    )


async def test_a_killed_worker_resumes_and_spend_is_not_reserved_twice(
    sessions, database_url: str
) -> None:
    novel, job, _ = await seed(sessions, novel_cap="5", job_cap="5")
    plain = database_url.replace("postgresql+asyncpg://", "postgresql://")
    dbos_db = f"{plain.rsplit('/', 1)[0]}/dbos_{uuid.uuid4().hex[:8]}"
    env = {
        "WORKER_LEDGER_URL": database_url,
        "WORKER_DBOS_URL": dbos_db,
        "WORKER_NOVEL": novel,
        "WORKER_JOB": job,
    }
    crashed = worker("crash", env)
    assert crashed.returncode == 1, crashed.stderr[-800:]

    recovered = worker("recover", env)
    assert recovered.returncode == 0, recovered.stderr[-800:]
    assert "result: ['Rain ended.', 'Rain ended.']" in recovered.stdout

    async with sessions() as session:
        rows = (
            await session.scalars(select(UsageEntryRow).where(UsageEntryRow.job_id == job))
        ).all()
    # One reservation per model call, each settled: the first call was not repeated on recovery.
    assert len(rows) == 2 and all(row.usd_settled is not None for row in rows)
