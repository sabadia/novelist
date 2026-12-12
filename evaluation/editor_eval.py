"""Does a literary editor pass raise a scene's rubric scores, and when is it worth its cost?

Starting from scenes that already have a judge score (the recorded judge run), each scene is passed
once through the editor role with a *polish* instruction: improve voice, dialogue, pacing, emotion
and prose without changing a fact, an event or the length by more than a fifth. The polished text
is scored by the same judge. The report gives the mean change per dimension, the change by starting
score (which is what a threshold needs), and the spend.

The judge is only moderately correlated with human reviewers (see the quality page), so a gain here
is a gain by the judge's measure; it says nothing certain about readers.
"""

from __future__ import annotations

import dataclasses
import json
from dataclasses import dataclass
from decimal import Decimal
from pathlib import Path
from statistics import mean
from typing import Any

from evaluation.judge_eval import DIMENSIONS, Rated, Scored

POLISH = {
    "en": (
        "You are a literary editor. Improve this scene's voice, dialogue, pacing, emotional "
        "movement and prose, without changing any fact, event, name, secret or outcome, and "
        "without adding scenes. Keep its length within 20% of the original. Return only the "
        "revised scene."
    ),
    "bn": (
        "তুমি একজন সাহিত্য সম্পাদক। এই দৃশ্যের কণ্ঠস্বর, সংলাপ, গতি, আবেগের বিকাশ ও গদ্য উন্নত করো; "
        "কোনো তথ্য, ঘটনা, নাম, গোপন কথা বা পরিণতি বদলাবে না, নতুন দৃশ্য যোগ করবে না। দৈর্ঘ্য মূলের "
        "২০% এর মধ্যে রাখো। শুধু সংশোধিত দৃশ্যটি দাও।"
    ),
}


@dataclass
class Pair:
    item: Rated
    before: dict[str, int]
    after: dict[str, int]
    words_before: int
    words_after: int


def polish_prompt(item: Rated) -> str:
    head = POLISH[item.language]
    return f"{head}\n\nBrief:\n{item.brief}\n\nCanon:\n{item.canon}\n\nScene:\n{item.text}"


def within_length(before: str, after: str, limit: float = 0.2) -> bool:
    old, new = len(before.split()), len(after.split())
    return old > 0 and abs(new - old) / old <= limit + 0.05


def mean_of(scores: dict[str, int]) -> float:
    return mean(scores[d] for d in DIMENSIONS)


def summarize(pairs: list[Pair]) -> dict[str, Any]:
    out: dict[str, Any] = {"scenes": len(pairs)}
    out["mean_change"] = round(mean(mean_of(p.after) - mean_of(p.before) for p in pairs), 3)
    out["per_dimension"] = {
        d: round(mean(p.after[d] - p.before[d] for p in pairs), 3) for d in DIMENSIONS
    }
    out["improved"] = sum(1 for p in pairs if mean_of(p.after) > mean_of(p.before))
    out["worse"] = sum(1 for p in pairs if mean_of(p.after) < mean_of(p.before))
    buckets: dict[str, list[float]] = {"low (<3.0)": [], "middle (3.0-3.9)": [], "high (>=4.0)": []}
    for p in pairs:
        start = mean_of(p.before)
        key = "low (<3.0)" if start < 3 else "middle (3.0-3.9)" if start < 4 else "high (>=4.0)"
        buckets[key].append(mean_of(p.after) - start)
    out["by_starting_score"] = {
        k: {"scenes": len(v), "mean_change": round(mean(v), 3) if v else None}
        for k, v in buckets.items()
    }
    out["mean_words_change"] = round(mean(p.words_after / p.words_before - 1 for p in pairs), 3)
    return out


async def run_polish(
    scored: list[Scored],
    *,
    models_file: Path,
    environ: dict[str, str],
    database_url: str,
    max_usd: float,
) -> tuple[list[Pair], float]:
    """Polish each scene and score the result. ``scored`` carries the baseline judge scores."""
    from pydantic import BaseModel, Field
    from pydantic_ai import Agent
    from sqlalchemy import func, select

    from evaluation.judge_eval import judge_prompt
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

    class Text(BaseModel):
        prose: str = Field(min_length=100)

    class Rubric(BaseModel):
        voice: int = Field(ge=1, le=5)
        dialogue: int = Field(ge=1, le=5)
        pacing: int = Field(ge=1, le=5)
        emotion: int = Field(ge=1, le=5)
        prose: int = Field(ge=1, le=5)
        brief: int = Field(ge=1, le=5)

    engine = create_engine(url=database_url)
    pairs: list[Pair] = []
    try:
        await upgrade(engine)
        sessions = session_factory(engine)
        registry = load_registry(models_file, environ)
        ledger = UsageLedger(sessions)
        novel = Novel(id=new_id(), title="editor", language="en", usd_budget=Decimal(str(max_usd)))
        job = Job(id=new_id(), novel_id=novel.id, kind=JobKind.GENERATE, status=JobStatus.RUNNING)
        async with SqlUnitOfWork(sessions) as uow:
            await uow.manuscript.create_novel(novel)
            await uow.jobs.create(job)
            await uow.commit()
        editor = {
            lang: Agent(metered_chain(registry, Role.EDITOR, lang, ledger=ledger), output_type=Text)  # type: ignore[arg-type]
            for lang in ("en", "bn")
        }
        judge = {
            lang: Agent(
                metered_chain(registry, Role.VALIDATOR, lang, ledger=ledger),
                output_type=Rubric,
                retries=2,
            )  # type: ignore[arg-type]
            for lang in ("en", "bn")
        }
        for s in scored:
            try:
                with spend_scope(novel.id, job.id):
                    edited = (
                        await editor[s.rated.language].run(
                            polish_prompt(s.rated), model_settings={"max_tokens": 6000}
                        )
                    ).output.prose
                    if not within_length(s.rated.text, edited):
                        continue
                    again = dataclasses.replace(s.rated, text=edited)
                    rated = (
                        await judge[s.rated.language].run(
                            judge_prompt(again), model_settings={"max_tokens": 4000}
                        )
                    ).output
            except BudgetExceededError:
                break
            except Exception:  # noqa: S112 - one unusable answer must not lose paid-for scenes
                continue
            pairs.append(
                Pair(
                    s.rated,
                    s.judge,
                    {d: int(getattr(rated, d)) for d in DIMENSIONS},
                    len(s.rated.text.split()),
                    len(edited.split()),
                )
            )
        async with sessions() as session:
            spent = await session.scalar(
                select(func.coalesce(func.sum(UsageEntryRow.usd_settled), 0)).where(
                    UsageEntryRow.novel_id == novel.id
                )
            )
        return pairs, float(spent or 0)
    finally:
        await engine.dispose()


def load_baseline(path: Path, runs: list[Path]) -> list[Scored]:
    """Rebuild Scored items (text and context) from the recorded judge run's baseline scores."""
    from evaluation.judge_eval import load_rated

    recorded = json.loads(path.read_text(encoding="utf-8"))["scores"]
    by_key = {(s["run"], s["sample"]): s["judge"] for s in recorded}
    return [
        Scored(r, by_key[(r.run, r.sample)])
        for r in load_rated(runs)
        if (r.run, r.sample) in by_key
    ]
