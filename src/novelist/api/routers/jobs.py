"""Jobs: start setup and generation, follow them (by polling or as a stream), and steer them.

Starting a job returns ``202`` with its location at once; the work runs in the worker. A request
may carry an ``Idempotency-Key``: repeating it returns the original answer instead of a second job,
and reusing it for a different request is refused.
"""

from __future__ import annotations

import asyncio
import datetime as dt
from collections.abc import AsyncGenerator
from decimal import Decimal
from typing import Annotated, Any, Literal

from fastapi import APIRouter, Depends, Header, Query, Request
from fastapi.responses import JSONResponse
from fastapi.sse import EventSourceResponse, ServerSentEvent
from pydantic import BaseModel, Field

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.api.deps import (
    AGENT_DENIED,
    AGENT_EXPORTS_ONLY,
    NOT_AGENT,
    Caller,
    Jobs,
    Uow,
    agent_may_steer,
    principal_for,
)
from novelist.api.models import (
    BranchName,
    Cursor,
    Id,
    IdPath,
    JobBudget,
    Page,
    PageSize,
    RequestModel,
    page_of,
)
from novelist.api.problems import ApiError, problem_responses
from novelist.api.routers.novels import branch_of, ensure_idle, load
from novelist.api.tiers import check_adult_route, check_tiers
from novelist.application.routing import Role as AgentRole
from novelist.application.routing import Tier
from novelist.domain.auth import Principal, Role, allows
from novelist.domain.documents import ExportFormat
from novelist.domain.idempotency import Conflict, InProgress, Replay, derived_id, request_hash
from novelist.domain.ids import new_id
from novelist.domain.jobs import TERMINAL, Job, JobKind, JobStatus

router = APIRouter(tags=["jobs"])
_ERRORS = problem_responses(401, 403, 404, 409, 422)
Key = Annotated[
    str | None,
    Header(
        alias="Idempotency-Key",
        pattern=r"^[A-Za-z0-9._:-]{1,128}$",
        description="Repeat a request safely: the same key and body return the first answer. "
        "1 to 128 letters, digits, dots, colons, dashes or underscores.",
    ),
]
POLL_SECONDS = 1.0
KEEPALIVE_SECONDS = 15.0
MAX_STREAM_SECONDS = 3600.0
_FINISHED = TERMINAL | {JobStatus.FAILED}


class SetupRequest(RequestModel):
    brief: str = Field(min_length=1, max_length=20_000, description="What the novel is about.")
    chapters: int = Field(default=3, ge=1, le=40)
    scenes_per_chapter: int = Field(default=3, ge=1, le=12)
    gate_bible: bool = Field(default=False, description="Pause for approval after the bible.")
    gate_outline: bool = Field(default=False, description="Pause for approval after the outline.")
    budget_usd: JobBudget | None = None


class GenerateRequest(RequestModel):
    chapters: list[int] | None = Field(
        default=None, max_length=1000, description="Chapter numbers to write; all if omitted."
    )
    force_editor: bool = False
    mode: Literal["autonomous", "gated", "cowrite"] = Field(
        default="autonomous",
        description="`gated` pauses where `gates` says; `cowrite` pauses before each scene so a "
        "person can direct it or write it, and the job then reads what they wrote.",
    )
    gates: list[Literal["scene", "chapter"]] = Field(
        default_factory=list,
        max_length=2,
        description="For `gated`: pause after each `scene` and/or each `chapter`.",
    )
    budget_usd: JobBudget | None = None


class JobView(BaseModel):
    id: str
    novel_id: str
    kind: JobKind
    status: JobStatus
    error_code: str | None
    created_at: dt.datetime | None
    finished_at: dt.datetime | None
    waiting_gate: str | None = Field(
        default=None,
        description="While `waiting_for_approval`, the gate to answer with `approve`: `bible`, "
        "`outline`, `scene` or `chapter`. Only `GET /v1/jobs/{id}` fills it.",
    )


class EventView(BaseModel):
    id: int = Field(description="Pass the last one you saw as `after` to continue.")
    type: str
    data: dict[str, Any]


class EventPage(BaseModel):
    items: list[EventView]
    cursor: int = Field(
        description="Send as `after` next time; equals `after` when nothing is new."
    )
    status: JobStatus = Field(description="The job's status now, so a poller knows when to stop.")


class Approval(RequestModel):
    gate: str = Field(pattern=r"^(bible|outline|budget|scene|chapter)$")
    approved: bool = True


class BudgetBody(RequestModel):
    usd: JobBudget | None = Field(description="The job's cap; null removes it.")


def view(job: Job) -> JobView:
    return JobView(
        id=job.id,
        novel_id=job.novel_id,
        kind=job.kind,
        status=job.status,
        error_code=job.error_code,
        created_at=job.created_at,
        finished_at=job.finished_at,
    )


async def start(
    request: Request,
    caller: Principal,
    uow: Uow,
    jobs: Jobs,
    novel_id: str,
    kind: JobKind,
    params: dict[str, Any],
    budget: Decimal | None,
    key: str | None,
    body: dict[str, Any],
) -> JSONResponse:
    """Create the job row, queue it, and answer 202. With a key, a retry finds the same job."""
    path = request.url.path
    if key is not None:
        outcome = await uow.idempotency.begin(
            caller.token_id, key, request_hash("POST", path, body)
        )
        if isinstance(outcome, Replay):
            await uow.commit()
            return _accepted(outcome.response, replayed=True)
        if isinstance(outcome, Conflict):
            raise ApiError(
                409,
                "idempotency.key_reused",
                "This Idempotency-Key was used for a different request",
            )
        if isinstance(outcome, InProgress):
            raise ApiError(
                409,
                "idempotency.in_progress",
                "The first request with this Idempotency-Key is still being handled",
                headers={"Retry-After": "1"},
            )
    novel = await load(uow, novel_id)
    tiers = _requested_tiers(novel.role_tiers)
    await check_tiers(request, uow, tiers)
    if tiers:  # fixed now, so a replayed workflow picks the same agents however settings change
        params = {**params, "role_tiers": {r.value: t.value for r, t in tiers.items()}}
    # An explicit novel's models are fixed too: only allowed ones. An export calls no model.
    if novel.content.explicit and kind is not JobKind.EXPORT:
        await check_adult_route(request, uow, tiers, novel.language)
        params = {**params, "adult": True}
    job_id = derived_id(caller.token_id, key) if key else new_id()
    existing = await _existing(uow, job_id)
    if existing is None:
        await ensure_idle(uow, novel_id, "This novel already has a job in progress")
        job = Job(id=job_id, novel_id=novel_id, kind=kind, status=JobStatus.QUEUED, params=params)
        await uow.jobs.create(job)
    else:  # a retry after the first attempt created the job but did not finish answering
        job = existing
    await uow.commit()  # the job (and the key's claim) exist before anything is queued
    if budget is not None:
        await jobs.set_budget(job.id, budget)
    await jobs.enqueue(job)
    answer = view(job).model_dump(mode="json")
    if key is not None:
        await uow.idempotency.complete(caller.token_id, key, status_code=202, response=answer)
        await uow.commit()
    return _accepted(answer, replayed=False)


def _requested_tiers(stored: dict[str, str]) -> dict[AgentRole, Tier]:
    chosen: dict[AgentRole, Tier] = {}
    for role, tier in stored.items():
        try:
            chosen[AgentRole(role)] = Tier(tier)
        except ValueError:
            continue
    return chosen


async def _existing(uow: Uow, job_id: str) -> Job | None:
    try:
        return await uow.jobs.get(job_id)
    except Exception:
        return None


def _accepted(answer: dict[str, Any], *, replayed: bool) -> JSONResponse:
    headers = {"Location": f"/v1/jobs/{answer['id']}"}
    if replayed:
        headers["Idempotency-Replayed"] = "true"
    return JSONResponse(answer, status_code=202, headers=headers)


def editor_on(caller: Principal, novel_id: str) -> None:
    have = caller.role_on(novel_id)
    if have is None:
        raise ApiError(404, "storage.not_found", "Not found")
    if not allows(have, Role.EDITOR):
        raise ApiError(403, "auth.forbidden", "This needs the editor role")


@router.post(
    "/v1/novels/{novel_id}/jobs/setup",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    status_code=202,
    response_model=JobView,
    summary="Start setup: the story bible, then the chapter outlines",
    responses=_ERRORS,
)
async def start_setup(
    novel_id: IdPath,
    body: SetupRequest,
    request: Request,
    caller: Caller,
    uow: Uow,
    jobs: Jobs,
    idempotency_key: Key = None,
) -> JSONResponse:
    editor_on(caller, novel_id)
    params = {
        "brief": body.brief,
        "chapters": body.chapters,
        "scenes_per_chapter": body.scenes_per_chapter,
        "gate_bible": body.gate_bible,
        "gate_outline": body.gate_outline,
    }
    return await start(
        request,
        caller,
        uow,
        jobs,
        novel_id,
        JobKind.SETUP,
        params,
        body.budget_usd,
        idempotency_key,
        body.model_dump(mode="json"),
    )


@router.post(
    "/v1/novels/{novel_id}/jobs/generate",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    status_code=202,
    response_model=JobView,
    summary="Start generation: write the scenes of the outlined chapters",
    responses=_ERRORS,
)
async def start_generate(
    novel_id: IdPath,
    body: GenerateRequest,
    request: Request,
    caller: Caller,
    uow: Uow,
    jobs: Jobs,
    branch_name: BranchName = None,
    idempotency_key: Key = None,
) -> JSONResponse:
    editor_on(caller, novel_id)
    params: dict[str, Any] = {
        "chapters": body.chapters,
        "force_editor": body.force_editor,
        "mode": body.mode,
        "gates": body.gates,
    }
    if branch_name is not None:
        params["branch_id"] = (await branch_of(uow, novel_id, branch_name)).id
    return await start(
        request,
        caller,
        uow,
        jobs,
        novel_id,
        JobKind.GENERATE,
        params,
        body.budget_usd,
        idempotency_key,
        body.model_dump(mode="json") | {"branch": branch_name},
    )


class ExportRequest(RequestModel):
    format: ExportFormat = Field(description="markdown, epub or docx.")


@router.post(
    "/v1/novels/{novel_id}/jobs/export",
    status_code=202,
    response_model=JobView,
    summary="Render the manuscript as Markdown, EPUB or DOCX",
    responses=problem_responses(401, 403, 404, 409, 422),
)
async def start_export(
    novel_id: IdPath,
    body: ExportRequest,
    request: Request,
    caller: Caller,
    uow: Uow,
    jobs: Jobs,
    idempotency_key: Key = None,
    branch_name: BranchName = None,
) -> JSONResponse:
    editor_on(caller, novel_id)
    params: dict[str, Any] = {"format": body.format.value}
    if branch_name is not None:
        params["branch_id"] = (await branch_of(uow, novel_id, branch_name)).id
    return await start(
        request,
        caller,
        uow,
        jobs,
        novel_id,
        JobKind.EXPORT,
        params,
        None,
        idempotency_key,
        body.model_dump(mode="json") | {"branch": branch_name},
    )


class RepairRequest(RequestModel):
    scene_ids: Annotated[list[Id], Field(max_length=500)] | None = Field(
        default=None, description="Only these scenes. Default: every stale scene."
    )
    budget_usd: JobBudget | None = None


@router.post(
    "/v1/novels/{novel_id}/jobs/repair",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    status_code=202,
    response_model=JobView,
    summary="Propose repairs for the scenes an edit left stale",
    responses=problem_responses(401, 403, 404, 409, 422),
)
async def start_repair(
    novel_id: IdPath,
    body: RepairRequest,
    request: Request,
    caller: Caller,
    uow: Uow,
    jobs: Jobs,
    branch_name: BranchName = None,
    idempotency_key: Key = None,
) -> JSONResponse:
    editor_on(caller, novel_id)
    params: dict[str, Any] = {"scene_ids": body.scene_ids}
    if branch_name is not None:
        params["branch_id"] = (await branch_of(uow, novel_id, branch_name)).id
    return await start(
        request,
        caller,
        uow,
        jobs,
        novel_id,
        JobKind.REPAIR,
        params,
        body.budget_usd,
        idempotency_key,
        body.model_dump(mode="json") | {"branch": branch_name},
    )


class ReviseRequest(RequestModel):
    budget_usd: JobBudget | None = None


@router.post(
    "/v1/novels/{novel_id}/scenes/{scene_id}/revise",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    status_code=202,
    response_model=JobView,
    summary="Read a scene a person changed and bring canon in line with it",
    responses=problem_responses(401, 403, 404, 409, 422),
)
async def start_revise(
    novel_id: IdPath,
    scene_id: IdPath,
    body: ReviseRequest,
    request: Request,
    caller: Caller,
    uow: Uow,
    jobs: Jobs,
    branch_name: BranchName = None,
    idempotency_key: Key = None,
) -> JSONResponse:
    editor_on(caller, novel_id)
    scene = await uow.manuscript.get_scene(scene_id)
    if scene is None or scene.novel_id != novel_id:
        raise ApiError(404, "storage.not_found", "Not found")
    branch = await branch_of(uow, novel_id, branch_name)
    if await uow.manuscript.head_revision(branch.id, scene_id) is None:
        raise ApiError(404, "manuscript.no_prose", "This scene has no prose yet")
    params: dict[str, Any] = {"scene_id": scene_id}
    if branch_name is not None:
        params["branch_id"] = branch.id
    return await start(
        request,
        caller,
        uow,
        jobs,
        novel_id,
        JobKind.REVISE,
        params,
        body.budget_usd,
        idempotency_key,
        {"scene_id": scene_id, "branch": branch_name, **body.model_dump(mode="json")},
    )


@router.get("/v1/novels/{novel_id}/jobs", summary="A novel's jobs, newest first", responses=_ERRORS)
async def list_jobs(
    novel_id: IdPath,
    caller: Caller,
    uow: Uow,
    status: Annotated[JobStatus | None, Query()] = None,
    cursor: Cursor = None,
    limit: PageSize = 50,
) -> Page[JobView]:
    await load_visible(caller, uow, novel_id)
    rows = await uow.jobs.by_novel(novel_id, status=status, after=cursor, limit=limit + 1)
    return page_of([view(j) for j in rows], limit, lambda item: item.id)


async def load_visible(caller: Principal, uow: Uow, novel_id: str) -> None:
    if caller.role_on(novel_id) is None:
        raise ApiError(404, "storage.not_found", "Not found")
    await load(uow, novel_id)


async def job_for(caller: Principal, uow: Uow, job_id: str, need: Role) -> Job:
    """The job, if the caller can reach its novel at ``need``; otherwise it does not exist."""
    job = await uow.jobs.get(job_id)  # NotFoundError becomes the same 404
    have = caller.role_on(job.novel_id)
    if have is None:
        raise ApiError(404, "storage.not_found", "Not found")
    if not allows(have, need):
        raise ApiError(403, "auth.forbidden", f"This needs the {need.value} role")
    return job


@router.get("/v1/jobs/{job_id}", summary="Show a job", responses=_ERRORS)
async def get_job(job_id: IdPath, caller: Caller, uow: Uow) -> JobView:
    job = await job_for(caller, uow, job_id, Role.VIEWER)
    shown = view(job)
    if job.status is JobStatus.WAITING_FOR_APPROVAL:
        shown.waiting_gate = await uow.jobs.waiting_gate(job.id)
    return shown


@router.get(
    "/v1/jobs/{job_id}/events",
    summary="A job's events after a cursor (polling)",
    responses=_ERRORS,
)
async def list_events(
    job_id: IdPath,
    caller: Caller,
    uow: Uow,
    after: Annotated[int, Query(ge=0, description="The last event id you saw.")] = 0,
    limit: Annotated[int, Query(ge=1, le=500)] = 200,
) -> EventPage:
    job = await job_for(caller, uow, job_id, Role.VIEWER)
    events = await uow.jobs.events(job_id, after=after, limit=limit)
    return EventPage(
        items=[EventView(id=e.id, type=e.type, data=e.data) for e in events],
        cursor=events[-1].id if events else after,
        status=job.status,
    )


async def current(uow: Uow, caller: Principal) -> Principal:
    """The caller as they are now: a revoked or expired token is no longer anyone."""
    record = await uow.tokens.get(caller.token_id)
    if record is None or not record.usable(dt.datetime.now(dt.UTC)):
        raise ApiError(401, "auth.invalid_token", "The token is not valid")
    return await principal_for(uow, record)


async def can_watch(request: Request, caller: Caller, job_id: IdPath) -> None:
    """Refuse before the first byte. The stream is a generator, whose body runs only after the
    response has started, so this has to be a dependency: once started, the status cannot change."""
    async with SqlUnitOfWork(request.app.state.sessions) as uow:
        await job_for(caller, uow, job_id, Role.VIEWER)


Watchable = Depends(can_watch)


@router.get(
    "/v1/jobs/{job_id}/events/stream",
    response_class=EventSourceResponse,
    summary="A job's events as a server-sent event stream",
    responses=problem_responses(401, 403, 404, 422),
    dependencies=[Watchable],
)
async def stream_events(
    job_id: IdPath,
    request: Request,
    caller: Caller,
    after: Annotated[int, Query(ge=0, description="Start after this event id.")] = 0,
    last_event_id: Annotated[
        int | None,
        Header(ge=0, description="Sent by a reconnecting client; takes precedence over `after`."),
    ] = None,
) -> AsyncGenerator[ServerSentEvent]:
    sessions = request.app.state.sessions
    cursor = last_event_id if last_event_id is not None else after
    loop = asyncio.get_running_loop()
    started = last_sent = loop.time()
    while True:
        # A short transaction per poll: a stream never holds a connection while it waits, and a
        # token revoked or narrowed mid-stream ends the stream at the next poll.
        try:
            async with SqlUnitOfWork(sessions) as uow:
                job = await job_for(await current(uow, caller), uow, job_id, Role.VIEWER)
                events = await uow.jobs.events(job_id, after=cursor, limit=200)
        except ApiError:
            return  # revoked, expired or no longer allowed: end the stream
        for event in events:
            cursor = event.id
            last_sent = loop.time()
            yield ServerSentEvent(data=event.data, event=event.type, id=str(event.id))
        if events:
            continue  # more may be waiting: read again before sleeping
        if job.status in _FINISHED:
            yield ServerSentEvent(data={"status": job.status.value}, event="end", id=str(cursor))
            return
        now = loop.time()
        if now - started > MAX_STREAM_SECONDS:
            return  # a client reconnects with Last-Event-ID and carries on
        if now - last_sent >= KEEPALIVE_SECONDS:
            last_sent = now
            yield ServerSentEvent(comment="keepalive")
        await asyncio.sleep(POLL_SECONDS)


@router.post(
    "/v1/jobs/{job_id}/cancel",
    openapi_extra=AGENT_EXPORTS_ONLY,
    summary="Stop a job",
    responses=_ERRORS,
)
async def cancel_job(job_id: IdPath, caller: Caller, uow: Uow, jobs: Jobs) -> JobView:
    agent_may_steer(caller, (await job_for(caller, uow, job_id, Role.EDITOR)).kind)
    await jobs.cancel(job_id)
    return view(await uow.jobs.get(job_id))


@router.post(
    "/v1/jobs/{job_id}/resume",
    openapi_extra=AGENT_EXPORTS_ONLY,
    status_code=202,
    summary="Continue a job that failed, is paused for budget, or lost its worker",
    responses=_ERRORS,
)
async def resume_job(job_id: IdPath, caller: Caller, uow: Uow, jobs: Jobs) -> JobView:
    agent_may_steer(caller, (await job_for(caller, uow, job_id, Role.EDITOR)).kind)
    try:
        await jobs.resume(job_id)
    except ValueError as error:
        raise ApiError(409, "job.cannot_resume", "This job cannot be resumed") from error
    return view(await uow.jobs.get(job_id))


@router.post(
    "/v1/jobs/{job_id}/approve",
    openapi_extra=AGENT_EXPORTS_ONLY,
    status_code=202,
    summary="Answer a gate the job is waiting at",
    responses=_ERRORS,
)
async def approve_job(
    job_id: IdPath, body: Approval, caller: Caller, uow: Uow, jobs: Jobs
) -> JobView:
    agent_may_steer(caller, (await job_for(caller, uow, job_id, Role.EDITOR)).kind)
    try:
        await jobs.approve(job_id, body.gate, approved=body.approved)
    except LookupError as error:
        raise ApiError(409, "job.not_started", "The job has not started yet") from error
    return view(await uow.jobs.get(job_id))


@router.put(
    "/v1/jobs/{job_id}/budget",
    openapi_extra=AGENT_EXPORTS_ONLY,
    summary="Set a job's USD cap",
    responses=_ERRORS,
)
async def set_budget(
    job_id: IdPath, body: BudgetBody, caller: Caller, uow: Uow, jobs: Jobs
) -> JobView:
    agent_may_steer(caller, (await job_for(caller, uow, job_id, Role.EDITOR)).kind)
    await jobs.set_budget(job_id, body.usd)
    return view(await uow.jobs.get(job_id))
