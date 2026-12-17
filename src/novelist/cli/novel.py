"""Novels: create, edit, delete, set up, generate, settings, spend, outline and export."""

from __future__ import annotations

import uuid
from decimal import Decimal, InvalidOperation
from pathlib import Path
from typing import Annotated

import typer

from novelist.cli.client import Json, api, emit, fail, operation, parse_id
from novelist.cli.common import INVALID

app = typer.Typer(help="Create and steer novels.", no_args_is_help=True)
Key = Annotated[
    str | None,
    typer.Option(help="Makes a retry safe. Default: a fresh key for this run."),
]


@app.command()
@operation("novels.create_novel")
def create(
    title: Annotated[str, typer.Option(help="Working title.")],
    language: Annotated[str, typer.Option(help="en or bn.")] = "en",
    premise: Annotated[str, typer.Option(help="What it is about.")] = "",
    style_guide: Annotated[str, typer.Option(help="Voice and style notes.")] = "",
    genre: Annotated[str, typer.Option(help="literary or erotica.")] = "literary",
    rating: Annotated[str, typer.Option(help="general, mature or explicit.")] = "general",
    form: Annotated[str, typer.Option(help="novel, serial or one_shot.")] = "novel",
    lane: Annotated[
        list[str] | None,
        typer.Option(help="A theme the author allows (explicit novels). Repeatable."),
    ] = None,
    dialect: Annotated[str | None, typer.Option(help="en, bn_bd or bn_kolkata.")] = None,
    dialogue_format: Annotated[str, typer.Option(help="quoted or script.")] = "quoted",
    min_age: Annotated[int, typer.Option(min=18, max=99, help="Youngest allowed age.")] = 18,
    chapter_words: Annotated[
        str | None, typer.Option(help="Words per chapter as LOW-HIGH, such as 2800-3200.")
    ] = None,
    json: Json = False,
) -> None:
    """Create an empty novel and print its id."""
    content: dict[str, object] = {
        "genre": genre,
        "rating": rating,
        "form": form,
        "lanes": sorted(set(lane or [])),
        "dialogue_format": dialogue_format,
        "min_age": min_age,
    }
    if dialect is not None:
        content["dialect"] = dialect
    if chapter_words is not None:
        low, _, high = chapter_words.partition("-")
        if not (low.isdigit() and high.isdigit()):
            fail("--chapter-words looks like 2800-3200.", INVALID)
        content["chapter_words"] = {"low": int(low), "high": int(high)}
    body = {
        "title": title,
        "language": language,
        "premise": premise,
        "style_guide": style_guide,
        "content": content,
    }
    emit(
        api().request("POST", "/v1/novels", body=body).json(), as_json=json, text=lambda d: d["id"]
    )


@app.command("list")
@operation("novels.list_novels")
def list_novels(
    cursor: Annotated[str | None, typer.Option(help="The previous page's next cursor.")] = None,
    limit: Annotated[int, typer.Option(min=1, max=200, help="Items per page.")] = 50,
    json: Json = False,
) -> None:
    """The novels this token can reach."""
    emit(api().get("/v1/novels", params={"cursor": cursor, "limit": limit}), as_json=json)


@app.command()
@operation("novels.get_novel")
def show(novel_id: str, json: Json = False) -> None:
    """A novel's brief and version."""
    emit(api().get(f"/v1/novels/{parse_id(novel_id)}"), as_json=json)


@app.command()
@operation("novels.patch_novel")
def edit(
    novel_id: str,
    title: Annotated[str | None, typer.Option(help="The novel's title.")] = None,
    premise: Annotated[str | None, typer.Option(help="What the novel is about.")] = None,
    style_guide: Annotated[str | None, typer.Option(help="Voice and style notes.")] = None,
    lane: Annotated[
        list[str] | None,
        typer.Option(help="Replace the allowed themes with these. Repeatable."),
    ] = None,
    if_match: Annotated[
        str | None, typer.Option(help="The version you read; default: current.")
    ] = None,
    json: Json = False,
) -> None:
    """Change the title, the brief or the allowed themes."""
    body: dict[str, object] = {
        k: v
        for k, v in {"title": title, "premise": premise, "style_guide": style_guide}.items()
        if v is not None
    }
    if lane is not None:
        current = api().get(f"/v1/novels/{parse_id(novel_id)}")["content"]
        body["content"] = {**current, "lanes": sorted(set(lane))}
    if not body:
        fail("Give at least one of --title, --premise, --style-guide, --lane.", INVALID)
    emit(
        api().write("PATCH", f"/v1/novels/{parse_id(novel_id)}", body, if_match=if_match),
        as_json=json,
    )


@app.command()
@operation("novels.delete_novel")
def delete(
    novel_id: str,
    yes: Annotated[bool, typer.Option("--yes", help="Do not ask.")] = False,
    json: Json = False,
) -> None:
    """Delete a novel and everything under it. This cannot be undone."""
    novel_id = parse_id(novel_id)
    if not yes and not typer.confirm(f"Delete novel {novel_id} and everything in it?"):
        raise typer.Exit(1)
    api().request("DELETE", f"/v1/novels/{novel_id}")
    emit({"deleted": novel_id}, as_json=json, text="deleted")


@app.command()
@operation("jobs.start_setup")
def setup(
    novel_id: str,
    brief: Annotated[str, typer.Option(help="What the novel is about.")],
    chapters: Annotated[int, typer.Option(min=1, max=40, help="Chapters to outline.")] = 3,
    scenes: Annotated[int, typer.Option(min=1, max=12, help="Scenes per chapter.")] = 3,
    gate_bible: Annotated[bool, typer.Option(help="Pause for approval after the bible.")] = False,
    gate_outline: Annotated[
        bool, typer.Option(help="Pause for approval after the outline.")
    ] = False,
    budget: Annotated[str | None, typer.Option(help="USD cap for this job.")] = None,
    idempotency_key: Key = None,
    json: Json = False,
) -> None:
    """Queue the setup job: story bible, then chapter outlines."""
    body = {
        "brief": brief,
        "chapters": chapters,
        "scenes_per_chapter": scenes,
        "gate_bible": gate_bible,
        "gate_outline": gate_outline,
        "budget_usd": money(budget),
    }
    start(parse_id(novel_id), "setup", body, idempotency_key, json)


@app.command()
@operation("jobs.start_generate")
def generate(
    novel_id: str,
    only: Annotated[str | None, typer.Option(help="Chapter numbers, like 1,2.")] = None,
    editor: Annotated[bool, typer.Option(help="Force the editor pass.")] = False,
    cowrite: Annotated[
        bool,
        typer.Option(
            help="Pause before each scene so you can direct it (edit its brief) or write it "
            "yourself; approve with `job approve JOB scene`."
        ),
    ] = False,
    gate: Annotated[
        list[str] | None,
        typer.Option(
            help="Pause after each `scene` or `chapter` for you to review or edit. Repeatable."
        ),
    ] = None,
    budget: Annotated[str | None, typer.Option(help="USD cap for this job.")] = None,
    idempotency_key: Key = None,
    json: Json = False,
) -> None:
    """Queue the generate job: write the scenes of the outlined chapters."""
    gates = gate or []
    if any(g not in {"scene", "chapter"} for g in gates):
        fail("--gate is scene or chapter.", INVALID)
    if cowrite and gates:
        fail("Use --cowrite or --gate, not both.", INVALID)
    mode = "cowrite" if cowrite else "gated" if gates else "autonomous"
    try:
        chapters = [int(c) for c in only.split(",")] if only else None
    except ValueError:
        fail("--only takes chapter numbers like 1,2.", INVALID)
    body = {
        "chapters": chapters,
        "force_editor": editor,
        "mode": mode,
        "gates": gates,
        "budget_usd": money(budget),
    }
    start(parse_id(novel_id), "generate", body, idempotency_key, json)


def money(value: str | None) -> str | None:
    if value is None:
        return None
    try:
        return str(Decimal(value))
    except InvalidOperation:
        fail(f"{value!r} is not an amount in USD.", INVALID)


def start(novel_id: str, kind: str, body: dict, key: str | None, json: bool) -> None:
    body = {k: v for k, v in body.items() if v is not None}
    headers = {"Idempotency-Key": key or f"cli-{uuid.uuid4()}"}
    job = (
        api()
        .request("POST", f"/v1/novels/{novel_id}/jobs/{kind}", body=body, headers=headers)
        .json()
    )
    emit(
        job,
        as_json=json,
        text=lambda d: f"{d['id']}\nqueued; follow it with: novelist job watch {d['id']}",
    )


@app.command()
@operation("jobs.list_jobs")
def jobs(
    novel_id: str,
    status: Annotated[str | None, typer.Option(help="Only jobs in this status.")] = None,
    cursor: Annotated[str | None, typer.Option(help="The previous page's next cursor.")] = None,
    limit: Annotated[int, typer.Option(min=1, max=200, help="Items per page.")] = 50,
    json: Json = False,
) -> None:
    """A novel's jobs, newest first."""
    params = {"status": status, "cursor": cursor, "limit": limit}
    emit(api().get(f"/v1/novels/{parse_id(novel_id)}/jobs", params=params), as_json=json)


@app.command()
@operation("usage.novel_usage")
def usage(novel_id: str, json: Json = False) -> None:
    """What the novel has spent: settled, in flight and unresolved."""
    emit(api().get(f"/v1/novels/{parse_id(novel_id)}/usage"), as_json=json)


@app.command()
@operation("usage.get_settings")
def settings(novel_id: str, json: Json = False) -> None:
    """The spending cap and the per-role model tiers."""
    emit(api().get(f"/v1/novels/{parse_id(novel_id)}/settings"), as_json=json)


@app.command("set")
@operation("usage.put_settings")
def set_settings(
    novel_id: str,
    budget: Annotated[str | None, typer.Option(help="USD cap, or `none` to remove it.")] = None,
    tier: Annotated[list[str] | None, typer.Option(help="role=tier, repeatable.")] = None,
    remove_tier: Annotated[
        list[str] | None, typer.Option(help="A role to put back on its default.")
    ] = None,
    if_match: Annotated[
        str | None, typer.Option(help="The version you read; default: the current one.")
    ] = None,
    json: Json = False,
) -> None:
    """Change the cap or the tiers; whatever you do not mention stays as it is."""
    path = f"/v1/novels/{parse_id(novel_id)}/settings"
    client = api()
    current = client.get(path)
    tiers = dict(current["role_tiers"])
    for pair in tier or []:
        role, _, name = pair.partition("=")
        if not name:
            fail(f"{pair!r} is not role=tier.", INVALID)
        tiers[role] = name
    for role in remove_tier or []:
        tiers.pop(role, None)
    cap = current["usd_budget"] if budget is None else (None if budget == "none" else money(budget))
    emit(
        client.write("PUT", path, {"usd_budget": cap, "role_tiers": tiers}, if_match=if_match),
        as_json=json,
    )


@app.command()
@operation("manuscript.get_outline")
def outline(novel_id: str, json: Json = False) -> None:
    """Chapters and their scenes, and which scenes have prose."""

    def text(data: dict) -> str:
        rows: list[str] = []
        for chapter in data["chapters"]:
            rows.append(f"{chapter['ordinal']}. {chapter['title']}  [{chapter['id']}]")
            rows.extend(
                f"   scene {s['ordinal']}  {'written' if s['revision_id'] else 'empty'}  "
                f"[{s['id']}]"
                for s in chapter["scenes"]
            )
        return "\n".join(rows)

    emit(api().get(f"/v1/novels/{parse_id(novel_id)}/outline"), as_json=json, text=text)


@app.command()
def export(
    novel_id: str,
    format: Annotated[str, typer.Option("--format", help="markdown, epub or docx.")] = "markdown",
    out: Annotated[
        Path | None,
        typer.Option(help="Write here. Without it, Markdown is printed; EPUB and DOCX need it."),
    ] = None,
) -> None:
    """Render the manuscript, wait for it and save it (`export start` plus `export download`)."""
    from novelist.cli.export import FORMATS, run_and_fetch

    if format not in FORMATS:
        fail(f"--format is one of {', '.join(FORMATS)}.", INVALID)
    if out is None and format != "markdown":
        fail("EPUB and DOCX are binary files: give --out FILE.", INVALID)
    _, data = run_and_fetch(parse_id(novel_id), format)
    if out is None:
        typer.echo(data.decode("utf-8"))
    else:
        out.write_bytes(data)
        typer.echo(f"wrote {out}")
