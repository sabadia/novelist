"""Canon: what the story has established, searchable, with the passages that support each claim."""

from __future__ import annotations

from typing import Annotated

from fastapi import APIRouter, Depends, Query
from pydantic import BaseModel, Field

from novelist.api.deps import Uow, novel_role
from novelist.api.models import NO_NUL, IdPath, PageSize
from novelist.api.problems import problem_responses
from novelist.api.routers.novels import load
from novelist.domain.auth import Principal, Role
from novelist.domain.canon import Assertion, AssertionKind, AssertionStatus, Origin

router = APIRouter(prefix="/v1/novels/{novel_id}", tags=["canon"])
Viewer = Annotated[Principal, Depends(novel_role(Role.VIEWER))]


class EvidenceView(BaseModel):
    revision_id: str
    start: int
    end: int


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
) -> AssertionPage:
    await load(uow, novel_id)
    branch = await uow.manuscript.main_branch(novel_id)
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
