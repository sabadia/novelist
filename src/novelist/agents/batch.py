"""Opt-in bulk execution for a single batch-capable model. No automatic resubmissions."""

import asyncio
from collections.abc import Sequence
from datetime import timedelta

from pydantic_ai.capabilities import BatchModelRequests
from pydantic_ai.models import Model
from pydantic_ai.usage import UsageLimits

from novelist.agents.roles import RoleDeps, RoleOutput, role_agent
from novelist.agents.telemetry import ModelRunFailedError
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

    Pass a ``MeteredModel`` so every request reserves spend before submission. An unmetered model
    bypasses the usage ledger and budgets.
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
    agent = role_agent(role, language, batch=batch)
    deps = RoleDeps(stable_prefix=stable_prefix)
    async with agent:
        with agent.override(model=model):
            results = await asyncio.gather(
                *(
                    agent.run(text, deps=deps, usage_limits=UsageLimits(request_limit=1))
                    for text in inputs
                ),
                return_exceptions=True,
            )
    return [item if isinstance(item, BaseException) else item.output for item in results]


async def run_bulk_chain(
    role: Role,
    language: Language,
    models: Sequence[Model],
    inputs: Sequence[str],
    *,
    stable_prefix: str = "",
    max_wait: timedelta = timedelta(seconds=1),
    poll_interval: timedelta = timedelta(seconds=30),
) -> list[RoleOutput | BaseException]:
    """``run_bulk`` with fallback: a request that failed transiently goes to the next model.

    A batch is not a fallback chain, so each model runs its own batch, and only the requests that
    failed transiently (an expired batch, a rate limit, a 5xx) move on. A refusal by the budget, a
    4xx, or a result the model returned stays as it is. Every model must support batches.
    """
    results: list[RoleOutput | BaseException | None] = [None] * len(inputs)
    pending = list(range(len(inputs)))
    for model in models:
        if not pending:
            break
        outcomes = await run_bulk(
            role,
            language,
            model,
            [inputs[i] for i in pending],
            stable_prefix=stable_prefix,
            max_wait=max_wait,
            poll_interval=poll_interval,
        )
        retry: list[int] = []
        for index, outcome in zip(pending, outcomes, strict=True):
            results[index] = outcome
            if isinstance(outcome, ModelRunFailedError) and outcome.transient:
                retry.append(index)
        pending = retry
    return [item if item is not None else ModelRunFailedError() for item in results]
