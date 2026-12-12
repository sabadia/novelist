"""Which scenes an edit may have left out of step, and why."""

from __future__ import annotations

from typing import Annotated

from fastapi import APIRouter, Depends, Response
from pydantic import BaseModel, Field

from novelist.api.deps import Uow, novel_role
from novelist.api.models import BranchName, IdPath
from novelist.api.problems import ApiError, problem_responses
from novelist.api.routers.novels import branch_of, load
from novelist.domain.auth import Principal, Role
from novelist.domain.impact import ReasonKind

router = APIRouter(prefix="/v1/novels/{novel_id}", tags=["impact"])
Viewer = Annotated[Principal, Depends(novel_role(Role.VIEWER))]
Editor = Annotated[Principal, Depends(novel_role(Role.EDITOR))]


class ReasonView(BaseModel):
    kind: ReasonKind
    entity_id: str
    entity_name: str | None = Field(description="Null when the entity was since deleted.")
    predicate: str | None = Field(description="The predicate of the fact that changed.")


class CauseView(BaseModel):
    scene_id: str
    ordinal: int | None
    revision_id: str = Field(description="The revision of the edited scene that caused it.")


class StaleSceneView(BaseModel):
    scene_id: str
    chapter_id: str
    ordinal: int
    reasons: list[ReasonView]
    caused_by: list[CauseView]


class Impact(BaseModel):
    scenes: list[StaleSceneView]
    chapters_with_stale_summaries: list[str] = Field(description="Chapter ids.")


@router.get(
    "/impact",
    summary="Scenes an edit may have left out of step, with the reason",
    responses=problem_responses(401, 403, 404, 422),
)
async def get_impact(
    novel_id: IdPath, _: Viewer, uow: Uow, branch_name: BranchName = None
) -> Impact:
    await load(uow, novel_id)
    branch = await branch_of(uow, novel_id, branch_name)
    marks = await uow.impact.open_marks(novel_id, branch.id)
    scenes = {s.id: s for s in await uow.manuscript.scenes(novel_id)}
    names = {e.id: e.name for e in await uow.manuscript.entities(novel_id)}
    grouped: dict[str, StaleSceneView] = {}
    for m in marks:
        scene = scenes.get(m.scene_id)
        if scene is None:
            continue
        view = grouped.setdefault(
            scene.id,
            StaleSceneView(
                scene_id=scene.id,
                chapter_id=scene.chapter_id,
                ordinal=scene.ordinal,
                reasons=[],
                caused_by=[],
            ),
        )
        for r in m.reasons:
            item = ReasonView(
                kind=r.kind,
                entity_id=r.entity_id,
                entity_name=names.get(r.entity_id),
                predicate=r.predicate,
            )
            if item not in view.reasons:
                view.reasons.append(item)
        cause_scene = scenes.get(m.cause_scene_id)
        view.caused_by.append(
            CauseView(
                scene_id=m.cause_scene_id,
                ordinal=cause_scene.ordinal if cause_scene else None,
                revision_id=m.cause_revision_id,
            )
        )
    items = sorted(grouped.values(), key=lambda v: v.ordinal)
    return Impact(scenes=items, chapters_with_stale_summaries=sorted({v.chapter_id for v in items}))


@router.delete(
    "/impact/{scene_id}",
    status_code=204,
    summary="Say a scene was looked at and is fine as it is",
    responses=problem_responses(401, 403, 404, 422),
)
async def dismiss(
    novel_id: IdPath, scene_id: IdPath, _: Editor, uow: Uow, branch_name: BranchName = None
) -> Response:
    await load(uow, novel_id)
    branch = await branch_of(uow, novel_id, branch_name)
    if not await uow.impact.clear(branch.id, scene_id):
        raise ApiError(404, "storage.not_found", "Not found")
    await uow.commit()
    return Response(status_code=204)
