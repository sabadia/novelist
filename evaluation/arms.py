"""The two writing arms, built on Pydantic AI so any provider (or a test model) can run them."""

import json
from dataclasses import dataclass

from pydantic import BaseModel, Field
from pydantic_ai import Agent
from pydantic_ai.models import Model
from pydantic_ai.usage import RunUsage, UsageLimits

from evaluation import prompts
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


@dataclass
class _Run:
    """Tracks usage across the calls of one arm for one fixture."""

    model: Model
    limits: UsageLimits | None
    usage: RunUsage

    async def text(self, prompt: str) -> str:
        agent = Agent(self.model, output_type=str)
        result = await agent.run(prompt, usage=self.usage, usage_limits=self.limits)
        return result.output

    async def structured[T: BaseModel](self, prompt: str, output_type: type[T]) -> T:
        agent = Agent(self.model, output_type=output_type)
        result = await agent.run(prompt, usage=self.usage, usage_limits=self.limits)
        return result.output


def _finish(run: _Run, text: str, found: Impact) -> ArmOutput:
    return ArmOutput(
        text=text,
        impact=json.dumps(found.model_dump(), ensure_ascii=False),
        requests=run.usage.requests,
        input_tokens=run.usage.input_tokens,
        output_tokens=run.usage.output_tokens,
    )


async def direct_arm(
    fixture: Fixture, model: Model, limits: UsageLimits | None = None
) -> ArmOutput:
    """One request for the scene, then the impact check on the final prose."""
    run = _Run(model, limits, RunUsage())
    text = await run.text(prompts.direct(fixture))
    found = await run.structured(prompts.impact(fixture, text), Impact)
    return _finish(run, text, found)


async def structured_arm(
    fixture: Fixture, model: Model, limits: UsageLimits | None = None
) -> ArmOutput:
    """Plan, draft, review, one targeted rewrite when the review cites defects, then impact."""
    run = _Run(model, limits, RunUsage())
    scene_plan = await run.text(prompts.plan(fixture))
    text = await run.text(prompts.draft(fixture, scene_plan))
    review = await run.structured(prompts.review(fixture, text), Review)
    if review.defects:
        text = await run.text(prompts.rewrite(fixture, text, review.defects))
    found = await run.structured(prompts.impact(fixture, text), Impact)
    return _finish(run, text, found)


ARMS = {"direct": direct_arm, "structured": structured_arm}
