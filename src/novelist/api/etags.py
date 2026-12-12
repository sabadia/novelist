"""ETag and If-Match: an edit says which version it was based on, and a stale one is refused."""

from __future__ import annotations

import re
from typing import Annotated

from fastapi import Header

from novelist.api.problems import ApiError

_TAG = re.compile(r'^(?:W/)?"?(\d{1,18})"?$')


def etag(version: int) -> str:
    return f'"{version}"'


def parse_if_match(value: str | None) -> int:
    """The version an edit was based on. A missing header is refused (428), a malformed one is a
    plain mistake (400); a version that no longer matches is the repository's 412."""
    if value is None or not value.strip():
        raise ApiError(428, "precondition.required", "Send If-Match with the ETag you last read")
    match = _TAG.match(value.strip())
    if match is None:
        raise ApiError(400, "precondition.invalid", "If-Match must be an ETag you were given")
    return int(match.group(1))


async def if_match(
    if_match: Annotated[
        str | None, Header(alias="If-Match", description="The ETag last read.")
    ] = None,
) -> int:
    return parse_if_match(if_match)


_REVISION = re.compile(r'^(?:W/)?"?([0-9a-fA-F-]{36}|none)"?$')
NO_REVISION = "none"


def revision_tag(revision_id: str | None) -> str:
    """The ETag of a scene's prose: its head revision id, or ``"none"`` before there is any."""
    return f'"{revision_id or NO_REVISION}"'


async def if_match_revision(
    if_match: Annotated[
        str | None,
        Header(
            alias="If-Match",
            description='The prose ETag last read, or `"none"` for a scene with no prose.',
        ),
    ] = None,
) -> str | None:
    """The head revision an edit was based on (``None`` for a scene that has no prose yet)."""
    if if_match is None or not if_match.strip():
        raise ApiError(428, "precondition.required", "Send If-Match with the ETag you last read")
    match = _REVISION.match(if_match.strip())
    if match is None:
        raise ApiError(400, "precondition.invalid", "If-Match must be an ETag you were given")
    return None if match.group(1) == NO_REVISION else match.group(1).lower()
