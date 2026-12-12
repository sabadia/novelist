"""Waiting out a budget pause: a person raises the cap or declines, and the call is retried."""

from __future__ import annotations

from collections.abc import Awaitable, Callable
from typing import TypeVar

from novelist.application.spend import BudgetExceededError
from novelist.domain.jobs import JobStatus
from novelist.workflows.services import Gates, Services, Steps

T = TypeVar("T")


async def _move(services: Services, job_id: str, *, was: JobStatus, to: JobStatus) -> None:
    """Change the job's status only if it is as expected, so doing it twice does nothing."""
    async with services.uow() as uow:
        if (await uow.jobs.get(job_id)).status is was:
            await uow.jobs.transition(job_id, to)
            await uow.commit()


async def retrying_when_funded[T](
    services: Services,
    steps: Steps,
    gates: Gates,
    job_id: str,
    call: Callable[[], Awaitable[T]],
) -> T:
    """Run ``call``. If the budget refuses it, wait at the ``budget`` gate and try again.

    Declining re-raises the refusal, which the job lifecycle leaves as ``paused_for_budget``.

    The ledger pauses the job when it refuses a request. After a restart the refusal is replayed
    from the step log without asking the ledger, and the job has been marked running again, so
    the pause is recorded here too, as a step that does nothing when the job is already paused.
    """
    while True:
        try:
            return await call()
        except BudgetExceededError:
            await steps.step(
                "budget-paused",
                lambda: _move(
                    services, job_id, was=JobStatus.RUNNING, to=JobStatus.PAUSED_FOR_BUDGET
                ),
            )
            if not await gates.approve("budget"):
                raise
            await steps.step(
                "budget-resumed",
                lambda: _move(
                    services, job_id, was=JobStatus.PAUSED_FOR_BUDGET, to=JobStatus.RUNNING
                ),
            )
