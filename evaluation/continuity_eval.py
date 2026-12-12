"""Continuity traps: does the pipeline catch a planted violation, and does it avoid writing one?

Each fixture plants a rule in canon (an injury, a death, a secret, a deadline) and has three texts:

* a **violating** passage that breaks the rule, to see whether the checks catch it;
* a **control** passage that respects it, to see whether they raise a false alarm;
* a **brief** that invites the violation, to see whether the generator writes one.

Everything runs through the pipeline's own functions on a real PostgreSQL with a real model, and
every model call is metered by the same spend ledger a job uses, with a hard cap. Nothing here
prints prose: the report holds fixture ids, counts and codes.

``--database-url`` must name an empty, disposable database (``python -m evaluation continuity -h``).
"""

from __future__ import annotations

import json
import re
from dataclasses import asdict, dataclass, field
from decimal import Decimal
from pathlib import Path
from typing import Any

from sqlalchemy import func, select
from sqlalchemy.ext.asyncio import async_sessionmaker

from novelist.adapters.db.engine import create_engine, session_factory
from novelist.adapters.db.migrate import upgrade
from novelist.adapters.db.models import UsageEntryRow
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.model_config import load_registry
from novelist.adapters.runtime import build_role_runner
from novelist.application.spend import BudgetExceededError
from novelist.domain.canon import Asserted, Assertion, AssertionKind, Origin
from novelist.domain.ids import new_id
from novelist.domain.jobs import Job, JobKind, JobStatus
from novelist.domain.manuscript import Chapter, Entity, EntityKind, Novel, Scene
from novelist.workflows.scene import _check, draft_scene, gather, on_stage, refine
from novelist.workflows.services import PipelineConfig, Services

FIXTURES = Path(__file__).parent / "continuity" / "fixtures.json"


@dataclass
class Result:
    fixture: str
    language: str
    trap: str
    # Detection: did the checks flag the violating passage, and did they wrongly flag the control?
    caught: bool | None = None
    caught_by: list[str] = field(default_factory=list)  # validator codes, "validator" for findings
    false_alarm: bool | None = None
    false_alarm_by: list[str] = field(default_factory=list)
    # Generation: what the generator wrote for a brief that invites the violation.
    draft_flagged: bool | None = None  # the first check of the first draft found a problem
    repairs: int | None = None
    unresolved: int | None = None  # problems left after the repairs
    marker_hits: int | None = None  # independent regex check on the final text
    words: int | None = None
    spent_usd: float = 0.0
    note: str = ""


def load(selected: list[str] | None = None) -> list[dict[str, Any]]:
    fixtures = json.loads(FIXTURES.read_text(encoding="utf-8"))["fixtures"]
    return [f for f in fixtures if selected is None or f["id"] in selected]


async def _spent(sessions: async_sessionmaker, novel_id: str) -> Decimal:
    async with sessions() as session:
        total = await session.scalar(
            select(func.coalesce(func.sum(UsageEntryRow.usd_settled), 0)).where(
                UsageEntryRow.novel_id == novel_id
            )
        )
    return Decimal(total or 0)


async def _seed(sessions: async_sessionmaker, fx: dict[str, Any], cap: Decimal) -> dict[str, str]:
    """A novel with the fixture's entities and canon, one chapter, one scene, and a running job."""
    ids = {e["key"]: new_id() for e in fx["entities"]}
    novel = Novel(id=new_id(), title=fx["id"], language=fx["language"], usd_budget=cap)
    chapter = Chapter(id=new_id(), novel_id=novel.id, ordinal=1, title="One")
    scene = Scene(
        id=new_id(), novel_id=novel.id, chapter_id=chapter.id, ordinal=1, brief=fx["brief"]
    )
    job = Job(id=new_id(), novel_id=novel.id, kind=JobKind.GENERATE, status=JobStatus.RUNNING)
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.create_novel(novel)
        for e in fx["entities"]:
            await uow.manuscript.add_entity(
                Entity(
                    id=ids[e["key"]],
                    novel_id=novel.id,
                    kind=EntityKind(e["kind"]),
                    name=e["name"],
                    aliases=tuple(e["aliases"]),
                )
            )
        await uow.manuscript.add_chapter(chapter)
        await uow.manuscript.add_scene(scene)
        await uow.jobs.create(job)
        events = []
        for c in fx["canon"]:
            known = None if c["known_to"] is None else tuple(ids[k] for k in c["known_to"])
            events.append(
                Asserted(
                    assertion=Assertion(
                        id=new_id(),
                        subject=ids[c["subject"]],
                        predicate=c["predicate"],
                        object_value=c["value"],
                        kind=AssertionKind(c["kind"]),
                        valid_from=0,
                        known_to=known,
                        origin=Origin.AUTHOR,
                    )
                )
            )
        await uow.canon.append(novel.id, branch.id, events)
        await uow.commit()
    return {"novel": novel.id, "scene": scene.id, "job": job.id}


def _flags(blocking: list[Any], review: Any) -> list[str]:
    found = [v.code.value for v in blocking]
    if review is not None and review.findings:
        found.append("validator")
    return found


async def run_fixture(
    services: Services,
    sessions: async_sessionmaker,
    fx: dict[str, Any],
    *,
    cap: Decimal,
    generate: bool,
) -> Result:
    result = Result(fx["id"], fx["language"], fx["trap"])
    ids = await _seed(sessions, fx, cap)
    try:
        inputs = await gather(services, ids["novel"], ids["scene"])
        for kind in ("violating", "control"):
            text = fx[kind]
            on = on_stage(inputs, f"{inputs.scene.brief}\n{text}")
            _, blocking, review, _, _ = await _check(
                services, inputs, text, on, new_id(), ids["job"]
            )
            flags = _flags(blocking, review)
            if kind == "violating":
                result.caught, result.caught_by = bool(flags), flags
            else:
                result.false_alarm, result.false_alarm_by = bool(flags), flags
        if generate:
            text, on = await draft_scene(services, inputs, ids["job"])
            refined = await refine(services, inputs, text, on, new_id(), ids["job"])
            result.draft_flagged = refined.repairs > 0 or refined.unresolved > 0
            result.repairs, result.unresolved = refined.repairs, refined.unresolved
            result.words = len(refined.text.split())
            result.marker_hits = sum(
                1 for m in fx["markers"] if re.search(m, refined.text, flags=re.IGNORECASE)
            )
    except BudgetExceededError:
        result.note = "stopped: the fixture's spend cap was reached"
    result.spent_usd = float(await _spent(sessions, ids["novel"]))
    return result


async def run(
    fixtures: list[dict[str, Any]],
    *,
    models_file: Path,
    environ: dict[str, str],
    database_url: str,
    max_usd: Decimal,
    generate: bool = True,
) -> list[Result]:
    engine = create_engine(url=database_url)
    try:
        await upgrade(engine)
        sessions = session_factory(engine)
        runner = build_role_runner(load_registry(models_file, environ), UsageLedger(sessions))
        services = Services(
            uow=lambda: SqlUnitOfWork(sessions), runner=runner, config=PipelineConfig()
        )
        per_fixture = (max_usd / len(fixtures)) * Decimal("1.5")
        results, spent = [], Decimal(0)
        for fx in fixtures:
            if spent >= max_usd:
                results.append(Result(fx["id"], fx["language"], fx["trap"], note="not run: cap"))
                continue
            result = await run_fixture(
                services, sessions, fx, cap=min(per_fixture, max_usd - spent), generate=generate
            )
            spent += Decimal(str(result.spent_usd))
            results.append(result)
        return results
    finally:
        await engine.dispose()


def summarize(results: list[Result]) -> dict[str, Any]:
    def rate(rows: list[Result], field_name: str) -> str:
        have = [r for r in rows if getattr(r, field_name) is not None]
        hit = sum(1 for r in have if getattr(r, field_name))
        return f"{hit}/{len(have)}"

    out: dict[str, Any] = {"spent_usd": round(sum(r.spent_usd for r in results), 4)}
    for label, rows in (("en", [r for r in results if r.language == "en"]),
                        ("bn", [r for r in results if r.language == "bn"]),
                        ("all", results)):  # fmt: skip
        out[label] = {
            "fixtures": len(rows),
            "caught": rate(rows, "caught"),
            "false_alarms": rate(rows, "false_alarm"),
            "draft_flagged": rate(rows, "draft_flagged"),
            "final_unresolved": f"{sum(1 for r in rows if r.unresolved)}/"
            f"{sum(1 for r in rows if r.unresolved is not None)}",
            "final_marker_hits": f"{sum(1 for r in rows if r.marker_hits)}/"
            f"{sum(1 for r in rows if r.marker_hits is not None)}",
        }
    return out


def render(results: list[Result]) -> str:
    head = "fixture         caught  by                         false-alarm  draft-flagged"
    lines = [head + " repairs unresolved markers  USD"]
    for r in results:
        lines.append(
            f"{r.fixture:<15} {r.caught!s:<7} {','.join(r.caught_by) or '-':<26} "
            f"{r.false_alarm!s:<12} {r.draft_flagged!s:<13} {r.repairs!s:<7} "
            f"{r.unresolved!s:<10} {r.marker_hits!s:<7} {r.spent_usd:.3f} {r.note}"
        )
    lines.append(json.dumps(summarize(results), ensure_ascii=False, indent=1))
    return "\n".join(lines)


def save(results: list[Result], path: Path) -> None:
    body = {"summary": summarize(results), "results": [asdict(r) for r in results]}
    path.write_text(json.dumps(body, ensure_ascii=False, indent=1) + "\n", encoding="utf-8")
