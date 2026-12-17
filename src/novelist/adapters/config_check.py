"""Look at a model configuration and say what would not work, before any job meets it.

Every finding is a stable code with a severity: an ``error`` means the configuration cannot work
(saving it is refused), a ``warning`` is worth a look, ``info`` only says what will happen. Nothing
here calls a provider, and no finding carries a key or a URL.
"""

from __future__ import annotations

from collections.abc import Mapping

from novelist.adapters.model_registry import ModelSpec, Provider
from novelist.adapters.pricing import PriceBook
from novelist.adapters.secret_box import provider_context
from novelist.application.ports import SecretBox, SecretUnreadableError
from novelist.application.routing import Role, Tier, role_tier
from novelist.domain.admin import ConfigIssue, ProviderRecord, Severity
from novelist.domain.modelconfig import (
    EMBEDDING_DIMENSION,
    ModelEntry,
    ModelsConfig,
    SystemSettings,
)

# Below this a caller is limited within seconds of opening the app, the owner's own tools included.
_LOW_RATE_LIMIT = 30


def _chain(config: ModelsConfig, tier: Tier) -> list[ModelEntry]:
    return next((chain for name, chain in config.tiers.items() if name == tier.value), [])


def _issue(code: str, severity: Severity, path: str, message: str) -> ConfigIssue:
    return ConfigIssue(code, severity, path, message)


def _connection_issues(
    path: str, record: ProviderRecord | None, box: SecretBox, *, needs_url: bool = False
) -> list[ConfigIssue]:
    if record is None:
        return [_issue("provider.unknown", "error", path, "No such provider connection")]
    found: list[ConfigIssue] = []
    kind = record.provider
    if kind == Provider.OPENAI_COMPATIBLE.value and not record.base_url:
        found.append(
            _issue("provider.url_missing", "error", path, "This connection has no base URL")
        )
    if kind == Provider.GEMINI.value and record.base_url:
        found.append(
            _issue(
                "provider.url_unexpected",
                "error",
                path,
                "A Gemini connection has no base URL; use an OpenAI-compatible one for a gateway",
            )
        )
    if needs_url and not record.base_url:
        found.append(
            _issue("provider.url_missing", "error", path, "This connection has no base URL")
        )
    if kind != Provider.OLLAMA.value:
        if record.key_blob is None:
            found.append(
                _issue("provider.no_key", "error", path, "This connection has no stored key")
            )
        else:
            try:
                box.open(record.key_blob, provider_context(record.id))
            except SecretUnreadableError:
                found.append(
                    _issue(
                        "provider.key_unreadable",
                        "error",
                        path,
                        "The stored key cannot be opened: the secret key changed. Enter it again",
                    )
                )
    return found


def _spec(entry: ModelEntry, record: ProviderRecord) -> ModelSpec | None:
    """A spec to ask the price book about; ``None`` when the entry cannot form one (reported
    elsewhere)."""
    from novelist.adapters.model_registry import ModelRates

    rates = None
    if entry.input_usd_per_mtok is not None and entry.output_usd_per_mtok is not None:
        rates = ModelRates(entry.input_usd_per_mtok, entry.output_usd_per_mtok)
    try:
        return ModelSpec(
            Provider(record.provider),
            entry.model,
            base_url=record.base_url,
            rates=rates,
            price_ref=entry.price_ref,
            batch_cost_factor=entry.batch_cost_factor,
            reasoning_in_output=entry.reasoning_in_output,
            uncensored=entry.uncensored,
            structured_output=entry.structured_output,
        )
    except ValueError:
        return None


def _entry_issues(
    path: str, entry: ModelEntry, providers: Mapping[str, ProviderRecord], box: SecretBox
) -> list[ConfigIssue]:
    record = providers.get(entry.provider_id)
    found = _connection_issues(f"{path}.provider_id", record, box)
    if any(c.isspace() for c in entry.model) or (
        entry.price_ref is not None and any(c.isspace() for c in entry.price_ref)
    ):
        found.append(
            _issue(
                "model.name_invalid",
                "error",
                f"{path}.model",
                "A model name and a price reference cannot contain white space",
            )
        )
    one_rate = (entry.input_usd_per_mtok is None) != (entry.output_usd_per_mtok is None)
    if one_rate:
        found.append(
            _issue(
                "model.rates_incomplete",
                "error",
                path,
                "Give both the input and the output rate, or neither",
            )
        )
    prompted_ok = (Provider.OPENAI_COMPATIBLE.value, Provider.OLLAMA.value)
    if entry.structured_output == "prompted" and record and record.provider not in prompted_ok:
        found.append(
            _issue(
                "model.structured_output_unsupported",
                "error",
                f"{path}.structured_output",
                "Prompted output is for OpenAI-compatible and Ollama connections",
            )
        )
    if record is not None and not one_rate:
        spec = _spec(entry, record)
        if spec is not None and not PriceBook().can_price(spec):
            found.append(
                _issue(
                    "model.unpriced",
                    "error",
                    path,
                    "No price for this model: give a price reference or both rates, or its "
                    "requests would be refused",
                )
            )
    return found


def check_models(
    config: ModelsConfig,
    providers: Mapping[str, ProviderRecord],
    box: SecretBox,
    *,
    adult_enabled: bool = False,
) -> list[ConfigIssue]:
    found: list[ConfigIssue] = []
    for tier, chain in config.tiers.items():
        for n, entry in enumerate(chain):
            found += _entry_issues(f"tiers.{tier}[{n}]", entry, providers, box)
        models = [(e.provider_id, e.model) for e in chain]
        if len(set(models)) < len(models):
            found.append(
                _issue(
                    "chain.duplicate_model", "warning", f"tiers.{tier}", "A model is listed twice"
                )
            )
        if len(chain) > 1 and len({e.provider_id for e in chain}) == 1:
            found.append(
                _issue(
                    "chain.no_fallback",
                    "warning",
                    f"tiers.{tier}",
                    "Every model is on one connection: if it fails there is no fallback",
                )
            )
    used = {role_tier(role, "en") for role in Role}
    for tier in sorted(used, key=lambda t: t.value):
        if not _chain(config, tier):
            roles = sorted(r.value for r in Role if role_tier(r, "en") == tier)
            found.append(
                _issue(
                    "tier.unconfigured",
                    "error",
                    f"tiers.{tier.value}",
                    f"The {tier.value} tier has no model, but these roles use it by default: "
                    + ", ".join(roles),
                )
            )
    if config.classifier is not None:
        found += _entry_issues("classifier", config.classifier, providers, box)
        if not config.classifier.uncensored:
            found.append(
                _issue(
                    "classifier.not_uncensored",
                    "error",
                    "classifier.uncensored",
                    "The classifier reads the same text as the writer, so it must be marked "
                    "uncensored",
                )
            )
    if config.embedding is None:
        found.append(
            _issue(
                "embedding.absent",
                "info",
                "embedding",
                "No embedding model: novels run without vector recall",
            )
        )
    else:
        record = providers.get(config.embedding.provider_id)
        found += _connection_issues("embedding.provider_id", record, box, needs_url=True)
        if record is not None and record.provider != Provider.OPENAI_COMPATIBLE.value:
            found.append(
                _issue(
                    "embedding.provider_unsupported",
                    "error",
                    "embedding.provider_id",
                    "Embeddings are served by an OpenAI-compatible connection",
                )
            )
        if config.embedding.dimension != EMBEDDING_DIMENSION:
            found.append(
                _issue(
                    "embedding.dimension",
                    "error",
                    "embedding.dimension",
                    f"The vector column is {EMBEDDING_DIMENSION} wide; the embedding model must "
                    "produce exactly that",
                )
            )
    if adult_enabled:
        for tier in sorted(used, key=lambda t: t.value):
            chain = _chain(config, tier)
            if chain and not any(e.uncensored for e in chain):
                found.append(
                    _issue(
                        "adult.no_uncensored_route",
                        "warning",
                        f"tiers.{tier.value}",
                        "Explicit novels are enabled but no model on this tier is marked "
                        "uncensored, so they cannot be written",
                    )
                )
    return found


def check_system(system: SystemSettings) -> list[ConfigIssue]:
    found: list[ConfigIssue] = []
    if 0 < system.rate_limit_per_minute < _LOW_RATE_LIMIT:
        found.append(
            _issue(
                "system.rate_limit_low",
                "warning",
                "rate_limit_per_minute",
                f"Under {_LOW_RATE_LIMIT} requests a minute the app can lock its own owner out",
            )
        )
    return found


def has_errors(issues: list[ConfigIssue]) -> bool:
    return any(i.severity == "error" for i in issues)


__all__ = ["Tier", "check_models", "check_system", "has_errors"]
