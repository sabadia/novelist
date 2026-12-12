"""Repairs: proposals for scenes an edit left stale, published only when you approve them."""

from __future__ import annotations

import uuid
from typing import Annotated

import typer

from novelist.cli.client import Json, api, emit, operation, parse_id

app = typer.Typer(
    help="Repair proposals for stale scenes; nothing is published until you approve it.",
    no_args_is_help=True,
)


def _row(r: dict) -> str:
    return (
        f"{r['id']}  scene {r['scene_ordinal']}  {r['status']}  {r['words']} words  "
        f"{r['unresolved']} unresolved"
    )


@app.command("propose")
@operation("jobs.start_repair")
def propose(
    novel_id: str,
    scene: Annotated[
        list[str] | None,
        typer.Option(help="Only this scene (an id). Repeatable. Default: every stale scene."),
    ] = None,
    budget: Annotated[str | None, typer.Option(help="USD cap for this job.")] = None,
    idempotency_key: Annotated[
        str | None, typer.Option(help="Makes a retry safe. Default: a fresh key for this run.")
    ] = None,
    json: Json = False,
) -> None:
    """Ask the editor to propose a repair for each stale scene. Then follow the job."""
    from novelist.cli.novel import money

    body = {
        "scene_ids": [parse_id(s) for s in scene] if scene else None,
        "budget_usd": money(budget),
    }
    headers = {"Idempotency-Key": idempotency_key or f"cli-{uuid.uuid4()}"}
    path = f"/v1/novels/{parse_id(novel_id)}/jobs/repair"
    job = api().request("POST", path, body=body, headers=headers).json()
    emit(
        job,
        as_json=json,
        text=lambda d: f"{d['id']}\nqueued; follow it with: novelist job watch {d['id']}",
    )


@app.command("list")
@operation("repairs.list_repairs")
def list_repairs(
    novel_id: str,
    status: Annotated[
        str | None, typer.Option(help="proposed, approved, rejected or superseded.")
    ] = None,
    scene: Annotated[str | None, typer.Option(help="Only this scene (an id).")] = None,
    limit: Annotated[int, typer.Option(min=1, max=200, help="Items per page.")] = 50,
    json: Json = False,
) -> None:
    """Repair proposals, newest first."""
    params = {"status": status, "scene_id": parse_id(scene) if scene else None, "limit": limit}
    emit(
        api().get(f"/v1/novels/{parse_id(novel_id)}/repairs", params=params),
        as_json=json,
        text=lambda d: "\n".join(_row(r) for r in d["items"]) or "no repairs",
    )


@app.command("show")
@operation("repairs.get_repair")
def show(novel_id: str, repair_id: str, json: Json = False) -> None:
    """One proposal: the proposed text and what it changes, by paragraph."""

    def render(d: dict) -> str:
        out = [_row(d), f"+{d['words_added']} -{d['words_removed']} words", ""]
        for c in d["changes"]:
            if c["op"] == "equal":
                continue
            out += [f"- {p}" for p in c["before"]] + [f"+ {p}" for p in c["after"]]
        return "\n".join(out)

    emit(
        api().get(f"/v1/novels/{parse_id(novel_id)}/repairs/{parse_id(repair_id)}"),
        as_json=json,
        text=render,
    )


@app.command("approve")
@operation("repairs.approve")
def approve(novel_id: str, repair_id: str, json: Json = False) -> None:
    """Publish the repair as the scene's next revision. Then run `novelist scene revise`."""
    path = f"/v1/novels/{parse_id(novel_id)}/repairs/{parse_id(repair_id)}/approve"
    emit(api().request("POST", path).json(), as_json=json, text=_row)


@app.command("reject")
@operation("repairs.reject")
def reject(novel_id: str, repair_id: str, json: Json = False) -> None:
    """Turn the repair down. The scene stays as it is, and stale."""
    path = f"/v1/novels/{parse_id(novel_id)}/repairs/{parse_id(repair_id)}/reject"
    emit(api().request("POST", path).json(), as_json=json, text=_row)
