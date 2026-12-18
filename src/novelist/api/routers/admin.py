"""Provider connections for the models the server calls, and the trail of changes (owner only).

A provider's API key is write-only: it is sealed with the server's secret key before it is stored,
and no response, log line or audit entry ever carries it. A response says only that a key exists,
the last four characters when the key is long enough to show them, and whether it can still be read.
"""

from __future__ import annotations

import datetime as dt
from enum import StrEnum
from typing import Annotated

from fastapi import APIRouter, Depends, Request, Response
from pydantic import BaseModel, Field, SecretStr, StringConstraints, ValidationError

from novelist.adapters.secret_box import provider_context
from novelist.api.deps import AGENT_DENIED, NOT_AGENT, Owner, Uow
from novelist.api.etags import etag, if_match
from novelist.api.models import Cursor, IdPath, Page, PageSize, RequestModel, page_of
from novelist.api.problems import ApiError, problem_responses
from novelist.application.ports import (
    NotFoundError,
    ProviderInUseError,
    SecretBox,
    SecretUnreadableError,
)
from novelist.domain.admin import ProviderRecord, last_four
from novelist.domain.modelconfig import ModelsConfig, provider_ids

router = APIRouter(prefix="/v1/admin", tags=["admin"])


class ProviderKind(StrEnum):
    """The kinds of provider a connection can be. Named apart from the models file's `Provider` so
    that a client generated from the API document has no type called `Provider` to clash with its
    own libraries; a test keeps the two lists equal."""

    ANTHROPIC = "anthropic"
    GEMINI = "gemini"
    OPENAI_COMPATIBLE = "openai-compatible"
    OLLAMA = "ollama"


_ERRORS = problem_responses(401, 403, 404, 422)

NAME = r"^[^\x00-\x1f\x7f]+$"
Name = Annotated[str, Field(min_length=1, max_length=80, pattern=NAME)]
# What `check_endpoint` accepts, written as a pattern so the API document states it: HTTPS, or HTTP
# to localhost, with no credentials, query or fragment.
_HOST = r"[A-Za-z0-9](?:[A-Za-z0-9.-]*[A-Za-z0-9])?(?::[0-9]{1,5})?"
_LOCAL = r"(?:localhost|127\.0\.0\.1|\[::1\])(?::[0-9]{1,5})?"
BaseUrl = Annotated[
    str,
    StringConstraints(
        max_length=2048,
        pattern=rf"^(?:https://{_HOST}|http://{_LOCAL})(?:/[^ ?#\x00-\x1f\x7f-\x9f]*)?$",
    ),
]
ApiKey = Annotated[
    SecretStr,
    Field(
        min_length=1, max_length=4096, description="The provider's key. It is never shown again."
    ),
]


def secret_box(request: Request) -> SecretBox:
    return request.app.state.secret_box


Box = Annotated[SecretBox, Depends(secret_box)]


class ProviderView(BaseModel):
    id: str
    name: str
    provider: ProviderKind
    base_url: str | None
    has_key: bool = Field(description="A key is stored. The key itself can never be read back.")
    key_last4: str | None = Field(
        description="The last four characters, to tell two keys apart; null for a short key."
    )
    key_readable: bool | None = Field(
        description="Whether the stored key can be opened with the server's secret key; null when "
        "there is no key. False means the secret key changed: enter the key again."
    )
    version: int
    created_at: dt.datetime | None
    updated_at: dt.datetime | None


class ProviderList(BaseModel):
    items: list[ProviderView]


class ProviderCreate(RequestModel):
    name: Name = Field(description="A name for this connection; unique, case aside.")
    provider: ProviderKind
    base_url: BaseUrl | None = Field(
        default=None,
        description="Where to call it: HTTPS, or HTTP to localhost; no credentials or query. An "
        "`openai-compatible` connection needs one; `gemini` has none. The config check reports a "
        "connection that does not fit its kind.",
    )
    api_key: ApiKey | None = Field(
        default=None, description="Stored sealed. Needs the server's secret key."
    )


class ProviderPatch(RequestModel):
    name: Name | None = None
    base_url: BaseUrl | None = None


class KeyBody(RequestModel):
    api_key: ApiKey


class SecretStoreView(BaseModel):
    configured: bool = Field(description="The server has a secret key, so keys can be stored.")
    stored_keys: int
    unreadable_keys: int = Field(
        description="Stored keys that cannot be opened with the current secret key."
    )


class AuditView(BaseModel):
    id: str
    at: dt.datetime | None
    token_id: str | None
    token_name: str = Field(description="The token's name when it made the change.")
    action: str
    target_kind: str
    target_id: str | None
    fields: list[str] = Field(description="Which fields changed. Never their values.")


def _view(record: ProviderRecord, box: SecretBox) -> ProviderView:
    readable: bool | None = None
    if record.key_blob is not None:
        try:
            box.open(record.key_blob, provider_context(record.id))
            readable = True
        except SecretUnreadableError:
            readable = False
    return ProviderView(
        id=record.id,
        name=record.name,
        provider=ProviderKind(record.provider),
        base_url=record.base_url,
        has_key=record.has_key,
        key_last4=record.key_last4,
        key_readable=readable,
        version=record.version,
        created_at=record.created_at,
        updated_at=record.updated_at,
    )


def _seal(box: SecretBox, provider_id: str, key: SecretStr) -> tuple[bytes, str | None]:
    secret = key.get_secret_value()
    return box.seal(secret, provider_context(provider_id)), last_four(secret)


async def _changed(uow: Uow, caller: Owner, action: str, target: str, fields: list[str]) -> None:
    """Note who changed what (field names only) and tell workers the configuration moved."""
    await uow.audit.record(
        token_id=caller.token_id,
        token_name=caller.name,
        action=action,
        target_kind="provider",
        target_id=target,
        fields=fields,
    )
    await uow.config.bump()


@router.get(
    "/providers",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    summary="The configured provider connections",
    responses=problem_responses(401, 403),
)
async def list_providers(_: Owner, uow: Uow, box: Box) -> ProviderList:
    return ProviderList(items=[_view(r, box) for r in await uow.providers.all()])


@router.post(
    "/providers",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    status_code=201,
    summary="Add a provider connection",
    responses=problem_responses(401, 403, 409, 422),
)
async def create_provider(
    body: ProviderCreate, caller: Owner, uow: Uow, box: Box, response: Response
) -> ProviderView:
    if body.api_key is not None and not box.configured:
        raise ApiError(
            409,
            "secret_store.not_configured",
            "The server has no NOVELIST_SECRET_KEY, so a key cannot be stored",
        )
    # The id is needed to bind the sealed key to its row, so the row is made without the key first.
    record = await uow.providers.create(
        name=body.name,
        provider=body.provider.value,
        base_url=body.base_url,
        key_blob=None,
        key_last4=None,
        created_by=caller.token_id,
    )
    fields = ["name", "provider"] + (["base_url"] if body.base_url else [])
    if body.api_key is not None:
        blob, hint = _seal(box, record.id, body.api_key)
        record = await uow.providers.set_key(record.id, blob=blob, last4=hint)
        fields.append("api_key")
    await _changed(uow, caller, "provider.create", record.id, fields)
    await uow.commit()
    response.headers["Location"] = f"/v1/admin/providers/{record.id}"
    response.headers["ETag"] = etag(record.version)
    return _view(record, box)


async def _get(uow: Uow, provider_id: str) -> ProviderRecord:
    record = await uow.providers.get(provider_id)
    if record is None:
        raise NotFoundError("provider not found")
    return record


@router.get(
    "/providers/{provider_id}",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    summary="One provider connection",
    responses=_ERRORS,
)
async def get_provider(
    provider_id: IdPath, _: Owner, uow: Uow, box: Box, response: Response
) -> ProviderView:
    record = await _get(uow, provider_id)
    response.headers["ETag"] = etag(record.version)
    return _view(record, box)


@router.patch(
    "/providers/{provider_id}",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    summary="Rename a connection or change where it points",
    responses=problem_responses(401, 403, 404, 409, 422),
)
async def patch_provider(
    provider_id: IdPath,
    body: ProviderPatch,
    caller: Owner,
    uow: Uow,
    box: Box,
    response: Response,
    version: Annotated[int, Depends(if_match)],
) -> ProviderView:
    await _get(uow, provider_id)
    record = await uow.providers.update(
        provider_id, version=version, name=body.name, base_url=body.base_url
    )
    fields = [f for f, v in (("name", body.name), ("base_url", body.base_url)) if v is not None]
    await _changed(uow, caller, "provider.update", provider_id, fields)
    await uow.commit()
    response.headers["ETag"] = etag(record.version)
    return _view(record, box)


@router.delete(
    "/providers/{provider_id}",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    status_code=204,
    summary="Remove a provider connection and its stored key",
    responses=problem_responses(401, 403, 404, 409),
)
async def delete_provider(provider_id: IdPath, caller: Owner, uow: Uow) -> Response:
    await _get(uow, provider_id)
    saved = await uow.documents.get("models")
    if saved is not None:
        try:
            used = provider_ids(ModelsConfig.model_validate(saved[0]))
        except ValidationError:
            used = set()
        if provider_id.lower() in used:
            raise ProviderInUseError("The saved model configuration uses this connection.")
    await uow.providers.delete(provider_id)
    await _changed(uow, caller, "provider.delete", provider_id, [])
    await uow.commit()
    return Response(status_code=204)


@router.put(
    "/providers/{provider_id}/key",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    summary="Store or replace a connection's key",
    responses=problem_responses(401, 403, 404, 409, 422),
)
async def set_provider_key(
    provider_id: IdPath, body: KeyBody, caller: Owner, uow: Uow, box: Box, response: Response
) -> ProviderView:
    await _get(uow, provider_id)
    if not box.configured:
        raise ApiError(
            409,
            "secret_store.not_configured",
            "The server has no NOVELIST_SECRET_KEY, so a key cannot be stored",
        )
    blob, hint = _seal(box, provider_id, body.api_key)
    record = await uow.providers.set_key(provider_id, blob=blob, last4=hint)
    await _changed(uow, caller, "provider.key_set", provider_id, ["api_key"])
    await uow.commit()
    response.headers["ETag"] = etag(record.version)
    return _view(record, box)


@router.delete(
    "/providers/{provider_id}/key",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    summary="Forget a connection's stored key",
    responses=_ERRORS,
)
async def clear_provider_key(
    provider_id: IdPath, caller: Owner, uow: Uow, box: Box, response: Response
) -> ProviderView:
    await _get(uow, provider_id)
    record = await uow.providers.set_key(provider_id, blob=None, last4=None)
    await _changed(uow, caller, "provider.key_cleared", provider_id, ["api_key"])
    await uow.commit()
    response.headers["ETag"] = etag(record.version)
    return _view(record, box)


@router.get(
    "/secret-store",
    summary="Whether provider keys can be stored and read",
    responses=problem_responses(401, 403),
)
async def secret_store_status(_: Owner, uow: Uow, box: Box) -> SecretStoreView:
    stored = [r for r in await uow.providers.all() if r.key_blob is not None]
    unreadable = 0
    for record in stored:
        try:
            box.open(record.key_blob or b"", provider_context(record.id))
        except SecretUnreadableError:
            unreadable += 1
    return SecretStoreView(
        configured=box.configured, stored_keys=len(stored), unreadable_keys=unreadable
    )


@router.get(
    "/audit",
    summary="Who changed the configuration, newest first",
    responses=problem_responses(401, 403, 422),
)
async def list_audit(
    _: Owner, uow: Uow, cursor: Cursor = None, limit: PageSize = 50
) -> Page[AuditView]:
    entries = await uow.audit.page(before=cursor, limit=limit + 1)
    return page_of(
        [
            AuditView(
                id=e.id,
                at=e.at,
                token_id=e.token_id,
                token_name=e.token_name,
                action=e.action,
                target_kind=e.target_kind,
                target_id=e.target_id,
                fields=list(e.fields),
            )
            for e in entries
        ],
        limit,
        lambda v: v.id,
    )
