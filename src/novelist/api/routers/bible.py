"""The story bible: characters, places, items and groups, and the novel's rules and arcs."""

from __future__ import annotations

from typing import Annotated

from fastapi import APIRouter, Depends, Query, Response
from pydantic import BaseModel, Field

from novelist.api.deps import Uow, novel_role
from novelist.api.etags import etag, if_match
from novelist.api.models import Cursor, IdPath, Page, PageSize, RequestModel, page_of
from novelist.api.problems import ApiError, problem_responses
from novelist.api.routers.novels import Rule, load
from novelist.domain.auth import Principal, Role
from novelist.domain.ids import new_id
from novelist.domain.manuscript import Entity, EntityKind

router = APIRouter(prefix="/v1/novels/{novel_id}", tags=["bible"])
_ERRORS = problem_responses(401, 403, 404, 412, 422, 428)
Name = Annotated[str, Field(min_length=1, max_length=200)]
Aliases = Annotated[list[Name], Field(max_length=50)]
Viewer = Annotated[Principal, Depends(novel_role(Role.VIEWER))]
Editor = Annotated[Principal, Depends(novel_role(Role.EDITOR))]


class EntityCreate(RequestModel):
    kind: EntityKind
    name: Name
    aliases: Aliases = Field(default_factory=list)
    description: str = Field(default="", max_length=5000)


class EntityPatch(RequestModel):
    name: Name | None = None
    aliases: Aliases | None = None
    description: str | None = Field(default=None, max_length=5000)


class EntityView(BaseModel):
    id: str
    novel_id: str
    kind: EntityKind
    name: str
    aliases: list[str]
    description: str
    version: int


class Items(RequestModel):
    items: list[Rule] = Field(max_length=200)


class ItemsView(Items):
    version: int


def entity_view(e: Entity) -> EntityView:
    return EntityView(
        id=e.id,
        novel_id=e.novel_id,
        kind=e.kind,
        name=e.name,
        aliases=list(e.aliases),
        description=e.description,
        version=e.version,
    )


async def owned(uow, novel_id: str, entity_id: str) -> Entity:
    entity = await uow.manuscript.get_entity(entity_id)
    if entity is None or entity.novel_id != novel_id:
        raise ApiError(404, "storage.not_found", "Not found")
    return entity


@router.post(
    "/entities", status_code=201, summary="Add a character, place, item or group", responses=_ERRORS
)
async def create_entity(
    novel_id: IdPath, body: EntityCreate, _: Editor, uow: Uow, response: Response
) -> EntityView:
    await load(uow, novel_id)
    entity = Entity(
        id=new_id(),
        novel_id=novel_id,
        kind=body.kind,
        name=body.name,
        aliases=tuple(body.aliases),
        description=body.description,
    )
    await uow.manuscript.add_entity(entity)
    await uow.commit()
    response.headers["Location"] = f"/v1/novels/{novel_id}/entities/{entity.id}"
    response.headers["ETag"] = etag(entity.version)
    return entity_view(entity)


@router.get("/entities", summary="List the story bible's entities", responses=_ERRORS)
async def list_entities(
    novel_id: IdPath,
    _: Viewer,
    uow: Uow,
    kind: Annotated[EntityKind | None, Query()] = None,
    cursor: Cursor = None,
    limit: PageSize = 50,
) -> Page[EntityView]:
    rows = [
        e
        for e in await uow.manuscript.entities(novel_id)
        if (kind is None or e.kind is kind) and (cursor is None or e.id > cursor)
    ]
    return page_of([entity_view(e) for e in rows[: limit + 1]], limit, lambda item: item.id)


@router.get("/entities/{entity_id}", summary="Show an entity", responses=_ERRORS)
async def get_entity(
    novel_id: IdPath, entity_id: IdPath, _: Viewer, uow: Uow, response: Response
) -> EntityView:
    entity = await owned(uow, novel_id, entity_id)
    response.headers["ETag"] = etag(entity.version)
    return entity_view(entity)


@router.patch("/entities/{entity_id}", summary="Change an entity", responses=_ERRORS)
async def patch_entity(
    novel_id: IdPath,
    entity_id: IdPath,
    body: EntityPatch,
    _: Editor,
    uow: Uow,
    version: Annotated[int, Depends(if_match)],
    response: Response,
) -> EntityView:
    await owned(uow, novel_id, entity_id)
    entity = await uow.manuscript.update_entity(
        entity_id, expected_version=version, **body.model_dump(exclude_unset=True)
    )
    await uow.commit()
    response.headers["ETag"] = etag(entity.version)
    return entity_view(entity)


@router.delete(
    "/entities/{entity_id}",
    status_code=204,
    summary="Delete an entity canon no longer uses",
    responses=problem_responses(401, 403, 404, 409, 412, 428),
)
async def delete_entity(
    novel_id: IdPath,
    entity_id: IdPath,
    _: Editor,
    uow: Uow,
    version: Annotated[int, Depends(if_match)],
) -> Response:
    await owned(uow, novel_id, entity_id)
    await uow.manuscript.delete_entity(entity_id, expected_version=version)
    await uow.commit()
    return Response(status_code=204)


def list_resource(name: str, field: str) -> None:
    """``GET`` and ``PUT`` for a list that lives on the novel: its rules, or its arcs."""

    @router.get(f"/{name}", summary=f"The novel's {name}", responses=_ERRORS, name=f"get_{name}")
    async def read(novel_id: IdPath, _: Viewer, uow: Uow, response: Response) -> ItemsView:
        novel = await load(uow, novel_id)
        response.headers["ETag"] = etag(novel.version)
        return ItemsView(items=list(getattr(novel, field)), version=novel.version)

    @router.put(
        f"/{name}", summary=f"Replace the novel's {name}", responses=_ERRORS, name=f"put_{name}"
    )
    async def replace(
        novel_id: IdPath,
        body: Items,
        _: Editor,
        uow: Uow,
        version: Annotated[int, Depends(if_match)],
        response: Response,
    ) -> ItemsView:
        novel = await uow.manuscript.update_novel(
            novel_id,
            expected_version=version,
            world_rules=body.items if field == "world_rules" else None,
            arcs=body.items if field == "arcs" else None,
        )
        await uow.commit()
        response.headers["ETag"] = etag(novel.version)
        return ItemsView(items=list(getattr(novel, field)), version=novel.version)


list_resource("rules", "world_rules")
list_resource("arcs", "arcs")
