"""Tokens: who can call the API, and which novels they may reach. Owner tokens only."""

from __future__ import annotations

import datetime as dt

from fastapi import APIRouter, Response
from pydantic import BaseModel, Field, StrictBool

from novelist.api.deps import Caller, Owner, Uow
from novelist.api.models import Cursor, Id, IdPath, Page, PageSize, RequestModel, page_of
from novelist.api.problems import ApiError, problem_responses
from novelist.application.ports import NotFoundError
from novelist.domain import pairing
from novelist.domain.auth import Principal, Role, TokenRecord, new_token
from novelist.domain.ids import new_id
from novelist.domain.pairing import PairingSpec

router = APIRouter(prefix="/v1", tags=["tokens"])
_ERRORS = problem_responses(401, 403, 404, 422)


class Grant(RequestModel):
    novel_id: Id
    role: Role


class TokenCreate(RequestModel):
    name: str = Field(min_length=1, max_length=80)
    role: Role
    expires_in_days: int | None = Field(default=None, ge=1, le=3650)
    grants: list[Grant] = Field(default_factory=list, max_length=200)
    adult_content: StrictBool = Field(
        default=False,
        description="Let this token see and write explicit novels. Without it they are hidden "
        "from the token, whatever it was granted.",
    )
    agent: StrictBool = Field(
        default=False,
        description="The token is for an outside LLM agent (Claude, Codex, Hermes and others). It "
        "can do everything a person can, but cannot start or steer Novelist's own agents. A token "
        "made with an agent token is always an agent token.",
    )


class TokenView(BaseModel):
    id: str
    name: str
    role: Role
    revoked: bool
    created_at: dt.datetime | None
    expires_at: dt.datetime | None
    grants: dict[str, Role]
    adult_content: bool = Field(description="The owner allowed this token explicit novels.")
    adult_content_at: dt.datetime | None = Field(
        description="When the owner allowed it; null if they have not."
    )
    agent: bool = Field(description="The token is for an outside LLM agent.")


class TokenCreated(TokenView):
    token: str = Field(description="The secret. It is shown once and cannot be read again.")


class GrantBody(RequestModel):
    role: Role


class PairingCreated(BaseModel):
    code: str = Field(
        description="Shown once. Give it to the person, or show it as a QR code; it works once, "
        "within ten minutes, and is then swapped for a token."
    )
    expires_at: dt.datetime
    name: str
    role: Role


class PairingRedeem(RequestModel):
    code: str = Field(
        min_length=1, max_length=40, description="The code, with or without the dash."
    )


class AdultContentBody(RequestModel):
    allowed: StrictBool = Field(
        description="Allow explicit novels for this token, or take it back."
    )


class Me(BaseModel):
    token_id: str
    name: str
    role: Role
    grants: dict[str, Role]
    adult_content: bool = Field(description="This token may see and write explicit novels.")
    agent: bool = Field(description="This token is for an outside LLM agent.")


def view(record: TokenRecord) -> TokenView:
    return TokenView(
        id=record.id,
        name=record.name,
        role=record.role,
        revoked=record.revoked,
        created_at=record.created_at,
        expires_at=record.expires_at,
        grants=dict(record.grants),
        adult_content=record.adult_content_at is not None,
        adult_content_at=record.adult_content_at,
        agent=record.agent,
    )


def _check_adult(owner: Principal, allowed: bool) -> None:
    """An agent token may pass on explicit-novel access it has, but never widen it: that is the
    person's decision."""
    if allowed and owner.agent and not owner.adult:
        raise ApiError(
            403,
            "auth.agent_forbidden",
            "An agent token cannot allow explicit novels the person did not",
        )


def _reaches(owner: Principal, record: TokenRecord) -> TokenRecord:
    """An agent token manages agent tokens only, so it cannot lock the person out. Any other
    token answers as not found."""
    if owner.agent and not record.agent:
        raise ApiError(404, "storage.not_found", "Not found")
    return record


async def _must_get(uow, token_id: str) -> TokenRecord:
    record = await uow.tokens.get(token_id)
    if record is None:
        raise NotFoundError(f"token {token_id} not found")
    return record


@router.get("/me", summary="Who the token belongs to", responses=_ERRORS)
async def me(caller: Caller) -> Me:
    return Me(
        token_id=caller.token_id,
        name=caller.name,
        role=caller.role,
        grants=dict(caller.grants),
        adult_content=caller.adult,
        agent=caller.agent,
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
    _check_adult(owner, body.adult_content)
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
        adult_content_at=dt.datetime.now(dt.UTC) if body.adult_content else None,
        agent=body.agent or owner.agent,
    )
    await uow.tokens.create(record, digest)
    await uow.commit()
    stored = await _must_get(uow, record.id)
    response.headers["Location"] = f"/v1/tokens/{record.id}"
    return TokenCreated(**view(stored).model_dump(), token=secret)


@router.post(
    "/pairing-codes",
    status_code=201,
    summary="Make a one-time pairing code for a new token",
    responses=_ERRORS,
)
async def create_pairing(body: TokenCreate, owner: Owner, uow: Uow) -> PairingCreated:
    """The code stands for the token described here; nothing is created until it is redeemed."""
    for grant in body.grants:
        if await uow.manuscript.get_novel(grant.novel_id) is None:
            raise NotFoundError(f"novel {grant.novel_id} not found")
    _check_adult(owner, body.adult_content)
    code, digest = pairing.new_code()
    now = dt.datetime.now(dt.UTC)
    expires = now + pairing.LIFETIME
    spec = PairingSpec(
        name=body.name,
        role=body.role,
        expires_in_days=body.expires_in_days,
        grants={g.novel_id: g.role for g in body.grants},
        adult_content=body.adult_content,
        agent=body.agent or owner.agent,
    )
    await uow.pairing.create(digest, spec, created_by=owner.token_id, expires_at=expires, now=now)
    await uow.commit()
    return PairingCreated(code=code, expires_at=expires, name=body.name, role=body.role)


@router.post(
    "/pair/redeem",
    status_code=201,
    summary="Swap a pairing code for a token",
    responses=problem_responses(401, 422, 429),
)
async def redeem_pairing(body: PairingRedeem, uow: Uow, response: Response) -> TokenCreated:
    """No token is needed. A wrong, used or expired code is one and the same ``401``, and counts
    against the caller's failed-sign-in limit."""
    now = dt.datetime.now(dt.UTC)
    spec = (
        await uow.pairing.redeem(pairing.digest(body.code), now=now)
        if pairing.looks_like_a_code(body.code)
        else None
    )
    if spec is None:
        raise ApiError(401, "pair.invalid_code", "The pairing code is not valid")
    grants = {
        novel_id: role
        for novel_id, role in spec.grants.items()
        if await uow.manuscript.get_novel(novel_id) is not None
    }
    secret, token_digest = new_token()
    expires = (
        None if spec.expires_in_days is None else now + dt.timedelta(days=spec.expires_in_days)
    )
    record = TokenRecord(
        id=new_id(),
        name=spec.name,
        role=spec.role,
        expires_at=expires,
        grants=grants,
        adult_content_at=now if spec.adult_content else None,
        agent=spec.agent,
    )
    await uow.tokens.create(record, token_digest)
    await uow.commit()
    stored = await _must_get(uow, record.id)
    response.headers["Location"] = f"/v1/tokens/{record.id}"
    return TokenCreated(**view(stored).model_dump(), token=secret)


@router.get("/tokens", summary="List tokens", responses=_ERRORS)
async def list_tokens(
    owner: Owner,
    uow: Uow,
    cursor: Cursor = None,
    limit: PageSize = 50,
) -> Page[TokenView]:
    rows = await uow.tokens.page(after=cursor, limit=limit + 1, agent_only=owner.agent)
    return page_of([view(r) for r in rows], limit, lambda item: item.id)


@router.get("/tokens/{token_id}", summary="Show a token", responses=_ERRORS)
async def get_token(token_id: IdPath, owner: Owner, uow: Uow) -> TokenView:
    record = await uow.tokens.get(token_id)
    if record is None:
        raise ApiError(404, "storage.not_found", "Not found")
    return view(_reaches(owner, record))


@router.put(
    "/tokens/{token_id}/adult-content",
    summary="Allow or take back explicit novels for a token",
    responses=_ERRORS,
)
async def set_adult_content(
    token_id: IdPath, body: AdultContentBody, owner: Owner, uow: Uow
) -> TokenView:
    """Without this a token cannot see or write an explicit novel: they are hidden from it. It is
    the owner's decision, per token, and can be taken back at any time."""
    _reaches(owner, await _must_get(uow, token_id))
    _check_adult(owner, body.allowed)
    await uow.tokens.set_adult_content(token_id, dt.datetime.now(dt.UTC) if body.allowed else None)
    await uow.commit()
    return view(await _must_get(uow, token_id))


@router.delete("/tokens/{token_id}", status_code=204, summary="Revoke a token", responses=_ERRORS)
async def revoke_token(token_id: IdPath, owner: Owner, uow: Uow) -> Response:
    if owner.agent:
        _reaches(owner, await _must_get(uow, token_id))
    await uow.tokens.revoke(token_id)
    await uow.commit()
    return Response(status_code=204)


@router.put(
    "/tokens/{token_id}/grants/{novel_id}",
    summary="Let a token reach a novel, or change how far",
    responses=_ERRORS,
)
async def grant_novel(
    token_id: IdPath, novel_id: IdPath, body: GrantBody, owner: Owner, uow: Uow
) -> TokenView:
    target = await uow.tokens.get(token_id)
    if target is None or await uow.manuscript.get_novel(novel_id) is None:
        raise ApiError(404, "storage.not_found", "Not found")
    _reaches(owner, target)
    await uow.tokens.grant(token_id, novel_id, body.role)
    await uow.commit()
    return view(await _must_get(uow, token_id))


@router.delete(
    "/tokens/{token_id}/grants/{novel_id}",
    status_code=204,
    summary="Take a novel away from a token",
    responses=_ERRORS,
)
async def ungrant_novel(token_id: IdPath, novel_id: IdPath, owner: Owner, uow: Uow) -> Response:
    target = await uow.tokens.get(token_id)
    if target is None:
        raise ApiError(404, "storage.not_found", "Not found")
    _reaches(owner, target)
    await uow.tokens.ungrant(token_id, novel_id)
    await uow.commit()
    return Response(status_code=204)
