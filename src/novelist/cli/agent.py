"""The agent workspace from the command line, for an LLM agent that has a shell but not MCP.

An agent asks for a role's task and context, does the role itself, and sends back its answer as
JSON. The server checks everything it sends (ADR 0013). Every command prints JSON with ``--json``,
which is what an agent should use.
"""

from __future__ import annotations

import json as jsonlib
from pathlib import Path
from typing import Annotated, Any

import typer

from novelist.cli.client import Json, api, emit, fail, operation, parse_id, read_text_arg
from novelist.cli.common import INVALID

app = typer.Typer(
    help="Do the roles of Novelist's own agents yourself, with its memory and checks.",
    no_args_is_help=True,
)
File = Annotated[Path | None, typer.Option(help="The answer as JSON; - for standard input.")]


def base(novel_id: str) -> str:
    return f"/v1/novels/{parse_id(novel_id)}"


def scene_base(novel_id: str, scene_id: str) -> str:
    return f"{base(novel_id)}/scenes/{parse_id(scene_id)}/agent"


def document(file: Path | None) -> Any:
    try:
        return jsonlib.loads(read_text_arg(file))
    except ValueError:
        fail("The input is not valid JSON.", INVALID)


@app.command("playbook")
@operation("agent.get_playbook")
def playbook(
    novel_id: str,
    role: Annotated[
        str,
        typer.Option(
            help="architect, outliner, planner, novelist, extractor, validator, impact_checker, "
            "summarizer or editor."
        ),
    ],
    chapters: Annotated[int, typer.Option(min=1, max=200, help="For the outliner.")] = 10,
    scenes_per_chapter: Annotated[int, typer.Option(min=1, max=50, help="For the outliner.")] = 3,
    json: Json = False,
) -> None:
    """A role's instructions, genre guidance, output schema and, for two roles, its task."""
    params = {"role": role, "chapters": chapters, "scenes_per_chapter": scenes_per_chapter}
    emit(api().get(f"{base(novel_id)}/agent/playbook", params=params), as_json=json)


@app.command("bible")
@operation("agent.submit_bible")
def bible(novel_id: str, file: File = None, json: Json = False) -> None:
    """Store the story bible you wrote (the architect's answer)."""
    body = document(file)
    emit(api().request("POST", f"{base(novel_id)}/agent/bible", body=body).json(), as_json=json)


@app.command("outline")
@operation("agent.submit_outline")
def outline(novel_id: str, file: File = None, json: Json = False) -> None:
    """Create the chapters and scenes you outlined (the outliner's answer)."""
    body = document(file)
    emit(api().request("POST", f"{base(novel_id)}/agent/outline", body=body).json(), as_json=json)


@app.command("brief")
@operation("agent.get_scene_brief")
def brief(novel_id: str, scene_id: str, json: Json = False) -> None:
    """What the planner is told about a scene, and its task."""
    emit(api().get(f"{scene_base(novel_id, scene_id)}/brief"), as_json=json)


@app.command("context")
@operation("agent.build_context")
def context(novel_id: str, scene_id: str, file: File = None, json: Json = False) -> None:
    """Send your scene plan; get the built context and the task for drafting the scene."""
    body = document(file)
    emit(
        api().request("POST", f"{scene_base(novel_id, scene_id)}/context", body=body).json(),
        as_json=json,
    )


@app.command("check")
@operation("agent.check_scene")
def check(novel_id: str, scene_id: str, file: File = None, json: Json = False) -> None:
    """Check a scene's prose and what you read from it, without saving anything."""
    body = document(file)
    emit(
        api().request("POST", f"{scene_base(novel_id, scene_id)}/check", body=body).json(),
        as_json=json,
    )


@app.command("commit")
@operation("agent.commit_scene")
def commit(
    novel_id: str,
    scene_id: str,
    file: File = None,
    if_match: Annotated[
        str | None,
        typer.Option(help="The revision you built on; `none` if there is none. Default: current."),
    ] = None,
    accept_unresolved: Annotated[
        int, typer.Option(min=0, max=100, help="Commit with up to this many unresolved problems.")
    ] = 0,
    json: Json = False,
) -> None:
    """Publish a scene's prose and the facts it establishes."""
    body = document(file)
    path = f"/v1/novels/{parse_id(novel_id)}/scenes/{parse_id(scene_id)}"
    tag = if_match or api().etag_of(f"{path}/text")
    emit(
        api()
        .request(
            "POST",
            f"{path}/agent/commit",
            body=body,
            params={"accept_unresolved": accept_unresolved},
            headers={"If-Match": f'"{tag.strip(chr(34))}"'},
        )
        .json(),
        as_json=json,
    )


@app.command("repair-brief")
@operation("agent.get_repair_brief")
def repair_brief(novel_id: str, scene_id: str, json: Json = False) -> None:
    """What changed under a stale scene, and the task to repair it."""
    emit(api().get(f"{scene_base(novel_id, scene_id)}/repair-brief"), as_json=json)


@app.command("summary")
@operation("agent.put_chapter_summary")
def summary(
    novel_id: str,
    chapter_id: str,
    file: Annotated[
        Path | None, typer.Option(help="The summary text; - for standard input.")
    ] = None,
    json: Json = False,
) -> None:
    """Save the summary of a finished chapter (the summarizer's answer)."""
    path = f"{base(novel_id)}/chapters/{parse_id(chapter_id)}/agent/summary"
    body = {"summary": read_text_arg(file).strip()}
    emit(api().request("PUT", path, body=body).json(), as_json=json)


@app.command("recall")
@operation("agent.recall_passages")
def recall(
    novel_id: str,
    query: Annotated[str, typer.Argument(help="What to look for.")],
    before: Annotated[
        int | None, typer.Option(min=0, help="Only scenes with an ordinal before this one.")
    ] = None,
    limit: Annotated[int, typer.Option(min=1, max=50, help="How many passages.")] = 8,
    json: Json = False,
) -> None:
    """Earlier passages that bear on a question."""
    params = {"q": query, "before": before, "limit": limit}
    emit(api().get(f"{base(novel_id)}/agent/recall", params=params), as_json=json)
