"""Construct provider models lazily and resolve explicit, ordered fallback chains."""

from __future__ import annotations

from collections.abc import Callable, Mapping, Sequence
from dataclasses import dataclass, field
from decimal import Decimal
from enum import StrEnum
from urllib.parse import urlsplit

from pydantic import SecretStr
from pydantic_ai.exceptions import (
    ModelConnectionError,
    ModelHTTPError,
    ModelQuotaExceededError,
    ModelRateLimitError,
    ModelRequestTimeout,
    ModelServerError,
    ModelUnavailableError,
)
from pydantic_ai.models import Model
from pydantic_ai.models.fallback import FallbackModel

from novelist.application.routing import Role, Tier, role_tier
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

    def __post_init__(self) -> None:
        if not self.model or any(c.isspace() for c in self.model):
            raise ValueError("A model ID is required and cannot contain whitespace.")
        if self.provider == Provider.OPENAI_COMPATIBLE and not self.base_url:
            raise ValueError("An OpenAI-compatible endpoint requires an explicit base URL.")
        if self.provider in (Provider.ANTHROPIC, Provider.GEMINI) and self.base_url is not None:
            raise ValueError("Use an OpenAI-compatible model spec for a gateway endpoint.")
        if self.base_url is not None:
            url = urlsplit(self.base_url)
            loopback = url.hostname in {"localhost", "127.0.0.1", "::1"}
            transport_ok = url.scheme == "https" or (url.scheme == "http" and loopback)
            if (
                not transport_ok
                or not url.hostname
                or url.username is not None
                or url.query
                or url.fragment
            ):
                raise ValueError(
                    "Model base URL requires HTTPS or loopback HTTP, without credentials or query."
                )


def build_model(spec: ModelSpec) -> Model:
    match spec.provider:
        case Provider.ANTHROPIC:
            from pydantic_ai.models.anthropic import AnthropicModel
            from pydantic_ai.providers.anthropic import AnthropicProvider

            return AnthropicModel(
                spec.model,
                provider=AnthropicProvider(
                    api_key=spec.api_key, base_url="https://api.anthropic.com"
                ),
            )
        case Provider.GEMINI:
            from pydantic_ai.models.google import GoogleModel
            from pydantic_ai.providers.google import GoogleProvider

            return GoogleModel(spec.model, provider=GoogleProvider(api_key=spec.api_key))
        case Provider.OPENAI_COMPATIBLE:
            from pydantic_ai.models.openai import OpenAIChatModel
            from pydantic_ai.providers.openai_compatible import OpenAICompatibleProvider

            return OpenAIChatModel(
                spec.model,
                provider=OpenAICompatibleProvider(
                    "openai-compatible", base_url=spec.base_url or "", api_key=spec.api_key
                ),
            )
        case Provider.OLLAMA:
            from pydantic_ai.models.ollama import OllamaModel
            from pydantic_ai.providers.ollama import OllamaProvider

            return OllamaModel(
                spec.model,
                provider=OllamaProvider(
                    base_url=spec.base_url or "http://127.0.0.1:11434/v1", api_key=spec.api_key
                ),
            )


def retryable(error: Exception) -> bool:
    if isinstance(error, ModelHTTPError):
        return error.status_code in {408, 429} or 500 <= error.status_code < 600
    return isinstance(
        error,
        (
            ModelConnectionError,
            ModelRequestTimeout,
            ModelQuotaExceededError,
            ModelRateLimitError,
            ModelServerError,
            ModelUnavailableError,
        ),
    )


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

    def build(self, spec: ModelSpec) -> Model:
        return self._factory(spec)

    def candidates(
        self,
        role: Role,
        language: Language,
        *,
        overrides: Mapping[tuple[Role, Language], Tier] | None = None,
    ) -> tuple[ModelSpec, ...]:
        tier = role_tier(role, language, overrides)
        if tier not in self._tiers:
            raise ValueError(f"Model tier is not configured: {tier}")
        return self._tiers[tier]

    def resolve(
        self,
        role: Role,
        language: Language,
        *,
        overrides: Mapping[tuple[Role, Language], Tier] | None = None,
    ) -> Model:
        """Build an unmetered chain. Production callers use ``metered_chain`` instead."""
        first, *rest = (
            self._factory(spec) for spec in self.candidates(role, language, overrides=overrides)
        )
        return FallbackModel(first, *rest, fallback_on=retryable) if rest else first
