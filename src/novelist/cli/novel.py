"""Novels: create, set up, generate, export, and see what they cost."""

from __future__ import annotations

from decimal import Decimal
from pathlib import Path
from typing import Annotated

import typer

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.durable.runtime import client_for, sessions_for
from novelist.adapters.reports import cost_report, export_markdown
from novelist.cli.common import INVALID, emit, fail, parse_id, run
from novelist.config import get_settings
from novelist.domain.ids import new_id
from novelist.domain.jobs import Job, JobKind, JobStatus
from novelist.domain.manuscript import Novel

app = typer.Typer(help="Create novels and run setup and generation.", no_args_is_help=True)
Json = Annotated[bool, typer.Option("--json", help="Machine-readable output.")]


@app.command()
def create(
    title: Annotated[str, typer.Option(help="Working title.")],
    language: Annotated[str, typer.Option(help="en or bn.")] = "en",
    json: Json = False,
) -> None:
    """Create an empty novel and print its id."""
    if language not in ("en", "bn"):
        fail("--language must be en or bn.", INVALID)
    novel = Novel(id=new_id(), title=title, language=language)  # type: ignore[arg-type]

    async def go() -> str:
        async with SqlUnitOfWork(sessions_for(get_settings())) as uow:
            await uow.manuscript.create_novel(novel)
            await uow.commit()
        return novel.id

    novel_id = run(go)
    emit({"novel_id": novel_id}, as_json=json, text=novel_id)


def _submit(job: Job, budget: Decimal | None, json: bool) -> None:
    async def go() -> None:
        await client_for(get_settings()).submit(job, usd_budget=budget)

    run(go)
    emit(
        {"job_id": job.id, "status": JobStatus.QUEUED.value},
        as_json=json,
        text=f"{job.id}\nqueued; follow it with: novelist job watch {job.id}",
    )


@app.command()
def setup(
    novel_id: str,
    brief: Annotated[str, typer.Option(help="What the novel is about.")],
    chapters: Annotated[int, typer.Option(min=1, max=40)] = 3,
    scenes: Annotated[int, typer.Option(min=1, max=12, help="Scenes per chapter.")] = 3,
    gate_bible: Annotated[bool, typer.Option(help="Pause for approval after the bible.")] = False,
    gate_outline: Annotated[
        bool, typer.Option(help="Pause for approval after the outline.")
    ] = False,
    budget: Annotated[Decimal | None, typer.Option(help="USD cap for this job.")] = None,
    json: Json = False,
) -> None:
    """Queue the setup job: story bible, then chapter outlines."""
    novel_id = parse_id(novel_id)
    job = Job(
        id=new_id(),
        novel_id=novel_id,
        kind=JobKind.SETUP,
        status=JobStatus.QUEUED,
        params={
            "brief": brief,
            "chapters": chapters,
            "scenes_per_chapter": scenes,
            "gate_bible": gate_bible,
            "gate_outline": gate_outline,
        },
    )
    _submit(job, budget, json)


@app.command()
def generate(
    novel_id: str,
    only: Annotated[str | None, typer.Option(help="Chapter numbers, like 1,2.")] = None,
    editor: Annotated[bool, typer.Option(help="Force the editor pass.")] = False,
    budget: Annotated[Decimal | None, typer.Option(help="USD cap for this job.")] = None,
    json: Json = False,
) -> None:
    """Queue the generate job: write the scenes of the outlined chapters."""
    novel_id = parse_id(novel_id)
    try:
        chapters = [int(c) for c in only.split(",")] if only else None
    except ValueError:
        fail("--only takes chapter numbers like 1,2.", INVALID)
    job = Job(
        id=new_id(),
        novel_id=novel_id,
        kind=JobKind.GENERATE,
        status=JobStatus.QUEUED,
        params={"chapters": chapters, "force_editor": editor},
    )
    _submit(job, budget, json)


@app.command()
def export(
    novel_id: str,
    out: Annotated[Path | None, typer.Option(help="Write here instead of printing.")] = None,
) -> None:
    """The manuscript as Markdown."""
    novel_id = parse_id(novel_id)
    text = run(lambda: export_markdown(sessions_for(get_settings()), novel_id))
    if out is None:
        typer.echo(text)
    else:
        out.write_text(text, encoding="utf-8")
        typer.echo(f"wrote {out}")


@app.command()
def cost(novel_id: str, json: Json = False) -> None:
    """Spend so far by role, and per thousand words written."""
    novel_id = parse_id(novel_id)
    report = run(lambda: cost_report(sessions_for(get_settings()), novel_id))
    per_k = report.usd_per_thousand_words
    data = {
        "words": report.words,
        "total_usd": str(report.total_usd),
        "usd_per_1000_words": None if per_k is None else str(round(per_k, 4)),
        "roles": [
            {
                "role": r.role,
                "calls": r.calls,
                "settled_usd": str(r.settled_usd),
                "unsettled_reserved_usd": str(r.reserved_unsettled_usd),
                "input_tokens": r.input_tokens,
                "output_tokens": r.output_tokens,
            }
            for r in report.roles
        ],
    }
    lines = [f"{r.role:<14} {r.calls:>4} calls  ${r.settled_usd}" for r in report.roles]
    lines.append(
        f"total ${report.total_usd} for {report.words} words"
        + (f" (${round(per_k, 4)} per 1,000)" if per_k is not None else "")
    )
    emit(data, as_json=json, text="\n".join(lines))
