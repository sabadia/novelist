"""Default model tiers and per-novel role overrides, without provider dependencies."""

from collections.abc import Mapping
from enum import StrEnum

from novelist.domain.manuscript import Language


class Role(StrEnum):
    ARCHITECT = "architect"
    OUTLINER = "outliner"
    PLANNER = "planner"
    NOVELIST = "novelist"
    EXTRACTOR = "extractor"
    VALIDATOR = "validator"
    IMPACT_CHECKER = "impact_checker"
    SUMMARIZER = "summarizer"
    EDITOR = "editor"


class Tier(StrEnum):
    PREMIUM = "premium"
    STANDARD = "standard"
    ECONOMY = "economy"
    LOCAL = "local"


_DEFAULTS = {
    Role.ARCHITECT: Tier.PREMIUM,
    Role.OUTLINER: Tier.PREMIUM,
    Role.PLANNER: Tier.ECONOMY,
    Role.NOVELIST: Tier.PREMIUM,
    Role.EXTRACTOR: Tier.ECONOMY,
    Role.VALIDATOR: Tier.PREMIUM,
    Role.IMPACT_CHECKER: Tier.PREMIUM,
    Role.SUMMARIZER: Tier.ECONOMY,
    Role.EDITOR: Tier.PREMIUM,
}


def role_tier(
    role: Role, language: Language, overrides: Mapping[tuple[Role, Language], Tier] | None = None
) -> Tier:
    """Use the current novel's override, otherwise the conservative defaults (ADR 0007)."""
    return (overrides or {}).get((role, language), _DEFAULTS[role])


class NoUncensoredRouteError(ValueError):
    """An explicit novel needs a model marked uncensored and the tier has none."""

    code = "model.no_uncensored_route"

    def __init__(self, tier: str = "") -> None:
        super().__init__(f"The {tier} model tier has no model marked uncensored.")
        self.tier = tier

    def __reduce__(self) -> tuple[object, ...]:
        return (type(self), (self.tier,))
