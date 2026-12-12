"""Compose the pieces a workflow needs: a role runner that meters every model attempt."""

from collections.abc import Awaitable, Callable, Mapping
from pathlib import Path

from pydantic_ai.capabilities import AbstractCapability
from pydantic_ai.models import Model
from sqlalchemy import select
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from novelist.adapters.db.models import JobRow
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
    tiers_for: Callable[[str], Awaitable[Mapping[Role, Tier]]] | None = None,
) -> RoleRunner:
    """Every model the runner uses reserves spend in ``ledger`` before a request is sent.

    Besides each role's default tier, an agent exists for every other tier the registry has, so a
    job may ask (through ``tiers_for``) for a different one.
    """

    def model_for(role: Role, language: Language) -> Model:
        # No novel or job here: the model charges the spend scope active when a request is made.
        return metered_chain(
            registry, role, language, ledger=ledger, prices=prices, overrides=overrides
        )

    def tier_model(tier: Tier) -> Callable[[Role, Language], Model]:
        def build(role: Role, language: Language) -> Model:
            return metered_chain(
                registry,
                role,
                language,
                ledger=ledger,
                prices=prices,
                overrides={(role, language): tier},
            )

        return build

    return RoleRunner(
        model_for,
        durability=durability,
        tier_models={tier: tier_model(tier) for tier in registry.tiers},
        tiers_for=tiers_for,
    )


def job_role_tiers(
    sessions: async_sessionmaker[AsyncSession],
) -> Callable[[str], Awaitable[Mapping[Role, Tier]]]:
    """Read the tiers a job was started with. They are fixed when the job is created, so a replayed
    workflow chooses the same agents it chose the first time."""
    known: dict[str, Mapping[Role, Tier]] = {}

    async def tiers(job_id: str) -> Mapping[Role, Tier]:
        if job_id not in known:
            async with sessions() as session:
                params = await session.scalar(select(JobRow.params).where(JobRow.id == job_id))
            chosen: dict[Role, Tier] = {}
            for role, tier in ((params or {}).get("role_tiers") or {}).items():
                try:
                    chosen[Role(role)] = Tier(tier)
                except ValueError:
                    continue  # a name this version does not know is ignored, not guessed at
            if len(known) > 256:
                known.clear()
            known[job_id] = chosen
        return known[job_id]

    return tiers


def role_runner_from_file(
    models_file: Path, environ: Mapping[str, str], ledger: UsageLedger
) -> RoleRunner:
    return build_role_runner(load_registry(models_file, environ), ledger)
