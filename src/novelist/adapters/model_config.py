"""Read the operator's model chains from TOML. Keys come from the environment, not the file."""

import tomllib
from collections.abc import Mapping
from decimal import Decimal
from pathlib import Path

from pydantic import BaseModel, ConfigDict, SecretStr, ValidationError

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


class _File(BaseModel):
    model_config = ConfigDict(extra="forbid", hide_input_in_errors=True)

    tiers: dict[Tier, list[_Entry]]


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
    return ModelSpec(entry.provider, entry.model, base_url=entry.base_url, api_key=key, rates=rates)


def load_registry(path: Path, environ: Mapping[str, str]) -> ModelRegistry:
    """Fail with a message that names the problem but never echoes a value from the file."""
    try:
        parsed = _File.model_validate(tomllib.loads(path.read_text(encoding="utf-8")))
        return ModelRegistry(
            {tier: [_spec(e, environ) for e in entries] for tier, entries in parsed.tiers.items()}
        )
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
