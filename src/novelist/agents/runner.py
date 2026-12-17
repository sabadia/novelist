"""Run one role and return its typed output.

Every agent is built once, up front, because a durable runtime registers agents before it starts:
one per role and language on the role's default tier, and one more for each other tier the
operator configured, so a novel can ask for a different tier without building anything while it
runs. ``durability`` supplies the capability that makes each agent durable, or nothing for plain
use. The model for each agent is fixed too: it charges whichever ``spend_scope`` is active when a
request is made, so one runner serves every novel and job.
"""

from collections.abc import Awaitable, Callable, Mapping
from typing import TypeVar

from pydantic_ai import Agent
from pydantic_ai.capabilities import AbstractCapability
from pydantic_ai.exceptions import UnexpectedModelBehavior
from pydantic_ai.models import Model
from pydantic_ai.usage import UsageLimits

from novelist.agents.roles import OUTPUT_RETRIES, RoleDeps, RoleOutput, role_agent
from novelist.agents.telemetry import ModelOutputInvalidError, RoleTierUnavailableError
from novelist.application.routing import NoUncensoredRouteError, Role, Tier, role_tier
from novelist.application.spend import spend_scope
from novelist.domain.manuscript import Language

MAX_REQUESTS_PER_RUN = OUTPUT_RETRIES + 1  # the first attempt plus the output-validation retries
LANGUAGES: tuple[Language, ...] = ("en", "bn")

OutputT = TypeVar("OutputT", bound=RoleOutput)


class RoleRunner:
    def __init__(
        self,
        model_for: Callable[[Role, Language], Model],
        *,
        durability: Callable[[], AbstractCapability[RoleDeps | None]] | None = None,
        tier_models: Mapping[Tier, Callable[[Role, Language], Model]] | None = None,
        tiers_for: Callable[[str], Awaitable[Mapping[Role, Tier]]] | None = None,
        adult_models: Mapping[Tier, Callable[[Role, Language], Model]] | None = None,
        adult_for: Callable[[str], Awaitable[bool]] | None = None,
    ) -> None:
        """``tier_models`` builds the model for a role and language on a given tier (other than the
        role's default); ``tiers_for`` says which tiers a job asked for, by job id.

        ``adult_models`` builds the same roles from models marked uncensored only, one set per tier
        that has such a model; ``adult_for`` says whether a job is for an explicit novel. An adult
        job never uses an agent outside that set, and fails rather than fall back to one."""
        self._tiers_for = tiers_for
        self._adult_for = adult_for
        self._adult: dict[tuple[Role, Language, Tier], Agent[RoleDeps | None, RoleOutput]] = {
            (role, language, tier): role_agent(
                role,
                language,
                model=build(role, language),
                capabilities=[durability()] if durability else [],
                name_suffix=f"-{tier.value}-adult",
            )
            for tier, build in (adult_models or {}).items()
            for role in Role
            for language in LANGUAGES
        }
        self._variants: dict[tuple[Role, Language, Tier], Agent[RoleDeps | None, RoleOutput]] = {
            (role, language, tier): role_agent(
                role,
                language,
                model=build(role, language),
                capabilities=[durability()] if durability else [],
                name_suffix=f"-{tier.value}",
            )
            for tier, build in (tier_models or {}).items()
            for role in Role
            for language in LANGUAGES
            if role_tier(role, language) is not tier
        }
        self._agents: dict[tuple[Role, Language], Agent[RoleDeps | None, RoleOutput]] = {
            (role, language): role_agent(
                role,
                language,
                model=model_for(role, language),
                capabilities=[durability()] if durability else [],
            )
            for role in Role
            for language in LANGUAGES
        }

    async def _agent(
        self, role: Role, language: Language, job_id: str
    ) -> Agent[RoleDeps | None, RoleOutput]:
        """The agent on the tier this job asked for, else the role's default."""
        wanted = (await self._tiers_for(job_id)).get(role) if self._tiers_for else None
        if self._adult_for and await self._adult_for(job_id):
            tier = wanted or role_tier(role, language)
            try:
                return self._adult[role, language, tier]
            except KeyError:
                raise NoUncensoredRouteError(tier.value) from None
        if wanted is None or wanted is role_tier(role, language):
            return self._agents[role, language]
        try:
            return self._variants[role, language, wanted]
        except KeyError:
            raise RoleTierUnavailableError(role.value, wanted.value) from None

    async def run(
        self,
        role: Role,
        language: Language,
        prompt: str,
        *,
        novel_id: str,
        job_id: str,
        stable_prefix: str = "",
        addendum: str = "",
    ) -> RoleOutput:
        """Call inside a workflow for a durable run. Spend is charged to this novel and job."""
        agent = await self._agent(role, language, job_id)
        invalid = False
        with spend_scope(novel_id, job_id):
            try:
                result = await agent.run(
                    prompt,
                    deps=RoleDeps(stable_prefix=stable_prefix, addendum=addendum),
                    usage_limits=UsageLimits(request_limit=MAX_REQUESTS_PER_RUN),
                )
            except UnexpectedModelBehavior:
                invalid = True  # raised below, outside this block, so no model text is chained
        if invalid:
            raise ModelOutputInvalidError
        return result.output

    async def run_as(
        self,
        expected: type[OutputT],
        role: Role,
        language: Language,
        prompt: str,
        *,
        novel_id: str,
        job_id: str,
        stable_prefix: str = "",
        addendum: str = "",
    ) -> OutputT:
        """``run`` with the output narrowed to the schema the caller expects."""
        output = await self.run(
            role,
            language,
            prompt,
            novel_id=novel_id,
            job_id=job_id,
            stable_prefix=stable_prefix,
            addendum=addendum,
        )
        if not isinstance(output, expected):
            raise TypeError(
                f"{role.value} returned {type(output).__name__}, not {expected.__name__}"
            )
        return output


class UnconfiguredRunner(RoleRunner):
    """The runner of a worker that has no model configuration yet. It builds no agent, and a job
    that needs one fails with ``models.tier_unconfigured``, naming the role and its tier, until an
    owner saves a configuration. Nothing is sent anywhere."""

    def __init__(self) -> None:  # no agent is built: there is no model to build one on
        pass

    async def _agent(
        self, role: Role, language: Language, job_id: str
    ) -> Agent[RoleDeps | None, RoleOutput]:
        raise RoleTierUnavailableError(role.value, role_tier(role, language).value)
