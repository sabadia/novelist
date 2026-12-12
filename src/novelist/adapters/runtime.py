"""Compose the pieces a workflow needs: a role runner that meters every model attempt."""

from collections.abc import Callable, Mapping
from pathlib import Path

from pydantic_ai.capabilities import AbstractCapability
from pydantic_ai.models import Model

from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.metered_model import metered_chain
from novelist.adapters.model_config import load_registry
from novelist.adapters.model_registry import ModelRegistry
from novelist.adapters.pricing import PriceBook
from novelist.agents.roles import RoleDeps
from novelist.agents.runner import RoleRunner
from novelist.application.routing import Role, Tier
from novelist.domain.manuscript import Language


def build_role_runner(
    registry: ModelRegistry,
    ledger: UsageLedger,
    *,
    prices: PriceBook | None = None,
    overrides: Mapping[tuple[Role, Language], Tier] | None = None,
    durability: Callable[[], AbstractCapability[RoleDeps | None]] | None = None,
) -> RoleRunner:
    """Every model the runner uses reserves spend in ``ledger`` before a request is sent."""

    def model_for(role: Role, language: Language) -> Model:
        # No novel or job here: the model charges the spend scope active when a request is made.
        return metered_chain(
            registry, role, language, ledger=ledger, prices=prices, overrides=overrides
        )

    return RoleRunner(model_for, durability=durability)


def role_runner_from_file(
    models_file: Path, environ: Mapping[str, str], ledger: UsageLedger
) -> RoleRunner:
    return build_role_runner(load_registry(models_file, environ), ledger)
