"""What this server is and can do, without a token: an app calls it before it signs in."""

from __future__ import annotations

import datetime as dt
from pathlib import Path

from fastapi import APIRouter, Request
from pydantic import BaseModel, Field

from novelist import __version__
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.model_config import ModelConfigError, configured_tiers
from novelist.api.deps import Owner, Uow
from novelist.api.limits import LIMITS, MAX_JOB_USD, MAX_NOVEL_USD
from novelist.api.problems import problem_responses
from novelist.api.tiers import configured

router = APIRouter(tags=["server"])

API_VERSION = "v1"
MIN_APP_VERSION = "1.0.0"
"""The oldest app this server's API still suits. Raised only by a breaking change."""

FEATURES: dict[str, bool] = {
    "pairing": True,
    "admin_config": True,
    "web_app": False,
    "worker_status": True,
    "adult_content": False,  # on only when the operator turns it on (NOVELIST_ADULT_CONTENT)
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


async def configuration_state(request: Request) -> tuple[bool | None, int]:
    """Whether any tier is configured (``None`` when there is nothing to look at) and the
    configuration's version. If the database cannot be asked, the file alone answers."""
    try:
        async with SqlUnitOfWork(request.app.state.sessions) as uow:
            version = await uow.config.version()
            summary = await configured(request, uow)
    except Exception:
        return _from_file(request), 0
    if summary is None:
        return None, version
    return (bool(summary.tiers) if summary.readable else False), version


def _from_file(request: Request) -> bool | None:
    path = request.app.state.models_file()
    if path is None:
        return None
    try:
        return bool(configured_tiers(Path(path)))
    except ModelConfigError:
        return False


@router.get("/v1/info", summary="What this server is and can do")
async def info(request: Request) -> Info:
    models_ready, config_version = await configuration_state(request)
    return Info(
        name="Novelist",
        version=__version__,
        api_version=API_VERSION,
        app=AppCompatibility(min_version=MIN_APP_VERSION, max_version=None),
        languages=["en", "bn"],
        features={
            **FEATURES,
            "web_app": bool(getattr(request.app.state, "serves_app", False)),
            "adult_content": bool(request.app.state.adult_content()),
        },
        limits=LIMITS,
        max_job_usd=MAX_JOB_USD,
        max_novel_usd=MAX_NOVEL_USD,
        models_configured=models_ready,
        config_version=config_version,
    )


WORKER_ALIVE_SECONDS = 30
"""A worker beats every ten seconds; it counts as alive for three beats."""


class WorkerView(BaseModel):
    id: str
    version: str
    started_at: dt.datetime
    beat_at: dt.datetime


class WorkerStatus(BaseModel):
    alive: bool = Field(description="At least one worker has sent a heartbeat recently.")
    alive_within_seconds: int
    workers: list[WorkerView]
    queued_jobs: int = Field(description="Jobs waiting for a worker.")
    running_jobs: int


@router.get(
    "/v1/admin/worker",
    summary="Whether a worker is running, and how many jobs wait",
    responses=problem_responses(401, 403),
)
async def worker_status(owner: Owner, uow: Uow) -> WorkerStatus:
    """With no worker, a started job stays queued; this is how an app can say so."""
    now = dt.datetime.now(dt.UTC)
    beats = await uow.workers.recent(since=now - dt.timedelta(seconds=WORKER_ALIVE_SECONDS))
    depth = await uow.workers.queue_depth()
    return WorkerStatus(
        alive=bool(beats),
        alive_within_seconds=WORKER_ALIVE_SECONDS,
        workers=[
            WorkerView(id=b.id, version=b.version, started_at=b.started_at, beat_at=b.beat_at)
            for b in beats
        ],
        queued_jobs=depth["queued"],
        running_jobs=depth["running"],
    )
