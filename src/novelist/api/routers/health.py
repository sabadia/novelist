"""Liveness and readiness, without a token: an orchestrator calls these."""

from __future__ import annotations

from fastapi import APIRouter, Request
from fastapi.responses import JSONResponse
from pydantic import BaseModel

from novelist.adapters.db.migrate import is_current
from novelist.api.problems import problem_responses, respond

router = APIRouter(tags=["health"])


class Status(BaseModel):
    status: str


@router.get("/healthz", summary="The process is up")
async def healthz() -> Status:
    return Status(status="ok")


@router.get(
    "/readyz",
    summary="The process can serve requests",
    response_model=Status,
    responses=problem_responses(503),
)
async def readyz(request: Request) -> Status | JSONResponse:
    problems: list[str] = []
    try:
        if not await is_current(request.app.state.engine):
            problems.append("database schema is behind the code")
    except Exception:
        problems.append("database is not reachable")
    if problems:
        return respond(request, 503, "service.not_ready", "Not ready", checks=problems)
    return Status(status="ready")
