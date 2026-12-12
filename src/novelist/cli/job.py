"""Jobs: look at them, follow them, steer them."""

from __future__ import annotations

import asyncio
import json as jsonlib
from decimal import Decimal
from typing import Annotated

import typer

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.durable.runtime import client_for, sessions_for
from novelist.cli.common import CONFLICT, FAILED, OK, emit, parse_id, run
from novelist.config import get_settings
from novelist.domain.jobs import TERMINAL, JobStatus

app = typer.Typer(help="Inspect and steer jobs.", no_args_is_help=True)
Json = Annotated[bool, typer.Option("--json", help="Machine-readable output.")]

_STOPS = TERMINAL | {
    JobStatus.FAILED,
    JobStatus.WAITING_FOR_APPROVAL,
    JobStatus.PAUSED_FOR_BUDGET,
}


@app.command()
def show(job_id: str, json: Json = False) -> None:
    """Status, workflow id and the latest events."""
    job_id = parse_id(job_id)

    async def go():  # type: ignore[no-untyped-def]
        async with SqlUnitOfWork(sessions_for(get_settings())) as uow:
            return await uow.jobs.get(job_id), await uow.jobs.events(job_id, limit=500)

    job, events = run(go)
    data = {
        "job_id": job.id,
        "novel_id": job.novel_id,
        "kind": job.kind.value,
        "status": job.status.value,
        "error_code": job.error_code,
        "events": [{"id": e.id, "type": e.type, **e.data} for e in events],
    }
    summary = f"{job.id}  {job.kind.value}  {job.status.value}" + (
        f"  ({job.error_code})" if job.error_code else ""
    )
    emit(data, as_json=json, text=summary)


@app.command()
def watch(
    job_id: str,
    timeout: Annotated[int, typer.Option(help="Give up after this many seconds.")] = 3600,
    json: Json = False,
) -> None:
    """Print new events until the job finishes, fails, or needs a person.

    Exit code: 0 succeeded, 1 failed or timed out, 4 cancelled, waiting for approval, or paused
    for budget.
    """
    job_id = parse_id(job_id)

    async def go() -> int:
        sessions = sessions_for(get_settings())
        after, waited = 0, 0.0
        while True:
            async with SqlUnitOfWork(sessions) as uow:
                job = await uow.jobs.get(job_id)
                events = await uow.jobs.events(job_id, after=after)
            for event in events:
                after = event.id
                typer.echo(
                    jsonlib.dumps({"type": event.type, **event.data})
                    if json
                    else f"{event.type} {event.data}"
                )
            if job.status in _STOPS and not events:
                typer.echo(f"status: {job.status.value}")
                if job.status is JobStatus.SUCCEEDED:
                    return OK
                return FAILED if job.status is JobStatus.FAILED else CONFLICT
            if waited >= timeout:
                typer.echo("timed out waiting for the job")
                return FAILED
            await asyncio.sleep(1)
            waited += 1

    raise typer.Exit(run(go))


@app.command()
def cancel(job_id: str) -> None:
    """Stop a job. A late write from its worker is refused."""
    job_id = parse_id(job_id)
    run(lambda: client_for(get_settings()).cancel(job_id))
    typer.echo("cancelled")


@app.command()
def resume(job_id: str) -> None:
    """Continue a job that failed, is paused for budget, or lost its worker."""
    job_id = parse_id(job_id)
    typer.echo(run(lambda: client_for(get_settings()).resume(job_id)))


@app.command()
def approve(
    job_id: str,
    gate: Annotated[str, typer.Argument(help="bible, outline or budget.")],
    reject: Annotated[bool, typer.Option(help="Reject instead of approve.")] = False,
) -> None:
    """Answer a gate the job is waiting at."""
    job_id = parse_id(job_id)
    run(lambda: client_for(get_settings()).approve(job_id, gate, approved=not reject))
    typer.echo("rejected" if reject else "approved")


@app.command()
def budget(job_id: str, usd: Decimal) -> None:
    """Set a job's USD cap (raise it, then resume a job paused for budget)."""
    job_id = parse_id(job_id)
    run(lambda: client_for(get_settings()).set_budget(job_id, usd))
    typer.echo(f"budget ${usd}")
