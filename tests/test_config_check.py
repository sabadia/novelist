"""What the configuration check finds, one finding at a time."""

import pytest

from novelist.adapters.config_check import check_models, check_system, has_errors
from novelist.adapters.secret_box import AesGcmSecretBox, provider_context
from novelist.domain.admin import ProviderRecord
from novelist.domain.modelconfig import ModelsConfig, SystemSettings

BOX = AesGcmSecretBox(bytes(range(32)))
OTHER = AesGcmSecretBox(bytes(range(1, 33)))
GATEWAY = "https://gateway.example/v1"


def record(
    pid: str, kind: str = "openai-compatible", url: str | None = GATEWAY, *, key=True, box=BOX
):
    blob = box.seal("sk-0123456789abcdef", provider_context(pid)) if key else None
    return ProviderRecord(pid, f"c-{pid[:4]}", kind, url, blob, None, 1, None, None)


A = "aaaaaaaa-aaaa-4aaa-8aaa-aaaaaaaaaaaa"
B = "bbbbbbbb-bbbb-4bbb-8bbb-bbbbbbbbbbbb"
PRICED = {"price_ref": "anthropic:claude-haiku-5-5"}


def entry(pid: str = A, model: str = "m", **more) -> dict:
    return {"provider_id": pid, "model": model, **PRICED, **more}


def config(**tiers) -> ModelsConfig:
    return ModelsConfig.model_validate(
        {"tiers": tiers or {"premium": [entry()], "economy": [entry(B)]}}
    )


PROVIDERS = {A: record(A), B: record(B)}


def codes(issues) -> set[str]:
    return {i.code for i in issues}


def test_a_working_configuration_has_no_errors_and_says_vector_recall_is_off() -> None:
    issues = check_models(config(), PROVIDERS, BOX)
    assert not has_errors(issues)
    assert codes(issues) == {"embedding.absent"}


def test_an_entry_must_point_at_a_connection_that_exists() -> None:
    gone = config(premium=[entry("cccccccc-cccc-4ccc-8ccc-cccccccccccc")], economy=[entry(B)])
    found = check_models(gone, PROVIDERS, BOX)
    assert "provider.unknown" in codes(found)
    assert (
        next(i for i in found if i.code == "provider.unknown").path
        == "tiers.premium[0].provider_id"
    )


def test_a_connection_needs_a_key_that_still_opens_unless_it_is_local() -> None:
    no_key = {A: record(A, key=False), B: record(B)}
    assert "provider.no_key" in codes(check_models(config(), no_key, BOX))
    stale = {A: record(A, box=OTHER), B: record(B)}
    assert "provider.key_unreadable" in codes(check_models(config(), stale, BOX))
    local = {A: record(A, "ollama", None, key=False), B: record(B)}
    assert not has_errors(check_models(config(), local, BOX))


def test_a_connection_must_fit_its_kind() -> None:
    no_url = {A: record(A, url=None), B: record(B)}
    assert "provider.url_missing" in codes(check_models(config(), no_url, BOX))
    gemini_url = {A: record(A, "gemini", GATEWAY), B: record(B)}
    assert "provider.url_unexpected" in codes(check_models(config(), gemini_url, BOX))


def test_a_model_the_catalogue_cannot_price_needs_rates_or_a_reference() -> None:
    bare = {"provider_id": A, "model": "mystery-1"}
    unpriced = config(premium=[bare], economy=[entry(B)])
    assert "model.unpriced" in codes(check_models(unpriced, PROVIDERS, BOX))
    rated = config(
        premium=[{**bare, "input_usd_per_mtok": "1", "output_usd_per_mtok": "5"}],
        economy=[entry(B)],
    )
    assert not has_errors(check_models(rated, PROVIDERS, BOX))
    half = config(premium=[{**bare, "input_usd_per_mtok": "1"}], economy=[entry(B)])
    assert "model.rates_incomplete" in codes(check_models(half, PROVIDERS, BOX))


def test_every_tier_a_role_uses_by_default_needs_a_model() -> None:
    found = check_models(config(premium=[entry()]), PROVIDERS, BOX)
    missing = [i for i in found if i.code == "tier.unconfigured"]
    assert [i.path for i in missing] == ["tiers.economy"]
    assert "planner" in missing[0].message and has_errors(found)


def test_a_chain_on_one_connection_or_with_a_repeat_is_only_a_warning() -> None:
    chain = config(premium=[entry(), entry(model="m2"), entry()], economy=[entry(B)])
    found = check_models(chain, PROVIDERS, BOX)
    assert {"chain.duplicate_model", "chain.no_fallback"} <= codes(found)
    assert not has_errors(found)


def test_prompted_output_is_for_openai_style_connections() -> None:
    claude = {A: record(A, "anthropic", None), B: record(B)}
    prompted = config(premium=[entry(structured_output="prompted")], economy=[entry(B)])
    assert "model.structured_output_unsupported" in codes(check_models(prompted, claude, BOX))
    assert not has_errors(check_models(prompted, PROVIDERS, BOX))


def test_the_classifier_must_be_uncensored_and_the_embedding_must_fit_the_column() -> None:
    body = {
        "tiers": {"premium": [entry()], "economy": [entry(B)]},
        "classifier": entry(),
        "embedding": {"provider_id": A, "model": "e", "dimension": 768},
    }
    found = codes(check_models(ModelsConfig.model_validate(body), PROVIDERS, BOX))
    assert {"classifier.not_uncensored", "embedding.dimension"} <= found
    body["classifier"] = entry(uncensored=True)
    body["embedding"] = {"provider_id": A, "model": "e"}
    assert not has_errors(check_models(ModelsConfig.model_validate(body), PROVIDERS, BOX))
    on_gemini = {A: record(A, "gemini", None), B: record(B)}
    assert "embedding.provider_unsupported" in codes(
        check_models(ModelsConfig.model_validate(body), on_gemini, BOX)
    )


def test_explicit_novels_enabled_without_an_uncensored_model_is_a_warning() -> None:
    found = check_models(config(), PROVIDERS, BOX, adult_enabled=True)
    assert "adult.no_uncensored_route" in codes(found) and not has_errors(found)
    marked = config(premium=[entry(uncensored=True)], economy=[entry(B, uncensored=True)])
    assert "adult.no_uncensored_route" not in codes(
        check_models(marked, PROVIDERS, BOX, adult_enabled=True)
    )
    assert "adult.no_uncensored_route" not in codes(check_models(config(), PROVIDERS, BOX))


def test_no_finding_carries_a_key_or_a_url() -> None:
    found = check_models(config(premium=[entry()]), {A: record(A, key=False), B: record(B)}, BOX)
    text = " ".join(f"{i.code} {i.path} {i.message}" for i in found)
    assert "sk-0123" not in text and "gateway.example" not in text


@pytest.mark.parametrize(("limit", "warned"), [(0, False), (5, True), (30, False), (600, False)])
def test_a_tiny_rate_limit_is_warned_about(limit: int, warned: bool) -> None:
    found = check_system(SystemSettings(rate_limit_per_minute=limit))
    assert bool(found) is warned


@pytest.mark.parametrize("name", ["gpt\u00a05", "gpt\u20035"])
def test_a_model_name_with_white_space_is_an_error(name: str) -> None:
    # The schema cannot tell Unicode white space apart reliably, so the check does.
    odd = config(premium=[entry(model=name)], economy=[entry(B)])
    assert "model.name_invalid" in codes(check_models(odd, PROVIDERS, BOX))
