"""The model configuration (tiers, embedding, classifier), its check, its import from a models
file, and the system limits. Owner tokens only.

While a model configuration is saved here it replaces the ``models.toml`` file; deleting it goes
back to the file. A configuration with an ``error`` finding is refused, so a worker is never handed
one that cannot work.
"""

from __future__ import annotations

import logging
import os
from pathlib import Path
from typing import Annotated, Any, Literal

from fastapi import APIRouter, Depends, FastAPI, Request, Response
from pydantic import BaseModel, Field, StrictBool, ValidationError

from novelist.adapters.config_check import check_models, check_system, has_errors
from novelist.adapters.config_import import import_models_file
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.model_config import ModelConfigError
from novelist.api.deps import AGENT_DENIED, NOT_AGENT, Owner, Uow
from novelist.api.etags import etag, if_match
from novelist.api.models import RequestModel
from novelist.api.problems import ApiError, problem_responses
from novelist.api.routers.admin import Box
from novelist.domain.admin import ConfigIssue
from novelist.domain.modelconfig import ModelsConfig, SystemSettings

_log = logging.getLogger("novelist.api")

router = APIRouter(prefix="/v1/admin", tags=["admin"])
MODELS = "models"
SYSTEM = "system"


class IssueView(BaseModel):
    code: str = Field(description="A stable code, documented in the error reference.")
    severity: Literal["error", "warning", "info"]
    path: str = Field(description="Where in the configuration, e.g. `tiers.premium[0].model`.")
    message: str


class ValidationView(BaseModel):
    ok: bool = Field(description="No finding is an error.")
    issues: list[IssueView]


class ModelsConfigView(BaseModel):
    source: Literal["database", "file", "none"] = Field(
        description="Where the worker's models come from now: a saved configuration, the models "
        "file, or nowhere."
    )
    version: int = Field(description="The saved configuration's version; 0 when there is none.")
    models: ModelsConfig | None = Field(
        description="The saved configuration; null when the source is the file or nothing."
    )


class ValidateBody(RequestModel):
    models: ModelsConfig | None = Field(
        default=None, description="Check this instead of the saved configuration."
    )
    system: SystemSettings | None = Field(
        default=None, description="Check these limits instead of the saved ones."
    )


class ImportBody(RequestModel):
    overwrite: StrictBool = Field(
        default=False, description="Replace a configuration that is already saved."
    )


class ImportView(BaseModel):
    models: ModelsConfig
    version: int
    connections_created: int
    connections_reused: int
    keys_stored: int
    notes: list[str] = Field(description="What could not be brought over, by variable name.")


class SystemView(BaseModel):
    settings: SystemSettings
    version: int = Field(description="The saved version; 0 while the defaults are in force.")
    source: Literal["database", "default"]


def _views(issues: list[ConfigIssue]) -> list[IssueView]:
    return [
        IssueView(code=i.code, severity=i.severity, path=i.path, message=i.message) for i in issues
    ]


def _parse(body: dict[str, Any]) -> ModelsConfig | None:
    try:
        return ModelsConfig.model_validate(body)
    except ValidationError:
        return None


async def _stored(uow: Uow) -> tuple[ModelsConfig | None, int]:
    found = await uow.documents.get(MODELS)
    return (_parse(found[0]), found[1]) if found else (None, 0)


async def _check(request: Request, uow: Uow, box: Box, config: ModelsConfig) -> list[ConfigIssue]:
    providers = {r.id: r for r in await uow.providers.all()}
    adult = bool(request.app.state.adult_content())
    return check_models(config, providers, box, adult_enabled=adult)


def _touched(config: ModelsConfig) -> list[str]:
    parts = [f"tiers.{tier}" for tier in config.tiers]
    return parts + [n for n in ("embedding", "classifier") if getattr(config, n) is not None]


@router.get(
    "/models",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    summary="The saved model configuration, and where the worker's models come from",
    responses=problem_responses(401, 403),
)
async def get_models_config(
    request: Request, _: Owner, uow: Uow, response: Response
) -> ModelsConfigView:
    config, version = await _stored(uow)
    response.headers["ETag"] = etag(version)
    if config is not None:
        return ModelsConfigView(source="database", version=version, models=config)
    has_file = request.app.state.models_file() is not None
    return ModelsConfigView(source="file" if has_file else "none", version=0, models=None)


@router.put(
    "/models",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    summary="Save the model configuration",
    responses=problem_responses(401, 403, 409, 422),
)
async def put_models_config(
    body: ModelsConfig,
    request: Request,
    caller: Owner,
    uow: Uow,
    box: Box,
    response: Response,
    version: Annotated[int, Depends(if_match)],
) -> ModelsConfigView:
    issues = await _check(request, uow, box, body)
    if has_errors(issues):
        raise ApiError(
            409,
            "config.invalid",
            "The configuration cannot work, so it was not saved",
            issues=[i.model_dump() for i in _views(issues) if i.severity == "error"],
        )
    new = await uow.documents.put(MODELS, body.model_dump(mode="json"), version=version)
    await uow.audit.record(
        token_id=caller.token_id,
        token_name=caller.name,
        action="models.update",
        target_kind="models",
        target_id=None,
        fields=_touched(body),
    )
    await uow.config.bump()
    await uow.commit()
    response.headers["ETag"] = etag(new)
    return ModelsConfigView(source="database", version=new, models=body)


@router.delete(
    "/models",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    status_code=204,
    summary="Forget the saved configuration and go back to the models file",
    responses=problem_responses(401, 403, 404),
)
async def delete_models_config(caller: Owner, uow: Uow) -> Response:
    if not await uow.documents.delete(MODELS):
        raise ApiError(404, "storage.not_found", "There is no saved model configuration")
    await uow.audit.record(
        token_id=caller.token_id,
        token_name=caller.name,
        action="models.delete",
        target_kind="models",
        target_id=None,
    )
    await uow.config.bump()
    await uow.commit()
    return Response(status_code=204)


@router.post(
    "/config/validate",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    summary="Check a configuration without saving it",
    responses=problem_responses(401, 403, 422),
)
async def validate_config(
    request: Request, _: Owner, uow: Uow, box: Box, body: ValidateBody | None = None
) -> ValidationView:
    """Checks what is given, or what is saved. It calls no provider and changes nothing."""
    body = body or ValidateBody()
    config = body.models
    if config is None:
        config, _version = await _stored(uow)
    issues: list[ConfigIssue] = await _check(request, uow, box, config) if config else []
    system = body.system
    if system is None:
        found = await uow.documents.get(SYSTEM)
        system = SystemSettings.model_validate(found[0]) if found else SystemSettings()
    issues += check_system(system)
    return ValidationView(ok=not has_errors(issues), issues=_views(issues))


@router.post(
    "/models/import",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    summary="Bring the models file into the database",
    responses=problem_responses(401, 403, 409, 422),
)
async def import_models(
    body: ImportBody, request: Request, caller: Owner, uow: Uow, box: Box, response: Response
) -> ImportView:
    """Makes a provider connection for each endpoint the file uses, storing the key from the
    environment variable the file names, and saves a configuration that points at them."""
    path = request.app.state.models_file()
    if path is None:
        raise ApiError(409, "config.no_models_file", "This server has no models file to import")
    _, version = await _stored(uow)
    if version and not body.overwrite:
        raise ApiError(409, "config.exists", "A configuration is saved already; send overwrite")
    try:
        config, summary = await import_models_file(
            uow, box, Path(path), os.environ, created_by=caller.token_id
        )
    except ModelConfigError as error:
        raise ApiError(409, "config.models_invalid", str(error)) from None
    issues = await _check(request, uow, box, config)
    if has_errors(issues):
        raise ApiError(
            409,
            "config.invalid",
            "The file's configuration cannot work as imported, so nothing was saved",
            issues=[i.model_dump() for i in _views(issues) if i.severity == "error"],
        )
    new = await uow.documents.put(MODELS, config.model_dump(mode="json"), version=version)
    await uow.audit.record(
        token_id=caller.token_id,
        token_name=caller.name,
        action="models.import",
        target_kind="models",
        target_id=None,
        fields=_touched(config),
    )
    await uow.config.bump()
    await uow.commit()
    response.headers["ETag"] = etag(new)
    return ImportView(
        models=config,
        version=new,
        connections_created=summary.connections_created,
        connections_reused=summary.connections_reused,
        keys_stored=summary.keys_stored,
        notes=summary.notes,
    )


@router.get("/system", summary="The system limits", responses=problem_responses(401, 403))
async def get_system(_: Owner, uow: Uow, response: Response) -> SystemView:
    found = await uow.documents.get(SYSTEM)
    response.headers["ETag"] = etag(found[1] if found else 0)
    if found is None:
        return SystemView(settings=SystemSettings(), version=0, source="default")
    return SystemView(
        settings=SystemSettings.model_validate(found[0]), version=found[1], source="database"
    )


@router.put(
    "/system",
    summary="Change the system limits",
    responses=problem_responses(401, 403, 409, 422),
)
async def put_system(
    body: SystemSettings,
    request: Request,
    caller: Owner,
    uow: Uow,
    response: Response,
    version: Annotated[int, Depends(if_match)],
) -> SystemView:
    """The API applies them at once, and again whenever it starts."""
    new = await uow.documents.put(SYSTEM, body.model_dump(mode="json"), version=version)
    await uow.audit.record(
        token_id=caller.token_id,
        token_name=caller.name,
        action="system.update",
        target_kind="system",
        target_id=None,
        fields=["rate_limit_per_minute", "auth_failures_per_minute"],
    )
    await uow.commit()
    limits = request.app.state.rate_limits
    limits.per_minute, limits.failures_per_minute = (
        body.rate_limit_per_minute,
        body.auth_failures_per_minute,
    )
    response.headers["ETag"] = etag(new)
    return SystemView(settings=body, version=new, source="database")


async def apply_saved_limits(app: FastAPI) -> None:
    """Put the saved system limits in force, as the API starts. With none saved, or no database to
    ask, the environment's values stay."""
    try:
        async with SqlUnitOfWork(app.state.sessions) as uow:
            found = await uow.documents.get(SYSTEM)
        if found is None:
            return
        saved = SystemSettings.model_validate(found[0])
    except Exception:
        _log.warning("the saved system limits could not be read; the defaults stay", exc_info=False)
        return
    limits = app.state.rate_limits
    limits.per_minute = saved.rate_limit_per_minute
    limits.failures_per_minute = saved.auth_failures_per_minute
