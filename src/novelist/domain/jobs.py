"""Jobs: a unit of long-running work on one novel, its status machine and its event log."""

from __future__ import annotations

import datetime as dt
from enum import StrEnum
from typing import Any

from pydantic import BaseModel, ConfigDict


class JobKind(StrEnum):
    SETUP = "setup"  # premise to bible to outlines
    GENERATE = "generate"  # write the scenes of some chapters
    EXPORT = "export"  # render the manuscript as Markdown, EPUB or DOCX
    REPAIR = "repair"  # propose repairs for scenes an edit left stale
    REVISE = "revise"  # read a scene a person changed and bring canon in line with it


class JobStatus(StrEnum):
    QUEUED = "queued"
    RUNNING = "running"
    WAITING_FOR_APPROVAL = "waiting_for_approval"
    PAUSED_FOR_BUDGET = "paused_for_budget"
    SUCCEEDED = "succeeded"
    FAILED = "failed"
    CANCELLED = "cancelled"


TERMINAL = frozenset({JobStatus.SUCCEEDED, JobStatus.CANCELLED})
"""A failed job may be retried by an operator, so ``failed`` is not terminal."""

_ALLOWED: dict[JobStatus, frozenset[JobStatus]] = {
    JobStatus.QUEUED: frozenset({JobStatus.RUNNING, JobStatus.CANCELLED}),
    JobStatus.RUNNING: frozenset(
        {
            JobStatus.WAITING_FOR_APPROVAL,
            JobStatus.PAUSED_FOR_BUDGET,
            JobStatus.SUCCEEDED,
            JobStatus.FAILED,
            JobStatus.CANCELLED,
        }
    ),
    JobStatus.WAITING_FOR_APPROVAL: frozenset(
        {JobStatus.RUNNING, JobStatus.QUEUED, JobStatus.CANCELLED}
    ),
    JobStatus.PAUSED_FOR_BUDGET: frozenset(
        {JobStatus.RUNNING, JobStatus.QUEUED, JobStatus.FAILED, JobStatus.CANCELLED}
    ),
    JobStatus.FAILED: frozenset({JobStatus.RUNNING, JobStatus.QUEUED, JobStatus.CANCELLED}),
    JobStatus.SUCCEEDED: frozenset(),
    JobStatus.CANCELLED: frozenset(),
}


def can_transition(source: JobStatus, target: JobStatus) -> bool:
    return target in _ALLOWED[source]


class Job(BaseModel):
    model_config = ConfigDict(frozen=True)

    id: str
    novel_id: str
    kind: JobKind
    status: JobStatus
    params: dict[str, Any] = {}
    workflow_id: str | None = None
    error_code: str | None = None
    created_at: dt.datetime | None = None
    finished_at: dt.datetime | None = None


class JobEvent(BaseModel):
    """One entry of a job's log. ``id`` is the cursor a client resumes from."""

    model_config = ConfigDict(frozen=True)

    id: int
    job_id: str
    type: str
    data: dict[str, Any]


class Lease(BaseModel):
    """The right to publish for a job. A newer lease has a larger ``fence``, so an older holder's
    late result is refused."""

    model_config = ConfigDict(frozen=True)

    job_id: str
    owner: str
    fence: int


_MAX_TEXT = 200


def metadata_only(data: dict[str, Any]) -> dict[str, Any]:
    """Refuse event data that could carry prose: only short scalars, flat, or short lists of ids."""

    def scalar(value: Any) -> bool:
        return (
            value is None
            or isinstance(value, bool | int | float)
            or (isinstance(value, str) and len(value) <= _MAX_TEXT)
        )

    for key, value in data.items():
        ok = scalar(value) or (
            isinstance(value, list | tuple) and len(value) <= 50 and all(scalar(v) for v in value)
        )
        if not ok:
            raise ValueError(f"Job event field {key!r} is not metadata.")
    return data
