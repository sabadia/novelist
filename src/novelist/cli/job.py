"""Jobs: look at them, follow them, steer them."""

from __future__ import annotations

import json as jsonlib
import time
from typing import Annotated, Any

import httpx2
import typer

from novelist.cli.client import Json, api, emit, fail, operation, parse_id
from novelist.cli.common import CONFLICT, FAILED, INVALID, OK

app = typer.Typer(help="Inspect and steer jobs.", no_args_is_help=True)
_STOPS = {"succeeded", "cancelled", "failed", "waiting_for_approval", "paused_for_budget"}


def exit_for(status: str) -> int:
    """0 succeeded, 1 failed, 4 anything that needs a person (cancelled, waiting, paused)."""
    return OK if status == "succeeded" else FAILED if status == "failed" else CONFLICT


@app.command()
@operation("jobs.get_job")
def show(job_id: str, json: Json = False) -> None:
    """A job's status and error code."""
    emit(api().get(f"/v1/jobs/{parse_id(job_id)}"), as_json=json)


@app.command()
@operation("jobs.list_events")
def events(
    job_id: str,
    after: Annotated[int, typer.Option(min=0, help="The last event id you saw.")] = 0,
    limit: Annotated[int, typer.Option(min=1, max=500, help="Items per page.")] = 200,
    json: Json = False,
) -> None:
    """Events after a cursor, once. Use `watch` to keep following."""
    emit(
        api().get(f"/v1/jobs/{parse_id(job_id)}/events", params={"after": after, "limit": limit}),
        as_json=json,
    )


def show_event(event: dict[str, Any], *, as_json: bool) -> None:
    typer.echo(
        jsonlib.dumps(
            {"id": event["id"], "type": event["type"], **event["data"]}, ensure_ascii=False
        )
        if as_json
        else f"{event['type']} {event['data']}"
    )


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
    client = api()
    after, started = 0, time.monotonic()
    while True:
        page = client.get(f"/v1/jobs/{job_id}/events", params={"after": after})
        for event in page["items"]:
            show_event(event, as_json=json)
        after = page["cursor"]
        if page["status"] in _STOPS and not page["items"]:
            typer.echo(f"status: {page['status']}")
            raise typer.Exit(exit_for(page["status"]))
        if time.monotonic() - started >= timeout:
            typer.echo("timed out waiting for the job")
            raise typer.Exit(FAILED)
        if not page["items"]:
            time.sleep(1)


@app.command()
@operation("jobs.stream_events")
def stream(
    job_id: str,
    after: Annotated[int, typer.Option(min=0, help="Start after this event id.")] = 0,
    json: Json = False,
) -> None:
    """Follow the job's server-sent event stream, reconnecting from the last event if it drops.

    It ends when the job does. Exit codes as for `watch`.
    """
    job_id = parse_id(job_id)
    client = api()
    last, drops, finished = after, 0, None
    while drops < 5 and finished is None:
        headers = {"Last-Event-ID": str(last)} if last else {}
        fields: dict[str, str] = {}
        try:
            for line in client.lines(
                f"/v1/jobs/{job_id}/events/stream", headers=headers, params={}
            ):
                if line:
                    key, _, value = line.partition(":")
                    if key:  # a line starting with ":" is a keepalive comment
                        fields[key] = value.lstrip()
                    continue
                if not fields:
                    continue
                if fields.get("id", "").isdigit():
                    last = int(fields["id"])
                if fields.get("event") == "end":
                    finished = jsonlib.loads(fields["data"])["status"]
                    break
                if "event" in fields:
                    show_event(
                        {
                            "id": last,
                            "type": fields["event"],
                            "data": jsonlib.loads(fields.get("data", "{}")),
                        },
                        as_json=json,
                    )
                fields = {}
        except (httpx2.TransportError, ValueError):
            drops += 1  # the connection dropped or went quiet: ask again from the last event
            time.sleep(min(drops, 3))
            continue
        drops += 1  # the server closed the stream (its time limit): carry on from the last event
    if finished is None:
        fail("The stream kept dropping.", FAILED)
    typer.echo(f"status: {finished}")
    raise typer.Exit(exit_for(finished))


@app.command()
@operation("jobs.cancel_job")
def cancel(job_id: str, json: Json = False) -> None:
    """Stop a job. A late write from its worker is refused."""
    emit(
        api().request("POST", f"/v1/jobs/{parse_id(job_id)}/cancel").json(),
        as_json=json,
        text="cancelled",
    )


@app.command()
@operation("jobs.resume_job")
def resume(job_id: str, json: Json = False) -> None:
    """Continue a job that failed, is paused for budget, or lost its worker."""
    emit(
        api().request("POST", f"/v1/jobs/{parse_id(job_id)}/resume").json(),
        as_json=json,
        text="resumed",
    )


@app.command()
@operation("jobs.approve_job")
def approve(
    job_id: str,
    gate: Annotated[str, typer.Argument(help="bible, outline, budget, scene or chapter.")],
    reject: Annotated[bool, typer.Option(help="Reject instead of approve.")] = False,
    json: Json = False,
) -> None:
    """Answer a gate the job is waiting at."""
    if gate not in {"bible", "outline", "budget", "scene", "chapter"}:
        fail("The gate is bible, outline, budget, scene or chapter.", INVALID)
    body = {"gate": gate, "approved": not reject}
    response = api().request("POST", f"/v1/jobs/{parse_id(job_id)}/approve", body=body).json()
    emit(response, as_json=json, text="rejected" if reject else "approved")


@app.command()
@operation("jobs.set_budget")
def budget(
    job_id: str,
    usd: Annotated[str, typer.Argument(help="The cap in USD, or `none`.")],
    json: Json = False,
) -> None:
    """Set a job's USD cap (raise it, then resume a job paused for budget)."""
    from novelist.cli.novel import money

    body = {"usd": None if usd == "none" else money(usd)}
    emit(
        api().request("PUT", f"/v1/jobs/{parse_id(job_id)}/budget", body=body).json(), as_json=json
    )


@app.command()
@operation("usage.job_usage")
def usage(job_id: str, json: Json = False) -> None:
    """What one job has spent."""
    emit(api().get(f"/v1/jobs/{parse_id(job_id)}/usage"), as_json=json)
