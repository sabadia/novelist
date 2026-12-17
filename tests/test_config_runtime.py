"""The saved model configuration turned into what the worker runs, without a database."""

import base64
import datetime as dt
from decimal import Decimal
from typing import Any

import pytest
from pydantic import SecretStr

from novelist.adapters.config_runtime import (
    classifier_for,
    embedder_for,
    registry_for,
    spec_for,
    summarize,
)
from novelist.adapters.model_config import ModelConfigError
from novelist.adapters.model_registry import Provider
from novelist.adapters.secret_box import AesGcmSecretBox, provider_context
from novelist.application.routing import Role, Tier
from novelist.domain.admin import ProviderRecord
from novelist.domain.modelconfig import ModelsConfig

KEY = SecretStr(base64.b64encode(bytes(range(32))).decode())
OTHER = SecretStr(base64.b64encode(bytes(range(1, 33))).decode())
SECRET = "sk-live-0123456789abcdefXYZ"  # noqa: S105
A = "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa"
B = "bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb"
BOX = AesGcmSecretBox.from_setting(KEY)
NO_LEDGER: Any = None


def chain(registry, tier: Tier):
    """The models of one tier, asked for through the role that is given that tier."""
    key = (Role.NOVELIST, "en")
    return registry.candidates(*key, overrides={key: tier})


def record(
    pid: str, *, kind="openai-compatible", url="https://gw.example/v1", key=SECRET, name="gw"
):
    blob = BOX.seal(key, provider_context(pid)) if key else None
    return ProviderRecord(
        pid, name, kind, url, blob, None, 1, dt.datetime.now(dt.UTC), dt.datetime.now(dt.UTC)
    )


def entry(pid=A, model="m", **more):
    return {"provider_id": pid, "model": model, "price_ref": "anthropic:claude-haiku-5-5", **more}


def config(**tiers):
    return ModelsConfig.model_validate({"tiers": tiers})


def test_a_registry_takes_its_url_key_and_flags_from_the_connection_and_entry() -> None:
    cfg = config(
        premium=[entry(uncensored=True, structured_output="prompted")],
        economy=[entry(A, "m2", input_usd_per_mtok="1.5", output_usd_per_mtok="4", price_ref=None)],
    )
    registry = registry_for(cfg, {A: record(A)}, BOX)
    assert set(registry.tiers) == {Tier.PREMIUM, Tier.ECONOMY}
    assert registry.uncensored_tiers == (Tier.PREMIUM,)
    spec = chain(registry, Tier.PREMIUM)[0]
    assert spec.provider is Provider.OPENAI_COMPATIBLE and spec.model == "m"
    assert spec.base_url == "https://gw.example/v1" and spec.structured_output == "prompted"
    assert spec.api_key is not None and spec.api_key.get_secret_value() == SECRET
    rated = chain(registry, Tier.ECONOMY)[0]
    assert rated.rates is not None and rated.rates.input_usd_per_mtok == Decimal("1.5")
    assert SECRET not in repr(spec)


def test_an_empty_chain_is_a_tier_that_is_not_configured() -> None:
    registry = registry_for(config(premium=[entry()], standard=[]), {A: record(A)}, BOX)
    assert registry.tiers == (Tier.PREMIUM,)


def test_a_key_sealed_under_another_secret_key_is_named_by_connection_and_never_shown() -> None:
    other = AesGcmSecretBox.from_setting(OTHER)
    with pytest.raises(ModelConfigError) as error:
        registry_for(config(premium=[entry()]), {A: record(A, name="my gateway")}, other)
    assert "my gateway" in str(error.value) and SECRET not in str(error.value)


def test_a_connection_that_is_gone_is_an_error_naming_the_place() -> None:
    with pytest.raises(ModelConfigError, match=r"tiers\.premium\[0\]"):
        registry_for(config(premium=[entry(B)]), {A: record(A)}, BOX)


def test_a_connection_with_no_key_gives_a_model_with_no_key() -> None:
    spec = spec_for(
        config(premium=[entry()]).tiers["premium"][0],
        {A: record(A, key="", kind="ollama")},
        BOX,
        "x",
    )
    assert spec.api_key is None and spec.provider is Provider.OLLAMA


def test_the_embedder_needs_a_url_and_a_key_and_carries_the_flag() -> None:
    cfg = ModelsConfig.model_validate(
        {"embedding": {"provider_id": A, "model": "e", "dimension": 1024, "uncensored": True}}
    )
    embedder = embedder_for(cfg.embedding, {A: record(A)}, BOX)
    assert embedder is not None and embedder.uncensored is True
    assert embedder_for(None, {}, BOX) is None
    with pytest.raises(ModelConfigError):
        embedder_for(cfg.embedding, {A: record(A, key="")}, BOX)


def test_the_classifier_must_be_marked_uncensored() -> None:
    plain = ModelsConfig.model_validate({"classifier": entry()}).classifier
    allowed = ModelsConfig.model_validate({"classifier": entry(uncensored=True)}).classifier
    with pytest.raises(ModelConfigError):
        classifier_for(plain, {A: record(A)}, BOX, NO_LEDGER)
    assert classifier_for(None, {}, BOX, NO_LEDGER) is None
    assert classifier_for(allowed, {A: record(A)}, BOX, NO_LEDGER) is not None


def test_the_summary_names_the_provider_kind_and_model_and_the_uncensored_tiers() -> None:
    cfg = config(premium=[entry(uncensored=True)], economy=[entry(B, "z")])
    summary = summarize(cfg, {A: record(A)})
    assert summary.source == "database"
    assert summary.tiers[Tier.PREMIUM] == [("openai-compatible", "m")]
    assert summary.tiers[Tier.ECONOMY] == [("unknown", "z")]
    assert summary.uncensored == frozenset({Tier.PREMIUM})


async def test_a_worker_with_no_configuration_fails_a_job_with_the_stable_code() -> None:
    from novelist.agents.runner import UnconfiguredRunner
    from novelist.agents.telemetry import RoleTierUnavailableError

    runner = UnconfiguredRunner()
    with pytest.raises(RoleTierUnavailableError) as error:
        await runner.run(Role.NOVELIST, "en", "hello", novel_id="n", job_id="j")
    assert error.value.code == "models.tier_unconfigured" and error.value.tier == "premium"
