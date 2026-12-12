"""Submit and steer jobs from another process (the CLI, later the API). The worker does the work.

A job is a row in the application database; its workflow has the same id, so submitting twice
never starts two workflows. Control goes through the database (status, budget) and DBOS messages
(approvals); nothing here runs a model.
"""

from __future__ import annotations

import asyncio
from decimal import Decimal
from typing import Any

from dbos import DBOSClient
from sqlalchemy import update
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from novelist.adapters.db.models import JobRow
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.durable.app import (
    APPROVE_TOPIC_PREFIX,
    EXPORT_WORKFLOW,
    GENERATE_WORKFLOW,
    QUEUE_NAME,
    REPAIR_WORKFLOW,
    REVISE_WORKFLOW,
    SETUP_WORKFLOW,
)
from novelist.application.spend import usd
from novelist.domain.ids import new_id
from novelist.domain.jobs import Job, JobKind, JobStatus

_ALIVE = {"PENDING", "ENQUEUED", "DELAYED"}
_WORKFLOW = {
    JobKind.SETUP: SETUP_WORKFLOW,
    JobKind.GENERATE: GENERATE_WORKFLOW,
    JobKind.REVISE: REVISE_WORKFLOW,
    JobKind.REPAIR: REPAIR_WORKFLOW,
    JobKind.EXPORT: EXPORT_WORKFLOW,
}


class JobClient:
    def __init__(self, sessions: async_sessionmaker[AsyncSession], dbos_url: str) -> None:
        self._sessions = sessions
        self._client = DBOSClient(system_database_url=dbos_url)

    def _enqueue(self, job: Job, workflow_id: str) -> None:
        self._client.enqueue(
            {
                "workflow_name": _WORKFLOW[job.kind],
                "queue_name": QUEUE_NAME,
                "workflow_id": workflow_id,
            },
            job.id,
            job.novel_id,
            dict(job.params),
        )

    async def enqueue(self, job: Job) -> None:
        await asyncio.to_thread(self._enqueue, job, job.id)

    async def submit(self, job: Job, *, usd_budget: Decimal | None = None) -> None:
        async with SqlUnitOfWork(self._sessions) as uow:
            await uow.jobs.create(job)
            await uow.commit()
        if usd_budget is not None:
            await self.set_budget(job.id, usd_budget)
        await asyncio.to_thread(self._enqueue, job, job.id)

    async def set_budget(self, job_id: str, usd_budget: Decimal | None) -> None:
        async with self._sessions.begin() as session:
            await session.execute(
                update(JobRow)
                .where(JobRow.id == job_id)
                .values(usd_budget=None if usd_budget is None else usd(usd_budget))
            )

    async def _workflow_alive(self, workflow_id: str | None) -> bool:
        if not workflow_id:
            return False

        def check() -> bool:
            try:
                handle: Any = self._client.retrieve_workflow(workflow_id)
                return str(handle.get_status().status) in _ALIVE
            except Exception:  # an unknown workflow is not alive
                return False

        return await asyncio.to_thread(check)

    async def approve(self, job_id: str, gate: str, *, approved: bool = True) -> None:
        async with SqlUnitOfWork(self._sessions) as uow:
            job = await uow.jobs.get(job_id)
        if job.workflow_id is None:
            raise LookupError("The job has not started, so nothing is waiting for approval.")
        await asyncio.to_thread(
            self._client.send,
            job.workflow_id,
            "approve" if approved else "reject",
            APPROVE_TOPIC_PREFIX + gate,
        )

    async def resume(self, job_id: str) -> str:
        """Continue a paused, waiting or failed job. Returns what was done."""
        async with SqlUnitOfWork(self._sessions) as uow:
            job = await uow.jobs.get(job_id)
        if job.status in {JobStatus.SUCCEEDED, JobStatus.CANCELLED}:
            raise ValueError(f"A {job.status.value} job cannot be resumed.")
        alive = await self._workflow_alive(job.workflow_id)
        if alive and job.status is JobStatus.WAITING_FOR_APPROVAL:
            return "waiting: use approve with the gate name"
        if alive and job.status is JobStatus.PAUSED_FOR_BUDGET and job.workflow_id:
            await asyncio.to_thread(
                self._client.send, job.workflow_id, "approve", APPROVE_TOPIC_PREFIX + "budget"
            )
            return "resumed the waiting workflow"
        if alive:
            return "already running"
        workflow_id = f"{job_id}-r-{new_id()[:8]}"
        # Say so first, so a watcher sees the job queued again rather than its old failure.
        async with SqlUnitOfWork(self._sessions) as uow:
            await uow.jobs.transition(job_id, JobStatus.QUEUED)
            await uow.commit()
        await asyncio.to_thread(self._enqueue, job, workflow_id)
        return f"queued a new workflow {workflow_id}"

    async def cancel(self, job_id: str) -> None:
        """Stop the job: its status says so first, so a late write is refused, then the workflow."""
        async with SqlUnitOfWork(self._sessions) as uow:
            job = await uow.jobs.get(job_id)
            await uow.jobs.transition(job_id, JobStatus.CANCELLED)
            await uow.commit()
        if job.workflow_id:
            await asyncio.to_thread(self._client.cancel_workflow, job.workflow_id)
