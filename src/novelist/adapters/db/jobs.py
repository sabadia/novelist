"""Job storage: status machine, event log, and the fenced lease that guards publishing."""

from __future__ import annotations

import datetime as dt
from collections.abc import Mapping

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import AsyncSession

from novelist.adapters.db.models import JobEventRow, JobRow
from novelist.application.ports import (
    JobStateError,
    LeaseHeldError,
    LeaseLostError,
    NotFoundError,
)
from novelist.domain.jobs import (
    TERMINAL,
    Job,
    JobEvent,
    JobKind,
    JobStatus,
    Lease,
    can_transition,
    metadata_only,
)


def _job(row: JobRow) -> Job:
    return Job(
        id=row.id,
        novel_id=row.novel_id,
        kind=JobKind(row.kind),
        status=JobStatus(row.status),
        params=dict(row.params or {}),
        workflow_id=row.workflow_id,
        error_code=row.error_code,
        created_at=row.created_at,
        finished_at=row.finished_at,
    )


class SqlJobs:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def _locked(self, job_id: str) -> JobRow:
        row = await self._s.scalar(select(JobRow).where(JobRow.id == job_id).with_for_update())
        if row is None:
            raise NotFoundError(f"job {job_id} not found")
        return row

    async def create(self, job: Job) -> None:
        self._s.add(
            JobRow(
                id=job.id,
                novel_id=job.novel_id,
                kind=job.kind.value,
                status=job.status.value,
                # The author's own input (a brief) lives in the database, never in the event log.
                params=dict(job.params),
            )
        )
        await self._s.flush()

    async def by_novel(
        self,
        novel_id: str,
        *,
        status: JobStatus | None = None,
        after: str | None = None,
        limit: int = 50,
    ) -> list[Job]:
        query = select(JobRow).where(JobRow.novel_id == novel_id).order_by(JobRow.id.desc())
        if status is not None:
            query = query.where(JobRow.status == status.value)
        if after is not None:
            query = query.where(JobRow.id < after)
        return [_job(r) for r in (await self._s.execute(query.limit(limit))).scalars()]

    async def get(self, job_id: str) -> Job:
        row = await self._s.get(JobRow, job_id)
        if row is None:
            raise NotFoundError(f"job {job_id} not found")
        return _job(row)

    async def transition(
        self,
        job_id: str,
        target: JobStatus,
        *,
        error_code: str | None = None,
        gate: str | None = None,
    ) -> Job:
        row = await self._locked(job_id)
        source = JobStatus(row.status)
        if source is target:
            return _job(row)
        if not can_transition(source, target):
            raise JobStateError(f"a {source.value} job cannot become {target.value}")
        row.status = target.value
        row.error_code = error_code if target is JobStatus.FAILED else None
        if target in TERMINAL:
            row.finished_at = func.now()
        if target is not JobStatus.RUNNING:
            # Nobody is working on it now, so the next workflow may take over at once. The fence
            # is kept: whoever held the old lease is still refused once a newer one exists.
            row.lease_owner = None
            row.lease_expires_at = None
        data: dict[str, object] = {"from": source.value, "to": target.value}
        if gate is not None and target is JobStatus.WAITING_FOR_APPROVAL:
            data["gate"] = gate
        self._s.add(JobEventRow(job_id=job_id, type="status", data=data))
        await self._s.flush()
        await self._s.refresh(row)
        return _job(row)

    async def waiting_gate(self, job_id: str) -> str | None:
        latest = (
            await self._s.execute(
                select(JobEventRow)
                .where(JobEventRow.job_id == job_id, JobEventRow.type == "status")
                .order_by(JobEventRow.id.desc())
                .limit(1)
            )
        ).scalar_one_or_none()
        if latest is None or latest.data.get("to") != JobStatus.WAITING_FOR_APPROVAL.value:
            return None
        gate = latest.data.get("gate")
        return gate if isinstance(gate, str) else None

    async def set_workflow(self, job_id: str, workflow_id: str) -> None:
        row = await self._locked(job_id)
        row.workflow_id = workflow_id

    async def append_event(self, job_id: str, type: str, data: Mapping[str, object]) -> int:
        event = JobEventRow(job_id=job_id, type=type, data=metadata_only(dict(data)))
        self._s.add(event)
        await self._s.flush()
        return event.id

    async def events(self, job_id: str, *, after: int = 0, limit: int = 200) -> list[JobEvent]:
        rows = (
            await self._s.execute(
                select(JobEventRow)
                .where(JobEventRow.job_id == job_id, JobEventRow.id > after)
                .order_by(JobEventRow.id)
                .limit(limit)
            )
        ).scalars()
        return [JobEvent(id=r.id, job_id=r.job_id, type=r.type, data=dict(r.data)) for r in rows]

    async def acquire_lease(self, job_id: str, owner: str, *, ttl_seconds: int) -> Lease:
        row = await self._locked(job_id)
        if JobStatus(row.status) in TERMINAL:
            raise JobStateError(f"job {job_id} has finished")
        live = (
            row.lease_owner is not None
            and row.lease_owner != owner
            and row.lease_expires_at is not None
            and await self._s.scalar(
                select(JobRow.id).where(JobRow.id == job_id, JobRow.lease_expires_at > func.now())
            )
            is not None
        )
        if live:
            raise LeaseHeldError(f"job {job_id} is leased to another owner")
        row.lease_owner = owner
        row.lease_fence = row.lease_fence + 1
        row.lease_expires_at = func.now() + dt.timedelta(seconds=ttl_seconds)
        await self._s.flush()
        await self._s.refresh(row)
        return Lease(job_id=job_id, owner=owner, fence=row.lease_fence)

    async def assert_lease(
        self, lease: Lease, *, ttl_seconds: int | None = None, waiting_ok: bool = False
    ) -> None:
        row = await self._locked(lease.job_id)
        allowed = {JobStatus.RUNNING}
        if waiting_ok:  # a replayed workflow reaches its gate while the job is waiting there
            allowed |= {JobStatus.WAITING_FOR_APPROVAL, JobStatus.PAUSED_FOR_BUDGET}
        if row.lease_fence != lease.fence or JobStatus(row.status) not in allowed:
            raise LeaseLostError(f"job {lease.job_id} is not running under this lease")
        if ttl_seconds is not None:
            row.lease_expires_at = func.now() + dt.timedelta(seconds=ttl_seconds)
            await self._s.flush()
