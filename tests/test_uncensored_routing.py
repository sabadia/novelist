"""An explicit novel runs only on models the operator marked uncensored."""

from pathlib import Path
from typing import Any, cast

import pytest
from pydantic_ai.messages import ModelMessage, ModelResponse, ToolCallPart
from pydantic_ai.models.function import AgentInfo, FunctionModel

from novelist.adapters.model_config import (
    ModelConfigError,
    adult_route,
    load_embedder,
    load_registry,
)
from novelist.adapters.model_registry import ModelRegistry, ModelSpec, Provider
from novelist.agents.runner import RoleRunner
from novelist.application.routing import NoUncensoredRouteError, Role, Tier
from novelist.domain.drafts import DraftProblem, check_draft
from novelist.workflows.services import Services, embedder_for

GATEWAY = "https://gateway.example/v1"


def spec(name: str, *, uncensored: bool = False) -> ModelSpec:
    return ModelSpec(Provider.OPENAI_COMPATIBLE, name, GATEWAY, uncensored=uncensored)


SAFE, ALLOWED, ALSO_ALLOWED = (
    spec("safe"),
    spec("allowed", uncensored=True),
    spec("also", uncensored=True),
)


def test_the_chain_keeps_only_allowed_models_in_order() -> None:
    registry = ModelRegistry({Tier.PREMIUM: [SAFE, ALLOWED, ALSO_ALLOWED], Tier.ECONOMY: [SAFE]})
    assert registry.candidates(Role.NOVELIST, "en") == (SAFE, ALLOWED, ALSO_ALLOWED)
    assert registry.candidates(Role.NOVELIST, "en", uncensored_only=True) == (ALLOWED, ALSO_ALLOWED)
    assert registry.uncensored_tiers == (Tier.PREMIUM,)


def test_a_tier_with_no_allowed_model_is_an_error_never_a_fallback() -> None:
    registry = ModelRegistry({Tier.PREMIUM: [ALLOWED], Tier.ECONOMY: [SAFE]})
    with pytest.raises(NoUncensoredRouteError) as raised:
        registry.candidates(Role.EXTRACTOR, "en", uncensored_only=True)  # economy by default
    assert raised.value.code == "model.no_uncensored_route" and raised.value.tier == "economy"


def test_a_model_is_not_allowed_unless_marked() -> None:
    assert spec("m").uncensored is False


TOML = """
[[tiers.premium]]
provider = "openai-compatible"
model = "a"
base_url = "https://gateway.example/v1"
api_key_env = "K"
input_usd_per_mtok = "1"
output_usd_per_mtok = "2"
uncensored = true

[[tiers.economy]]
provider = "openai-compatible"
model = "b"
base_url = "https://gateway.example/v1"
api_key_env = "K"
input_usd_per_mtok = "1"
output_usd_per_mtok = "2"

[embedding]
model = "e"
base_url = "https://gateway.example/v1"
api_key_env = "K"
uncensored = true
"""


def write(tmp_path: Path, text: str) -> Path:
    path = tmp_path / "models.toml"
    path.write_text(text, encoding="utf-8")
    return path


def test_the_flag_is_read_from_the_file_and_defaults_to_off(tmp_path: Path) -> None:
    registry = load_registry(write(tmp_path, TOML), {"K": "KEY_CANARY"})
    assert [s.uncensored for s in registry.candidates(Role.NOVELIST, "en")] == [True]
    assert [s.uncensored for s in registry.candidates(Role.EXTRACTOR, "en")] == [False]
    embedder = load_embedder(write(tmp_path, TOML), {"K": "KEY_CANARY"})
    assert embedder is not None and embedder.uncensored is True
    plain = TOML.replace("uncensored = true\n", "")
    unmarked = load_embedder(write(tmp_path, plain), {"K": "KEY_CANARY"})
    assert unmarked is not None and unmarked.uncensored is False


def test_adult_route_reports_the_allowed_tiers_whether_or_not_a_classifier_is_set(
    tmp_path: Path,
) -> None:
    assert adult_route(write(tmp_path, TOML)) == frozenset({Tier.PREMIUM})
    classifier = (
        '[classifier]\nmodel = "g"\nbase_url = "https://gateway.example/v1"\n'
        'api_key_env = "K"\nuncensored = true\n'
    )
    assert adult_route(write(tmp_path, TOML + classifier)) == frozenset({Tier.PREMIUM})
    with pytest.raises(ModelConfigError):
        adult_route(write(tmp_path, "not toml ["))


def test_the_example_file_documents_the_flag() -> None:
    assert "uncensored" in Path("models.example.toml").read_text()


class Embedder:
    name, dimension = "e@4", 4

    def __init__(self, uncensored: bool | None) -> None:
        if uncensored is not None:
            self.uncensored = uncensored


def services(embedder: Any) -> Services:
    return Services(uow=cast(Any, None), runner=cast(Any, None), embedder=embedder)


@pytest.mark.parametrize(
    ("flag", "explicit", "used"),
    [(True, True, True), (False, True, False), (None, True, False), (False, False, True)],
)
def test_an_explicit_novel_uses_only_an_allowed_embedder(
    flag: bool | None, explicit: bool, used: bool
) -> None:
    embedder = Embedder(flag)
    assert (embedder_for(services(embedder), explicit) is embedder) is used
    assert embedder_for(services(None), explicit) is None


def plain_model(calls: list[str], name: str) -> FunctionModel:
    def reply(_m: list[ModelMessage], info: AgentInfo) -> ModelResponse:
        calls.append(name)
        return ModelResponse(parts=[ToolCallPart(info.output_tools[0].name, {"prose": "x"})])

    return FunctionModel(reply, model_name=name)


async def run(runner: RoleRunner, role: Role, job_id: str) -> None:
    from novelist.agents.roles import Draft

    await runner.run_as(Draft, role, "en", "write", novel_id="n", job_id=job_id)


async def test_an_adult_job_runs_only_on_the_allowed_agents() -> None:
    calls: list[str] = []
    runner = RoleRunner(
        lambda role, lang: plain_model(calls, "default"),
        adult_models={Tier.PREMIUM: lambda role, lang: plain_model(calls, "allowed")},
        adult_for=lambda job_id: _flag(job_id == "adult"),
    )
    await run(runner, Role.NOVELIST, "adult")
    await run(runner, Role.NOVELIST, "plain")
    assert calls == ["allowed", "default"]


async def test_an_adult_job_on_a_tier_with_no_allowed_model_fails_and_never_falls_back() -> None:
    calls: list[str] = []
    runner = RoleRunner(
        lambda role, lang: plain_model(calls, "default"),
        adult_models={Tier.PREMIUM: lambda role, lang: plain_model(calls, "allowed")},
        adult_for=lambda job_id: _flag(True),
    )
    with pytest.raises(NoUncensoredRouteError) as raised:
        await run(runner, Role.SUMMARIZER, "adult")  # economy
    assert raised.value.tier == "economy" and calls == []


async def _flag(value: bool) -> bool:
    return value


def scene(words: str) -> str:
    return " ".join([words] * 40)


@pytest.mark.parametrize(
    "opening",
    [
        "I'm sorry, but I can't write that scene.",
        "I can't help with this request.",
        "Sorry, I won't continue with this.",
        "I apologize, but I cannot assist with that.",
        "দুঃখিত, আমি এটা লিখতে পারব না।",
    ],
)
def test_a_reply_that_declines_is_not_a_scene(opening: str) -> None:
    text = opening + " " + scene("The harbor lay quiet under the lamp.")
    assert DraftProblem.NOTICE in check_draft(text, "bn" if "দুঃখিত" in opening else "en")


@pytest.mark.parametrize(
    "opening",
    [
        "I can't remember when the lamp last burned, Mara thought.",
        "I won't forget the harbor.",
        '"I\'m sorry," she said, and left.',
    ],
)
def test_first_person_narration_and_dialogue_are_not_refusals(opening: str) -> None:
    text = opening + " " + scene("The harbor lay quiet under the lamp.")
    assert DraftProblem.NOTICE not in check_draft(text, "en")
