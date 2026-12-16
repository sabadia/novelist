"""Canon: what the story has established, searchable, with the passages that support each claim."""

from __future__ import annotations

from typing import Annotated

from fastapi import APIRouter, Depends, Query, Response
from pydantic import BaseModel, Field

from novelist.api.deps import Uow, novel_role
from novelist.api.models import NO_NUL, BranchName, Id, IdPath, PageSize, RequestModel
from novelist.api.problems import ApiError, problem_responses
from novelist.api.routers.novels import branch_of, load
from novelist.domain.auth import Principal, Role
from novelist.domain.canon import (
    Asserted,
    Assertion,
    AssertionKind,
    AssertionStatus,
    Closed,
    Origin,
    Retracted,
)
from novelist.domain.ids import new_id

router = APIRouter(prefix="/v1/novels/{novel_id}", tags=["canon"])
Viewer = Annotated[Principal, Depends(novel_role(Role.VIEWER))]
Editor = Annotated[Principal, Depends(novel_role(Role.EDITOR))]


class EvidenceView(BaseModel):
    revision_id: str
    start: int = Field(description="Code points into the revision's text, inclusive.")
    end: int = Field(description="Code points into the revision's text, exclusive.")
    scene_id: str | None = Field(
        default=None, description="The revision's scene. Only `GET /canon/{id}` fills this."
    )
    scene_ordinal: int | None = Field(
        default=None, description="That scene's position. Only `GET /canon/{id}` fills this."
    )
    quote: str | None = Field(
        default=None, description="The cited words. Only `GET /canon/{id}` fills this."
    )


class AssertionView(BaseModel):
    id: str
    subject: str
    subject_name: str | None
    predicate: str
    object_entity: str | None
    object_name: str | None
    object_value: str | None
    kind: AssertionKind
    status: AssertionStatus
    origin: Origin
    valid_from: int
    valid_to: int | None
    story_time: int | None
    known_to: list[str] | None = Field(description="Who knows it; null means everyone.")
    evidence: list[EvidenceView]
    position: int = Field(description="Its place in the canon log; pass the last one as `after`.")


class AssertionPage(BaseModel):
    items: list[AssertionView]
    next_after: int | None = Field(
        description="Send as `after` for the next page; null at the end."
    )


def view(a: Assertion, names: dict[str, str]) -> AssertionView:
    return AssertionView(
        id=a.id,
        subject=a.subject,
        subject_name=names.get(a.subject),
        predicate=a.predicate,
        object_entity=a.object_entity,
        object_name=names.get(a.object_entity) if a.object_entity else None,
        object_value=a.object_value,
        kind=a.kind,
        status=a.status,
        origin=a.origin,
        valid_from=a.valid_from,
        valid_to=a.valid_to,
        story_time=a.story_time,
        known_to=None if a.known_to is None else list(a.known_to),
        evidence=[
            EvidenceView(revision_id=e.revision_id, start=e.start, end=e.end) for e in a.evidence
        ],
        position=a.seq,
    )


@router.get(
    "/canon",
    summary="Search what the story has established",
    responses=problem_responses(401, 403, 404, 422),
)
async def search_canon(
    novel_id: IdPath,
    _: Viewer,
    uow: Uow,
    text: Annotated[
        str | None, Query(max_length=200, pattern=NO_NUL, description="In the predicate or value.")
    ] = None,
    subject: Annotated[
        str | None, Query(max_length=64, pattern=NO_NUL, description="An entity id.")
    ] = None,
    predicate: Annotated[str | None, Query(max_length=100, pattern=NO_NUL)] = None,
    kind: AssertionKind | None = None,
    status: AssertionStatus | None = None,
    origin: Origin | None = None,
    as_of: Annotated[int | None, Query(ge=0, description="Only what holds at this scene.")] = None,
    after: Annotated[int | None, Query(ge=0, description="The last position seen.")] = None,
    limit: PageSize = 50,
    branch_name: BranchName = None,
) -> AssertionPage:
    await load(uow, novel_id)
    branch = await branch_of(uow, novel_id, branch_name)
    rows = await uow.canon.search(
        novel_id,
        branch.id,
        text=text,
        subject=subject,
        predicate=predicate,
        kind=kind,
        status=status,
        origin=origin,
        as_of=as_of,
        after_seq=after,
        limit=limit + 1,
    )
    names = {e.id: e.name for e in await uow.manuscript.entities(novel_id)}
    shown = rows[:limit]
    return AssertionPage(
        items=[view(a, names) for a in shown],
        next_after=shown[-1].seq if len(rows) > limit and shown else None,
    )


class AssertionCreate(RequestModel):
    subject: Id = Field(description="The entity it is about.")
    predicate: Annotated[str, Field(pattern=r"^[a-z][a-z0-9_]*$", max_length=60)] = Field(
        description="What is said of the subject, in lower snake case, for example `located_at`."
    )
    object_entity: Id | None = Field(default=None, description="The entity it points to.")
    object_value: Annotated[str, Field(min_length=1, max_length=2000)] | None = Field(
        default=None, description="A literal value, when it points to no entity."
    )
    kind: AssertionKind = AssertionKind.FACT
    valid_from: int = Field(default=0, ge=0, description="The scene it starts to hold at.")
    valid_to: int | None = Field(default=None, ge=1, description="The scene it stops holding at.")
    known_to: list[Id] | None = Field(
        default=None, max_length=200, description="The characters who know it; null: everyone."
    )
    story_time: int | None = None


class CloseBody(RequestModel):
    at: int = Field(ge=1, description="The scene it stops holding at (exclusive).")


async def _names(uow: Uow, novel_id: str) -> dict[str, str]:
    return {e.id: e.name for e in await uow.manuscript.entities(novel_id)}


async def _assertion(uow: Uow, novel_id: str, branch_id: str, assertion_id: str) -> Assertion:
    for a in await uow.canon.assertions(novel_id, branch_id):
        if a.id == assertion_id:
            return a
    raise ApiError(404, "storage.not_found", "Not found")


@router.post(
    "/canon",
    status_code=201,
    summary="State a fact the story must keep to",
    responses=problem_responses(401, 403, 404, 422),
)
async def add_assertion(
    novel_id: IdPath,
    body: AssertionCreate,
    _: Editor,
    uow: Uow,
    response: Response,
    branch_name: BranchName = None,
) -> AssertionView:
    await load(uow, novel_id)
    names = await _names(uow, novel_id)
    referenced = [
        body.subject,
        *([body.object_entity] if body.object_entity else []),
        *(body.known_to or []),
    ]
    unknown = sorted({i for i in referenced if i not in names})
    if unknown:
        raise ApiError(
            404,
            "canon.unknown_entity",
            "An entity named here is not in this novel",
            entities=unknown,
        )
    if (body.object_entity is None) == (body.object_value is None):
        raise ApiError(
            409, "canon.invalid_assertion", "Give exactly one of object_entity and object_value"
        )
    if body.valid_to is not None and body.valid_to <= body.valid_from:
        raise ApiError(409, "canon.invalid_assertion", "valid_to must be after valid_from")
    branch = await branch_of(uow, novel_id, branch_name)
    assertion = Assertion(
        id=new_id(),
        subject=body.subject,
        predicate=body.predicate,
        object_entity=body.object_entity,
        object_value=body.object_value,
        kind=body.kind,
        valid_from=body.valid_from,
        valid_to=body.valid_to,
        known_to=None if body.known_to is None else tuple(body.known_to),
        story_time=body.story_time,
        origin=Origin.AUTHOR,
    )
    await uow.canon.append(novel_id, branch.id, [Asserted(assertion=assertion)])
    await uow.commit()
    stored = await _assertion(uow, novel_id, branch.id, assertion.id)
    response.headers["Location"] = f"/v1/novels/{novel_id}/canon/{assertion.id}"
    return view(stored, names)


@router.get(
    "/canon/{assertion_id}",
    summary="One assertion",
    responses=problem_responses(401, 403, 404, 422),
)
async def get_assertion(
    novel_id: IdPath,
    assertion_id: IdPath,
    _: Viewer,
    uow: Uow,
    branch_name: BranchName = None,
) -> AssertionView:
    await load(uow, novel_id)
    branch = await branch_of(uow, novel_id, branch_name)
    shown = view(
        await _assertion(uow, novel_id, branch.id, assertion_id), await _names(uow, novel_id)
    )
    await _cite(uow, novel_id, shown.evidence)
    return shown


async def _cite(uow: Uow, novel_id: str, evidence: list[EvidenceView]) -> None:
    """Fill in where each span comes from and what it says, for revisions of this novel."""
    for span in evidence:
        revision = await uow.manuscript.revision(span.revision_id)
        scene = None if revision is None else await uow.manuscript.get_scene(revision.scene_id)
        if revision is None or scene is None or scene.novel_id != novel_id:
            continue
        span.scene_id = scene.id
        span.scene_ordinal = scene.ordinal
        span.quote = revision.text[span.start : span.end]


@router.post(
    "/canon/{assertion_id}/close",
    summary="Say a fact stops holding at a scene",
    responses=problem_responses(401, 403, 404, 422),
)
async def close_assertion(
    novel_id: IdPath,
    assertion_id: IdPath,
    body: CloseBody,
    _: Editor,
    uow: Uow,
    branch_name: BranchName = None,
) -> AssertionView:
    await load(uow, novel_id)
    branch = await branch_of(uow, novel_id, branch_name)
    await _assertion(uow, novel_id, branch.id, assertion_id)
    await uow.canon.append(
        novel_id, branch.id, [Closed(assertion_id=assertion_id, valid_to=body.at)]
    )
    await uow.commit()
    return view(
        await _assertion(uow, novel_id, branch.id, assertion_id), await _names(uow, novel_id)
    )


@router.delete(
    "/canon/{assertion_id}",
    status_code=204,
    summary="Take back a fact that was wrong",
    responses=problem_responses(401, 403, 404, 422),
)
async def retract_assertion(
    novel_id: IdPath,
    assertion_id: IdPath,
    _: Editor,
    uow: Uow,
    branch_name: BranchName = None,
) -> Response:
    await load(uow, novel_id)
    branch = await branch_of(uow, novel_id, branch_name)
    await _assertion(uow, novel_id, branch.id, assertion_id)
    await uow.canon.append(novel_id, branch.id, [Retracted(assertion_id=assertion_id)])
    await uow.commit()
    return Response(status_code=204)
