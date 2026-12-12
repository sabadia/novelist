from collections.abc import Sequence
from dataclasses import replace
from datetime import timedelta
from decimal import Decimal

import pytest
from pydantic_ai.capabilities import Caching
from pydantic_ai.messages import ModelMessage, ModelResponse, ToolCallPart
from pydantic_ai.models.batch import Batch, BatchResult, EncodedBatchRequest
from pydantic_ai.models.function import AgentInfo, FunctionModel
from pydantic_ai.models.test import TestModel
from pydantic_ai.usage import RequestUsage

from novelist.adapters.metered_model import MeteredModel
from novelist.adapters.pricing import PriceBook
from novelist.agents.batch import run_bulk, run_bulk_chain
from novelist.agents.roles import RoleDeps, Summary, role_agent
from novelist.agents.telemetry import ModelRunFailedError
from novelist.application.routing import Role
from novelist.application.spend import BudgetExceededError
from tests.test_metered_model import HAIKU, FakeLedger


async def test_cache_marks_stable_instructions_not_per_scene_messages() -> None:
    def render(_messages: list[ModelMessage], info: AgentInfo) -> ModelResponse:
        assert info.instructions and info.instructions.endswith("Stable story foundation")
        return ModelResponse(parts=[ToolCallPart(info.output_tools[0].name, {"prose": "Scene"})])

    agent = role_agent(Role.NOVELIST, "en")
    assert Caching(messages=False).get_model_settings() == {"cache": {"messages": False}}
    with agent.override(model=FunctionModel(render)):
        await agent.run(
            "Changing scene brief", deps=RoleDeps(stable_prefix="Stable story foundation")
        )


async def test_bulk_submits_a_real_in_memory_batch() -> None:
    sizes: list[int] = []

    class Recorder(TestModel):
        async def batch_create(self, requests: Sequence[EncodedBatchRequest]) -> Batch:
            sizes.append(len(requests))
            return await super().batch_create(requests)

    model = Recorder(custom_output_args={"summary": "Rain ended.", "unresolved_threads": []})
    results = await run_bulk(
        Role.SUMMARIZER,
        "en",
        model,
        ["first", "second"],
        max_wait=timedelta(seconds=1),
        poll_interval=timedelta(milliseconds=5),
    )
    assert sizes == [2]
    assert results == [Summary(summary="Rain ended.", unresolved_threads=[])] * 2


async def test_bulk_never_silently_falls_back_to_unbatched_calls() -> None:
    class NoBatch(TestModel):
        @property
        def batch_max_requests(self) -> None:
            return None

    with pytest.raises(ValueError, match="does not support batch"):
        await run_bulk(Role.EXTRACTOR, "bn", NoBatch(), ["synthetic passage"])


SUMMARY = {"summary": "Rain ended.", "unresolved_threads": []}


class Recorder(TestModel):
    def __init__(self, *, fail_create: bool = False, **kwargs) -> None:
        super().__init__(**kwargs)
        self.submitted: list[int] = []
        self._fail_create = fail_create

    async def batch_create(self, requests: Sequence[EncodedBatchRequest]) -> Batch:
        self.submitted.append(len(requests))
        if self._fail_create:
            raise ConnectionError("provider unreachable")
        return await super().batch_create(requests)


def metered(model: TestModel, ledger: FakeLedger) -> MeteredModel:
    return MeteredModel(model, HAIKU, ledger, "novel", "job", "summarizer", PriceBook())


async def run(model: MeteredModel, inputs: list[str]) -> list:
    return await run_bulk(
        Role.SUMMARIZER,
        "en",
        model,
        inputs,
        poll_interval=timedelta(milliseconds=5),
    )


async def test_metered_batch_reserves_each_request_then_settles_from_results() -> None:
    ledger, inner = FakeLedger(), Recorder(custom_output_args=SUMMARY)
    results = await run(metered(inner, ledger), ["first", "second"])
    assert inner.submitted == [2]
    assert results == [Summary(summary="Rain ended.", unresolved_threads=[])] * 2
    assert len(ledger.reserved) == len(ledger.settled) == 2
    assert {s["attempt"] for s in ledger.settled} == {"attempt-1", "attempt-2"}
    # Settled at the catalogue's batch price: half the plain price, not the plain price.
    book = PriceBook()
    for item in ledger.settled:
        usage = RequestUsage(input_tokens=item["in"], output_tokens=item["out"])
        plain = book.cost(HAIKU, usage)
        assert plain is not None and item["usd"] == book.cost(HAIKU, usage, batch=True)
        assert isinstance(item["usd"], Decimal) and item["usd"] < plain


async def test_refused_budget_submits_nothing() -> None:
    ledger, inner = FakeLedger(refuse=True), Recorder(custom_output_args=SUMMARY)
    results = await run(metered(inner, ledger), ["first", "second"])
    assert inner.submitted == []
    assert all(isinstance(item, BudgetExceededError) for item in results)


async def test_failed_submission_keeps_every_reservation() -> None:
    ledger, inner = FakeLedger(), Recorder(custom_output_args=SUMMARY, fail_create=True)
    results = await run(metered(inner, ledger), ["first", "second"])
    assert inner.submitted == [2] and all(isinstance(item, BaseException) for item in results)
    assert len(ledger.reserved) == 2 and ledger.settled == []


async def test_a_request_without_a_reservation_is_never_submitted() -> None:
    inner = Recorder(custom_output_args=SUMMARY)
    foreign = EncodedBatchRequest(custom_id="x", group="g", body="{}")
    with pytest.raises(ValueError, match="no spend reservation"):
        await metered(inner, FakeLedger()).batch_create([foreign])
    assert inner.submitted == []


async def test_an_errored_result_keeps_its_full_reservation() -> None:
    class OneErrors(Recorder):
        async def batch_results(self, batch: Batch) -> list[BatchResult]:
            first, *rest = await super().batch_results(batch)
            return [replace(first, status="errored", body='{"error": {"message": "x"}}'), *rest]

    ledger = FakeLedger()
    results = await run(metered(OneErrors(custom_output_args=SUMMARY), ledger), ["a", "b"])
    assert sum(isinstance(item, BaseException) for item in results) == 1
    assert len(ledger.reserved) == 2 and len(ledger.settled) == 1


class Expires(Recorder):
    async def batch_results(self, batch: Batch) -> list[BatchResult]:
        return [replace(r, status="expired", body=None) for r in await super().batch_results(batch)]


async def test_requests_that_expired_move_on_to_the_next_model_in_the_chain() -> None:
    ledger = FakeLedger()
    slow, good = Expires(custom_output_args=SUMMARY), Recorder(custom_output_args=SUMMARY)
    results = await run_bulk_chain(
        Role.SUMMARIZER,
        "en",
        [metered(slow, ledger), metered(good, ledger)],
        ["a", "b"],
        poll_interval=timedelta(milliseconds=5),
    )
    assert results == [Summary(summary="Rain ended.", unresolved_threads=[])] * 2
    assert (slow.submitted, good.submitted) == ([2], [2])
    # The expired attempts keep their reservations; only the second model's are settled.
    assert len(ledger.reserved) == 4 and len(ledger.settled) == 2


async def test_a_refused_budget_is_not_retried_on_another_model() -> None:
    ledger = FakeLedger(refuse=True)
    first, second = Recorder(custom_output_args=SUMMARY), Recorder(custom_output_args=SUMMARY)
    results = await run_bulk_chain(
        Role.SUMMARIZER,
        "en",
        [metered(first, ledger), metered(second, ledger)],
        ["a"],
        poll_interval=timedelta(milliseconds=5),
    )
    assert isinstance(results[0], BudgetExceededError)
    assert (first.submitted, second.submitted) == ([], [])


async def test_a_chain_that_runs_out_of_models_reports_the_last_failure() -> None:
    ledger = FakeLedger()
    results = await run_bulk_chain(
        Role.SUMMARIZER,
        "en",
        [metered(Expires(custom_output_args=SUMMARY), ledger)],
        ["a"],
        poll_interval=timedelta(milliseconds=5),
    )
    assert isinstance(results[0], ModelRunFailedError) and results[0].transient


async def test_a_request_the_provider_rejected_is_not_retried_on_another_model() -> None:
    class Rejects(Recorder):
        async def batch_results(self, batch: Batch) -> list[BatchResult]:
            body = '{"type": "error", "error": {"type": "invalid_request_error", "message": "x"}}'
            return [
                replace(r, status="errored", body=body) for r in await super().batch_results(batch)
            ]

    ledger, good = FakeLedger(), Recorder(custom_output_args=SUMMARY)
    results = await run_bulk_chain(
        Role.SUMMARIZER,
        "en",
        [metered(Rejects(custom_output_args=SUMMARY), ledger), metered(good, ledger)],
        ["a"],
        poll_interval=timedelta(milliseconds=5),
    )
    assert isinstance(results[0], ModelRunFailedError) and not results[0].transient
    assert good.submitted == []
