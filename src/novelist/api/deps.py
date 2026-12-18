"""What a route needs from the request: a unit of work and the authenticated caller."""

from __future__ import annotations

import datetime as dt
from collections.abc import AsyncIterator
from dataclasses import replace
from decimal import Decimal
from typing import Annotated, Any

from fastapi import Depends, Request
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.agents.runner import UnconfiguredRunner
from novelist.api.models import IdPath
from novelist.api.problems import ApiError
from novelist.application.ports import JobControl
from novelist.domain.auth import (
    Principal,
    Role,
    TokenRecord,
    allows,
    digest,
    looks_like_a_token,
)
from novelist.domain.jobs import Job, JobKind
from novelist.workflows.services import Services

_BEARER = {"WWW-Authenticate": "Bearer"}
_scheme = HTTPBearer(auto_error=False, description="A token made with `novelist token create`.")


async def get_uow(request: Request) -> AsyncIterator[SqlUnitOfWork]:
    """One transaction per request; a route commits if it changed anything."""
    async with SqlUnitOfWork(request.app.state.sessions) as uow:
        yield uow


Uow = Annotated[SqlUnitOfWork, Depends(get_uow)]


class LazyJobs:
    """The durable job client, built the first time a job is actually started or steered.

    It needs the workflow database to exist, so building it while a request is still being checked
    would make a malformed or unauthorised request fail on a backend it never needed.
    """

    def __init__(self, state: Any) -> None:
        self._state = state

    def _client(self) -> JobControl:
        if self._state.jobs is None:
            self._state.jobs = self._state.jobs_factory()
        return self._state.jobs

    async def enqueue(self, job: Job) -> None:
        await self._client().enqueue(job)

    async def set_budget(self, job_id: str, usd_budget: Decimal | None) -> None:
        await self._client().set_budget(job_id, usd_budget)

    async def approve(self, job_id: str, gate: str, *, approved: bool = True) -> None:
        await self._client().approve(job_id, gate, approved=approved)

    async def resume(self, job_id: str) -> str:
        return await self._client().resume(job_id)

    async def cancel(self, job_id: str) -> None:
        await self._client().cancel(job_id)


def get_jobs(request: Request) -> JobControl:
    return LazyJobs(request.app.state)


Jobs = Annotated[JobControl, Depends(get_jobs)]


async def get_agent_services(request: Request) -> Services:
    """The services an outside agent's requests use: the same storage, floor, genre packs and
    embedder as the worker, built from the saved model configuration, but with no role agent: the
    API never runs one (ADR 0013)."""
    state = request.app.state
    if state.agent_live is None:
        state.agent_live = state.agent_live_factory()
    return replace(await state.agent_live.current(), runner=UnconfiguredRunner())


AgentServices = Annotated[Services, Depends(get_agent_services)]


async def principal_for(uow: SqlUnitOfWork, record: TokenRecord) -> Principal:
    """The caller a token stands for. A token the owner has not allowed explicit novels cannot
    reach any of them, whatever it was granted."""
    allowed = record.adult_content_at is not None
    hidden = frozenset() if allowed else frozenset(await uow.manuscript.explicit_novels())
    return Principal(
        record.id, record.name, record.role, record.grants, allowed, hidden, record.agent
    )


async def get_principal(
    request: Request,
    credentials: Annotated[HTTPAuthorizationCredentials | None, Depends(_scheme)],
) -> Principal:
    """Check the token in a transaction of its own, so a long response (an event stream) does not
    hold a database connection just because it needed to know who is calling."""
    if credentials is None:
        raise ApiError(401, "auth.missing_token", "Authentication is required", headers=_BEARER)
    token = credentials.credentials
    record = None
    principal = None
    if looks_like_a_token(token):
        async with SqlUnitOfWork(request.app.state.sessions) as uow:
            record = await uow.tokens.find(digest(token))
            if record is not None and record.usable(dt.datetime.now(dt.UTC)):
                principal = await principal_for(uow, record)
    if principal is None:
        # One answer for unknown, revoked and expired, so a caller learns nothing about a token.
        raise ApiError(401, "auth.invalid_token", "The token is not valid", headers=_BEARER)
    return principal


Caller = Annotated[Principal, Depends(get_principal)]


def require_owner(caller: Caller) -> Principal:
    if not caller.is_owner:
        raise ApiError(403, "auth.forbidden", "This needs an owner token")
    return caller


Owner = Annotated[Principal, Depends(require_owner)]


def forbid_agent(caller: Caller) -> Principal:
    """The route starts or steers Novelist's own agents, or sets the models they run on. A token an
    outside LLM agent holds does the work of those agents itself and may not use them."""
    if caller.agent:
        raise ApiError(
            403,
            "auth.agent_forbidden",
            "This is for Novelist's own agents; an agent token does that work itself",
        )
    return caller


NOT_AGENT = Depends(forbid_agent)
"""Put ``dependencies=[NOT_AGENT]`` on a route an agent token may not call. A test lists them."""
AGENT_DENIED = {"x-novelist-agent": "denied"}
"""``openapi_extra`` for such a route, so a client (the MCP server) can leave it out."""
AGENT_EXPORTS_ONLY = {"x-novelist-agent": "exports-only"}
"""``openapi_extra`` for a route that steers a job: an agent token may steer an export only."""


def agent_may_steer(caller: Principal, kind: JobKind) -> None:
    """An agent token may steer only jobs that call no model: an export."""
    if caller.agent and kind is not JobKind.EXPORT:
        raise ApiError(
            403,
            "auth.agent_forbidden",
            "This job runs Novelist's own agents; an agent token may steer only exports",
        )


def novel_role(need: Role):
    """A dependency: the caller's role on ``novel_id`` must be at least ``need``.

    A novel the caller has no grant on is answered as not found, so its existence stays private.
    """

    async def check(novel_id: IdPath, caller: Caller) -> Principal:
        have = caller.role_on(novel_id)
        if have is None:
            raise ApiError(404, "storage.not_found", "Not found")
        if not allows(have, need):
            raise ApiError(403, "auth.forbidden", f"This needs the {need.value} role")
        return caller

    return check
