"""Durable reservations. An unset settlement keeps the full reservation charged."""

from decimal import Decimal

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from novelist.adapters.db.models import JobEventRow, JobRow, NovelRow, UsageEntryRow
from novelist.application.ports import NotFoundError
from novelist.application.spend import PAUSED_FOR_BUDGET, BudgetExceededError, usd
from novelist.domain.ids import new_id


class UsageLedger:
    def __init__(self, sessions: async_sessionmaker[AsyncSession]) -> None:
        self._sessions = sessions

    async def reserve(
        self, novel_id: str, job_id: str | None, *, role: str, model: str, upper_usd: Decimal
    ) -> str:
        """Commit the reservation before I/O. Caller supplies a worst-case cost for one attempt.

        Without a job (an outside agent's safety check) only the novel's cap applies, and nothing
        pauses: the call is refused."""
        amount = usd(upper_usd)
        attempt_id = new_id()
        blocked = False
        async with self._sessions.begin() as session:
            # Lock the novel before the job. Serializes all reservations against a shared cap.
            novel = await session.scalar(
                select(NovelRow).where(NovelRow.id == novel_id).with_for_update()
            )
            if novel is None:
                raise NotFoundError("Novel not found.")
            job = None
            if job_id is not None:
                job = await session.scalar(
                    select(JobRow)
                    .where(JobRow.id == job_id, JobRow.novel_id == novel_id)
                    .with_for_update()
                )
                if job is None:
                    raise NotFoundError("Job not found in novel.")
                if job.status not in {"queued", "running", PAUSED_FOR_BUDGET}:
                    raise ValueError("Job cannot reserve model spend in its current state.")
            cost = func.coalesce(UsageEntryRow.usd_settled, UsageEntryRow.usd_reserved)
            novel_total, job_total = (
                await session.execute(
                    select(
                        func.coalesce(func.sum(cost), 0),
                        func.coalesce(func.sum(cost).filter(UsageEntryRow.job_id == job_id), 0),
                    ).where(UsageEntryRow.novel_id == novel_id)
                )
            ).one()
            blocked = novel.usd_budget is not None and novel_total + amount > novel.usd_budget
            if job is not None:
                blocked = (
                    blocked
                    or (job.usd_budget is not None and job_total + amount > job.usd_budget)
                    or job.status == PAUSED_FOR_BUDGET
                )
            if blocked:
                if job is not None and job.status != PAUSED_FOR_BUDGET:
                    job.status = PAUSED_FOR_BUDGET
                    session.add(JobEventRow(job_id=job_id, type=PAUSED_FOR_BUDGET))
            else:
                session.add(
                    UsageEntryRow(
                        id=attempt_id,
                        novel_id=novel_id,
                        job_id=job_id,
                        role=role,
                        model=model,
                        usd_reserved=amount,
                    )
                )
        if blocked:
            raise BudgetExceededError()
        return attempt_id

    async def settle(
        self, attempt_id: str, *, actual_usd: Decimal, input_tokens: int, output_tokens: int
    ) -> None:
        """Settle only known costs. Replaying the same settlement is safe."""
        actual = usd(actual_usd)
        if not 0 <= input_tokens < 2**31 or not 0 <= output_tokens < 2**31:
            raise ValueError("Token count is outside the supported range.")
        async with self._sessions.begin() as session:
            # Use the same lock as reservation so changed effective costs cannot race the cap check.
            novel_id = await session.scalar(
                select(UsageEntryRow.novel_id).where(UsageEntryRow.id == attempt_id)
            )
            if novel_id is None:
                raise NotFoundError("Usage attempt not found.")
            await session.scalar(
                select(NovelRow.id).where(NovelRow.id == novel_id).with_for_update()
            )
            row = await session.get(UsageEntryRow, attempt_id, with_for_update=True)
            if row is None:
                raise NotFoundError("Usage attempt not found.")
            if row.usd_settled is not None:
                if (row.usd_settled, row.input_tokens, row.output_tokens) != (
                    actual,
                    input_tokens,
                    output_tokens,
                ):
                    raise ValueError("Usage attempt already has a different settlement.")
                return
            row.usd_settled = actual
            row.input_tokens = input_tokens
            row.output_tokens = output_tokens
