"""Exports: a rendered manuscript, kept for a while, downloaded by someone allowed to read it."""

from __future__ import annotations

import datetime as dt
from typing import Annotated

from fastapi import APIRouter, Depends
from fastapi.responses import Response
from pydantic import BaseModel, Field

from novelist.api.deps import Caller, Uow, novel_role
from novelist.api.models import Cursor, IdPath, Page, PageSize, page_of
from novelist.api.problems import ApiError, problem_responses
from novelist.api.routers.novels import load
from novelist.domain.auth import Principal, Role
from novelist.domain.documents import MEDIA_TYPES, ExportFile, ExportFormat

router = APIRouter(tags=["exports"])
Viewer = Annotated[Principal, Depends(novel_role(Role.VIEWER))]
_ERRORS = problem_responses(401, 403, 404, 410, 422)


class ExportView(BaseModel):
    id: str
    novel_id: str
    branch_id: str
    format: ExportFormat
    filename: str
    words: int
    size_bytes: int
    created_at: dt.datetime | None
    expires_at: dt.datetime | None = Field(description="It cannot be downloaded after this.")
    expired: bool


def _view(e: ExportFile) -> ExportView:
    now = dt.datetime.now(dt.UTC)
    return ExportView(
        id=e.id,
        novel_id=e.novel_id,
        branch_id=e.branch_id,
        format=e.format,
        filename=e.filename,
        words=e.words,
        size_bytes=e.size_bytes,
        created_at=e.created_at,
        expires_at=e.expires_at,
        expired=e.expires_at is not None and e.expires_at <= now,
    )


@router.get(
    "/v1/novels/{novel_id}/exports",
    summary="A novel's exports, newest first",
    responses=problem_responses(401, 403, 404, 422),
)
async def list_exports(
    novel_id: IdPath, _: Viewer, uow: Uow, cursor: Cursor = None, limit: PageSize = 50
) -> Page[ExportView]:
    await load(uow, novel_id)
    rows = await uow.exports.for_novel(novel_id, after=cursor, limit=limit + 1)
    return page_of([_view(r) for r in rows if not _view(r).expired], limit, lambda v: v.id)


async def _readable(caller: Caller, uow: Uow, export_id: str) -> ExportFile:
    export = await uow.exports.get(export_id)
    if export is None or caller.role_on(export.novel_id) is None:
        raise ApiError(404, "storage.not_found", "Not found")
    return export


@router.get("/v1/exports/{export_id}", summary="One export's details", responses=_ERRORS)
async def get_export(export_id: IdPath, caller: Caller, uow: Uow) -> ExportView:
    view = _view(await _readable(caller, uow, export_id))
    if view.expired:
        raise ApiError(410, "export.expired", "This export has expired; make another")
    return view


@router.get(
    "/v1/exports/{export_id}/download",
    summary="Download an export",
    responses={
        200: {
            "description": "The file.",
            "content": {
                media.split(";")[0]: {"schema": {"type": "string", "format": "binary"}}
                for media in MEDIA_TYPES.values()
            },
        },
        **_ERRORS,
    },
)
async def download_export(export_id: IdPath, caller: Caller, uow: Uow) -> Response:
    export = await _readable(caller, uow, export_id)
    if _view(export).expired:
        raise ApiError(410, "export.expired", "This export has expired; make another")
    content = await uow.exports.content(export_id)
    if content is None:
        raise ApiError(404, "storage.not_found", "Not found")
    return Response(
        content=content,
        media_type=MEDIA_TYPES[export.format],
        headers={
            "Content-Disposition": f'attachment; filename="{export.filename}"',
            "Cache-Control": "private, no-store",
            "X-Content-Type-Options": "nosniff",
        },
    )
