"""The outline and the prose: chapters, scenes, text, revisions and diffs."""

from __future__ import annotations

from pathlib import Path
from typing import Annotated

import typer

from novelist.cli.client import Json, api, emit, fail, operation, parse_id, read_text_arg
from novelist.cli.common import INVALID

chapter = typer.Typer(help="Chapters.", no_args_is_help=True)
scene = typer.Typer(help="Scenes.", no_args_is_help=True)
text = typer.Typer(help="A scene's prose.", no_args_is_help=True)
revision = typer.Typer(help="A scene's revisions.", no_args_is_help=True)
IfMatch = Annotated[str | None, typer.Option(help="The version you read; default: current.")]


def base(novel_id: str) -> str:
    return f"/v1/novels/{parse_id(novel_id)}"


@chapter.command("add")
@operation("manuscript.create_chapter")
def add_chapter(
    novel_id: str,
    title: Annotated[str, typer.Option(help="The chapter's title.")] = "",
    outline: Annotated[str, typer.Option(help="What happens in the chapter.")] = "",
    json: Json = False,
) -> None:
    """Add a chapter at the end and print its id."""
    result = (
        api()
        .request("POST", f"{base(novel_id)}/chapters", body={"title": title, "outline": outline})
        .json()
    )
    emit(result, as_json=json, text=lambda d: d["id"])


@chapter.command("show")
@operation("manuscript.get_chapter")
def show_chapter(novel_id: str, chapter_id: str, json: Json = False) -> None:
    """A chapter and its scenes."""
    emit(api().get(f"{base(novel_id)}/chapters/{parse_id(chapter_id)}"), as_json=json)


@chapter.command("edit")
@operation("manuscript.patch_chapter")
def edit_chapter(
    novel_id: str,
    chapter_id: str,
    title: Annotated[str | None, typer.Option(help="The chapter's title.")] = None,
    outline: Annotated[str | None, typer.Option(help="What happens in the chapter.")] = None,
    if_match: IfMatch = None,
    json: Json = False,
) -> None:
    """Change a chapter's title or outline."""
    body = {k: v for k, v in {"title": title, "outline": outline}.items() if v is not None}
    if not body:
        fail("Give --title or --outline.", INVALID)
    path = f"{base(novel_id)}/chapters/{parse_id(chapter_id)}"
    emit(api().write("PATCH", path, body, if_match=if_match), as_json=json)


@scene.command("add")
@operation("manuscript.create_scene")
def add_scene(
    novel_id: str,
    chapter_id: str,
    brief: Annotated[str, typer.Option(help="What happens in it.")] = "",
    heat: Annotated[
        int | None, typer.Option(min=0, max=4, help="How much it shows, 0 (none) to 4 (the peak).")
    ] = None,
    json: Json = False,
) -> None:
    """Add a scene at the end of the last chapter and print its id."""
    path = f"{base(novel_id)}/chapters/{parse_id(chapter_id)}/scenes"
    emit(
        api().request("POST", path, body={"brief": brief, "heat": heat}).json(),
        as_json=json,
        text=lambda d: d["id"],
    )


@scene.command("show")
@operation("manuscript.get_scene")
def show_scene(novel_id: str, scene_id: str, json: Json = False) -> None:
    """A scene's brief and head revision."""
    emit(api().get(f"{base(novel_id)}/scenes/{parse_id(scene_id)}"), as_json=json)


@scene.command("edit")
@operation("manuscript.patch_scene")
def edit_scene(
    novel_id: str,
    scene_id: str,
    brief: Annotated[str | None, typer.Option(help="What happens in it.")] = None,
    heat: Annotated[
        int | None, typer.Option(min=0, max=4, help="How much it shows, 0 (none) to 4 (the peak).")
    ] = None,
    clear_heat: Annotated[
        bool, typer.Option("--clear-heat", help="Remove the planned heat.")
    ] = False,
    if_match: IfMatch = None,
    json: Json = False,
) -> None:
    """Change a scene's brief or its planned heat."""
    body: dict[str, object] = {}
    if brief is not None:
        body["brief"] = brief
    if heat is not None and clear_heat:
        fail("Give --heat or --clear-heat, not both.", INVALID)
    if heat is not None:
        body["heat"] = heat
    if clear_heat:
        body["heat"] = None
    if not body:
        fail("Give at least one of --brief, --heat, --clear-heat.", INVALID)
    path = f"{base(novel_id)}/scenes/{parse_id(scene_id)}"
    emit(api().write("PATCH", path, body, if_match=if_match), as_json=json)


@text.command("show")
@operation("manuscript.get_text")
def show_text(novel_id: str, scene_id: str, json: Json = False) -> None:
    """A scene's current prose."""
    emit(
        api().get(f"{base(novel_id)}/scenes/{parse_id(scene_id)}/text"),
        as_json=json,
        text=lambda d: d["text"],
    )


@text.command("write")
@operation("manuscript.put_text")
def write_text(
    novel_id: str,
    scene_id: str,
    file: Annotated[Path | None, typer.Option(help="The prose; - for standard input.")] = None,
    if_match: Annotated[
        str | None, typer.Option(help="The revision you read; `none` if there is no prose yet.")
    ] = None,
    json: Json = False,
) -> None:
    """Write a scene's prose as a new revision."""
    path = f"{base(novel_id)}/scenes/{parse_id(scene_id)}/text"
    emit(
        api().write("PUT", path, {"text": read_text_arg(file)}, if_match=if_match),
        as_json=json,
        text=lambda d: d["id"],
    )


@revision.command("list")
@operation("manuscript.list_revisions")
def list_revisions(
    novel_id: str,
    scene_id: str,
    cursor: Annotated[str | None, typer.Option(help="The previous page's next cursor.")] = None,
    limit: Annotated[int, typer.Option(min=1, max=200, help="Items per page.")] = 50,
    json: Json = False,
) -> None:
    """A scene's revisions, oldest first."""
    params = {"cursor": cursor, "limit": limit}
    emit(
        api().get(f"{base(novel_id)}/scenes/{parse_id(scene_id)}/revisions", params=params),
        as_json=json,
    )


@revision.command("show")
@operation("manuscript.get_revision")
def show_revision(novel_id: str, scene_id: str, revision_id: str, json: Json = False) -> None:
    """One revision with its prose."""
    path = f"{base(novel_id)}/scenes/{parse_id(scene_id)}/revisions/{parse_id(revision_id)}"
    emit(api().get(path), as_json=json, text=lambda d: d["text"])


@revision.command("diff")
@operation("manuscript.get_diff")
def diff_revision(
    novel_id: str,
    scene_id: str,
    revision_id: str,
    against: Annotated[
        str | None, typer.Option(help="Another revision. Default: its parent.")
    ] = None,
    json: Json = False,
) -> None:
    """What changed in a revision, by paragraph."""
    path = f"{base(novel_id)}/scenes/{parse_id(scene_id)}/revisions/{parse_id(revision_id)}/diff"
    params = {"against": parse_id(against) if against else None}

    def render(d: dict) -> str:
        marks = {"insert": "+", "delete": "-", "replace": "~", "equal": " "}
        rows = [f"+{d['words_added']} words, -{d['words_removed']} words"]
        for change in d["changes"]:
            rows += [f"- {p}" for p in change["before"] if change["op"] != "equal"]
            rows += [
                f"{marks[change['op']].replace('~', '+')} {p}"
                for p in change["after"]
                if change["op"] != "equal"
            ]
        return "\n".join(rows)

    emit(api().get(path, params=params), as_json=json, text=render)


@scene.command("revise")
@operation("jobs.start_revise")
def revise_scene(
    novel_id: str,
    scene_id: str,
    budget: Annotated[str | None, typer.Option(help="USD cap for this job.")] = None,
    idempotency_key: Annotated[
        str | None, typer.Option(help="Makes a retry safe. Default: a fresh key for this run.")
    ] = None,
    json: Json = False,
) -> None:
    """Read a scene a person changed, and bring canon in line with it.

    Run it after `text write`: it retracts the facts the earlier text established, records what the
    new text establishes, and re-indexes the prose for recall. It never rewrites your words.
    """
    import uuid

    from novelist.cli.novel import money

    body = {"budget_usd": money(budget)}
    headers = {"Idempotency-Key": idempotency_key or f"cli-{uuid.uuid4()}"}
    path = f"{base(novel_id)}/scenes/{parse_id(scene_id)}/revise"
    job = (
        api()
        .request("POST", path, body={k: v for k, v in body.items() if v}, headers=headers)
        .json()
    )
    emit(
        job,
        as_json=json,
        text=lambda d: f"{d['id']}\nqueued; follow it with: novelist job watch {d['id']}",
    )
