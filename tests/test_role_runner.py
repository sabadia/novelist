import pytest
from pydantic_ai.messages import ModelMessage, ModelResponse, ToolCallPart
from pydantic_ai.models.function import AgentInfo, FunctionModel
from pydantic_ai.models.test import TestModel

from novelist.adapters.model_registry import ModelRegistry
from novelist.adapters.pricing import PriceBook
from novelist.adapters.runtime import build_role_runner
from novelist.agents.roles import Summary
from novelist.agents.runner import LANGUAGES, MAX_REQUESTS_PER_RUN, RoleRunner
from novelist.agents.telemetry import ModelOutputInvalidError
from novelist.application.routing import Role, Tier
from novelist.application.spend import BudgetExceededError, current_spend_scope
from tests.test_metered_model import HAIKU, FakeLedger

SUMMARY = {"summary": "Rain ended.", "unresolved_threads": []}


def runner_with(model: TestModel | FunctionModel) -> RoleRunner:
    return RoleRunner(lambda *_: model)


async def test_returns_the_typed_output_of_the_role() -> None:
    out = await runner_with(TestModel(custom_output_args=SUMMARY)).run(
        Role.SUMMARIZER, "en", "Summarize.", novel_id="n", job_id="j"
    )
    assert out == Summary(summary="Rain ended.", unresolved_threads=[])


async def test_every_role_and_language_has_its_own_uniquely_named_agent() -> None:
    runner = RoleRunner(lambda *_: TestModel())
    names = {agent.name for agent in runner._agents.values()}
    assert len(names) == len(Role) * len(LANGUAGES) == 18


async def test_the_model_for_each_agent_is_chosen_once_at_construction() -> None:
    asked: list[tuple[Role, str]] = []

    def model_for(role, language):
        asked.append((role, language))
        return TestModel(custom_output_args=SUMMARY)

    runner = RoleRunner(model_for)
    await runner.run(Role.SUMMARIZER, "bn", "x", novel_id="n1", job_id="j1")
    await runner.run(Role.SUMMARIZER, "bn", "x", novel_id="n2", job_id="j2")
    assert len(asked) == 18  # not one per run


async def test_the_stable_prefix_reaches_the_instructions_and_the_scope_charges_the_job() -> None:
    seen: dict = {}

    def respond(_messages: list[ModelMessage], info: AgentInfo) -> ModelResponse:
        seen["instructions"] = info.instructions
        seen["scope"] = current_spend_scope()
        return ModelResponse(parts=[ToolCallPart(info.output_tools[0].name, SUMMARY)])

    await runner_with(FunctionModel(respond)).run(
        Role.SUMMARIZER, "en", "x", novel_id="n9", job_id="j9", stable_prefix="STORY BIBLE 77"
    )
    assert seen["instructions"].endswith("STORY BIBLE 77")
    assert (seen["scope"].novel_id, seen["scope"].job_id) == ("n9", "j9")


async def test_a_run_outside_a_scope_cannot_spend() -> None:
    with pytest.raises(RuntimeError, match="spend_scope"):
        current_spend_scope()


async def test_a_model_that_never_produces_valid_output_stops_after_a_few_requests() -> None:
    calls = {"n": 0}

    class Garbage(TestModel):
        async def request(self, *args, **kwargs):
            calls["n"] += 1
            return await super().request(*args, **kwargs)

    with pytest.raises(ModelOutputInvalidError) as raised:
        await runner_with(Garbage(custom_output_args={"nonsense": 1})).run(
            Role.SUMMARIZER, "en", "x", novel_id="n", job_id="j"
        )
    assert calls["n"] == MAX_REQUESTS_PER_RUN == 4  # the first attempt and three retries
    assert raised.value.code == "llm.output_invalid"
    assert raised.value.__context__ is None  # no model text is chained to the error


async def test_a_model_that_needs_two_retries_still_gets_through() -> None:
    calls = {"n": 0}

    def respond(_messages: list[ModelMessage], info: AgentInfo) -> ModelResponse:
        calls["n"] += 1
        args = SUMMARY if calls["n"] == 3 else {"summary": "only half an answer"}
        return ModelResponse(parts=[ToolCallPart(info.output_tools[0].name, args)])

    out = await runner_with(FunctionModel(respond)).run(
        Role.SUMMARIZER, "en", "x", novel_id="n", job_id="j"
    )
    assert out == Summary(summary="Rain ended.", unresolved_threads=[]) and calls["n"] == 3


def metered_runner(ledger: FakeLedger) -> RoleRunner:
    registry = ModelRegistry(
        {tier: [HAIKU] for tier in (Tier.PREMIUM, Tier.ECONOMY)},
        factory=lambda _spec: TestModel(custom_output_args=SUMMARY),
    )
    return build_role_runner(registry, ledger, prices=PriceBook())


async def test_runtime_charges_each_run_to_its_own_novel_and_job() -> None:
    ledger = FakeLedger()
    runner = metered_runner(ledger)
    await runner.run(Role.SUMMARIZER, "en", "a", novel_id="n1", job_id="j1")
    await runner.run(Role.SUMMARIZER, "en", "b", novel_id="n2", job_id="j2")
    assert [(r["novel"], r["job"]) for r in ledger.reserved] == [("n1", "j1"), ("n2", "j2")]
    assert len(ledger.settled) == 2


async def test_runtime_refuses_when_the_budget_does() -> None:
    with pytest.raises(BudgetExceededError):
        await metered_runner(FakeLedger(refuse=True)).run(
            Role.SUMMARIZER, "en", "x", novel_id="n", job_id="j"
        )
