"""What a novel has spent, and the settings that steer it: a spending cap and a tier per role."""

from __future__ import annotations

from decimal import Decimal
from typing import Annotated

from fastapi import APIRouter, Depends, Request, Response
from pydantic import BaseModel, Field

from novelist.adapters.reports import Usage, usage_summary
from novelist.api.deps import AGENT_DENIED, NOT_AGENT, Caller, Owner, Uow, novel_role
from novelist.api.etags import etag, if_match
from novelist.api.models import IdPath, NovelBudget, RequestModel
from novelist.api.problems import problem_responses
from novelist.api.routers.jobs import job_for
from novelist.api.routers.novels import load
from novelist.api.tiers import check_tiers, known_tiers
from novelist.application.routing import Role, Tier, role_tier
from novelist.domain.auth import Principal
from novelist.domain.auth import Role as Access

router = APIRouter(tags=["usage"])
_ERRORS = problem_responses(401, 403, 404, 412, 422, 428)
Editor = Annotated[Principal, Depends(novel_role(Access.EDITOR))]
Money = Annotated[Decimal, Field(max_digits=14, decimal_places=6)]


class RoleUsageView(BaseModel):
    role: str
    calls: int
    settled_usd: Money
    in_flight_usd: Money
    unresolved_usd: Money
    input_tokens: int
    output_tokens: int


class UsageView(BaseModel):
    settled_usd: Money = Field(description="Billed and known.")
    in_flight_usd: Money = Field(description="Reserved for a call of a job that is still working.")
    unresolved_usd: Money = Field(
        description="Reserved for a call that never settled after its job ended: it may have been "
        "billed, so it counts against the cap."
    )
    total_usd: Money = Field(description="What the cap counts: settled + in flight + unresolved.")
    budget_usd: Money | None = Field(description="The cap that applies, if any.")
    remaining_usd: Money | None
    words: int | None = Field(description="Words in the manuscript now; absent for one job.")
    usd_per_thousand_words: Money | None
    roles: list[RoleUsageView]


class NovelSettings(RequestModel):
    usd_budget: NovelBudget | None = Field(
        default=None, description="Cap on all spend on this novel; null for none."
    )
    role_tiers: dict[Role, Tier] = Field(
        default_factory=dict,
        description="Roles that should use a tier other than their default.",
    )


class SettingsView(NovelSettings):
    version: int
    defaults: dict[Role, Tier] = Field(description="The tier each role uses unless overridden.")
    configured_tiers: list[Tier] | None = Field(
        description="Tiers the worker can run; null if this server does not know."
    )


class TierModels(BaseModel):
    tier: Tier
    models: list[str] = Field(description="`provider/model`, in the order they are tried.")


class ModelsView(BaseModel):
    configured: bool
    tiers: list[TierModels]
    defaults: dict[Role, Tier]


def usage_view(usage: Usage, cap: Decimal | None, *, with_words: bool = True) -> UsageView:
    remaining = None if cap is None else max(cap - usage.total_usd, Decimal(0))
    per_k = usage.usd_per_thousand_words
    per_k = None if per_k is None else per_k.quantize(Decimal("0.000001"))
    return UsageView(
        settled_usd=usage.settled_usd,
        in_flight_usd=usage.in_flight_usd,
        unresolved_usd=usage.unresolved_usd,
        total_usd=usage.total_usd,
        budget_usd=cap,
        remaining_usd=remaining,
        words=usage.words if with_words else None,
        usd_per_thousand_words=per_k if with_words else None,
        roles=[
            RoleUsageView(
                role=r.role,
                calls=r.calls,
                settled_usd=r.settled_usd,
                in_flight_usd=r.in_flight_usd,
                unresolved_usd=r.unresolved_usd,
                input_tokens=r.input_tokens,
                output_tokens=r.output_tokens,
            )
            for r in usage.roles
        ],
    )


@router.get("/v1/novels/{novel_id}/usage", summary="What the novel has spent", responses=_ERRORS)
async def novel_usage(novel_id: IdPath, _: Editor, uow: Uow, request: Request) -> UsageView:
    novel = await load(uow, novel_id)
    usage = await usage_summary(request.app.state.sessions, novel_id)
    return usage_view(usage, novel.usd_budget)


@router.get("/v1/jobs/{job_id}/usage", summary="What one job has spent", responses=_ERRORS)
async def job_usage(job_id: IdPath, caller: Caller, uow: Uow, request: Request) -> UsageView:
    job = await job_for(caller, uow, job_id, Access.EDITOR)
    cap = await _job_cap(request, job.id)
    usage = await usage_summary(request.app.state.sessions, job.novel_id, job.id)
    return usage_view(usage, cap, with_words=False)


async def _job_cap(request: Request, job_id: str) -> Decimal | None:
    from sqlalchemy import select

    from novelist.adapters.db.models import JobRow

    async with request.app.state.sessions() as session:
        return await session.scalar(select(JobRow.usd_budget).where(JobRow.id == job_id))


async def settings_view(request: Request, uow: Uow, novel) -> SettingsView:
    known = await known_tiers(request, uow)
    chosen: dict[Role, Tier] = {}
    for role, tier in novel.role_tiers.items():
        try:
            chosen[Role(role)] = Tier(tier)
        except ValueError:
            continue
    return SettingsView(
        usd_budget=novel.usd_budget,
        role_tiers=chosen,
        version=novel.version,
        defaults={role: role_tier(role, novel.language) for role in Role},
        configured_tiers=None if known is None else sorted(known),
    )


@router.get(
    "/v1/novels/{novel_id}/settings",
    summary="The novel's spending cap and model tiers",
    responses=_ERRORS,
)
async def get_settings(
    novel_id: IdPath, _: Editor, uow: Uow, request: Request, response: Response
) -> SettingsView:
    novel = await load(uow, novel_id)
    response.headers["ETag"] = etag(novel.version)
    return await settings_view(request, uow, novel)


@router.put(
    "/v1/novels/{novel_id}/settings",
    dependencies=[NOT_AGENT],
    openapi_extra=AGENT_DENIED,
    summary="Replace the novel's spending cap and model tiers",
    responses=_ERRORS,
)
async def put_settings(
    novel_id: IdPath,
    body: NovelSettings,
    _: Annotated[Principal, Depends(novel_role(Access.OWNER))],
    uow: Uow,
    request: Request,
    version: Annotated[int, Depends(if_match)],
    response: Response,
) -> SettingsView:
    await load(uow, novel_id)
    await check_tiers(request, uow, body.role_tiers)
    novel = await uow.manuscript.set_novel_settings(
        novel_id,
        expected_version=version,
        usd_budget=body.usd_budget,
        role_tiers={role.value: tier.value for role, tier in body.role_tiers.items()},
    )
    await uow.commit()
    response.headers["ETag"] = etag(novel.version)
    return await settings_view(request, uow, novel)


@router.get(
    "/v1/models",
    summary="The model tiers the server's worker can run (owner token)",
    responses=problem_responses(401, 403),
)
async def get_models(_: Owner, request: Request, uow: Uow) -> ModelsView:
    known = await known_tiers(request, uow)
    return ModelsView(
        configured=known is not None,
        tiers=[
            TierModels(tier=tier, models=[f"{p}/{m}" for p, m in entries])
            for tier, entries in sorted((known or {}).items(), key=lambda kv: kv[0].value)
        ],
        defaults={role: role_tier(role, "en") for role in Role},
    )
