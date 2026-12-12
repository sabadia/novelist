from decimal import Decimal
from pathlib import Path

import pytest

from novelist.adapters.model_config import ModelConfigError, load_embedder, load_registry
from novelist.adapters.model_registry import Provider
from novelist.application.routing import Role, Tier

EXAMPLE = Path("models.example.toml")
ENV = {
    "ANTHROPIC_API_KEY": "KEY_CANARY_A",
    "GEMINI_API_KEY": "KEY_CANARY_G",
    "GATEWAY_API_KEY": "KEY_CANARY_W",
}


def write(tmp_path: Path, text: str) -> Path:
    path = tmp_path / "models.toml"
    path.write_text(text, encoding="utf-8")
    return path


def test_example_file_loads_and_routes_default_roles() -> None:
    registry = load_registry(EXAMPLE, ENV)
    assert [s.provider for s in registry.candidates(Role.NOVELIST, "bn")] == [
        Provider.ANTHROPIC
    ] * 2
    assert registry.candidates(Role.EXTRACTOR, "en")[0].provider == Provider.GEMINI


def test_a_tier_missing_from_the_file_is_an_error_not_a_fallback(tmp_path: Path) -> None:
    path = write(tmp_path, '[[tiers.premium]]\nprovider = "ollama"\nmodel = "m"\n')
    registry = load_registry(path, ENV)
    assert registry.candidates(Role.NOVELIST, "en")
    with pytest.raises(ValueError, match="not configured"):
        registry.candidates(Role.EXTRACTOR, "en")


def test_declared_rates_and_gateway_url_are_read() -> None:
    registry = load_registry(EXAMPLE, ENV)
    spec = registry.candidates(
        Role.NOVELIST, "en", overrides={(Role.NOVELIST, "en"): Tier.STANDARD}
    )[0]
    assert spec.rates is not None and spec.rates.input_usd_per_mtok == Decimal("1.00")
    assert spec.base_url == "https://gateway.example/v1"


def test_a_missing_key_variable_is_named_and_no_value_is_printed(tmp_path: Path) -> None:
    env = {k: v for k, v in ENV.items() if k != "GEMINI_API_KEY"}
    with pytest.raises(ModelConfigError, match="GEMINI_API_KEY"):
        load_registry(EXAMPLE, env)


def test_errors_never_echo_keys_or_file_values(tmp_path: Path) -> None:
    path = write(
        tmp_path,
        '[[tiers.premium]]\nprovider = "SECRETISH_PROVIDER_77"\nmodel = "m"\n',
    )
    with pytest.raises(ModelConfigError) as error:
        load_registry(path, ENV)
    assert "SECRETISH_PROVIDER_77" not in str(error.value)
    assert "tiers.premium" in str(error.value)


@pytest.mark.parametrize(
    "text",
    [
        '[[tiers.premium]]\nprovider = "anthropic"\nmodel = "m"\nextra = 1\n',
        '[[tiers.premium]]\nprovider = "openai-compatible"\nmodel = "m"\n',
        '[[tiers.premium]]\nprovider = "openai-compatible"\nmodel = "m"\nbase_url = "http://evil.test/v1"\n',
        '[[tiers.premium]]\nprovider = "ollama"\nmodel = "m"\ninput_usd_per_mtok = "1"\n',
        '[[tiers.cheapest]]\nprovider = "ollama"\nmodel = "m"\n',
        "not = [valid",
    ],
)
def test_invalid_files_are_rejected(tmp_path: Path, text: str) -> None:
    with pytest.raises(ModelConfigError):
        load_registry(write(tmp_path, text), ENV)


def test_unreadable_file_is_a_config_error(tmp_path: Path) -> None:
    with pytest.raises(ModelConfigError):
        load_registry(tmp_path / "missing.toml", ENV)


def test_keys_are_hidden_from_repr(tmp_path: Path) -> None:
    registry = load_registry(EXAMPLE, ENV)
    assert "KEY_CANARY" not in repr(registry.candidates(Role.NOVELIST, "en"))


def test_embedding_table_builds_the_hosted_embedder() -> None:
    embedder = load_embedder(EXAMPLE, ENV)
    assert embedder is not None
    assert embedder.name == "gemini/gemini-embedding-001@1024" and embedder.dimension == 1024
    assert "KEY_CANARY" not in repr(embedder.__dict__.get("_url", ""))


def test_a_file_without_an_embedding_table_has_no_hosted_embedder(tmp_path: Path) -> None:
    assert (
        load_embedder(write(tmp_path, '[[tiers.premium]]\nprovider = "ollama"\nmodel = "m"\n'), ENV)
        is None
    )


def test_the_embedding_key_variable_must_be_set() -> None:
    with pytest.raises(ModelConfigError, match="GATEWAY_API_KEY"):
        load_embedder(EXAMPLE, {})


def test_price_reference_and_batch_factor_come_from_the_file(tmp_path: Path) -> None:
    path = write(
        tmp_path,
        '[[tiers.premium]]\nprovider = "openai-compatible"\nmodel = "cc/m"\n'
        'base_url = "https://gw.test/v1"\nprice_ref = "anthropic:claude-haiku-4-5"\n'
        'batch_cost_factor = "0.5"\n',
    )
    spec = load_registry(path, ENV).candidates(Role.NOVELIST, "en")[0]
    assert spec.price_ref == "anthropic:claude-haiku-4-5" and spec.batch_cost_factor == Decimal(
        "0.5"
    )


def test_reasoning_in_output_comes_from_the_file(tmp_path: Path) -> None:
    body = (
        '[[tiers.economy]]\nprovider = "openai-compatible"\nmodel = "gemini-3.5-flash-lite"\n'
        'base_url = "https://gw.test/v1"\ninput_usd_per_mtok = "0.30"\n'
        'output_usd_per_mtok = "2.50"\nreasoning_in_output = false\n'
    )
    spec = load_registry(write(tmp_path, body), ENV).candidates(Role.EXTRACTOR, "en")[0]
    assert spec.reasoning_in_output is False
    plain = write(tmp_path, body.replace("reasoning_in_output = false\n", ""))
    assert load_registry(plain, ENV).candidates(Role.EXTRACTOR, "en")[0].reasoning_in_output is None
