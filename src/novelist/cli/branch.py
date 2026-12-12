"""Branches: fork a novel at any scene and take the story somewhere else."""

from __future__ import annotations

from typing import Annotated

import typer

from novelist.cli.client import Json, api, emit, operation, parse_id

app = typer.Typer(
    help="Fork a novel at any scene. Use `--branch NAME` on any command to work on a branch.",
    no_args_is_help=True,
)


def _row(b: dict) -> str:
    where = (
        f"forked from {b['parent']} after scene {b['forked_at_scene']}" if b["parent"] else "main"
    )
    return f"{b['name']}  {b['scenes_with_prose']} scenes written  {where}"


@app.command("list")
@operation("branches.list_branches")
def list_branches(novel_id: str, json: Json = False) -> None:
    """A novel's branches, oldest first."""
    emit(
        api().get(f"/v1/novels/{parse_id(novel_id)}/branches"),
        as_json=json,
        text=lambda d: "\n".join(_row(b) for b in d["items"]),
    )


@app.command("show")
@operation("branches.get_branch")
def show(novel_id: str, name: str, json: Json = False) -> None:
    """One branch."""
    emit(api().get(f"/v1/novels/{parse_id(novel_id)}/branches/{name}"), as_json=json, text=_row)


@app.command("fork")
@operation("branches.fork_branch")
def fork(
    novel_id: str,
    name: Annotated[str, typer.Argument(help="The new branch's name.")],
    from_branch: Annotated[
        str | None, typer.Option("--from", help="The branch to fork. Default: main.")
    ] = None,
    at_scene: Annotated[
        int | None,
        typer.Option(
            "--at-scene",
            min=0,
            help="Keep scenes up to and including this one, counting from 1. Default: all.",
        ),
    ] = None,
    json: Json = False,
) -> None:
    """Fork a branch. Then `generate` on it to write the scenes after the fork differently."""
    body = {"name": name, "from_branch": from_branch, "at_scene": at_scene}
    emit(
        api().request("POST", f"/v1/novels/{parse_id(novel_id)}/branches", body=body).json(),
        as_json=json,
        text=_row,
    )
