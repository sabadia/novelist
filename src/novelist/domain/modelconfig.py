"""The model configuration an owner edits through the API: which connection and model serves each
tier, what it costs, the embedding model and the optional safety classifier.

It is the shape of the ``models.toml`` file, with each entry pointing at a provider connection (its
base URL and sealed key) instead of naming an environment variable. Every constraint a client can
satisfy is stated here, so the API document says it; what depends on other state (is the
connection there, does it have a key, is the model priced) is checked by the config check.
"""

from __future__ import annotations

from decimal import Decimal
from typing import Annotated, Literal

from pydantic import (
    BaseModel,
    BeforeValidator,
    ConfigDict,
    Field,
    StrictBool,
    StrictInt,
    WithJsonSchema,
)

TierName = Literal["premium", "standard", "economy", "local"]
TIERS: tuple[TierName, ...] = ("premium", "standard", "economy", "local")
EMBEDDING_DIMENSION = 1024
"""The width of the database's vector column: an embedding model must produce exactly this."""

_ID = r"^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$"
ConnectionId = Annotated[str, Field(pattern=_ID)]
# Written as character classes, not `\s`: the API document is read as ECMAScript and pydantic as
# Rust regex, and they disagree on which Unicode characters are white space.
_PLAIN = r"[^ \x00-\x1f\x7f-\x9f]"
ModelName = Annotated[str, Field(min_length=1, max_length=200, pattern=rf"^{_PLAIN}+$")]
PriceRef = Annotated[
    str, Field(max_length=200, pattern=r"^[^ :\x00-\x1f\x7f-\x9f]+:" + _PLAIN + r"+$")
]


def _decimal_string(pattern: str) -> object:
    return WithJsonSchema({"type": "string", "pattern": pattern, "examples": ["1.50"]})


def _only_text(value: object) -> object:
    """A rate is written as a string, as the document says; a bare JSON number is the wrong type.
    A ``Decimal`` is what the models file gives, and is exact, so it is accepted."""
    if not isinstance(value, str | Decimal):
        raise ValueError("write the amount as a string")
    return value


# USD per million tokens: a non-negative amount with at most six decimals, sent as a string.
Rate = Annotated[
    Decimal,
    BeforeValidator(_only_text),
    Field(ge=0, lt=1_000_000),
    _decimal_string(r"^(?:0|[1-9][0-9]{0,5})(?:\.[0-9]{1,6})?$"),
]
# The share of the plain price a batch request settles at: above 0, at most 1.
BatchFactor = Annotated[
    Decimal,
    BeforeValidator(_only_text),
    Field(gt=0, le=1),
    _decimal_string(r"^(?:1(?:\.0{1,6})?|0\.[0-9]{0,5}[1-9])$"),
]


class ModelEntry(BaseModel):
    """One model in a tier's chain. The first is tried first; the rest are the fallbacks."""

    model_config = ConfigDict(extra="forbid")

    provider_id: ConnectionId = Field(description="The provider connection that serves it.")
    model: ModelName
    price_ref: PriceRef | None = Field(
        default=None,
        description="`provider:model` in the price catalogue, for a gateway model whose own name "
        "is not in it. Give it, or both rates, or the model cannot be priced.",
    )
    input_usd_per_mtok: Rate | None = None
    output_usd_per_mtok: Rate | None = None
    batch_cost_factor: BatchFactor = Decimal(1)
    reasoning_in_output: StrictBool | None = Field(
        default=None,
        description="Whether the provider's output count already includes thinking tokens; "
        "null means unknown, and thinking tokens are then added (it can only over-count).",
    )
    uncensored: StrictBool = Field(
        default=False,
        description="Your statement that the provider allows this model to read and write "
        "explicit fiction. An explicit novel runs only on such entries.",
    )
    structured_output: Literal["tool", "prompted"] = Field(
        default="tool",
        description="`prompted` for a model that ignores tool calls (OpenAI-compatible and "
        "Ollama connections only).",
    )


class EmbeddingEntry(BaseModel):
    model_config = ConfigDict(extra="forbid")

    provider_id: ConnectionId
    model: ModelName
    dimension: StrictInt = Field(
        default=EMBEDDING_DIMENSION,
        ge=1,
        le=65536,
        description=f"Must be {EMBEDDING_DIMENSION}, the width of the vector column.",
    )
    uncensored: StrictBool = Field(
        default=False,
        description="Let an explicit novel use vector recall. Without it such a novel runs "
        "without recall.",
    )


class ModelsConfig(BaseModel):
    """The whole model configuration. It replaces the ``models.toml`` file while one is saved."""

    model_config = ConfigDict(extra="forbid")

    tiers: dict[TierName, list[ModelEntry]] = Field(
        default_factory=dict,
        description="The chain of each tier; a tier with no entry is not configured.",
    )
    embedding: EmbeddingEntry | None = None
    classifier: ModelEntry | None = Field(
        default=None,
        description="The optional safety classifier: an entry that must be marked uncensored, "
        "since it reads the same text as the writer.",
    )


class SystemSettings(BaseModel):
    """Limits the API process applies to every caller."""

    model_config = ConfigDict(extra="forbid")

    rate_limit_per_minute: StrictInt = Field(
        default=600,
        ge=0,
        le=1_000_000,
        description="Requests one caller may make per minute; 0 turns the limit off.",
    )
    auth_failures_per_minute: StrictInt = Field(
        default=30,
        ge=0,
        le=1_000_000,
        description="Failed sign-ins one address may make per minute before it is refused "
        "for the rest of the minute; 0 turns it off.",
    )


def provider_ids(config: ModelsConfig) -> set[str]:
    """Every provider connection the configuration refers to."""
    entries = [e for chain in config.tiers.values() for e in chain]
    if config.classifier is not None:
        entries.append(config.classifier)
    ids = {e.provider_id.lower() for e in entries}
    if config.embedding is not None:
        ids.add(config.embedding.provider_id.lower())
    return ids
