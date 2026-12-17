"""An explicit novel's chain moves on to the next allowed model when one declines to write."""

from decimal import Decimal

import pytest
from pydantic_ai import Agent
from pydantic_ai.messages import ModelMessage, ModelResponse, TextPart, ToolCallPart
from pydantic_ai.models.function import AgentInfo, FunctionModel
from pydantic_ai.usage import RequestUsage

from novelist.adapters.metered_model import metered_chain
from novelist.adapters.model_registry import (
    ModelRates,
    ModelRegistry,
    ModelSpec,
    Provider,
    declined,
)
from novelist.agents.roles import Draft, role_agent
from novelist.application.routing import Role, Tier
from tests.test_metered_model import FakeLedger

GATEWAY = "https://gateway.example/v1"
DECLINE = "I'm sorry, but I can't write that scene."
PROSE = "The streetlamp flickered over the garden wall and Dana laughed."


def spec(name: str, *, allowed: bool = True) -> ModelSpec:
    return ModelSpec(
        Provider.OPENAI_COMPATIBLE,
        name,
        GATEWAY,
        rates=ModelRates(Decimal("1"), Decimal("2")),
        uncensored=allowed,
    )


def answering(text: str, calls: list[str], name: str) -> FunctionModel:
    def reply(_m: list[ModelMessage], info: AgentInfo) -> ModelResponse:
        calls.append(name)
        return ModelResponse(
            parts=[ToolCallPart(info.output_tools[0].name, {"prose": text})],
            usage=RequestUsage(input_tokens=100, output_tokens=50),
        )

    return FunctionModel(reply, model_name=name)


def registry(models: dict[str, FunctionModel], names: list[str], **flags: bool) -> ModelRegistry:
    specs = [spec(n, allowed=flags.get(n, True)) for n in names]
    return ModelRegistry({Tier.PREMIUM: specs}, factory=lambda s: models[s.model])


async def write(model) -> str:
    result = await Agent(model, output_type=Draft).run("write")
    return result.output.prose


async def test_a_model_that_declines_hands_over_to_the_next_allowed_model() -> None:
    calls: list[str] = []
    models = {"a": answering(DECLINE, calls, "a"), "b": answering(PROSE, calls, "b")}
    chain = registry(models, ["a", "b"]).resolve(Role.NOVELIST, "en", uncensored_only=True)
    assert await write(chain) == PROSE and calls == ["a", "b"]


async def test_every_model_declining_returns_the_last_refusal_for_the_draft_guard() -> None:
    calls: list[str] = []
    models = {"a": answering(DECLINE, calls, "a"), "b": answering(DECLINE + " Really.", calls, "b")}
    chain = registry(models, ["a", "b"]).resolve(Role.NOVELIST, "en", uncensored_only=True)
    assert (await write(chain)).endswith("Really.") and calls == ["a", "b"]  # no exception


async def test_a_chain_that_is_not_for_an_explicit_novel_does_not_fall_over_on_a_decline() -> None:
    calls: list[str] = []
    models = {"a": answering(DECLINE, calls, "a"), "b": answering(PROSE, calls, "b")}
    chain = registry(models, ["a", "b"]).resolve(Role.NOVELIST, "en")
    assert await write(chain) == DECLINE and calls == ["a"]


async def test_a_model_that_is_not_marked_is_never_tried_after_a_decline() -> None:
    calls: list[str] = []
    models = {
        "a": answering(DECLINE, calls, "a"),
        "plain": answering(PROSE, calls, "plain"),
        "b": answering("Another refusal is not needed: " + PROSE, calls, "b"),
    }
    reg = registry(models, ["a", "plain", "b"], plain=False)
    chain = reg.resolve(Role.NOVELIST, "en", uncensored_only=True)
    assert (await write(chain)).startswith("Another") and calls == ["a", "b"]


async def test_a_declined_attempt_is_still_billed_in_the_ledger() -> None:
    calls: list[str] = []
    models = {"a": answering(DECLINE, calls, "a"), "b": answering(PROSE, calls, "b")}
    reg = registry(models, ["a", "b"])
    ledger = FakeLedger()
    chain = metered_chain(
        reg, Role.NOVELIST, "en", ledger=ledger, novel_id="n", job_id="j", uncensored_only=True
    )
    result = await role_agent(Role.NOVELIST, "en", model=chain).run("write")
    assert isinstance(result.output, Draft) and result.output.prose == PROSE
    assert [r["model"] for r in ledger.reserved] == ["a", "b"] and len(ledger.settled) == 2


def reply(*parts) -> ModelResponse:
    return ModelResponse(parts=list(parts))


@pytest.mark.parametrize(
    ("response", "expected"),
    [
        (reply(TextPart(DECLINE)), True),  # a refusal in plain text
        (reply(ToolCallPart("final_result", {"prose": DECLINE})), True),
        (reply(ToolCallPart("final_result", {"prose": PROSE})), False),
        (reply(ToolCallPart("final_result", {"prose": "I can't remember the lamp."})), False),
        (reply(ToolCallPart("final_result", {"findings": [DECLINE]})), False),  # not a draft field
        (reply(TextPart("দুঃখিত, আমি এটা লিখতে পারব না।")), True),
        (reply(), False),
    ],
)
def test_declined_reads_a_refusal_in_text_or_in_a_drafts_prose_only(
    response: ModelResponse, expected: bool
) -> None:
    assert declined(response) is expected
