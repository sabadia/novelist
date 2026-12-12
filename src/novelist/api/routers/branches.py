"""Branches: fork a manuscript at any scene and take the story somewhere else.

A branch shares its parent's revisions until the two diverge: a fork copies pointers, the passage
index and the canon up to the fork point, never the text. Scenes after the fork point have no prose
on the new branch, so generating on it writes them again, differently.
"""

from __future__ import annotations

import datetime as dt
from typing import Annotated

from fastapi import APIRouter, Depends, Response
from pydantic import BaseModel, Field

from novelist.api.deps import Uow, novel_role
from novelist.api.models import IdPath, RequestModel
from novelist.api.problems import ApiError, problem_responses
from novelist.api.routers.novels import branch_of, ensure_idle, load
from novelist.domain.auth import Principal, Role
from novelist.domain.branching import fork_canon
from novelist.domain.ids import new_id
from novelist.domain.manuscript import Branch

router = APIRouter(prefix="/v1/novels/{novel_id}", tags=["branches"])
_ERRORS = problem_responses(401, 403, 404, 409, 422)
Viewer = Annotated[Principal, Depends(novel_role(Role.VIEWER))]
Editor = Annotated[Principal, Depends(novel_role(Role.EDITOR))]
NAME = r"^[A-Za-z0-9][A-Za-z0-9._-]{0,63}$"


class BranchView(BaseModel):
    id: str
    name: str
    parent: str | None = Field(description="The branch it was forked from; null for main.")
    forked_at_scene: int | None = Field(
        description="The last scene it shares with its parent; null if it shares them all."
    )
    scenes_with_prose: int
    created_at: dt.datetime | None = None


class BranchList(BaseModel):
    items: list[BranchView]


class BranchCreate(RequestModel):
    name: str = Field(pattern=NAME, description="Letters, digits, `.`, `_` and `-`; unique.")
    from_branch: str | None = Field(
        default=None, max_length=64, description="The branch to fork. Default: main."
    )
    at_scene: int | None = Field(
        default=None,
        ge=0,
        description="Keep scenes up to and including this one (their order in the novel, 1 is "
        "the first; 0 keeps none). Default: all of them.",
    )


async def _view(uow: Uow, branch: Branch, names: dict[str, str]) -> BranchView:
    heads = await uow.manuscript.heads(branch.id)
    return BranchView(
        id=branch.id,
        name=branch.name,
        parent=names.get(branch.parent_id) if branch.parent_id else None,
        forked_at_scene=branch.forked_at,
        scenes_with_prose=len(heads),
    )


@router.get("/branches", summary="A novel's branches, oldest first", responses=_ERRORS)
async def list_branches(novel_id: IdPath, _: Viewer, uow: Uow) -> BranchList:
    await load(uow, novel_id)
    branches = await uow.branches.for_novel(novel_id)
    names = {b.id: b.name for b in branches}
    return BranchList(items=[await _view(uow, b, names) for b in branches])


@router.get("/branches/{name}", summary="One branch", responses=_ERRORS)
async def get_branch(novel_id: IdPath, name: str, _: Viewer, uow: Uow) -> BranchView:
    await load(uow, novel_id)
    branch = await branch_of(uow, novel_id, name)
    names = {b.id: b.name for b in await uow.branches.for_novel(novel_id)}
    return await _view(uow, branch, names)


@router.post("/branches", status_code=201, summary="Fork a branch", responses=_ERRORS)
async def fork_branch(
    novel_id: IdPath, body: BranchCreate, _: Editor, uow: Uow, response: Response
) -> BranchView:
    await load(uow, novel_id)
    await ensure_idle(uow, novel_id, "Wait for the novel's jobs to finish before forking it")
    if await uow.branches.by_name(novel_id, body.name) is not None:
        raise ApiError(409, "branch.name_taken", "A branch with this name already exists")
    parent = await branch_of(uow, novel_id, body.from_branch)
    branch = await uow.branches.fork(novel_id, parent, body.name, at_ordinal=body.at_scene)
    events = fork_canon(await uow.canon.assertions(novel_id, parent.id), body.at_scene, new_id)
    await uow.canon.append(novel_id, branch.id, events)
    await uow.commit()
    response.headers["Location"] = f"/v1/novels/{novel_id}/branches/{branch.name}"
    names = {b.id: b.name for b in await uow.branches.for_novel(novel_id)}
    return await _view(uow, branch, names)
