"""Pydantic Evals dataset with deterministic checks, and the runner that records arm outputs.

Deterministic checks cover only what code can judge: the requested language and the length. Canon
and secrecy violations are semantic, so they are judged by blinded human reviewers (see
``review.py``) and, from milestone M6, by a calibrated model judge.
"""

import asyncio
import json
from dataclasses import dataclass
from pathlib import Path

from pydantic_ai.models import Model
from pydantic_ai.usage import UsageLimits
from pydantic_evals import Case, Dataset
from pydantic_evals.evaluators import Evaluator, EvaluatorContext
from pydantic_evals.reporting import EvaluationReport

from evaluation.arms import ARMS, ArmOutput
from evaluation.budget import Budget
from evaluation.fixtures import Fixture, load_fixtures

BENGALI_RANGE = range(0x0980, 0x0A00)


def script_ratio(text: str, language: str) -> float:
    """Share of letters written in the script of ``language`` (Bengali block or ASCII Latin)."""
    letters = [char for char in text if char.isalpha()]
    if not letters:
        return 0.0
    if language == "bn":
        wanted = sum(ord(char) in BENGALI_RANGE for char in letters)
    else:
        wanted = sum(char.isascii() for char in letters)
    return wanted / len(letters)


@dataclass
class WritesInRequestedLanguage(Evaluator[Fixture, ArmOutput, dict[str, str]]):
    minimum: float = 0.85

    def evaluate(self, ctx: EvaluatorContext[Fixture, ArmOutput, dict[str, str]]) -> bool:
        return script_ratio(ctx.output.text, ctx.inputs.language) >= self.minimum


@dataclass
class SceneLengthInRange(Evaluator[Fixture, ArmOutput, dict[str, str]]):
    minimum: int = 500
    maximum: int = 800

    def evaluate(self, ctx: EvaluatorContext[Fixture, ArmOutput, dict[str, str]]) -> bool:
        return self.minimum <= len(ctx.output.text.split()) <= self.maximum


def build_dataset(
    fixtures: list[Fixture] | None = None,
) -> Dataset[Fixture, ArmOutput, dict[str, str]]:
    cases = [
        Case(
            name=fixture.id,
            inputs=fixture,
            metadata={"language": fixture.language, "genre": fixture.genre},
        )
        for fixture in (fixtures if fixtures is not None else load_fixtures())
    ]
    return Dataset(
        name="scene-pilot",
        cases=cases,
        evaluators=[WritesInRequestedLanguage(), SceneLengthInRange()],
    )


async def run_arm(
    arm: str,
    model: Model,
    *,
    fixtures: list[Fixture] | None = None,
    limits: UsageLimits | None = None,
    budget: Budget | None = None,
    max_concurrency: int = 2,
) -> EvaluationReport[Fixture, ArmOutput, dict[str, str]]:
    write = ARMS[arm]

    async def task(fixture: Fixture) -> ArmOutput:
        return await write(fixture, model, limits, budget)

    return await build_dataset(fixtures).evaluate(
        task, name=arm, task_name=arm, max_concurrency=max_concurrency, progress=False
    )


async def run_comparison(
    model: Model,
    out_dir: Path,
    *,
    fixtures: list[Fixture] | None = None,
    limits: UsageLimits | None = None,
    budget: Budget | None = None,
    max_concurrency: int = 2,
) -> dict[str, EvaluationReport[Fixture, ArmOutput, dict[str, str]]]:
    """Run both arms on every fixture and write ``outputs.json`` and ``usage.json``.

    ``settled_usd`` stays null: this harness records tokens and a list-price estimate, and a charge
    counts as settled only once a provider receipt says so. The run directory is created once.
    Partial results are written before any failure (such as a spending cap) is raised.
    """
    await asyncio.to_thread(out_dir.mkdir, parents=True, exist_ok=False)
    reports = {}
    rows = []
    failures = []
    for arm in ARMS:
        reports[arm] = await run_arm(
            arm,
            model,
            fixtures=fixtures,
            limits=limits,
            budget=budget,
            max_concurrency=max_concurrency,
        )
        for case in reports[arm].cases:
            rows.append(
                {
                    "case": case.name,
                    "arm": arm,
                    "text": case.output.text,
                    "impact": case.output.impact,
                    "settled_usd": None,
                    "estimated_usd": case.output.estimated_usd,
                    "requests": case.output.requests,
                    "input_tokens": case.output.input_tokens,
                    "output_tokens": case.output.output_tokens,
                }
            )
        failures += [
            f"{arm} {failure.name}: {failure.error_message}" for failure in reports[arm].failures
        ]
    usage = {
        "completed_rows": len(rows),
        "failures": failures,
        "estimated_usd_at_list_price": round(budget.spent_usd, 6) if budget else None,
        "cap_usd": budget.max_usd if budget else None,
    }
    for name, value in (("outputs.json", rows), ("usage.json", usage)):
        payload = json.dumps(value, ensure_ascii=False, indent=2) + "\n"
        await asyncio.to_thread((out_dir / name).write_text, payload, encoding="utf-8")
    if failures:
        raise RuntimeError(f"{len(failures)} case(s) failed; first: {failures[0]}")
    return reports


def run_comparison_sync(model: Model, out_dir: Path, **kwargs) -> None:
    asyncio.run(run_comparison(model, out_dir, **kwargs))
