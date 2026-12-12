"""Repair proposals for stale scenes: read them, approve or reject. Nothing publishes itself."""

from __future__ import annotations

import datetime as dt
from typing import Annotated

from fastapi import APIRouter, Depends, Query
from pydantic import BaseModel, Field

from novelist.api.deps import Uow, novel_role
from novelist.api.models import BranchName, Cursor, IdPath, Page, PageSize, page_of
from novelist.api.problems import ApiError, problem_responses
from novelist.api.routers.manuscript import ChangeView
from novelist.api.routers.novels import branch_of, load
from novelist.application.ports import StaleRevisionError
from novelist.domain.auth import Principal, Role
from novelist.domain.diff import diff as diff_text
from novelist.domain.ids import new_id
from novelist.domain.manuscript import Author, SceneRevision
from novelist.domain.repairs import RepairProposal, RepairStatus

router = APIRouter(prefix="/v1/novels/{novel_id}", tags=["repairs"])
_ERRORS = problem_responses(401, 403, 404, 409, 422)
Viewer = Annotated[Principal, Depends(novel_role(Role.VIEWER))]
Editor = Annotated[Principal, Depends(novel_role(Role.EDITOR))]


class RepairView(BaseModel):
    id: str
    scene_id: str
    scene_ordinal: int
    status: RepairStatus
    base_revision_id: str = Field(description="The revision this repair was written against.")
    words: int
    unresolved: int = Field(description="Problems the validators still saw in the proposed text.")
    published_revision_id: str | None = Field(description="Set once it was approved.")
    created_at: dt.datetime | None
    decided_at: dt.datetime | None


class RepairDetail(RepairView):
    text: str = Field(description="The proposed prose.")
    words_added: int
    words_removed: int
    changes: list[ChangeView] = Field(description="By paragraph, against the current text.")


async def _ordinals(uow: Uow, novel_id: str) -> dict[str, int]:
    return {s.id: s.ordinal for s in await uow.manuscript.scenes(novel_id)}


def _view(p: RepairProposal, ordinals: dict[str, int]) -> RepairView:
    return RepairView(
        id=p.id,
        scene_id=p.scene_id,
        scene_ordinal=ordinals.get(p.scene_id, 0),
        status=p.status,
        base_revision_id=p.base_revision_id,
        words=len(p.text.split()),
        unresolved=p.unresolved,
        published_revision_id=p.published_revision_id,
        created_at=p.created_at,
        decided_at=p.decided_at,
    )


async def _proposal(uow: Uow, novel_id: str, repair_id: str) -> RepairProposal:
    proposal = await uow.repairs.get(repair_id)
    if proposal is None or proposal.novel_id != novel_id:
        raise ApiError(404, "storage.not_found", "Not found")
    return proposal


@router.get(
    "/repairs",
    summary="Repair proposals, newest first",
    responses=problem_responses(401, 403, 404, 422),
)
async def list_repairs(
    novel_id: IdPath,
    _: Viewer,
    uow: Uow,
    status: RepairStatus | None = None,
    scene_id: Annotated[str | None, Query(max_length=64)] = None,
    cursor: Cursor = None,
    limit: PageSize = 50,
    branch_name: BranchName = None,
) -> Page[RepairView]:
    await load(uow, novel_id)
    branch = await branch_of(uow, novel_id, branch_name)
    found = await uow.repairs.proposals(novel_id, branch.id, status=status, scene_id=scene_id)
    if cursor is not None:
        found = [p for p in found if p.id < cursor]
    ordinals = await _ordinals(uow, novel_id)
    return page_of([_view(p, ordinals) for p in found[: limit + 1]], limit, lambda v: v.id)


@router.get("/repairs/{repair_id}", summary="One repair with its text", responses=_ERRORS)
async def get_repair(
    novel_id: IdPath, repair_id: IdPath, _: Viewer, uow: Uow, branch_name: BranchName = None
) -> RepairDetail:
    proposal = await _proposal(uow, novel_id, repair_id)
    branch = await branch_of(uow, novel_id, branch_name)
    head = await uow.manuscript.head_revision(branch.id, proposal.scene_id)
    result = diff_text(head.text if head else "", proposal.text)
    return RepairDetail(
        **_view(proposal, await _ordinals(uow, novel_id)).model_dump(),
        text=proposal.text,
        words_added=result.words_added,
        words_removed=result.words_removed,
        changes=[
            ChangeView(op=c.op, before=list(c.before), after=list(c.after)) for c in result.changes
        ],
    )


@router.post(
    "/repairs/{repair_id}/approve",
    summary="Publish a repair as the scene's next revision",
    responses=_ERRORS,
)
async def approve(
    novel_id: IdPath, repair_id: IdPath, _: Editor, uow: Uow, branch_name: BranchName = None
) -> RepairView:
    proposal = await _proposal(uow, novel_id, repair_id)
    if proposal.status is not RepairStatus.PROPOSED:
        raise ApiError(
            409, "repair.not_proposed", f"This repair is already {proposal.status.value}"
        )
    branch = await branch_of(uow, novel_id, branch_name)
    head = await uow.manuscript.head_revision(branch.id, proposal.scene_id)
    if head is None or head.id != proposal.base_revision_id:
        raise ApiError(409, "repair.stale_base", "The scene changed after this repair was written")
    novel = await load(uow, novel_id)
    revision = SceneRevision(
        id=new_id(),
        scene_id=proposal.scene_id,
        branch_id=branch.id,
        parent_id=head.id,
        text=proposal.text,
        language=novel.language,
        author=Author.MODEL,
    )
    # Decide first: publishing a revision supersedes every open proposal for the scene.
    if not await uow.repairs.decide(
        proposal.id, RepairStatus.APPROVED, published_revision_id=revision.id
    ):
        raise ApiError(409, "repair.not_proposed", "This repair was decided a moment ago")
    try:
        await uow.manuscript.add_revision(revision)
    except StaleRevisionError:
        raise ApiError(
            409, "repair.stale_base", "The scene changed after this repair was written"
        ) from None
    await uow.commit()
    done = await _proposal(uow, novel_id, repair_id)
    return _view(done, await _ordinals(uow, novel_id))


@router.post(
    "/repairs/{repair_id}/reject",
    summary="Turn a repair down; the scene stays as it is",
    responses=_ERRORS,
)
async def reject(novel_id: IdPath, repair_id: IdPath, _: Editor, uow: Uow) -> RepairView:
    proposal = await _proposal(uow, novel_id, repair_id)
    if not await uow.repairs.decide(proposal.id, RepairStatus.REJECTED):
        raise ApiError(
            409, "repair.not_proposed", f"This repair is already {proposal.status.value}"
        )
    await uow.commit()
    return _view(await _proposal(uow, novel_id, repair_id), await _ordinals(uow, novel_id))
