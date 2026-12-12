"""Waiting out a budget pause: a person raises the cap or declines, and the call is retried."""

from __future__ import annotations

from collections.abc import Awaitable, Callable
from typing import TypeVar

from novelist.application.spend import PAUSED_FOR_BUDGET, BudgetExceededError
from novelist.domain.jobs import JobStatus
from novelist.workflows.services import Gates, Services

T = TypeVar("T")


async def retrying_when_funded[T](
    services: Services, gates: Gates, job_id: str, call: Callable[[], Awaitable[T]]
) -> T:
    """Run ``call``. If the budget refuses it, wait at the ``budget`` gate and try again.

    Declining re-raises the refusal, which the job lifecycle leaves as ``paused_for_budget``.
    """
    while True:
        try:
            return await call()
        except BudgetExceededError:
            async with services.uow() as uow:
                status = (await uow.jobs.get(job_id)).status
            if status.value != PAUSED_FOR_BUDGET or not await gates.approve("budget"):
                raise
            async with services.uow() as uow:
                await uow.jobs.transition(job_id, JobStatus.RUNNING)
                await uow.commit()
