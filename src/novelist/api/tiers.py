"""Which model tiers the worker can run, as far as this server can tell."""

from __future__ import annotations

from pathlib import Path

from fastapi import Request

from novelist.adapters.model_config import ModelConfigError, adult_route, configured_tiers
from novelist.api.problems import ApiError
from novelist.application.routing import Role, Tier, role_tier
from novelist.domain.manuscript import Language


def known_tiers(request: Request) -> dict[Tier, list[tuple[str, str]]] | None:
    """What the worker's model file configures, or ``None`` if this server has no such file."""
    path = request.app.state.models_file()
    if path is None:
        return None
    try:
        return configured_tiers(Path(path))
    except ModelConfigError:
        return None


def check_tiers(request: Request, wanted: dict[Role, Tier]) -> None:
    """Refuse a tier the worker could not run. With no model file to look at, accept the request:
    the worker still fails a job that asks for a tier it lacks, with a stable code."""
    known = known_tiers(request)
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


def check_adult_route(request: Request, wanted: dict[Role, Tier], language: Language) -> None:
    """Refuse a job for an explicit novel that the configured models could not serve: every role
    needs a model marked uncensored on its tier, and the safety classifier must be configured.
    With no model file to look at, accept the request: the worker still fails the job."""
    path = request.app.state.models_file()
    if path is None:
        return
    try:
        allowed, has_classifier = adult_route(Path(path))
    except ModelConfigError:
        return
    needed = {wanted.get(role) or role_tier(role, language) for role in Role}
    missing = sorted(t.value for t in needed - allowed)
    if missing:
        raise ApiError(
            409,
            "model.no_uncensored_route",
            "An explicit novel needs a model marked uncensored on every tier it uses",
            tiers=missing,
        )
    if not has_classifier:
        raise ApiError(
            409,
            "floor.classifier_unavailable",
            "An explicit novel needs the safety classifier to be configured",
        )
