"""Which model tiers the worker can run, as far as this server can tell.

What the worker runs is the model configuration saved in the database when there is one, and the
models file otherwise; this reads the same two places in the same order.
"""

from __future__ import annotations

from pathlib import Path

from fastapi import Request
from pydantic import ValidationError

from novelist.adapters.config_runtime import Summary, summarize
from novelist.adapters.model_config import ModelConfigError, adult_route, configured_tiers
from novelist.api.problems import ApiError
from novelist.application.ports import UnitOfWork
from novelist.application.routing import Role, Tier, role_tier
from novelist.domain.manuscript import Language
from novelist.domain.modelconfig import ModelsConfig

MODELS_DOCUMENT = "models"


async def configured(request: Request, uow: UnitOfWork) -> Summary | None:
    """What the worker would run, or ``None`` when this server has neither a saved configuration nor
    a models file to look at. One that cannot be read comes back with ``readable`` false."""
    found = await uow.documents.get(MODELS_DOCUMENT)
    if found is not None:
        try:
            config = ModelsConfig.model_validate(found[0])
        except ValidationError:
            return Summary("database", {}, frozenset(), readable=False)
        return summarize(config, {r.id: r for r in await uow.providers.all()})
    path = request.app.state.models_file()
    if path is None:
        return None
    try:
        return Summary("file", configured_tiers(Path(path)), adult_route(Path(path)))
    except ModelConfigError:
        return Summary("file", {}, frozenset(), readable=False)


async def known_tiers(
    request: Request, uow: UnitOfWork
) -> dict[Tier, list[tuple[str, str]]] | None:
    summary = await configured(request, uow)
    return summary.tiers if summary is not None and summary.readable else None


async def check_tiers(request: Request, uow: UnitOfWork, wanted: dict[Role, Tier]) -> None:
    """Refuse a tier the worker could not run. With nothing to look at, accept the request: the
    worker still fails a job that asks for a tier it lacks, with a stable code."""
    known = await known_tiers(request, uow)
    if known is None:
        return
    missing = sorted({t.value for t in wanted.values() if t not in known})
    if missing:
        raise ApiError(
            422,
            "settings.tier_unconfigured",
            "A requested model tier is not configured",
            tiers=missing,
        )


async def check_adult_route(
    request: Request, uow: UnitOfWork, wanted: dict[Role, Tier], language: Language
) -> None:
    """Refuse a job for an explicit novel that the configured models could not serve: every role
    needs a model marked uncensored on its tier. The classifier is optional, so it is not checked.
    With nothing to look at, accept the request: the worker still fails the job."""
    summary = await configured(request, uow)
    if summary is None or not summary.readable:
        return
    needed = {wanted.get(role) or role_tier(role, language) for role in Role}
    missing = sorted(t.value for t in needed - summary.uncensored)
    if missing:
        raise ApiError(
            409,
            "model.no_uncensored_route",
            "An explicit novel needs a model marked uncensored on every tier it uses",
            tiers=missing,
        )
