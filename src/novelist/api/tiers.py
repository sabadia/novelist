"""Which model tiers the worker can run, as far as this server can tell."""

from __future__ import annotations

from pathlib import Path

from fastapi import Request

from novelist.adapters.model_config import ModelConfigError, configured_tiers
from novelist.api.problems import ApiError
from novelist.application.routing import Role, Tier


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
