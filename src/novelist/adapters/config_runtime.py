"""The model configuration saved in the database, turned into what the worker runs and what the API
reports: a registry, an embedder and a classifier, and a plain summary of the tiers.

A connection's key is opened here and goes straight into a model; it is never returned, logged or
put in an error. Anything that cannot be built raises :class:`ModelConfigError` with a message that
names the connection or the place, never a value.
"""

from __future__ import annotations

from collections.abc import Mapping
from dataclasses import dataclass
from decimal import Decimal
from typing import Literal

from pydantic import SecretStr

from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.embeddings.gateway import GatewayEmbedder
from novelist.adapters.metered_model import MeteredModel
from novelist.adapters.model_config import ModelConfigError
from novelist.adapters.model_registry import (
    ModelRates,
    ModelRegistry,
    ModelSpec,
    Provider,
    build_model,
)
from novelist.adapters.pricing import PriceBook
from novelist.adapters.safety import PromptClassifier
from novelist.adapters.secret_box import provider_context
from novelist.application.ports import SecretBox, SecretUnreadableError
from novelist.application.routing import Tier
from novelist.domain.admin import ProviderRecord
from novelist.domain.modelconfig import EmbeddingEntry, ModelEntry, ModelsConfig


@dataclass(frozen=True)
class Summary:
    """What a configuration offers, without any key: for the API to check a request against."""

    source: Literal["database", "file"]
    tiers: dict[Tier, list[tuple[str, str]]]
    uncensored: frozenset[Tier]
    readable: bool = True
    """False when there is a configuration that could not be read: nothing can be said of it."""


def summarize(config: ModelsConfig, providers: Mapping[str, ProviderRecord]) -> Summary:
    """The tiers a saved configuration configures, as ``(provider kind, model)`` for each entry."""
    tiers: dict[Tier, list[tuple[str, str]]] = {}
    adult: set[Tier] = set()
    for name, chain in config.tiers.items():
        if not chain:
            continue
        tier = Tier(name)
        tiers[tier] = [
            (
                providers[e.provider_id.lower()].provider
                if e.provider_id.lower() in providers
                else "unknown",
                e.model,
            )
            for e in chain
        ]
        if any(e.uncensored for e in chain):
            adult.add(tier)
    return Summary("database", tiers, frozenset(adult))


def _record(
    providers: Mapping[str, ProviderRecord], provider_id: str, where: str
) -> ProviderRecord:
    found = providers.get(provider_id.lower())
    if found is None:
        raise ModelConfigError(f"{where} refers to a provider connection that does not exist.")
    return found


def _key(record: ProviderRecord, box: SecretBox) -> SecretStr | None:
    if record.key_blob is None:
        return None
    try:
        return SecretStr(box.open(record.key_blob, provider_context(record.id)))
    except SecretUnreadableError:
        raise ModelConfigError(
            f"The key of the connection {record.name!r} cannot be read: the secret key of this "
            "server is not the one it was sealed with."
        ) from None


def _rates(entry: ModelEntry, where: str) -> ModelRates | None:
    given = (entry.input_usd_per_mtok, entry.output_usd_per_mtok)
    if (given[0] is None) != (given[1] is None):
        raise ModelConfigError(f"{where} declares only one of the input and output rates.")
    if given[0] is None or given[1] is None:
        return None
    return ModelRates(Decimal(given[0]), Decimal(given[1]))


def spec_for(
    entry: ModelEntry, providers: Mapping[str, ProviderRecord], box: SecretBox, where: str
) -> ModelSpec:
    record = _record(providers, entry.provider_id, where)
    try:
        kind = Provider(record.provider)
    except ValueError:
        raise ModelConfigError(f"The connection {record.name!r} has an unknown provider.") from None
    return ModelSpec(
        kind,
        entry.model,
        base_url=record.base_url,
        api_key=_key(record, box),
        rates=_rates(entry, where),
        price_ref=entry.price_ref,
        batch_cost_factor=Decimal(entry.batch_cost_factor),
        reasoning_in_output=entry.reasoning_in_output,
        uncensored=entry.uncensored,
        structured_output=entry.structured_output,
    )


def registry_for(
    config: ModelsConfig, providers: Mapping[str, ProviderRecord], box: SecretBox
) -> ModelRegistry:
    return ModelRegistry(
        {
            Tier(name): [
                spec_for(e, providers, box, f"tiers.{name}[{i}]") for i, e in enumerate(chain)
            ]
            for name, chain in config.tiers.items()
            if chain
        }
    )


def embedder_for(
    entry: EmbeddingEntry | None, providers: Mapping[str, ProviderRecord], box: SecretBox
) -> GatewayEmbedder | None:
    if entry is None:
        return None
    record = _record(providers, entry.provider_id, "embedding")
    key = _key(record, box)
    if record.base_url is None or key is None:
        raise ModelConfigError("The embedding connection needs a URL and a key.")
    return GatewayEmbedder(
        entry.model,
        base_url=record.base_url,
        api_key=key,
        dimension=entry.dimension,
        uncensored=entry.uncensored,
    )


def classifier_for(
    entry: ModelEntry | None,
    providers: Mapping[str, ProviderRecord],
    box: SecretBox,
    ledger: UsageLedger,
) -> PromptClassifier | None:
    if entry is None:
        return None
    if not entry.uncensored:
        raise ModelConfigError("The classifier must be marked uncensored.")
    spec = spec_for(entry, providers, box, "classifier")
    metered = MeteredModel(build_model(spec), spec, ledger, None, None, "classifier", PriceBook())
    return PromptClassifier(metered)
