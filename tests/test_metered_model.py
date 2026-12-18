from decimal import Decimal

import pytest
from pydantic_ai.exceptions import ModelHTTPError
from pydantic_ai.messages import ModelMessage, ModelRequest, ModelResponse
from pydantic_ai.models import ModelRequestParameters
from pydantic_ai.models.function import AgentInfo, FunctionModel
from pydantic_ai.models.test import TestModel
from pydantic_ai.settings import ModelSettings
from pydantic_ai.usage import RequestUsage

from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.metered_model import MeteredModel, metered_chain
from novelist.adapters.model_registry import ModelRates, ModelRegistry, ModelSpec, Provider
from novelist.adapters.pricing import PriceBook, UnpricedModelError, billable_output
from novelist.agents.roles import role_agent
from novelist.application.routing import Role, Tier
from novelist.application.spend import BudgetExceededError

HAIKU = ModelSpec(Provider.ANTHROPIC, "claude-haiku-4-5")
SONNET = ModelSpec(Provider.ANTHROPIC, "claude-sonnet-4-5")


class FakeLedger(UsageLedger):
    def __init__(self, *, refuse: bool = False, fail_settle: bool = False) -> None:
        self.reserved: list[dict[str, object]] = []
        self.settled: list[dict[str, object]] = []
        self._refuse, self._fail_settle = refuse, fail_settle

    async def reserve(
        self, novel_id: str, job_id: str | None, *, role: str, model: str, upper_usd: Decimal
    ) -> str:
        if self._refuse:
            raise BudgetExceededError()
        self.reserved.append(
            {"novel": novel_id, "job": job_id, "role": role, "model": model, "upper_usd": upper_usd}
        )
        return f"attempt-{len(self.reserved)}"

    async def settle(
        self, attempt_id: str, *, actual_usd: Decimal, input_tokens: int, output_tokens: int
    ) -> None:
        if self._fail_settle:
            raise RuntimeError("database unavailable")
        self.settled.append(
            {"attempt": attempt_id, "usd": actual_usd, "in": input_tokens, "out": output_tokens}
        )


class Spy:
    """A provider stand-in that records dispatches."""

    def __init__(self, *, status: int | None = None) -> None:
        self.calls = 0
        self.retries: list[object] = []
        self.status = status
        self.model = FunctionModel(self._respond, model_name="spy")

    def _respond(self, _messages: list[ModelMessage], info: AgentInfo) -> ModelResponse:
        self.calls += 1
        self.retries.append((info.model_settings or {}).get("max_retries"))
        if self.status is not None:
            raise ModelHTTPError(self.status, "spy", body={"detail": "PROVIDER_BODY_77"})
        return ModelResponse(parts=[], usage=RequestUsage(input_tokens=1000, output_tokens=200))


def metered(spy: Spy, ledger: UsageLedger, spec: ModelSpec = HAIKU) -> MeteredModel:
    return MeteredModel(spy.model, spec, ledger, "novel", "job", "novelist", PriceBook())


PROMPT: list[ModelMessage] = [ModelRequest.user_text_prompt("Write the scene.")]
LIMIT = ModelSettings(max_tokens=2_000)
PARAMS = ModelRequestParameters()


async def test_reserves_before_dispatch_and_settles_reported_usage() -> None:
    ledger, spy = FakeLedger(), Spy()
    await metered(spy, ledger).request(PROMPT, LIMIT, PARAMS)
    assert spy.calls == 1 and len(ledger.reserved) == 1
    reserved, settled = ledger.reserved[0]["upper_usd"], ledger.settled[0]
    assert isinstance(reserved, Decimal) and isinstance(settled["usd"], Decimal)
    assert Decimal(0) < settled["usd"] < reserved
    assert (settled["in"], settled["out"]) == (1000, 200)


async def test_client_retries_are_disabled_so_one_reservation_covers_one_attempt() -> None:
    spy = Spy()
    await metered(spy, FakeLedger()).request(
        PROMPT, ModelSettings(max_tokens=10, max_retries=5), PARAMS
    )
    assert spy.retries == [0]


async def test_budget_refusal_blocks_every_candidate_without_dispatch() -> None:
    first, second = Spy(), Spy()
    ledger = FakeLedger(refuse=True)
    registry = ModelRegistry(
        {Tier.PREMIUM: [HAIKU, SONNET]},
        factory=lambda spec: first.model if spec == HAIKU else second.model,
    )
    chain = metered_chain(
        registry, Role.NOVELIST, "en", ledger=ledger, novel_id="novel", job_id="job"
    )
    with pytest.raises(BudgetExceededError):
        await role_agent(Role.NOVELIST, "en").run("Write.", model=chain)
    assert (first.calls, second.calls) == (0, 0)


async def test_transient_failure_keeps_reservation_and_next_candidate_reserves_itself() -> None:
    down, up = Spy(status=503), Spy()
    ledger = FakeLedger()
    registry = ModelRegistry(
        {Tier.PREMIUM: [HAIKU, SONNET]},
        factory=lambda spec: down.model if spec == HAIKU else up.model,
    )
    chain = metered_chain(
        registry, Role.NOVELIST, "en", ledger=ledger, novel_id="novel", job_id="job"
    )
    await chain.request(PROMPT, LIMIT, PARAMS)
    assert (down.calls, up.calls) == (1, 1)
    assert [r["model"] for r in ledger.reserved] == ["spy", "spy"]
    # The failed attempt is never settled: its whole reservation stays charged.
    assert [s["attempt"] for s in ledger.settled] == ["attempt-2"]


async def test_non_transient_failure_does_not_fall_back() -> None:
    bad, other = Spy(status=400), Spy()
    registry = ModelRegistry(
        {Tier.PREMIUM: [HAIKU, SONNET]},
        factory=lambda spec: bad.model if spec == HAIKU else other.model,
    )
    chain = metered_chain(
        registry, Role.NOVELIST, "en", ledger=FakeLedger(), novel_id="novel", job_id="job"
    )
    with pytest.raises(ModelHTTPError):
        await chain.request(PROMPT, LIMIT, PARAMS)
    assert other.calls == 0


async def test_request_without_an_output_limit_is_refused_before_reserving() -> None:
    ledger, spy = FakeLedger(), Spy()
    with pytest.raises(ValueError, match="output token limit"):
        await metered(spy, ledger).request(PROMPT, None, PARAMS)
    assert ledger.reserved == [] and spy.calls == 0


async def test_unpriced_gateway_model_is_refused_until_rates_are_declared() -> None:
    gateway = ModelSpec(Provider.OPENAI_COMPATIBLE, "cc/new-model", base_url="https://gw.test/v1")
    ledger, spy = FakeLedger(), Spy()
    with pytest.raises(UnpricedModelError):
        await metered(spy, ledger, gateway).request(PROMPT, LIMIT, PARAMS)
    assert ledger.reserved == [] and spy.calls == 0

    rated = ModelSpec(
        Provider.OPENAI_COMPATIBLE,
        "cc/new-model",
        base_url="https://gw.test/v1",
        rates=ModelRates(Decimal(3), Decimal(15)),
    )
    await metered(spy, ledger, rated).request(PROMPT, LIMIT, PARAMS)
    assert ledger.settled[0]["usd"] == Decimal("0.006")  # 1000 * 3 / 1M + 200 * 15 / 1M


async def test_local_model_is_free() -> None:
    ledger, spy = FakeLedger(), Spy()
    await metered(spy, ledger, ModelSpec(Provider.OLLAMA, "qwen3")).request(PROMPT, LIMIT, PARAMS)
    assert ledger.settled[0]["usd"] == Decimal(0)


async def test_settlement_failure_does_not_discard_the_paid_response() -> None:
    ledger, spy = FakeLedger(fail_settle=True), Spy()
    response = await metered(spy, ledger).request(PROMPT, LIMIT, PARAMS)
    assert response.usage.output_tokens == 200 and len(ledger.reserved) == 1


async def test_ceiling_grows_with_request_and_output_limit() -> None:
    book = PriceBook()
    small = book.ceiling(HAIKU, PROMPT, ModelSettings(max_tokens=100), PARAMS)
    long_prompt: list[ModelMessage] = [ModelRequest.user_text_prompt("x" * 100_000)]
    assert book.ceiling(HAIKU, long_prompt, ModelSettings(max_tokens=100), PARAMS) > small
    assert book.ceiling(HAIKU, PROMPT, ModelSettings(max_tokens=10_000), PARAMS) > small


@pytest.mark.parametrize("operation", ["stream", "compact", "count"])
async def test_unmetered_paths_are_refused(operation: str) -> None:
    model = metered(Spy(), FakeLedger())
    with pytest.raises(NotImplementedError):
        match operation:
            case "stream":
                async with model.request_stream(PROMPT, LIMIT, PARAMS):
                    pass
            case "compact":
                await model.compact_messages(None, instructions=None)  # ty: ignore[invalid-argument-type]
            case _:
                await model.count_tokens(PROMPT, LIMIT, PARAMS)


async def test_ledger_rows_carry_metadata_but_never_prose() -> None:
    canary = "PRIVATE_SCENE_TEXT_9137"
    ledger = FakeLedger()
    chain = metered(Spy(), ledger)
    await chain.request([ModelRequest.user_text_prompt(canary)], LIMIT, PARAMS)
    assert canary not in repr((ledger.reserved, ledger.settled))


async def test_role_agent_runs_through_the_metered_model() -> None:
    ledger = FakeLedger()
    model = MeteredModel(
        TestModel(custom_output_args={"prose": "A short scene."}),
        HAIKU,
        ledger,
        "novel",
        "job",
        "novelist",
        PriceBook(),
    )
    result = await role_agent(Role.NOVELIST, "en").run("Write.", model=model)
    assert result.output.prose == "A short scene."  # ty: ignore[missing-attribute]
    assert len(ledger.reserved) == len(ledger.settled) == 1


async def test_a_gateway_model_can_borrow_a_catalogue_price() -> None:
    gateway = ModelSpec(
        Provider.OPENAI_COMPATIBLE,
        "cc/claude-haiku-4-5-20251001",
        base_url="https://gw.test/v1",
        price_ref="anthropic:claude-haiku-4-5",
    )
    ledger, spy = FakeLedger(), Spy()
    await metered(spy, ledger, gateway).request(PROMPT, LIMIT, PARAMS)
    # 1000 input and 200 output tokens at USD 1 and 5 per million.
    assert ledger.settled[0]["usd"] == Decimal("0.002")


async def test_declared_rates_apply_the_batch_factor_only_to_batches() -> None:
    spec = ModelSpec(
        Provider.OPENAI_COMPATIBLE,
        "m",
        base_url="https://gw.test/v1",
        rates=ModelRates(Decimal(3), Decimal(15)),
        batch_cost_factor=Decimal("0.5"),
    )
    usage = RequestUsage(input_tokens=1000, output_tokens=200)
    assert PriceBook().cost(spec, usage) == Decimal("0.006")
    assert PriceBook().cost(spec, usage, batch=True) == Decimal("0.003")


@pytest.mark.parametrize(
    "bad",
    [
        {"price_ref": "no-colon"},
        {"price_ref": "a: b"},
        {"batch_cost_factor": Decimal(0)},
        {"batch_cost_factor": Decimal(2)},
    ],
)
def test_price_reference_and_batch_factor_are_validated(bad: dict) -> None:
    with pytest.raises(ValueError):
        ModelSpec(Provider.OLLAMA, "m", **bad)


def thinking_spec(*, in_output: bool | None) -> ModelSpec:
    return ModelSpec(
        Provider.OPENAI_COMPATIBLE,
        "gemini-3.5-flash-lite",
        base_url="https://gw.test/v1",
        rates=ModelRates(Decimal("0.30"), Decimal("2.50")),
        reasoning_in_output=in_output,
    )


# What the gateway reported for one short answer: 23 completion tokens and 465 reasoning tokens.
THINKING = RequestUsage(
    input_tokens=1000,
    output_tokens=23,
    output_reasoning_tokens=465,
    details={"reasoning_tokens": 465},
)


def test_thinking_tokens_a_provider_counts_apart_are_billed_as_output() -> None:
    book = PriceBook()
    unknown = book.cost(thinking_spec(in_output=None), THINKING)
    apart = book.cost(thinking_spec(in_output=False), THINKING)
    # 1000 input at 0.30 and (23 + 465) output at 2.50 per million.
    assert unknown == apart == Decimal("0.0015200")
    assert book.cost(
        thinking_spec(in_output=None), RequestUsage(input_tokens=1000, output_tokens=23)
    ) == Decimal("0.0003575")


def test_thinking_tokens_already_in_the_output_count_are_not_billed_twice() -> None:
    included = RequestUsage(
        input_tokens=1000,
        output_tokens=488,
        output_reasoning_tokens=465,
        details={"reasoning_tokens": 465},
    )
    assert PriceBook().cost(thinking_spec(in_output=True), included) == Decimal("0.0015200")
    assert billable_output(thinking_spec(in_output=True), included) == 488


async def test_the_ledger_records_the_billed_output_including_thinking() -> None:
    ledger = FakeLedger()
    spy = Spy()
    spy.model = FunctionModel(
        lambda _m, _i: ModelResponse(parts=[], usage=THINKING), model_name="think"
    )
    await metered(spy, ledger, thinking_spec(in_output=False)).request(PROMPT, LIMIT, PARAMS)
    assert ledger.settled[0]["out"] == 488


async def test_a_separately_counted_thinking_model_reserves_for_the_thinking_too() -> None:
    plain = PriceBook().ceiling(thinking_spec(in_output=None), PROMPT, LIMIT, PARAMS)
    apart = PriceBook().ceiling(thinking_spec(in_output=False), PROMPT, LIMIT, PARAMS)
    assert apart > plain
    # 2,000 more output tokens at 2.50 per million.
    assert apart - plain == Decimal("0.005")
