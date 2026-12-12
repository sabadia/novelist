"""Opt-in end-to-end check of the whole model stack against a real gateway and a real ledger.

    set -a; . ./.env; set +a
    NOVELIST_LIVE_MODELS_FILE=models.toml uv run pytest tests/integration/test_live_models.py

It makes one tiny request to the file's economy tier (a few cents at most) and a second that the
budget must refuse before any request is sent.
"""

import os
from pathlib import Path

import pytest
from sqlalchemy import select

from novelist.adapters.db.models import UsageEntryRow
from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.metered_model import metered_chain
from novelist.adapters.model_config import load_registry
from novelist.agents.roles import Summary, role_agent
from novelist.application.routing import Role
from novelist.application.spend import BudgetExceededError
from tests.integration.test_usage_ledger import seed

pytestmark = pytest.mark.integration

FILE = os.environ.get("NOVELIST_LIVE_MODELS_FILE")
needs_live = pytest.mark.skipif(not FILE, reason="set NOVELIST_LIVE_MODELS_FILE to run")
TEXT = "Rain fell on the harbour all night. By morning the ferry had not come."


@needs_live
async def test_a_real_request_reserves_then_settles_from_reported_usage(sessions) -> None:
    assert FILE
    novel, job, _ = await seed(sessions, novel_cap="1", job_cap="0.50")
    chain = metered_chain(
        load_registry(Path(FILE), os.environ),
        Role.SUMMARIZER,
        "en",
        ledger=UsageLedger(sessions),
        novel_id=novel,
        job_id=job,
    )
    result = await role_agent(Role.SUMMARIZER, "en").run(f"Summarize: {TEXT}", model=chain)
    assert isinstance(result.output, Summary) and result.output.summary
    async with sessions() as session:
        rows = (
            await session.scalars(select(UsageEntryRow).where(UsageEntryRow.job_id == job))
        ).all()
    assert len(rows) == 1
    row = rows[0]
    assert row.usd_settled is not None and 0 < row.usd_settled < row.usd_reserved
    assert (row.input_tokens or 0) > 0 and (row.output_tokens or 0) > 0
    # The ledger holds metadata only: no prose from the prompt or the answer.
    assert TEXT not in repr(vars(row)) and result.output.summary not in repr(vars(row))


@needs_live
async def test_a_cap_below_the_ceiling_refuses_before_any_request(sessions) -> None:
    assert FILE
    novel, job, _ = await seed(sessions, novel_cap="1", job_cap="0.000001")
    chain = metered_chain(
        load_registry(Path(FILE), os.environ),
        Role.SUMMARIZER,
        "en",
        ledger=UsageLedger(sessions),
        novel_id=novel,
        job_id=job,
    )
    with pytest.raises(BudgetExceededError):
        await role_agent(Role.SUMMARIZER, "en").run(f"Summarize: {TEXT}", model=chain)
    async with sessions() as session:
        assert (
            await session.scalar(select(UsageEntryRow.id).where(UsageEntryRow.job_id == job))
            is None
        )
