from typing import Any

import pytest
from pydantic import SecretStr
from pydantic_ai import Agent
from pydantic_ai.exceptions import ModelHTTPError
from pydantic_ai.messages import ModelMessage, ModelResponse
from pydantic_ai.models.function import AgentInfo, FunctionModel
from pydantic_ai.models.openai import OpenAIChatModel
from pydantic_ai.models.test import TestModel

from novelist.adapters.model_registry import ModelRegistry, ModelSpec, Provider, build_model
from novelist.application.routing import Role, Tier
from novelist.domain.manuscript import Language

GATEWAY = "https://gateway.example/v1"
PRIMARY = ModelSpec(Provider.OPENAI_COMPATIBLE, "cc/premium", GATEWAY)
BACKUP = ModelSpec(Provider.OPENAI_COMPATIBLE, "cc/backup", GATEWAY)
LOCAL = ModelSpec(Provider.OLLAMA, "local-model")


def test_defaults_and_novel_language_override() -> None:
    router = ModelRegistry({Tier.PREMIUM: [PRIMARY], Tier.LOCAL: [LOCAL]})
    overrides: dict[tuple[Role, Language], Tier] = {(Role.NOVELIST, "en"): Tier.LOCAL}
    assert router.candidates(Role.NOVELIST, "en", overrides=overrides) == (LOCAL,)
    assert router.candidates(Role.NOVELIST, "bn", overrides=overrides) == (PRIMARY,)
    assert router.candidates(Role.NOVELIST, "en") == (PRIMARY,)
    assert router.candidates(Role.VALIDATOR, "bn") == (PRIMARY,)
    assert router.candidates(Role.IMPACT_CHECKER, "en") == (PRIMARY,)
    with pytest.raises(ValueError, match="economy"):
        router.candidates(Role.SUMMARIZER, "en")


@pytest.mark.parametrize("specs", [[], [PRIMARY, PRIMARY]])
def test_rejects_empty_and_duplicate_chains(specs: list[ModelSpec]) -> None:
    with pytest.raises(ValueError, match="distinct models"):
        ModelRegistry({Tier.PREMIUM: specs})


@pytest.mark.parametrize("status", [400, 401, 429, 503])
async def test_fallback_is_ordered_and_only_runs_on_transient_errors(status: int) -> None:
    calls: list[str] = []

    def fail(_messages: list[ModelMessage], _info: AgentInfo) -> ModelResponse:
        calls.append("primary")
        raise ModelHTTPError(status, "primary")

    class Backup(TestModel):
        async def request(self, messages, model_settings, model_request_parameters):
            calls.append("backup")
            return await super().request(messages, model_settings, model_request_parameters)

    models = {PRIMARY: FunctionModel(fail), BACKUP: Backup(custom_output_text="backup answer")}
    router = ModelRegistry({Tier.PREMIUM: [PRIMARY, BACKUP]}, factory=models.__getitem__)
    agent = Agent(router.resolve(Role.NOVELIST, "bn"))
    if status in {400, 401}:
        with pytest.raises(ModelHTTPError):
            await agent.run("synthetic input")
        assert calls == ["primary"]
    else:
        assert (await agent.run("synthetic input")).output == "backup answer"
        assert calls == ["primary", "backup"]


@pytest.mark.parametrize(
    ("provider", "model_id", "base_url", "system"),
    [
        (Provider.ANTHROPIC, "claude-example", None, "anthropic"),
        (Provider.GEMINI, "gemini-example", None, "google"),
        (Provider.OPENAI_COMPATIBLE, "cc/claude-example", GATEWAY, "openai-compatible"),
        (Provider.OPENAI_COMPATIBLE, "gemini/gemini-example", GATEWAY, "openai-compatible"),
        (Provider.OLLAMA, "example", None, "ollama"),
    ],
)
def test_provider_builders_use_explicit_model_ids(provider, model_id, base_url, system) -> None:
    model = build_model(ModelSpec(provider, model_id, base_url, SecretStr("example-key")))
    assert model.model_name == model_id
    assert model.system == system


async def test_compatible_gateway_never_inherits_openai_credentials(monkeypatch) -> None:
    monkeypatch.setenv("OPENAI_API_KEY", "must-not-be-sent")
    model = build_model(PRIMARY)
    async with model:
        assert isinstance(model, OpenAIChatModel)
        assert model.base_url and model.base_url.rstrip("/") == GATEWAY
        # No gateway credential was configured: the SDK gets a placeholder, not the shell key.
        assert model.client.api_key == "api-key-not-set"


@pytest.mark.parametrize("url", ["http://gateway.example/v1", "https://user:pass@host/v1"])
def test_unsafe_endpoints_are_rejected_without_echoing_them(url: str) -> None:
    with pytest.raises(ValueError, match="requires HTTPS") as error:
        ModelSpec(Provider.OPENAI_COMPATIBLE, "model", url)
    assert url not in str(error.value)


@pytest.mark.parametrize(
    ("provider", "base_url"),
    [
        (Provider.ANTHROPIC, None),
        (Provider.ANTHROPIC, "https://gateway.example"),
        (Provider.GEMINI, None),
        (Provider.OPENAI_COMPATIBLE, GATEWAY),
        (Provider.OLLAMA, None),
    ],
)
async def test_the_configured_key_reaches_the_sdk_as_plain_text(
    provider, base_url, monkeypatch
) -> None:
    for name in ("ANTHROPIC_API_KEY", "OPENAI_API_KEY", "GOOGLE_API_KEY", "GEMINI_API_KEY"):
        monkeypatch.setenv(name, "shell-key-must-not-be-sent")
    model = build_model(ModelSpec(provider, "example", base_url, SecretStr("configured-key")))
    async with model:
        client: Any = getattr(model, "client")  # noqa: B009
        key = getattr(client, "api_key", None) or client._api_client.api_key
        assert key == "configured-key"
        if base_url:
            assert str(client.base_url).rstrip("/").startswith(base_url.rstrip("/"))


def test_an_anthropic_gateway_needs_its_own_key_so_the_shell_key_is_never_sent() -> None:
    with pytest.raises(ValueError, match="own API key"):
        ModelSpec(Provider.ANTHROPIC, "claude-example", "https://gateway.example")
    ModelSpec(Provider.ANTHROPIC, "claude-example", "https://gateway.example", SecretStr("k"))
