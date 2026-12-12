"""A real durable worker with scripted models, for the kill-and-recover tests.

``python -m tests.support.pipeline_worker`` launches DBOS and waits. Environment switches make it
fail at a chosen moment. All of them count within this process, so a replacement starts clean:

``CRASH_AT_DRAFT=n``      die on the n-th scene draft, in the middle of a model call.
``CRASH_ROLE=r CRASH_NTH=n``  die when the n-th request of role ``r`` starts, after its spend was
                          reserved and before it was answered.
``HANG_ROLE=r HANG_NTH=n HANG_SECONDS=s``  stall that request for ``s`` seconds instead of dying.
``CRASH_AFTER_COMMIT=n``  die right after the n-th scene commit, before DBOS records the step.
``CRASH_EMBED=n``         die on the n-th embedding call.
``FINDING_FIRST=1``       the validator flags every unrepaired draft, so the editor runs.
``LEASE_TTL=s``           lease lifetime in seconds.
"""

import asyncio
import os
import threading
from collections.abc import Callable, Sequence
from decimal import Decimal
from typing import Any

from pydantic_ai.messages import ModelMessage, ModelResponse
from pydantic_ai.models.function import AgentInfo, FunctionModel

from novelist.adapters.db.engine import create_engine, session_factory
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.durable.app import Durability, DurableApp
from novelist.adapters.metered_model import MeteredModel
from novelist.adapters.model_registry import ModelRates, ModelSpec, Provider
from novelist.adapters.pricing import PriceBook
from novelist.adapters.runtime import job_role_tiers
from novelist.agents.runner import RoleRunner
from novelist.application.routing import Role, Tier
from novelist.workflows import scene as scene_workflow
from novelist.workflows.services import PipelineConfig, Services
from tests.support.scripted import Script

CRASH_AT = int(os.environ.get("CRASH_AT_DRAFT", "0"))
CRASH_ROLE, CRASH_NTH = os.environ.get("CRASH_ROLE", ""), int(os.environ.get("CRASH_NTH", "0"))
HANG_ROLE, HANG_NTH = os.environ.get("HANG_ROLE", ""), int(os.environ.get("HANG_NTH", "0"))
HANG_SECONDS = float(os.environ.get("HANG_SECONDS", "0"))
CRASH_AFTER_COMMIT = int(os.environ.get("CRASH_AFTER_COMMIT", "0"))
CRASH_EMBED = int(os.environ.get("CRASH_EMBED", "0"))
FINDING_FIRST = os.environ.get("FINDING_FIRST") == "1"
LEASE_TTL = int(os.environ.get("LEASE_TTL", "900"))
TIERED = os.environ.get("TIERED") == "1"  # one named model per tier, and jobs may choose
SPEC = ModelSpec(
    Provider.OPENAI_COMPATIBLE,
    "scripted",
    base_url="https://gateway.test/v1",
    rates=ModelRates(Decimal(10), Decimal(10)),  # a real, non-zero price, so spend can be compared
)
FINDING = {
    "evidence": "The keeper watched the water.",
    "reason": "A deliberate finding, so the editor runs.",
    "repair": "Add a closing line.",
}


class FailingScript(Script):
    """The scripted roles, plus the failure switches above."""

    def __init__(self, **kwargs: Any) -> None:
        super().__init__(**kwargs)
        self.seen: dict[str, int] = {}

    async def respond(
        self, role: Role, messages: list[ModelMessage], info: AgentInfo
    ) -> ModelResponse:
        n = self.seen[role.value] = self.seen.get(role.value, 0) + 1
        if role.value == CRASH_ROLE and n == CRASH_NTH:
            os._exit(1)
        if role.value == HANG_ROLE and n == HANG_NTH:
            await asyncio.sleep(HANG_SECONDS)
        if FINDING_FIRST and role is Role.VALIDATOR:
            text = "\n".join(str(getattr(p, "content", "")) for m in messages for p in m.parts)
            self.findings = lambda _n, repaired="The tide turned." in text: (
                [] if repaired else [FINDING]
            )
        return await super().respond(role, messages, info)


class CountingEmbedder:
    name = "scripted-embedder"
    dimension = 1024

    def __init__(self) -> None:
        self.calls = 0

    async def embed_documents(self, texts: Sequence[str]) -> list[list[float]]:
        self.calls += 1
        if CRASH_EMBED and self.calls == CRASH_EMBED:
            os._exit(1)
        return [[1.0] + [0.0] * 1023 for _ in texts]

    async def embed_query(self, text: str) -> list[float]:
        return [1.0] + [0.0] * 1023


async def maybe_crash(n: int) -> None:
    if CRASH_AT and n == CRASH_AT:
        os._exit(1)  # the worker dies during a model call, after the spend was reserved


def die_after_commits() -> None:
    """Make the n-th scene commit return, then kill the process before its step is recorded."""
    committed = {"n": 0}
    real = scene_workflow.commit_scene

    async def commit_then_die(*args: Any, **kwargs: Any) -> Any:
        result = await real(*args, **kwargs)
        committed["n"] += 1
        if committed["n"] == CRASH_AFTER_COMMIT:
            os._exit(1)
        return result

    vars(scene_workflow)["commit_scene"] = commit_then_die


def make_services(durability: Durability) -> Services:
    sessions = session_factory(create_engine(url=os.environ["WORKER_LEDGER_URL"]))
    ledger = UsageLedger(sessions)
    script = FailingScript(on_draft=maybe_crash)
    if CRASH_AFTER_COMMIT:
        die_after_commits()

    def model_for(role: Role, language: str) -> MeteredModel:
        return MeteredModel(
            script.model_for(role, language), SPEC, ledger, None, None, role.value, PriceBook()
        )

    def tier_model(tier: Tier) -> Callable[[Role, str], MeteredModel]:
        def build(role: Role, language: str) -> MeteredModel:
            # The ledger records the wrapped model's own name, so put the tier in it.
            inner = FunctionModel(
                lambda m, i, r=role: script.respond(r, m, i),
                model_name=f"{role.value}-{tier.value}",
            )
            return MeteredModel(inner, SPEC, ledger, None, None, role.value, PriceBook())

        return build

    return Services(
        uow=lambda: SqlUnitOfWork(sessions),
        runner=RoleRunner(
            model_for,
            durability=durability,
            tier_models={t: tier_model(t) for t in (Tier.PREMIUM, Tier.ECONOMY)}
            if TIERED
            else None,
            tiers_for=job_role_tiers(sessions) if TIERED else None,
        ),
        embedder=CountingEmbedder() if os.environ.get("WITH_EMBEDDER") else None,
        config=PipelineConfig(lease_ttl_seconds=LEASE_TTL),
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
