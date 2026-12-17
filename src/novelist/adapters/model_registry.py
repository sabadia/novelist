"""Construct provider models lazily and resolve explicit, ordered fallback chains."""

from __future__ import annotations

from collections.abc import Callable, Mapping, Sequence
from dataclasses import dataclass, field
from decimal import Decimal
from enum import StrEnum

from pydantic import SecretStr
from pydantic_ai.messages import ModelMessage, ModelResponse, TextPart, ToolCallPart
from pydantic_ai.models import Model, ModelRequestParameters
from pydantic_ai.models.fallback import FallbackModel
from pydantic_ai.models.wrapper import WrapperModel
from pydantic_ai.settings import ModelSettings

from novelist.adapters.endpoint import check_endpoint
from novelist.agents.telemetry import is_transient
from novelist.application.routing import NoUncensoredRouteError, Role, Tier, role_tier
from novelist.domain.drafts import opens_with_refusal
from novelist.domain.manuscript import Language


class Provider(StrEnum):
    ANTHROPIC = "anthropic"
    OPENAI_COMPATIBLE = "openai-compatible"
    GEMINI = "gemini"
    OLLAMA = "ollama"


@dataclass(frozen=True)
class ModelRates:
    """Operator-declared USD per million tokens, for gateway models absent from the price catalog.

    Enter the highest input rate that can apply, including any cache-write premium.
    """

    input_usd_per_mtok: Decimal
    output_usd_per_mtok: Decimal

    def __post_init__(self) -> None:
        for rate in (self.input_usd_per_mtok, self.output_usd_per_mtok):
            if not rate.is_finite() or rate < 0:
                raise ValueError("A model rate must be a finite, non-negative USD amount.")


@dataclass(frozen=True)
class ModelSpec:
    provider: Provider
    model: str
    base_url: str | None = field(default=None, repr=False)
    api_key: SecretStr | None = field(default=None, repr=False)
    rates: ModelRates | None = None
    # "provider:model" in the price catalogue, for a gateway model whose own name is not in it,
    # such as ``anthropic:claude-sonnet-5-5`` for ``cc/claude-sonnet-5-5``.
    price_ref: str | None = None
    # For declared rates only: batch requests settle at this share of the plain price. Catalogue
    # prices already carry the published batch rate. Leave it at 1 until an invoice shows the
    # discount; 1 only ever over-counts.
    batch_cost_factor: Decimal = Decimal(1)
    # Whether the provider's output token count already includes thinking tokens. OpenAI's does;
    # Gemini's, as a gateway reports it, may not. ``None`` means unknown, and the thinking tokens
    # are then added to the output, which can only over-count.
    reasoning_in_output: bool | None = None
    # The operator's statement that this model's provider allows it to read and write explicit
    # fiction. The app does not check the provider's terms; it only never sends an explicit novel
    # anywhere this is false.
    uncensored: bool = False
    # How the model returns structured output (a draft, a plan, a verdict). "tool" asks for a forced
    # tool call, which most hosted models support. A model or endpoint that ignores tool definitions
    # answers in text and every role fails, so "prompted" puts the JSON schema in the prompt and
    # reads the reply as JSON instead. Only for OpenAI-compatible and Ollama models.
    structured_output: str = "tool"

    def __post_init__(self) -> None:
        if self.structured_output not in ("tool", "prompted"):
            raise ValueError('structured_output is "tool" or "prompted".')
        if self.structured_output == "prompted" and self.provider not in (
            Provider.OPENAI_COMPATIBLE,
            Provider.OLLAMA,
        ):
            raise ValueError("Prompted output is for OpenAI-compatible and Ollama models.")
        if self.price_ref is not None:
            provider, _, model = self.price_ref.partition(":")
            if not provider or not model or any(c.isspace() for c in self.price_ref):
                raise ValueError("A price reference looks like provider:model.")
        if not self.batch_cost_factor.is_finite() or not 0 < self.batch_cost_factor <= 1:
            raise ValueError("The batch cost factor must be above 0 and at most 1.")
        if not self.model or any(c.isspace() for c in self.model):
            raise ValueError("A model ID is required and cannot contain whitespace.")
        if self.provider == Provider.OPENAI_COMPATIBLE and not self.base_url:
            raise ValueError("An OpenAI-compatible endpoint requires an explicit base URL.")
        if self.provider == Provider.GEMINI and self.base_url is not None:
            raise ValueError("Use an OpenAI-compatible model spec for a gateway endpoint.")
        if self.provider == Provider.ANTHROPIC and self.base_url is not None and not self.api_key:
            # Without a key the SDK would read ANTHROPIC_API_KEY from the shell and send it there.
            raise ValueError("An Anthropic-compatible gateway endpoint requires its own API key.")
        if self.base_url is not None:
            check_endpoint(self.base_url)


def _secret(spec: ModelSpec) -> str | None:
    """The key as the plain string an SDK sends."""
    return spec.api_key.get_secret_value() if spec.api_key else None


def _profile(spec: ModelSpec):
    """The profile that makes a model return its structured output as prompted JSON; ``None`` keeps
    the library's own choice for the model."""
    if spec.structured_output != "prompted":
        return None
    from pydantic_ai.profiles.openai import OpenAIModelProfile

    return OpenAIModelProfile(default_structured_output_mode="prompted")


def build_model(spec: ModelSpec) -> Model:
    match spec.provider:
        case Provider.ANTHROPIC:
            from pydantic_ai.models.anthropic import AnthropicModel
            from pydantic_ai.providers.anthropic import AnthropicProvider

            return AnthropicModel(
                spec.model,
                provider=AnthropicProvider(
                    api_key=_secret(spec),
                    base_url=spec.base_url or "https://api.anthropic.com",
                ),
            )
        case Provider.GEMINI:
            from pydantic_ai.models.google import GoogleModel
            from pydantic_ai.providers.google import GoogleProvider

            return GoogleModel(spec.model, provider=GoogleProvider(api_key=_secret(spec)))
        case Provider.OPENAI_COMPATIBLE:
            from pydantic_ai.models.openai import OpenAIChatModel
            from pydantic_ai.providers.openai_compatible import OpenAICompatibleProvider

            return OpenAIChatModel(
                spec.model,
                provider=OpenAICompatibleProvider(
                    "openai-compatible", base_url=spec.base_url or "", api_key=_secret(spec)
                ),
                profile=_profile(spec),
            )
        case Provider.OLLAMA:
            from pydantic_ai.models.ollama import OllamaModel
            from pydantic_ai.providers.ollama import OllamaProvider

            return OllamaModel(
                spec.model,
                provider=OllamaProvider(
                    base_url=spec.base_url or "http://127.0.0.1:11434/v1", api_key=_secret(spec)
                ),
                profile=_profile(spec),
            )


retryable = is_transient  # the fallback rule: transient failures only

_FINAL = "novelist_final_candidate"


def declined(response: ModelResponse) -> bool:
    """Whether a model answered by declining: its text opens with a refusal, or the prose of its
    draft does. The last candidate's answer is never declined here, so a chain whose every model
    declines hands the last refusal to the draft guard like a one-model chain would."""
    if (response.provider_details or {}).get(_FINAL):
        return False
    for part in response.parts:
        if isinstance(part, TextPart) and opens_with_refusal(part.content):
            return True
        if isinstance(part, ToolCallPart):
            prose = part.args_as_dict().get("prose")
            if isinstance(prose, str) and opens_with_refusal(prose):
                return True
    return False


class _FinalCandidate(WrapperModel):
    """Marks its answers so ``declined`` lets them through: there is no one left to fall back to."""

    async def request(
        self,
        messages: list[ModelMessage],
        model_settings: ModelSettings | None,
        model_request_parameters: ModelRequestParameters,
    ) -> ModelResponse:
        response = await super().request(messages, model_settings, model_request_parameters)
        response.provider_details = {**(response.provider_details or {}), _FINAL: True}
        return response


def chain_of(models: Sequence[Model], *, uncensored_only: bool = False) -> Model:
    """One model, or a fallback chain. A chain for an explicit novel also moves on when a model
    declines to write, since the operator marked several allowed models for that."""
    first, *rest = models
    if not rest:
        return first
    if not uncensored_only:
        return FallbackModel(first, *rest, fallback_on=retryable)
    *middle, last = rest
    return FallbackModel(first, *middle, _FinalCandidate(last), fallback_on=[retryable, declined])


class ModelRegistry:
    """Operator-configured models; a missing tier never silently crosses a provider boundary."""

    def __init__(
        self,
        tiers: Mapping[Tier, Sequence[ModelSpec]],
        *,
        factory: Callable[[ModelSpec], Model] = build_model,
    ) -> None:
        self._tiers = {tier: tuple(specs) for tier, specs in tiers.items()}
        if any(not specs or len(set(specs)) != len(specs) for specs in self._tiers.values()):
            raise ValueError("Each configured tier requires a nonempty chain of distinct models.")
        self._factory = factory

    @property
    def tiers(self) -> tuple[Tier, ...]:
        """The tiers the operator configured."""
        return tuple(self._tiers)

    @property
    def uncensored_tiers(self) -> tuple[Tier, ...]:
        """The tiers with at least one model marked uncensored."""
        return tuple(t for t, specs in self._tiers.items() if any(s.uncensored for s in specs))

    def build(self, spec: ModelSpec) -> Model:
        return self._factory(spec)

    def candidates(
        self,
        role: Role,
        language: Language,
        *,
        overrides: Mapping[tuple[Role, Language], Tier] | None = None,
        uncensored_only: bool = False,
    ) -> tuple[ModelSpec, ...]:
        """The chain for a role. With ``uncensored_only``, only models marked uncensored stay, in
        order; none left raises :class:`NoUncensoredRouteError` and never falls back to the rest."""
        tier = role_tier(role, language, overrides)
        if tier not in self._tiers:
            raise ValueError(f"Model tier is not configured: {tier}")
        chain = self._tiers[tier]
        if not uncensored_only:
            return chain
        allowed = tuple(spec for spec in chain if spec.uncensored)
        if not allowed:
            raise NoUncensoredRouteError(tier.value)
        return allowed

    def resolve(
        self,
        role: Role,
        language: Language,
        *,
        overrides: Mapping[tuple[Role, Language], Tier] | None = None,
        uncensored_only: bool = False,
    ) -> Model:
        """Build an unmetered chain. Production callers use ``metered_chain`` instead."""
        return chain_of(
            [
                self._factory(spec)
                for spec in self.candidates(
                    role, language, overrides=overrides, uncensored_only=uncensored_only
                )
            ],
            uncensored_only=uncensored_only,
        )
