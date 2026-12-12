"""Opt-in bulk execution for a single batch-capable model. No automatic resubmissions."""

import asyncio
from collections.abc import Sequence
from datetime import timedelta

from pydantic_ai.capabilities import BatchModelRequests
from pydantic_ai.models import Model
from pydantic_ai.usage import UsageLimits

from novelist.agents.roles import RoleOutput, role_agent
from novelist.application.routing import Role
from novelist.domain.manuscript import Language


async def run_bulk(
    role: Role,
    language: Language,
    model: Model,
    inputs: Sequence[str],
    *,
    stable_prefix: str = "",
    max_wait: timedelta = timedelta(seconds=1),
    poll_interval: timedelta = timedelta(seconds=30),
) -> list[RoleOutput | BaseException]:
    """Run independent extraction, summary, or eval inputs; retain their input order.

    Only call with free/test models or after reserving each request's undiscounted cost.
    The caller retains those reservations where final charges are not known.
    """
    if not inputs:
        return []
    if model.batch_max_requests is None:
        raise ValueError("Selected model does not support batch requests.")
    batch = BatchModelRequests(
        max_requests=len(inputs),
        max_wait=max_wait,
        poll_interval=poll_interval,
        max_resubmissions=0,
    )
    agent = role_agent(role, language, stable_prefix=stable_prefix, batch=batch)
    async with agent:
        with agent.override(model=model):
            results = await asyncio.gather(
                *(agent.run(text, usage_limits=UsageLimits(request_limit=1)) for text in inputs),
                return_exceptions=True,
            )
    return [item if isinstance(item, BaseException) else item.output for item in results]
