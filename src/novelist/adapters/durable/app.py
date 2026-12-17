"""The durable worker: DBOS workflows around the pipeline functions, run from a queue.

``DurableApp`` builds everything DBOS needs before it launches: the role agents (each durable),
the workflows and the queue. A separate process, or this one, then ``launch()``es it. Nothing
here decides what a job does; that is in ``novelist.workflows``.
"""

from __future__ import annotations

from collections.abc import Awaitable, Callable
from typing import Any, TypeVar

from dbos import DBOS, DBOSConfig
from pydantic_ai.capabilities import AbstractCapability
from pydantic_ai.durable_exec.dbos import DBOSDurability

from novelist.agents.roles import RoleDeps
from novelist.domain.documents import ExportFormat
from novelist.domain.ids import new_id
from novelist.workflows.generate import GenerateParams
from novelist.workflows.lifecycle import (
    run_export_job,
    run_generate_job,
    run_repair_job,
    run_revise_job,
    run_setup_job,
)
from novelist.workflows.services import Services
from novelist.workflows.setup import SetupParams

QUEUE_NAME = "novelist"
SETUP_WORKFLOW = "setup_workflow"
GENERATE_WORKFLOW = "generate_workflow"
REVISE_WORKFLOW = "revise_workflow"
REPAIR_WORKFLOW = "repair_workflow"
EXPORT_WORKFLOW = "export_workflow"
APPROVE_TOPIC_PREFIX = "gate:"

T = TypeVar("T")
Durability = Callable[[], AbstractCapability[RoleDeps | None]]


class DbosSteps:
    """Each step is checkpointed in the workflow database and replayed, not rerun, on recovery."""

    async def step(self, name: str, fn: Callable[[], Awaitable[T]]) -> T:
        async def run() -> T:
            return await fn()

        return await DBOS.run_step_async({"name": name}, run)

    async def new_id(self) -> str:
        async def make() -> str:
            return new_id()

        return await DBOS.run_step_async({"name": "new-id"}, make)


class DbosGates:
    """A gate waits for a message on its topic; anything but ``approve`` (or silence) rejects."""

    def __init__(self, timeout_seconds: float) -> None:
        self._timeout = timeout_seconds

    async def approve(self, name: str) -> bool:
        message = await DBOS.recv_async(APPROVE_TOPIC_PREFIX + name, timeout_seconds=self._timeout)
        return message == "approve"


class DurableApp:
    def __init__(
        self,
        make_services: Callable[[Durability], Services],
        *,
        current_services: Callable[[], Awaitable[Services]] | None = None,
        database_url: str,
        version: str,
        concurrency: int = 2,
        approval_timeout_seconds: float = 24 * 3600,
    ) -> None:
        DBOS(
            config=DBOSConfig(
                name="novelist",
                system_database_url=database_url,
                application_version=version,
            )
        )
        self._concurrency = concurrency
        self.services = make_services(lambda: DBOSDurability())
        steps, gates = DbosSteps(), DbosGates(approval_timeout_seconds)
        initial = self.services

        async def current() -> Services:
            """The services a job starts with: the latest saved configuration, when there is one."""
            return await current_services() if current_services is not None else initial

        @DBOS.workflow(name=SETUP_WORKFLOW)
        async def setup_workflow(job_id: str, novel_id: str, params: dict[str, Any]) -> None:
            await run_setup_job(
                await current(),
                steps,
                gates,
                job_id=job_id,
                novel_id=novel_id,
                owner=DBOS.workflow_id or job_id,
                params=SetupParams(**params),
            )

        @DBOS.workflow(name=GENERATE_WORKFLOW)
        async def generate_workflow(job_id: str, novel_id: str, params: dict[str, Any]) -> None:
            chapters = params.get("chapters")
            await run_generate_job(
                await current(),
                steps,
                gates,
                job_id=job_id,
                novel_id=novel_id,
                owner=DBOS.workflow_id or job_id,
                params=GenerateParams(
                    chapters=tuple(chapters) if chapters else None,
                    force_editor=bool(params.get("force_editor", False)),
                    branch_id=params.get("branch_id"),
                    mode=str(params.get("mode", "autonomous")),
                    gates=tuple(params.get("gates") or ()),
                ),
            )

        @DBOS.workflow(name=REVISE_WORKFLOW)
        async def revise_workflow(job_id: str, novel_id: str, params: dict[str, Any]) -> None:
            await run_revise_job(
                await current(),
                steps,
                gates,
                job_id=job_id,
                novel_id=novel_id,
                owner=DBOS.workflow_id or job_id,
                scene_id=str(params["scene_id"]),
                branch_id=params.get("branch_id"),
            )

        @DBOS.workflow(name=REPAIR_WORKFLOW)
        async def repair_workflow(job_id: str, novel_id: str, params: dict[str, Any]) -> None:
            scene_ids = params.get("scene_ids")
            await run_repair_job(
                await current(),
                steps,
                gates,
                job_id=job_id,
                novel_id=novel_id,
                owner=DBOS.workflow_id or job_id,
                scene_ids=tuple(scene_ids) if scene_ids else None,
                branch_id=params.get("branch_id"),
            )

        @DBOS.workflow(name=EXPORT_WORKFLOW)
        async def export_workflow(job_id: str, novel_id: str, params: dict[str, Any]) -> None:
            await run_export_job(
                await current(),
                steps,
                job_id=job_id,
                novel_id=novel_id,
                owner=DBOS.workflow_id or job_id,
                fmt=ExportFormat(params["format"]),
                branch_id=params.get("branch_id"),
            )

        self.export_workflow = export_workflow
        self.repair_workflow = repair_workflow
        self.setup_workflow = setup_workflow
        self.generate_workflow = generate_workflow
        self.revise_workflow = revise_workflow

    def launch(self) -> None:
        DBOS.launch()
        # The queue's settings live in the workflow database, so it is registered once that exists.
        DBOS.register_queue(QUEUE_NAME, worker_concurrency=self._concurrency)

    def shutdown(self) -> None:
        DBOS.destroy()
