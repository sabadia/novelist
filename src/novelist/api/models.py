"""Shapes shared by many endpoints."""

from __future__ import annotations

from decimal import Decimal
from typing import Annotated, Any

from fastapi import Path, Query
from pydantic import BaseModel, Field, StringConstraints, WithJsonSchema, model_validator

UUID_PATTERN = r"^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$"
# A malformed id is a 422 at the door, not a query the database would reject with a 500.
Id = Annotated[str, StringConstraints(pattern=UUID_PATTERN)]
IdPath = Annotated[str, Path(pattern=UUID_PATTERN)]
Cursor = Annotated[
    str | None, Query(pattern=UUID_PATTERN, description="The `next_cursor` of the last page.")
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


def _usd(integer_digits: int) -> object:
    """A positive USD amount sent as a string with at most six decimals, so the document says so
    exactly (Pydantic would describe a Decimal as a number or any string of digits)."""
    pattern = rf"^(?:[1-9]\d{{0,{integer_digits - 1}}}(?:\.\d{{1,6}})?|0\.\d{{0,5}}[1-9])$"
    return WithJsonSchema({"type": "string", "pattern": pattern, "examples": ["1.50"]})


JobBudget = Annotated[Decimal, Field(gt=0, le=10_000), _usd(4)]
NovelBudget = Annotated[Decimal, Field(gt=0, le=1_000_000), _usd(6)]


NO_NUL = r"^[^\x00]*$"

BranchName = Annotated[
    str | None,
    Query(
        alias="branch",
        max_length=64,
        pattern=NO_NUL,
        description="The branch to read or change, by name. Default: main.",
    ),
]
"""A free-text query value without the NUL character, which the database cannot store."""


def has_nul(value: Any) -> bool:
    if isinstance(value, str):
        return "\x00" in value
    if isinstance(value, dict):
        return any(has_nul(v) for v in value.values())
    if isinstance(value, (list, tuple)):
        return any(has_nul(v) for v in value)
    return False


class RequestModel(BaseModel):
    """The base of every request body. Text with a NUL character is refused up front: the database
    cannot store it, and would answer with a server error instead of a plain 422."""

    @model_validator(mode="before")
    @classmethod
    def _no_nul(cls, data: Any) -> Any:
        if has_nul(data):
            raise ValueError("text must not contain the NUL character")
        return data
