"""Read the operator's model chains from TOML. Keys come from the environment, not the file."""

import tomllib
from collections.abc import Callable, Mapping
from decimal import Decimal
from pathlib import Path
from typing import Literal, Self

from pydantic import BaseModel, ConfigDict, SecretStr, ValidationError, model_validator

from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.embeddings.gateway import GatewayEmbedder
from novelist.adapters.metered_model import MeteredModel
from novelist.adapters.model_registry import (
    ModelRates,
    ModelRegistry,
    ModelSpec,
    Provider,
    build_model,
)
from novelist.adapters.pricing import PriceBook
from novelist.adapters.safety import PromptClassifier
from novelist.application.routing import Tier


class ModelConfigError(ValueError):
    code = "config.models_invalid"


class _Entry(BaseModel):
    model_config = ConfigDict(extra="forbid", hide_input_in_errors=True)

    provider: Provider
    model: str
    base_url: str | None = None
    api_key_env: str | None = None
    input_usd_per_mtok: Decimal | None = None
    output_usd_per_mtok: Decimal | None = None
    price_ref: str | None = None
    batch_cost_factor: Decimal = Decimal(1)
    reasoning_in_output: bool | None = None
    uncensored: bool = False
    structured_output: Literal["tool", "prompted"] = "tool"


class _Embedding(BaseModel):
    model_config = ConfigDict(extra="forbid", hide_input_in_errors=True)

    model: str
    base_url: str
    api_key_env: str
    dimension: int = 1024
    uncensored: bool = False


class _Classifier(_Entry):
    """The optional safety classifier: the fields of any model entry (provider, model, base URL,
    key variable, price). It reads the same text as the writer, so it must be marked allowed."""

    provider: Provider = Provider.OPENAI_COMPATIBLE

    @model_validator(mode="after")
    def _must_be_allowed_to_read_explicit_text(self) -> Self:
        if not self.uncensored:
            raise ValueError("the classifier must be marked uncensored = true")
        return self


class _File(BaseModel):
    model_config = ConfigDict(extra="forbid", hide_input_in_errors=True)

    tiers: dict[Tier, list[_Entry]] = {}
    embedding: _Embedding | None = None
    classifier: _Classifier | None = None


def _spec(entry: _Entry, environ: Mapping[str, str]) -> ModelSpec:
    key = None
    if entry.api_key_env is not None:
        if not environ.get(entry.api_key_env):
            raise ModelConfigError(f"Environment variable {entry.api_key_env} is not set.")
        key = SecretStr(environ[entry.api_key_env])
    if (entry.input_usd_per_mtok is None) != (entry.output_usd_per_mtok is None):
        raise ModelConfigError("Declare both input and output rates, or neither.")
    rates = None
    if entry.input_usd_per_mtok is not None and entry.output_usd_per_mtok is not None:
        rates = ModelRates(entry.input_usd_per_mtok, entry.output_usd_per_mtok)
    return ModelSpec(
        entry.provider,
        entry.model,
        base_url=entry.base_url,
        api_key=key,
        rates=rates,
        price_ref=entry.price_ref,
        batch_cost_factor=entry.batch_cost_factor,
        reasoning_in_output=entry.reasoning_in_output,
        uncensored=entry.uncensored,
        structured_output=entry.structured_output,
    )


ModelsFile = _File
"""The parsed models file, for tools that read what it configures (the import into the database)."""


def read_models_file(path: Path) -> ModelsFile:
    """The models file as written, with the same refusals as when the worker reads it."""
    return _guarded(path, lambda f: f)


def load_registry(path: Path, environ: Mapping[str, str]) -> ModelRegistry:
    """Fail with a message that names the problem but never echoes a value from the file."""
    return _guarded(
        path,
        lambda f: ModelRegistry(
            {tier: [_spec(e, environ) for e in entries] for tier, entries in f.tiers.items()}
        ),
    )


def configured_tiers(path: Path) -> dict[Tier, list[tuple[str, str]]]:
    """Which tiers the file configures and the provider and model of each entry, without reading
    any key: enough for the API to check a request against what the worker can run."""
    return _guarded(
        path,
        lambda f: {
            tier: [(e.provider.value, e.model) for e in entries]
            for tier, entries in f.tiers.items()
        },
    )


def adult_route(path: Path) -> frozenset[Tier]:
    """The tiers that have a model marked uncensored: what an explicit novel needs. Reads no key,
    so the API can check a request against it."""
    return _guarded(
        path,
        lambda f: frozenset(
            t for t, entries in f.tiers.items() if any(e.uncensored for e in entries)
        ),
    )


def load_embedder(path: Path, environ: Mapping[str, str]) -> GatewayEmbedder | None:
    """The hosted embedder in the file's ``[embedding]`` table, or ``None`` if it has none."""

    def build(f: _File) -> GatewayEmbedder | None:
        if f.embedding is None:
            return None
        key = environ.get(f.embedding.api_key_env)
        if not key:
            raise ModelConfigError(f"Environment variable {f.embedding.api_key_env} is not set.")
        return GatewayEmbedder(
            f.embedding.model,
            base_url=f.embedding.base_url,
            api_key=SecretStr(key),
            dimension=f.embedding.dimension,
            uncensored=f.embedding.uncensored,
        )

    return _guarded(path, build)


def load_classifier(
    path: Path, environ: Mapping[str, str], ledger: UsageLedger
) -> PromptClassifier | None:
    """The safety classifier in the file's ``[classifier]`` table, or ``None`` if it has none. It is
    optional: without one, the floor is the word checks alone. It is metered like every model, so
    its spend is charged to the novel and job it checks."""

    def build(f: _File) -> PromptClassifier | None:
        if f.classifier is None:
            return None
        spec = _spec(f.classifier, environ)
        metered = MeteredModel(
            build_model(spec), spec, ledger, None, None, "classifier", PriceBook()
        )
        return PromptClassifier(metered)

    return _guarded(path, build)


def _guarded[T](path: Path, build: Callable[[_File], T]) -> T:
    try:
        return build(_File.model_validate(tomllib.loads(path.read_text(encoding="utf-8"))))
    except OSError:
        raise ModelConfigError("The model configuration file cannot be read.") from None
    except tomllib.TOMLDecodeError:
        raise ModelConfigError("The model configuration file is not valid TOML.") from None
    except ValidationError as error:
        places = sorted({".".join(str(p) for p in e["loc"]) for e in error.errors()})
        raise ModelConfigError(f"Invalid model configuration at: {', '.join(places)}.") from None
    except ModelConfigError:
        raise
    except ValueError as error:
        raise ModelConfigError(str(error)) from None
