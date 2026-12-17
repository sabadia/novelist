"""Novels: create, read, edit with an ETag, and delete."""

from __future__ import annotations

from typing import Annotated, Literal

from fastapi import APIRouter, Depends, Request, Response
from pydantic import BaseModel, Field

from novelist.api.deps import Caller, Uow, novel_role
from novelist.api.etags import etag, if_match
from novelist.api.models import Cursor, IdPath, Page, PageSize, RequestModel, page_of
from novelist.api.problems import ApiError, problem_responses
from novelist.domain.auth import Principal, Role, allows
from novelist.domain.content import ContentProfile
from novelist.domain.ids import new_id
from novelist.domain.jobs import JobStatus
from novelist.domain.manuscript import Branch, Language, Novel

router = APIRouter(prefix="/v1/novels", tags=["novels"])
_ERRORS = problem_responses(401, 403, 404, 412, 422, 428)
_ACTIVE = (
    JobStatus.QUEUED,
    JobStatus.RUNNING,
    JobStatus.WAITING_FOR_APPROVAL,
    JobStatus.PAUSED_FOR_BUDGET,
)
Rule = Annotated[str, Field(min_length=1, max_length=2000)]


class NovelCreate(RequestModel):
    title: str = Field(min_length=1, max_length=200)
    language: Literal["en", "bn"]
    premise: str = Field(default="", max_length=20_000)
    style_guide: str = Field(default="", max_length=20_000)
    content: ContentProfile = Field(
        default_factory=ContentProfile,
        description="The genre, rating, form and lanes. An explicit novel needs the server's "
        "adult-content switch on and a token the owner allowed explicit novels.",
    )


class NovelPatch(RequestModel):
    title: str | None = Field(default=None, min_length=1, max_length=200)
    premise: str | None = Field(default=None, max_length=20_000)
    style_guide: str | None = Field(default=None, max_length=20_000)
    world_rules: list[Rule] | None = Field(default=None, max_length=200)
    arcs: list[Rule] | None = Field(default=None, max_length=200)
    content: ContentProfile | None = Field(
        default=None,
        description="Lanes can change at any time. The genre and rating are fixed once the story "
        "bible exists, and the minimum age can only go up.",
    )


class NovelView(BaseModel):
    id: str
    title: str
    language: Language
    premise: str
    style_guide: str
    world_rules: list[str]
    arcs: list[str]
    content: ContentProfile
    version: int


def view(novel: Novel) -> NovelView:
    return NovelView(
        id=novel.id,
        title=novel.title,
        language=novel.language,
        premise=novel.premise,
        style_guide=novel.style_guide,
        world_rules=list(novel.world_rules),
        arcs=list(novel.arcs),
        content=novel.content,
        version=novel.version,
    )


async def load(uow, novel_id: str) -> Novel:
    novel = await uow.manuscript.get_novel(novel_id)
    if novel is None:
        raise ApiError(404, "storage.not_found", "Not found")
    return novel


async def ensure_idle(uow, novel_id: str, title: str) -> None:
    """Refuse while a job is queued, running, waiting or paused: it is working on the novel."""
    for status in _ACTIVE:
        if await uow.jobs.by_novel(novel_id, status=status, limit=1):
            raise ApiError(409, "novel.has_active_jobs", title)


async def branch_of(uow, novel_id: str, name: str | None) -> Branch:
    """The named branch of a novel, or main when no name is given."""
    if name is None:
        return await uow.manuscript.main_branch(novel_id)
    found = await uow.branches.by_name(novel_id, name)
    if found is None:
        raise ApiError(404, "storage.not_found", "Not found")
    return found


def writer(caller: Principal) -> Principal:
    """A token that can write anywhere: editors and owners, not viewers."""
    if not allows(caller.role, Role.EDITOR):
        raise ApiError(403, "auth.forbidden", "This needs the editor role")
    return caller


def allow_explicit(request: Request, caller: Principal) -> None:
    """An explicit novel needs the server's switch on and a token the owner allowed it."""
    if not request.app.state.adult_content():
        raise ApiError(403, "content.adult_disabled", "This server does not allow explicit novels")
    if not caller.adult:
        raise ApiError(
            403, "content.consent_required", "The owner has not allowed this token explicit novels"
        )


@router.post(
    "",
    status_code=201,
    summary="Create a novel",
    responses=problem_responses(401, 403, 404, 412, 422, 428),
)
async def create_novel(
    body: NovelCreate, request: Request, caller: Caller, uow: Uow, response: Response
) -> NovelView:
    writer(caller)
    content = body.content.fitted_to(body.language)
    if content.explicit:
        allow_explicit(request, caller)
    novel = Novel(
        id=new_id(),
        title=body.title,
        language=body.language,
        premise=body.premise,
        style_guide=body.style_guide,
        content=content,
    )
    await uow.manuscript.create_novel(novel)
    if not caller.is_owner:  # whoever made it can reach it
        await uow.tokens.grant(caller.token_id, novel.id, Role.OWNER)
    await uow.commit()
    response.headers["Location"] = f"/v1/novels/{novel.id}"
    response.headers["ETag"] = etag(novel.version)
    return view(novel)


@router.get("", summary="List the novels the token can reach", responses=_ERRORS)
async def list_novels(
    caller: Caller, uow: Uow, cursor: Cursor = None, limit: PageSize = 50
) -> Page[NovelView]:
    only = None if caller.is_owner else set(caller.grants)
    rows = await uow.manuscript.list_novels(
        after=cursor, limit=limit + 1, only=only, exclude=caller.hidden
    )
    return page_of([view(n) for n in rows], limit, lambda item: item.id)


@router.get("/{novel_id}", summary="Show a novel", responses=_ERRORS)
async def get_novel(
    novel_id: IdPath,
    _: Annotated[Principal, Depends(novel_role(Role.VIEWER))],
    uow: Uow,
    response: Response,
) -> NovelView:
    novel = await load(uow, novel_id)
    response.headers["ETag"] = etag(novel.version)
    return view(novel)


async def check_content_change(
    request: Request, caller: Principal, uow, novel: Novel, new: ContentProfile
) -> None:
    """Lanes may change at any time. Going explicit needs what creating one needs; the genre and
    rating are fixed once the story bible exists; the minimum age only goes up."""
    old = novel.content
    if new.explicit and not old.explicit:
        allow_explicit(request, caller)
    started = bool(
        await uow.manuscript.entities(novel.id) or await uow.manuscript.chapters(novel.id)
    )
    if started and (new.genre, new.rating) != (old.genre, old.rating):
        raise ApiError(
            409,
            "novel.content_locked",
            "The genre and rating cannot change once the story is set up",
        )
    if new.min_age < old.min_age:
        raise ApiError(409, "novel.content_locked", "The minimum age can only be raised")


@router.patch("/{novel_id}", summary="Change a novel's brief or title", responses=_ERRORS)
async def patch_novel(
    novel_id: IdPath,
    body: NovelPatch,
    request: Request,
    caller: Annotated[Principal, Depends(novel_role(Role.EDITOR))],
    uow: Uow,
    version: Annotated[int, Depends(if_match)],
    response: Response,
) -> NovelView:
    changes = body.model_dump(exclude_unset=True, exclude={"content"})
    if body.content is not None:
        novel = await load(uow, novel_id)
        content = body.content.fitted_to(novel.language)
        await check_content_change(request, caller, uow, novel, content)
        changes["content"] = content
    novel = await uow.manuscript.update_novel(novel_id, expected_version=version, **changes)
    await uow.commit()
    response.headers["ETag"] = etag(novel.version)
    return view(novel)


@router.delete(
    "/{novel_id}",
    status_code=204,
    summary="Delete a novel and everything under it",
    responses=problem_responses(401, 403, 404, 409),
)
async def delete_novel(
    novel_id: IdPath, _: Annotated[Principal, Depends(novel_role(Role.OWNER))], uow: Uow
) -> Response:
    await load(uow, novel_id)
    await ensure_idle(uow, novel_id, "Cancel the novel's jobs before deleting it")
    await uow.manuscript.delete_novel(novel_id)
    await uow.commit()
    return Response(status_code=204)
