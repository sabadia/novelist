"""Read the operator's model chains from TOML. Keys come from the environment, not the file."""

import tomllib
from collections.abc import Callable, Mapping
from decimal import Decimal
from pathlib import Path

from pydantic import BaseModel, ConfigDict, SecretStr, ValidationError

from novelist.adapters.embeddings.gateway import GatewayEmbedder
from novelist.adapters.model_registry import ModelRates, ModelRegistry, ModelSpec, Provider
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


class _Embedding(BaseModel):
    model_config = ConfigDict(extra="forbid", hide_input_in_errors=True)

    model: str
    base_url: str
    api_key_env: str
    dimension: int = 1024


class _File(BaseModel):
    model_config = ConfigDict(extra="forbid", hide_input_in_errors=True)

    tiers: dict[Tier, list[_Entry]] = {}
    embedding: _Embedding | None = None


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
    )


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
        )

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
