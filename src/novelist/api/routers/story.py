"""Plot threads and foreshadowing: things the author plants and later pays off.

Both are canon assertions written by the author (kind ``plan`` or ``foreshadow``), so the validators
and the context builder already see them. A thread or a plant is *open* until it is resolved at a
scene, and removed (retracted) if it was a mistake.
"""

from __future__ import annotations

from typing import Annotated, Literal

from fastapi import APIRouter, Depends, Query, Response
from pydantic import BaseModel, Field

from novelist.api.deps import Uow, novel_role
from novelist.api.models import BranchName, IdPath, Page, PageSize, RequestModel, page_of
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

router = APIRouter(prefix="/v1/novels/{novel_id}", tags=["story"])
_ERRORS = problem_responses(401, 403, 404, 422)
Viewer = Annotated[Principal, Depends(novel_role(Role.VIEWER))]
Editor = Annotated[Principal, Depends(novel_role(Role.EDITOR))]


class ItemCreate(RequestModel):
    text: str = Field(min_length=1, max_length=2000)
    opens_at: int = Field(default=0, ge=0, description="The scene ordinal it starts holding at.")


class Resolve(RequestModel):
    at: int = Field(ge=1, description="The scene ordinal it stops holding at (exclusive).")


class ItemView(BaseModel):
    id: str
    text: str
    opens_at: int
    resolved_at: int | None
    state: Literal["open", "resolved"]
    position: int = Field(description="Its place in the canon log; the paging cursor.")


def item_view(a: Assertion) -> ItemView:
    return ItemView(
        id=a.id,
        text=a.object_value or "",
        opens_at=a.valid_from,
        resolved_at=a.valid_to,
        state="open" if a.valid_to is None else "resolved",
        position=a.seq,
    )


def story_resource(
    path: str, predicate: str, kind: AssertionKind, noun: str, branch_name: BranchName = None
) -> None:
    async def fetch(uow, novel_id: str, item_id: str) -> tuple[str, Assertion]:
        await load(uow, novel_id)
        branch = await branch_of(uow, novel_id, branch_name)
        for a in await uow.canon.assertions(
            novel_id, branch.id, subject=novel_id, predicate=predicate
        ):
            if a.id == item_id and a.status is AssertionStatus.ACTIVE:
                return branch.id, a
        raise ApiError(404, "storage.not_found", "Not found")

    @router.post(
        f"/{path}",
        status_code=201,
        summary=f"Add a {noun}",
        responses=_ERRORS,
        name=f"create_{predicate}",
    )
    async def create(
        novel_id: IdPath, body: ItemCreate, _: Editor, uow: Uow, response: Response
    ) -> ItemView:
        await load(uow, novel_id)
        branch = await branch_of(uow, novel_id, branch_name)
        item = Assertion(
            id=new_id(),
            subject=novel_id,
            predicate=predicate,
            object_value=body.text,
            kind=kind,
            valid_from=body.opens_at,
            origin=Origin.AUTHOR,
        )
        await uow.canon.append(novel_id, branch.id, [Asserted(assertion=item)])
        await uow.commit()
        __, stored = await fetch(uow, novel_id, item.id)
        response.headers["Location"] = f"/v1/novels/{novel_id}/{path}/{item.id}"
        return item_view(stored)

    @router.get(f"/{path}", summary=f"List the {path}", responses=_ERRORS, name=f"list_{predicate}")
    async def list_items(
        novel_id: IdPath,
        _: Viewer,
        uow: Uow,
        state: Annotated[Literal["open", "resolved", "all"], Query()] = "all",
        cursor: Annotated[int | None, Query(ge=0, description="The last `position` seen.")] = None,
        limit: PageSize = 50,
    ) -> Page[ItemView]:
        await load(uow, novel_id)
        branch = await branch_of(uow, novel_id, branch_name)
        rows = await uow.canon.search(
            novel_id,
            branch.id,
            subject=novel_id,
            predicate=predicate,
            kind=kind,
            status=AssertionStatus.ACTIVE,
            after_seq=cursor,
            limit=500,
        )
        views = [item_view(a) for a in rows]
        if state != "all":
            views = [v for v in views if v.state == state]
        shown = views[: limit + 1]
        return page_of(shown, limit, lambda item: str(item.position))

    @router.post(
        f"/{path}/{{item_id}}/resolve",
        summary=f"Resolve a {noun} at a scene",
        responses=problem_responses(401, 403, 404, 422),
        name=f"resolve_{predicate}",
    )
    async def resolve(
        novel_id: IdPath, item_id: IdPath, body: Resolve, _: Editor, uow: Uow
    ) -> ItemView:
        branch_id, item = await fetch(uow, novel_id, item_id)
        await uow.canon.append(
            novel_id, branch_id, [Closed(assertion_id=item.id, valid_to=body.at)]
        )
        await uow.commit()
        __, stored = await fetch(uow, novel_id, item_id)
        return item_view(stored)

    @router.delete(
        f"/{path}/{{item_id}}",
        status_code=204,
        summary=f"Remove a {noun} that was a mistake",
        responses=_ERRORS,
        name=f"delete_{predicate}",
    )
    async def remove(novel_id: IdPath, item_id: IdPath, _: Editor, uow: Uow) -> Response:
        branch_id, item = await fetch(uow, novel_id, item_id)
        await uow.canon.append(novel_id, branch_id, [Retracted(assertion_id=item.id)])
        await uow.commit()
        return Response(status_code=204)


story_resource("threads", "thread", AssertionKind.PLAN, "plot thread")
story_resource("foreshadowing", "foreshadow", AssertionKind.FORESHADOW, "plant")
