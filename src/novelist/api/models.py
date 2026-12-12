"""Shapes shared by many endpoints."""

from __future__ import annotations

from pydantic import BaseModel, Field


class Page[T](BaseModel):
    """A page of a list. ``next_cursor`` is null on the last page; pass it back as ``cursor``."""

    items: list[T]
    next_cursor: str | None = None


def page_of[T](rows: list[T], limit: int, cursor_of) -> Page[T]:
    """Cut ``limit`` items from rows fetched with one more than the limit."""
    items = rows[:limit]
    more = len(rows) > limit
    return Page(items=items, next_cursor=cursor_of(items[-1]) if more and items else None)


Limit = Field(default=50, ge=1, le=200, description="Items per page.")
