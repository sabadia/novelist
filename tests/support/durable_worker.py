"""A worker for the crash-recovery test. Run as ``python -m tests.support.durable_worker MODE``.

``crash`` starts a workflow of two model calls and kills the process between them. ``recover``
launches DBOS again, which resumes the interrupted workflow, and prints its result.
Models are offline stand-ins; the ledger and the workflow database are real PostgreSQL.
"""

import asyncio
import os
import sys

from dbos import DBOS, DBOSConfig, SetWorkflowID
from pydantic_ai.durable_exec.dbos import DBOSDurability
from pydantic_ai.models.test import TestModel

from novelist.adapters.db.engine import create_engine, session_factory
from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.model_registry import ModelRegistry, ModelSpec, Provider
from novelist.adapters.runtime import build_role_runner
from novelist.application.routing import Role, Tier

MODE, NOVEL, JOB = sys.argv[1], os.environ["WORKER_NOVEL"], os.environ["WORKER_JOB"]
SUMMARY = {"summary": "Rain ended.", "unresolved_threads": []}
SPEC = ModelSpec(Provider.ANTHROPIC, "claude-haiku-4-5")

engine = create_engine(url=os.environ["WORKER_LEDGER_URL"])
registry = ModelRegistry(
    {tier: [SPEC] for tier in Tier},
    factory=lambda _spec: TestModel(custom_output_args=SUMMARY),
)
DBOS(config=DBOSConfig(name="durable-worker", system_database_url=os.environ["WORKER_DBOS_URL"]))
runner = build_role_runner(
    registry, UsageLedger(session_factory(engine)), durability=lambda: DBOSDurability()
)


@DBOS.workflow()
async def two_calls() -> list[str]:
    first = await runner.run(Role.SUMMARIZER, "en", "first", novel_id=NOVEL, job_id=JOB)
    if MODE == "crash":
        os._exit(1)  # the worker dies between the two model calls
    second = await runner.run(Role.SUMMARIZER, "en", "second", novel_id=NOVEL, job_id=JOB)
    return [getattr(first, "summary", ""), getattr(second, "summary", "")]


async def main() -> None:
    DBOS.launch()
    try:
        if MODE == "crash":
            with SetWorkflowID("durable-worker-test"):
                await two_calls()
        else:
            handle = await DBOS.retrieve_workflow_async("durable-worker-test")
            print("result:", await handle.get_result())
    finally:
        DBOS.destroy()
        await engine.dispose()


asyncio.run(main())
