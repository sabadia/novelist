"""A repair proposal: new text for a stale scene, published only after a person approves it."""

from __future__ import annotations

import datetime as dt
from enum import StrEnum

from pydantic import BaseModel, ConfigDict

MAX_CHANGE = 0.35  # a proposal may be at most this much longer or shorter than the scene it repairs


class RepairStatus(StrEnum):
    PROPOSED = "proposed"
    APPROVED = "approved"
    REJECTED = "rejected"
    SUPERSEDED = "superseded"  # the scene changed under it, or a newer proposal replaced it


class RepairProposal(BaseModel):
    model_config = ConfigDict(frozen=True)

    id: str
    novel_id: str
    scene_id: str
    base_revision_id: str  # the revision the repair was written against; approval needs it current
    text: str
    unresolved: int = 0  # problems the validators still saw in the proposed text
    status: RepairStatus = RepairStatus.PROPOSED
    job_id: str | None = None
    published_revision_id: str | None = None
    created_at: dt.datetime | None = None
    decided_at: dt.datetime | None = None


def within_bounds(before: str, after: str, *, limit: float = MAX_CHANGE) -> bool:
    """Whether a repair kept the scene's length; a rewrite that changes the story is not one."""
    old, new = len(before.split()), len(after.split())
    if old == 0:
        return False
    return abs(new - old) / old <= limit
