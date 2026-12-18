import asyncio
from decimal import Decimal

import pytest
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from novelist.adapters.db.models import JobEventRow, JobRow, NovelRow, UsageEntryRow
from novelist.adapters.db.usage import UsageLedger
from novelist.application.ports import NotFoundError
from novelist.application.spend import PAUSED_FOR_BUDGET, BudgetExceededError
from novelist.domain.ids import new_id

pytestmark = pytest.mark.integration


async def seed(
    sessions: async_sessionmaker[AsyncSession],
    *,
    novel_cap: str | None = "1",
    job_cap: str | None = "0.40",
) -> tuple[str, str, str]:
    novel, first, second = new_id(), new_id(), new_id()
    async with sessions.begin() as session:
        session.add(
            NovelRow(
                id=novel,
                title="Synthetic",
                language="en",
                usd_budget=Decimal(novel_cap) if novel_cap else None,
            )
        )
        await session.flush()
        session.add_all(
            [
                JobRow(
                    id=job,
                    novel_id=novel,
                    kind="draft",
                    status="running",
                    usd_budget=Decimal(job_cap) if job_cap else None,
                )
                for job in (first, second)
            ]
        )
    return novel, first, second


async def reserve(ledger: UsageLedger, novel: str, job: str, amount: str) -> str:
    return await ledger.reserve(
        novel, job, role="novelist", model="test", upper_usd=Decimal(amount)
    )


async def test_unsettled_attempt_counts_at_job_cap_and_pauses_once(sessions) -> None:
    novel, job, _ = await seed(sessions)
    ledger = UsageLedger(sessions)
    first = await reserve(ledger, novel, job, "0.3999991")
    for _ in range(2):
        with pytest.raises(BudgetExceededError):
            await reserve(ledger, novel, job, "0.0000001")
    async with sessions() as session:
        row = await session.get(UsageEntryRow, first)
        assert row is not None
        assert row.usd_reserved == Decimal("0.40") and row.usd_settled is None
        assert (
            await session.scalar(select(JobRow.status).where(JobRow.id == job))
        ) == PAUSED_FOR_BUDGET
        assert (
            await session.scalars(select(JobEventRow.type).where(JobEventRow.job_id == job))
        ).all() == [PAUSED_FOR_BUDGET]


async def test_settlement_releases_budget_and_is_idempotent(sessions) -> None:
    novel, job, _ = await seed(sessions)
    ledger = UsageLedger(sessions)
    first = await reserve(ledger, novel, job, "0.30")
    for _ in range(2):
        await ledger.settle(first, actual_usd=Decimal("0.10"), input_tokens=12, output_tokens=8)
    await reserve(ledger, novel, job, "0.30")
    with pytest.raises(ValueError, match="different settlement"):
        await ledger.settle(first, actual_usd=Decimal("0"), input_tokens=12, output_tokens=8)


async def test_concurrent_jobs_cannot_both_reserve_against_same_novel_cap(sessions) -> None:
    novel, first, second = await seed(sessions, novel_cap="0.40", job_cap=None)
    ledger = UsageLedger(sessions)
    outcomes = await asyncio.gather(
        reserve(ledger, novel, first, "0.25"),
        reserve(ledger, novel, second, "0.25"),
        return_exceptions=True,
    )
    assert sum(isinstance(x, str) for x in outcomes) == 1
    assert sum(isinstance(x, BudgetExceededError) for x in outcomes) == 1


async def test_jobs_cannot_charge_another_novel_or_reserve_invalid_amounts(sessions) -> None:
    novel, _, _ = await seed(sessions)
    _, job, _ = await seed(sessions)
    ledger = UsageLedger(sessions)
    with pytest.raises(NotFoundError):
        await reserve(ledger, novel, job, "0.25")
    for amount in ("NaN", "Infinity", "-0.005"):
        with pytest.raises(ValueError, match="USD amount"):
            await reserve(ledger, novel, job, amount)


async def test_a_call_with_no_job_is_charged_to_the_novel_and_stopped_by_its_cap(sessions) -> None:
    """An outside agent's safety check has no job: the novel's cap alone applies; no job pauses."""
    novel, job, _ = await seed(sessions, novel_cap="1", job_cap="0.40")
    ledger = UsageLedger(sessions)
    attempt = await ledger.reserve(
        novel, None, role="classifier", model="test", upper_usd=Decimal("0.60")
    )
    async with sessions() as session:
        row = await session.get(UsageEntryRow, attempt)
        assert row is not None and row.job_id is None and row.usd_reserved == Decimal("0.60")
    with pytest.raises(BudgetExceededError):  # 0.60 + 0.50 passes the novel's cap of 1
        await ledger.reserve(
            novel, None, role="classifier", model="test", upper_usd=Decimal("0.50")
        )
    async with sessions() as session:
        assert (await session.scalar(select(JobRow.status).where(JobRow.id == job))) == "running"
