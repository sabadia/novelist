"""A real durable worker with scripted models, for the kill-and-recover test.

``python -m tests.support.pipeline_worker`` launches DBOS and waits. With ``CRASH_AT_DRAFT=n`` the
worker kills itself on its n-th scene draft, in the middle of a model call.
"""

import os
import threading
from decimal import Decimal

from novelist.adapters.db.engine import create_engine, session_factory
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.durable.app import Durability, DurableApp
from novelist.adapters.metered_model import MeteredModel
from novelist.adapters.model_registry import ModelRates, ModelSpec, Provider
from novelist.adapters.pricing import PriceBook
from novelist.agents.runner import RoleRunner
from novelist.application.routing import Role
from novelist.workflows.services import PipelineConfig, Services
from tests.support.scripted import Script

CRASH_AT = int(os.environ.get("CRASH_AT_DRAFT", "0"))
SPEC = ModelSpec(
    Provider.OPENAI_COMPATIBLE,
    "scripted",
    base_url="https://gateway.test/v1",
    rates=ModelRates(Decimal(0), Decimal(0)),
)


async def maybe_crash(n: int) -> None:
    if CRASH_AT and n == CRASH_AT:
        os._exit(1)  # the worker dies during a model call, after the spend was reserved


def make_services(durability: Durability) -> Services:
    sessions = session_factory(create_engine(url=os.environ["WORKER_LEDGER_URL"]))
    ledger = UsageLedger(sessions)
    script = Script(on_draft=maybe_crash)

    def model_for(role: Role, language: str) -> MeteredModel:
        return MeteredModel(
            script.model_for(role, language), SPEC, ledger, None, None, role.value, PriceBook()
        )

    return Services(
        uow=lambda: SqlUnitOfWork(sessions),
        runner=RoleRunner(model_for, durability=durability),
        config=PipelineConfig(),
    )


def main() -> None:
    app = DurableApp(
        make_services,
        database_url=os.environ["WORKER_DBOS_URL"],
        version="test",
        concurrency=1,
    )
    app.launch()
    print("READY", flush=True)
    threading.Event().wait()


if __name__ == "__main__":
    main()
