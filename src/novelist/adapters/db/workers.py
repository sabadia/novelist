"""Worker heartbeats and the queue's depth: enough for an API to say whether jobs will run."""

from __future__ import annotations

import datetime as dt
from dataclasses import dataclass

from sqlalchemy import delete, func, select
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.ext.asyncio import AsyncSession

from novelist.adapters.db.models import JobRow, WorkerHeartbeatRow


@dataclass(frozen=True, slots=True)
class WorkerBeat:
    id: str
    version: str
    started_at: dt.datetime
    beat_at: dt.datetime


class SqlWorkers:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def beat(self, worker_id: str, version: str, *, now: dt.datetime) -> None:
        """Record that a worker is alive, and forget workers silent for a day."""
        await self._s.execute(
            delete(WorkerHeartbeatRow).where(
                WorkerHeartbeatRow.beat_at < now - dt.timedelta(days=1)
            )
        )
        await self._s.execute(
            pg_insert(WorkerHeartbeatRow)
            .values(id=worker_id, version=version, beat_at=now)
            .on_conflict_do_update(index_elements=["id"], set_={"version": version, "beat_at": now})
        )

    async def recent(self, *, since: dt.datetime) -> list[WorkerBeat]:
        rows = await self._s.execute(
            select(WorkerHeartbeatRow)
            .where(WorkerHeartbeatRow.beat_at >= since)
            .order_by(WorkerHeartbeatRow.beat_at.desc())
        )
        return [WorkerBeat(r.id, r.version, r.started_at, r.beat_at) for r in rows.scalars()]

    async def queue_depth(self) -> dict[str, int]:
        """How many jobs are queued and how many are running."""
        rows = await self._s.execute(
            select(JobRow.status, func.count())
            .where(JobRow.status.in_(["queued", "running"]))
            .group_by(JobRow.status)
        )
        counts = {status: n for status, n in rows}
        return {"queued": counts.get("queued", 0), "running": counts.get("running", 0)}
