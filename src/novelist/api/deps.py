"""What a route needs from the request: a unit of work and the authenticated caller."""

from __future__ import annotations

import datetime as dt
from collections.abc import AsyncIterator
from typing import Annotated

from fastapi import Depends, Request
from fastapi.security import HTTPAuthorizationCredentials, HTTPBearer

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.api.models import IdPath
from novelist.api.problems import ApiError
from novelist.application.ports import JobControl
from novelist.domain.auth import Principal, Role, allows, digest, looks_like_a_token

_BEARER = {"WWW-Authenticate": "Bearer"}
_scheme = HTTPBearer(auto_error=False, description="A token made with `novelist token create`.")


async def get_uow(request: Request) -> AsyncIterator[SqlUnitOfWork]:
    """One transaction per request; a route commits if it changed anything."""
    async with SqlUnitOfWork(request.app.state.sessions) as uow:
        yield uow


Uow = Annotated[SqlUnitOfWork, Depends(get_uow)]


def get_jobs(request: Request) -> JobControl:
    """The durable job client: one per process, built on first use because it needs the
    workflow database to exist."""
    state = request.app.state
    if state.jobs is None:
        state.jobs = state.jobs_factory()
    return state.jobs


Jobs = Annotated[JobControl, Depends(get_jobs)]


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
    if looks_like_a_token(token):
        async with SqlUnitOfWork(request.app.state.sessions) as uow:
            record = await uow.tokens.find(digest(token))
    if record is None or not record.usable(dt.datetime.now(dt.UTC)):
        # One answer for unknown, revoked and expired, so a caller learns nothing about a token.
        raise ApiError(401, "auth.invalid_token", "The token is not valid", headers=_BEARER)
    return Principal(record.id, record.name, record.role, record.grants)


Caller = Annotated[Principal, Depends(get_principal)]


def require_owner(caller: Caller) -> Principal:
    if not caller.is_owner:
        raise ApiError(403, "auth.forbidden", "This needs an owner token")
    return caller


Owner = Annotated[Principal, Depends(require_owner)]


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
