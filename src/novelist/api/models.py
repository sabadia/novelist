"""Shapes shared by many endpoints."""

from __future__ import annotations

from typing import Annotated

from fastapi import Path, Query
from pydantic import BaseModel, StringConstraints

_UUID = r"^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$"
# A malformed id is a 422 at the door, not a query the database would reject with a 500.
Id = Annotated[str, StringConstraints(pattern=_UUID)]
IdPath = Annotated[str, Path(pattern=_UUID)]
Cursor = Annotated[
    str | None, Query(pattern=_UUID, description="The `next_cursor` of the last page.")
]
PageSize = Annotated[int, Query(ge=1, le=200, description="Items per page.")]


class Page[T](BaseModel):
    """A page of a list. ``next_cursor`` is null on the last page; pass it back as ``cursor``."""

    items: list[T]
    next_cursor: str | None = None


def page_of[T](rows: list[T], limit: int, cursor_of) -> Page[T]:
    """Cut ``limit`` items from rows fetched with one more than the limit."""
    items = rows[:limit]
    more = len(rows) > limit
    return Page(items=items, next_cursor=cursor_of(items[-1]) if more and items else None)
