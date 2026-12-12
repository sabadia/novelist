"""The two writing arms, built on Pydantic AI so any provider (or a test model) can run them."""

import json
from dataclasses import dataclass

from pydantic import BaseModel, Field
from pydantic_ai import Agent
from pydantic_ai.models import Model
from pydantic_ai.settings import ModelSettings
from pydantic_ai.usage import RunUsage, UsageLimits

from evaluation import prompts
from evaluation.budget import Budget
from evaluation.fixtures import Fixture


class Review(BaseModel):
    defects: list[str] = Field(default_factory=list, description="Concrete defects, if any.")


class AffectedPassage(BaseModel):
    quote: str
    reason: str


class Impact(BaseModel):
    passages: list[AffectedPassage] = Field(default_factory=list)


class ArmOutput(BaseModel):
    """What one arm produced for one fixture."""

    text: str
    impact: str
    requests: int
    input_tokens: int
    output_tokens: int
    estimated_usd: float = 0.0


# A 500-800 word scene is about 1,200 English or 3,500 Bangla tokens; leave headroom.
SCENE_MAX_TOKENS = 4_500
STRUCTURED_MAX_TOKENS = 1_500


@dataclass
class _Run:
    """Tracks usage and spend across the calls of one arm for one fixture."""

    model: Model
    limits: UsageLimits | None
    usage: RunUsage
    budget: Budget | None = None
    estimated_usd: float = 0.0

    async def _call[T](self, prompt: str, output_type: type[T], max_tokens: int) -> T:
        reservation = self.budget.reserve(len(prompt), max_tokens) if self.budget else 0.0
        before_in, before_out = self.usage.input_tokens, self.usage.output_tokens
        # Some models answer a structured request in prose now and then; allow a few corrections.
        agent = Agent(self.model, output_type=output_type, retries=3)
        try:
            result = await agent.run(
                prompt,
                usage=self.usage,
                usage_limits=self.limits,
                model_settings=ModelSettings(max_tokens=max_tokens),
            )
        except BaseException:
            if self.budget:
                self.budget.keep_unsettled(reservation)
            raise
        if self.budget:
            self.estimated_usd += self.budget.settle(
                reservation,
                self.usage.input_tokens - before_in,
                self.usage.output_tokens - before_out,
            )
        return result.output

    async def text(self, prompt: str) -> str:
        return await self._call(prompt, str, SCENE_MAX_TOKENS)

    async def structured[T: BaseModel](self, prompt: str, output_type: type[T]) -> T:
        return await self._call(prompt, output_type, STRUCTURED_MAX_TOKENS)


def _finish(run: _Run, text: str, found: Impact) -> ArmOutput:
    return ArmOutput(
        text=text,
        impact=json.dumps(found.model_dump(), ensure_ascii=False),
        requests=run.usage.requests,
        input_tokens=run.usage.input_tokens,
        output_tokens=run.usage.output_tokens,
        estimated_usd=run.estimated_usd,
    )


async def direct_arm(
    fixture: Fixture,
    model: Model,
    limits: UsageLimits | None = None,
    budget: Budget | None = None,
) -> ArmOutput:
    """One request for the scene, then the impact check on the final prose."""
    run = _Run(model, limits, RunUsage(), budget)
    text = await run.text(prompts.direct(fixture))
    found = await run.structured(prompts.impact(fixture, text), Impact)
    return _finish(run, text, found)


def check_rewrite(draft: str, revised: str) -> None:
    """Catch obvious editorial preambles and gross length changes without exposing prose."""
    first = revised.lstrip(" \t\n#*_>").casefold()
    if first.startswith(
        (
            "here is the revised",
            "here's the revised",
            "revised scene:",
            "editor's note",
            "editorial notes",
            "changes made:",
            "what i changed",
            "i revised",
            "i fixed",
            "সংশোধিত দৃশ্য:",
            "সম্পাদকের মন্তব্য",
            "পরিবর্তনের তালিকা",
        )
    ):
        raise ValueError("Rewrite starts with editorial commentary.")
    before, after = len(draft.split()), len(revised.split())
    if not after or not before / 2 <= after <= before * 1.5:
        raise ValueError("Rewrite length changed beyond the allowed range.")


async def structured_arm(
    fixture: Fixture,
    model: Model,
    limits: UsageLimits | None = None,
    budget: Budget | None = None,
) -> ArmOutput:
    """Plan, draft, review, one targeted rewrite when the review cites defects, then impact."""
    run = _Run(model, limits, RunUsage(), budget)
    scene_plan = await run.text(prompts.plan(fixture))
    text = await run.text(prompts.draft(fixture, scene_plan))
    review = await run.structured(prompts.review(fixture, text), Review)
    if review.defects:
        revised = await run.text(prompts.rewrite(fixture, text, review.defects))
        check_rewrite(text, revised)
        text = revised
    found = await run.structured(prompts.impact(fixture, text), Impact)
    return _finish(run, text, found)


ARMS = {"direct": direct_arm, "structured": structured_arm}
