"""A job may ask for a different model tier for a role; the runner honours it or says it cannot."""

import pickle

import pytest
from pydantic_ai.models.test import TestModel

from novelist.adapters.model_registry import ModelRegistry, ModelSpec
from novelist.adapters.pricing import PriceBook
from novelist.adapters.runtime import build_role_runner
from novelist.agents.telemetry import RoleTierUnavailableError
from novelist.application.routing import Role, Tier, role_tier
from tests.test_metered_model import HAIKU, SONNET, FakeLedger
from tests.test_role_runner import SUMMARY


def runner(tiers: dict[Tier, ModelSpec], chosen: dict[Role, Tier] | None, ledger: FakeLedger):
    registry = ModelRegistry(
        {tier: [spec] for tier, spec in tiers.items()},
        # The ledger records the model's own name, so each spec's name tells the tiers apart.
        factory=lambda spec: TestModel(custom_output_args=SUMMARY, model_name=spec.model),
    )

    async def tiers_for(_job_id: str) -> dict[Role, Tier]:
        return chosen or {}

    return build_role_runner(registry, ledger, prices=PriceBook(), tiers_for=tiers_for)


async def used(r, role: Role, ledger: FakeLedger) -> str:
    await r.run(role, "en", "x", novel_id="n", job_id="j")
    return str(ledger.reserved[-1]["model"])


async def test_without_a_request_each_role_uses_its_default_tier() -> None:
    ledger = FakeLedger()
    r = runner({Tier.PREMIUM: SONNET, Tier.ECONOMY: HAIKU}, None, ledger)
    assert await used(r, Role.SUMMARIZER, ledger) == HAIKU.model  # economy by default
    assert await used(r, Role.SUMMARIZER, ledger) == HAIKU.model


async def test_a_job_can_move_a_role_to_another_configured_tier() -> None:
    ledger = FakeLedger()
    r = runner({Tier.PREMIUM: SONNET, Tier.ECONOMY: HAIKU}, {Role.SUMMARIZER: Tier.PREMIUM}, ledger)
    assert await used(r, Role.SUMMARIZER, ledger) == SONNET.model


async def test_a_request_changes_only_the_role_it_names() -> None:
    ledger = FakeLedger()
    r = runner({Tier.PREMIUM: SONNET, Tier.ECONOMY: HAIKU}, {Role.EXTRACTOR: Tier.PREMIUM}, ledger)
    assert await used(r, Role.SUMMARIZER, ledger) == HAIKU.model  # not named, so on its default


async def test_asking_for_the_default_tier_is_the_default() -> None:
    ledger = FakeLedger()
    default = role_tier(Role.SUMMARIZER, "en")
    r = runner({Tier.PREMIUM: SONNET, Tier.ECONOMY: HAIKU}, {Role.SUMMARIZER: default}, ledger)
    assert await used(r, Role.SUMMARIZER, ledger) == HAIKU.model


async def test_an_unconfigured_tier_fails_with_a_stable_code_and_calls_nothing() -> None:
    ledger = FakeLedger()
    r = runner({Tier.PREMIUM: SONNET, Tier.ECONOMY: HAIKU}, {Role.SUMMARIZER: Tier.LOCAL}, ledger)
    with pytest.raises(RoleTierUnavailableError) as error:
        await r.run(Role.SUMMARIZER, "en", "x", novel_id="n", job_id="j")
    assert error.value.code == "models.tier_unconfigured" and not ledger.reserved
    assert "local" in str(error.value) and "summarizer" in str(error.value)
    # A durable runtime ships errors between processes, so the error must survive pickling.
    again = pickle.loads(pickle.dumps(error.value))  # noqa: S301 - our own error, in-process
    assert (again.role, again.tier, again.code) == ("summarizer", "local", error.value.code)


async def test_every_extra_tier_agent_has_its_own_name_and_the_default_agents_keep_theirs() -> None:
    ledger = FakeLedger()
    r = runner({Tier.PREMIUM: SONNET, Tier.ECONOMY: HAIKU}, None, ledger)
    names = [a.name for a in [*r._agents.values(), *r._variants.values()]]
    assert len(names) == len(set(names))
    assert "summarizer-en" in names and "summarizer-en-premium" in names
    assert "novelist-bn" in names and "novelist-bn-economy" in names
    # one default agent per role and language, plus one per role and language for the other tier
    assert len(r._variants) == len(Role) * 2
