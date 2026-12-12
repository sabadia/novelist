"""Can a model judge a scene the way the human reviewers did?

The blinded human reviews recorded by the earlier evaluation rounds (six 1 to 5 scores per scene:
voice, dialogue, pacing, emotion, prose, brief) are the reference. A model is given the same brief
and canon and the same scene text, and scores it on the same rubric, without seeing any human score
or which arm wrote the scene. The report compares judge and humans, and sets that against how well
the humans agree with each other, which is the most any judge can be expected to match.

The agreement numbers are pure functions of the scores (``compare``), so they are tested without a
model. ``run_judge`` is the only part that spends money; it goes through the same spend ledger as a
job, with a hard cap.
"""

from __future__ import annotations

import json
import math
from dataclasses import dataclass, field
from itertools import combinations
from pathlib import Path
from statistics import mean
from typing import Any

DIMENSIONS = ("voice", "dialogue", "pacing", "emotion", "prose", "brief")
RUBRIC = {
    "voice": "Distinctive diction, stable perspective.",
    "dialogue": "Character-specific speech, natural idiom, subtext.",
    "pacing": "Purposeful beats, effective transitions.",
    "emotion": "Believable movement conveyed through action and detail.",
    "prose": "Clarity, rhythm, precision, language-appropriate usage.",
    "brief": "Intent, constraints, tone and language fulfilled.",
}


@dataclass(frozen=True)
class Rated:
    """One scene text with the scores humans gave it."""

    run: str
    sample: str
    fixture: str
    language: str
    brief: str
    canon: str
    text: str
    human: tuple[dict[str, int], ...]  # one score dict per reviewer


@dataclass
class Scored:
    rated: Rated
    judge: dict[str, int] = field(default_factory=dict)


def load_rated(runs: list[Path]) -> list[Rated]:
    """Every sample in the given run directories that at least one human rated."""
    found: list[Rated] = []
    for run in runs:
        review = json.loads((run / "review.json").read_text(encoding="utf-8"))
        ratings = json.loads((run / "ratings.json").read_text(encoding="utf-8"))["ratings"]
        by_sample: dict[str, list[dict[str, int]]] = {}
        for r in ratings:
            by_sample.setdefault(r["sample"], []).append(
                {d: int(r["scores"][d]) for d in DIMENSIONS}
            )
        for entry in review:
            fx = entry["fixture"]
            for sample, body in entry["samples"].items():
                if sample not in by_sample:
                    continue
                canon = fx.get("canon", "")
                found.append(
                    Rated(
                        run=run.name,
                        sample=sample,
                        fixture=fx["id"],
                        language=fx["language"],
                        brief=fx["brief"],
                        canon=canon
                        if isinstance(canon, str)
                        else json.dumps(canon, ensure_ascii=False),
                        text=body["text"],
                        human=tuple(by_sample[sample]),
                    )
                )
    return found


# ---- statistics (no model) -------------------------------------------------------------------


def _ranks(values: list[float]) -> list[float]:
    order = sorted(range(len(values)), key=lambda i: values[i])
    ranks = [0.0] * len(values)
    i = 0
    while i < len(order):
        j = i
        while j + 1 < len(order) and values[order[j + 1]] == values[order[i]]:
            j += 1
        for k in range(i, j + 1):
            ranks[order[k]] = (i + j) / 2 + 1  # ties share the mean rank
        i = j + 1
    return ranks


def pearson(a: list[float], b: list[float]) -> float | None:
    if len(a) < 3:
        return None
    ma, mb = mean(a), mean(b)
    da, db = [x - ma for x in a], [y - mb for y in b]
    norm = math.sqrt(sum(x * x for x in da) * sum(y * y for y in db))
    return sum(x * y for x, y in zip(da, db, strict=True)) / norm if norm else None


def spearman(a: list[float], b: list[float]) -> float | None:
    return pearson(_ranks(a), _ranks(b))


def _agreement(pairs: list[tuple[int, int]]) -> tuple[float, float] | None:
    if not pairs:
        return None
    exact = sum(1 for x, y in pairs if x == y) / len(pairs)
    within = sum(1 for x, y in pairs if abs(x - y) <= 1) / len(pairs)
    return exact, within


def compare(scored: list[Scored]) -> dict[str, Any]:
    """Judge-versus-human agreement, and human-versus-human agreement as the ceiling."""
    out: dict[str, Any] = {"samples": len(scored)}
    judge_pairs = [
        (s.judge[d], h[d]) for s in scored for h in s.rated.human for d in DIMENSIONS if s.judge
    ]
    human_pairs = [
        (a[d], b[d]) for s in scored for a, b in combinations(s.rated.human, 2) for d in DIMENSIONS
    ]
    for label, pairs in (("judge_vs_human", judge_pairs), ("human_vs_human", human_pairs)):
        result = _agreement(pairs)
        out[label] = (
            None
            if result is None
            else {
                "pairs": len(pairs),
                "exact": round(result[0], 3),
                "within_one": round(result[1], 3),
            }
        )
    per_dimension = {}
    for d in DIMENSIONS:
        rows = [(s.judge[d], mean(h[d] for h in s.rated.human)) for s in scored if s.judge]
        j, h = [float(r[0]) for r in rows], [float(r[1]) for r in rows]
        rho = spearman(j, h)
        per_dimension[d] = {
            "spearman": None if rho is None else round(rho, 3),
            "mean_error": round(mean(a - b for a, b in zip(j, h, strict=True)), 3)
            if rows
            else None,
            "mean_abs_error": round(mean(abs(a - b) for a, b in zip(j, h, strict=True)), 3)
            if rows
            else None,
        }
    out["per_dimension"] = per_dimension
    overall = [
        (
            mean(s.judge[d] for d in DIMENSIONS),
            mean(mean(h[d] for d in DIMENSIONS) for h in s.rated.human),
        )
        for s in scored
        if s.judge
    ]
    rho = spearman([o[0] for o in overall], [o[1] for o in overall])
    out["overall_spearman"] = None if rho is None else round(rho, 3)
    return out


def by_language(scored: list[Scored]) -> dict[str, dict[str, Any]]:
    return {
        label: compare([s for s in scored if label == "all" or s.rated.language == label])
        for label in ("all", "en", "bn")
    }


# ---- the judge (spends money) ----------------------------------------------------------------


def judge_prompt(item: Rated) -> str:
    rubric = "\n".join(f"- {name}: {meaning}" for name, meaning in RUBRIC.items())
    return (
        "You are a careful fiction editor. Score ONE scene on this rubric, each from 1 (fails "
        "substantially) to 5 (reads as finished). Use the whole scale: 3 is competent but plain.\n"
        f"{rubric}\n\n"
        f"Language of the scene: {item.language}. Judge it as a fluent reader of that language.\n"
        f"Brief the writer was given:\n{item.brief}\n\n"
        f"Canon the scene must respect:\n{item.canon}\n\n"
        f"Scene:\n{item.text}\n\n"
        "Return the six scores and one short reason per score. Do not quote the scene."
    )


async def run_judge(
    items: list[Rated],
    *,
    models_file: Path,
    environ: dict[str, str],
    database_url: str,
    max_usd: float,
    tier_role: str = "validator",
) -> tuple[list[Scored], float]:
    """Score every item with the model the operator configured for ``tier_role``."""
    from decimal import Decimal

    from pydantic import BaseModel, Field
    from pydantic_ai import Agent
    from sqlalchemy import func, select

    from novelist.adapters.db.engine import create_engine, session_factory
    from novelist.adapters.db.migrate import upgrade
    from novelist.adapters.db.models import UsageEntryRow
    from novelist.adapters.db.repositories import SqlUnitOfWork
    from novelist.adapters.db.usage import UsageLedger
    from novelist.adapters.metered_model import metered_chain
    from novelist.adapters.model_config import load_registry
    from novelist.application.routing import Role
    from novelist.application.spend import BudgetExceededError, spend_scope
    from novelist.domain.ids import new_id
    from novelist.domain.jobs import Job, JobKind, JobStatus
    from novelist.domain.manuscript import Novel

    class Reasons(BaseModel):
        voice: str = Field(max_length=300)
        dialogue: str = Field(max_length=300)
        pacing: str = Field(max_length=300)
        emotion: str = Field(max_length=300)
        prose: str = Field(max_length=300)
        brief: str = Field(max_length=300)

    class Rubric(BaseModel):
        voice: int = Field(ge=1, le=5)
        dialogue: int = Field(ge=1, le=5)
        pacing: int = Field(ge=1, le=5)
        emotion: int = Field(ge=1, le=5)
        prose: int = Field(ge=1, le=5)
        brief: int = Field(ge=1, le=5)
        reasons: Reasons

    engine = create_engine(url=database_url)
    scored: list[Scored] = []
    try:
        await upgrade(engine)
        sessions = session_factory(engine)
        registry = load_registry(models_file, environ)
        ledger = UsageLedger(sessions)
        novel = Novel(id=new_id(), title="judge", language="en", usd_budget=Decimal(str(max_usd)))
        job = Job(id=new_id(), novel_id=novel.id, kind=JobKind.GENERATE, status=JobStatus.RUNNING)
        async with SqlUnitOfWork(sessions) as uow:
            await uow.manuscript.create_novel(novel)
            await uow.jobs.create(job)
            await uow.commit()
        agents = {
            lang: Agent(
                metered_chain(registry, Role(tier_role), lang, ledger=ledger),  # type: ignore[arg-type]
                output_type=Rubric,
                retries=2,
            )
            for lang in ("en", "bn")
        }
        for item in items:
            try:
                with spend_scope(novel.id, job.id):
                    run = await agents[item.language].run(
                        judge_prompt(item), model_settings={"max_tokens": 1500}
                    )
            except BudgetExceededError:
                break
            scored.append(Scored(item, {d: int(getattr(run.output, d)) for d in DIMENSIONS}))
        async with sessions() as session:
            spent = await session.scalar(
                select(func.coalesce(func.sum(UsageEntryRow.usd_settled), 0)).where(
                    UsageEntryRow.novel_id == novel.id
                )
            )
        return scored, float(spent or 0)
    finally:
        await engine.dispose()


def save(scored: list[Scored], spent: float, path: Path) -> None:
    body = {
        "spent_usd": round(spent, 4),
        "report": by_language(scored),
        "scores": [
            {
                "run": s.rated.run,
                "sample": s.rated.sample,
                "language": s.rated.language,
                "judge": s.judge,
                "human": list(s.rated.human),
            }
            for s in scored
        ],
    }
    path.write_text(json.dumps(body, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
