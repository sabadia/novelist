"""Tokens: who can call the API, and which novels they may reach. Owner tokens only."""

from __future__ import annotations

import datetime as dt
from typing import Annotated

from fastapi import APIRouter, Query, Response
from pydantic import BaseModel, Field

from novelist.api.deps import Caller, Owner, Uow
from novelist.api.models import Page, page_of
from novelist.api.problems import ApiError, problem_responses
from novelist.application.ports import NotFoundError
from novelist.domain.auth import Role, TokenRecord, new_token
from novelist.domain.ids import new_id

router = APIRouter(prefix="/v1", tags=["tokens"])
_ERRORS = problem_responses(401, 403, 404, 422)


class Grant(BaseModel):
    novel_id: str
    role: Role


class TokenCreate(BaseModel):
    name: str = Field(min_length=1, max_length=80)
    role: Role
    expires_in_days: int | None = Field(default=None, ge=1, le=3650)
    grants: list[Grant] = Field(default_factory=list, max_length=200)


class TokenView(BaseModel):
    id: str
    name: str
    role: Role
    revoked: bool
    created_at: dt.datetime | None
    expires_at: dt.datetime | None
    grants: dict[str, Role]


class TokenCreated(TokenView):
    token: str = Field(description="The secret. It is shown once and cannot be read again.")


class GrantBody(BaseModel):
    role: Role


class Me(BaseModel):
    token_id: str
    name: str
    role: Role
    grants: dict[str, Role]


def view(record: TokenRecord) -> TokenView:
    return TokenView(
        id=record.id,
        name=record.name,
        role=record.role,
        revoked=record.revoked,
        created_at=record.created_at,
        expires_at=record.expires_at,
        grants=dict(record.grants),
    )


async def _must_get(uow, token_id: str) -> TokenRecord:
    record = await uow.tokens.get(token_id)
    if record is None:
        raise NotFoundError(f"token {token_id} not found")
    return record


@router.get("/me", summary="Who the token belongs to", responses=_ERRORS)
async def me(caller: Caller) -> Me:
    return Me(
        token_id=caller.token_id, name=caller.name, role=caller.role, grants=dict(caller.grants)
    )


@router.post(
    "/tokens",
    status_code=201,
    summary="Create a token",
    responses=_ERRORS,
)
async def create_token(
    body: TokenCreate, owner: Owner, uow: Uow, response: Response
) -> TokenCreated:
    for grant in body.grants:
        if await uow.manuscript.get_novel(grant.novel_id) is None:
            raise NotFoundError(f"novel {grant.novel_id} not found")
    secret, digest = new_token()
    expires = (
        None
        if body.expires_in_days is None
        else dt.datetime.now(dt.UTC) + dt.timedelta(days=body.expires_in_days)
    )
    record = TokenRecord(
        id=new_id(),
        name=body.name,
        role=body.role,
        expires_at=expires,
        grants={g.novel_id: g.role for g in body.grants},
    )
    await uow.tokens.create(record, digest)
    await uow.commit()
    stored = await _must_get(uow, record.id)
    response.headers["Location"] = f"/v1/tokens/{record.id}"
    return TokenCreated(**view(stored).model_dump(), token=secret)


@router.get("/tokens", summary="List tokens", responses=_ERRORS)
async def list_tokens(
    owner: Owner,
    uow: Uow,
    cursor: Annotated[str | None, Query()] = None,
    limit: Annotated[int, Query(ge=1, le=200)] = 50,
) -> Page[TokenView]:
    rows = await uow.tokens.page(after=cursor, limit=limit + 1)
    return page_of([view(r) for r in rows], limit, lambda item: item.id)


@router.get("/tokens/{token_id}", summary="Show a token", responses=_ERRORS)
async def get_token(token_id: str, owner: Owner, uow: Uow) -> TokenView:
    record = await uow.tokens.get(token_id)
    if record is None:
        raise ApiError(404, "storage.not_found", "Not found")
    return view(record)


@router.delete("/tokens/{token_id}", status_code=204, summary="Revoke a token", responses=_ERRORS)
async def revoke_token(token_id: str, owner: Owner, uow: Uow) -> Response:
    await uow.tokens.revoke(token_id)
    await uow.commit()
    return Response(status_code=204)


@router.put(
    "/tokens/{token_id}/grants/{novel_id}",
    summary="Let a token reach a novel, or change how far",
    responses=_ERRORS,
)
async def grant_novel(
    token_id: str, novel_id: str, body: GrantBody, owner: Owner, uow: Uow
) -> TokenView:
    if await uow.tokens.get(token_id) is None or await uow.manuscript.get_novel(novel_id) is None:
        raise ApiError(404, "storage.not_found", "Not found")
    await uow.tokens.grant(token_id, novel_id, body.role)
    await uow.commit()
    return view(await _must_get(uow, token_id))


@router.delete(
    "/tokens/{token_id}/grants/{novel_id}",
    status_code=204,
    summary="Take a novel away from a token",
    responses=_ERRORS,
)
async def ungrant_novel(token_id: str, novel_id: str, owner: Owner, uow: Uow) -> Response:
    if await uow.tokens.get(token_id) is None:
        raise ApiError(404, "storage.not_found", "Not found")
    await uow.tokens.ungrant(token_id, novel_id)
    await uow.commit()
    return Response(status_code=204)
