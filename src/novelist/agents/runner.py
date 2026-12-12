"""Run one role and return its typed output.

All sixteen agents (eight roles, two languages) are built once, up front, because a durable runtime
registers agents before it starts. ``durability`` supplies the capability that makes each agent
durable, or nothing for plain use. The model for each agent is fixed too: it charges whichever
``spend_scope`` is active when a request is made, so one runner serves every novel and job.
"""

from collections.abc import Callable
from typing import TypeVar

from pydantic_ai import Agent
from pydantic_ai.capabilities import AbstractCapability
from pydantic_ai.exceptions import UnexpectedModelBehavior
from pydantic_ai.models import Model
from pydantic_ai.usage import UsageLimits

from novelist.agents.roles import OUTPUT_RETRIES, RoleDeps, RoleOutput, role_agent
from novelist.agents.telemetry import ModelOutputInvalidError
from novelist.application.routing import Role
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
    ) -> None:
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

    async def run(
        self,
        role: Role,
        language: Language,
        prompt: str,
        *,
        novel_id: str,
        job_id: str,
        stable_prefix: str = "",
    ) -> RoleOutput:
        """Call inside a workflow for a durable run. Spend is charged to this novel and job."""
        invalid = False
        with spend_scope(novel_id, job_id):
            try:
                result = await self._agents[role, language].run(
                    prompt,
                    deps=RoleDeps(stable_prefix=stable_prefix),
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
    ) -> OutputT:
        """``run`` with the output narrowed to the schema the caller expects."""
        output = await self.run(
            role, language, prompt, novel_id=novel_id, job_id=job_id, stable_prefix=stable_prefix
        )
        if not isinstance(output, expected):
            raise TypeError(
                f"{role.value} returned {type(output).__name__}, not {expected.__name__}"
            )
        return output
