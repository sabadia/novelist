"""What this server is and can do, without a token: an app calls it before it signs in."""

from __future__ import annotations

from pathlib import Path

from fastapi import APIRouter, Request
from pydantic import BaseModel, Field

from novelist import __version__
from novelist.adapters.model_config import ModelConfigError, configured_tiers
from novelist.api.limits import LIMITS, MAX_JOB_USD, MAX_NOVEL_USD

router = APIRouter(tags=["server"])

API_VERSION = "v1"
MIN_APP_VERSION = "1.0.0"
"""The oldest app this server's API still suits. Raised only by a breaking change."""

FEATURES: dict[str, bool] = {
    "pairing": False,
    "admin_config": False,
    "web_app": False,
    "worker_status": False,
}
"""Optional parts of the server an app may use. A part turns on when its code is in this build."""


class AppCompatibility(BaseModel):
    min_version: str = Field(description="The oldest app this server supports.")
    max_version: str | None = Field(
        description="The newest app known to work, or null when there is no known upper bound."
    )


class Info(BaseModel):
    name: str
    version: str = Field(description="The server's release version.")
    api_version: str = Field(description="The URL prefix of the API contract, such as `v1`.")
    app: AppCompatibility
    languages: list[str] = Field(description="Languages a novel can be written in.")
    features: dict[str, bool]
    limits: dict[str, int] = Field(description="Maximum lengths and counts the API accepts.")
    max_job_usd: int
    max_novel_usd: int
    models_configured: bool | None = Field(
        description="Whether the worker's model file configures any tier; null if this server has "
        "no model file to look at (the worker may still have one)."
    )
    config_version: int = Field(description="Changes when the server's configuration does.")


def models_configured(request: Request) -> bool | None:
    path = request.app.state.models_file()
    if path is None:
        return None
    try:
        return bool(configured_tiers(Path(path)))
    except ModelConfigError:
        return False


@router.get("/v1/info", summary="What this server is and can do")
async def info(request: Request) -> Info:
    return Info(
        name="Novelist",
        version=__version__,
        api_version=API_VERSION,
        app=AppCompatibility(min_version=MIN_APP_VERSION, max_version=None),
        languages=["en", "bn"],
        features={**FEATURES, "web_app": bool(getattr(request.app.state, "serves_app", False))},
        limits=LIMITS,
        max_job_usd=MAX_JOB_USD,
        max_novel_usd=MAX_NOVEL_USD,
        models_configured=models_configured(request),
        config_version=0,
    )
