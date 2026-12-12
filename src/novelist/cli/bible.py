"""The story bible: entities, world rules and arcs."""

from __future__ import annotations

import sys
from pathlib import Path
from typing import Annotated

import typer

from novelist.cli.client import Json, api, emit, fail, operation, parse_id
from novelist.cli.common import INVALID

entity = typer.Typer(help="Characters, locations, items and groups.", no_args_is_help=True)
rules = typer.Typer(help="The world's rules.", no_args_is_help=True)
arcs = typer.Typer(help="The novel's arcs.", no_args_is_help=True)
IfMatch = Annotated[str | None, typer.Option(help="The version you read; default: current.")]


@entity.command("add")
@operation("bible.create_entity")
def add(
    novel_id: str,
    kind: Annotated[str, typer.Option(help="character, location, item or group.")],
    name: Annotated[str, typer.Option(help="The entity's name.")],
    alias: Annotated[list[str] | None, typer.Option(help="Another name. Repeatable.")] = None,
    description: Annotated[str, typer.Option(help="A description.")] = "",
    json: Json = False,
) -> None:
    """Add an entity and print its id."""
    body = {"kind": kind, "name": name, "aliases": alias or [], "description": description}
    result = api().request("POST", f"/v1/novels/{parse_id(novel_id)}/entities", body=body).json()
    emit(result, as_json=json, text=lambda d: d["id"])


@entity.command("list")
@operation("bible.list_entities")
def list_entities(
    novel_id: str,
    kind: Annotated[str | None, typer.Option(help="character, location, item or group.")] = None,
    cursor: Annotated[str | None, typer.Option(help="The previous page's next cursor.")] = None,
    limit: Annotated[int, typer.Option(min=1, max=200, help="Items per page.")] = 50,
    json: Json = False,
) -> None:
    """The novel's entities."""
    params = {"kind": kind, "cursor": cursor, "limit": limit}
    emit(api().get(f"/v1/novels/{parse_id(novel_id)}/entities", params=params), as_json=json)


@entity.command("show")
@operation("bible.get_entity")
def show(novel_id: str, entity_id: str, json: Json = False) -> None:
    """One entity."""
    emit(api().get(f"/v1/novels/{parse_id(novel_id)}/entities/{parse_id(entity_id)}"), as_json=json)


@entity.command("edit")
@operation("bible.patch_entity")
def edit(
    novel_id: str,
    entity_id: str,
    name: Annotated[str | None, typer.Option(help="The entity's name.")] = None,
    alias: Annotated[
        list[str] | None, typer.Option(help="Replaces the aliases. Repeatable.")
    ] = None,
    description: Annotated[str | None, typer.Option(help="A description.")] = None,
    if_match: IfMatch = None,
    json: Json = False,
) -> None:
    """Change an entity."""
    body = {
        k: v
        for k, v in {"name": name, "aliases": alias, "description": description}.items()
        if v is not None
    }
    if not body:
        fail("Give at least one of --name, --alias, --description.", INVALID)
    path = f"/v1/novels/{parse_id(novel_id)}/entities/{parse_id(entity_id)}"
    emit(api().write("PATCH", path, body, if_match=if_match), as_json=json)


@entity.command("delete")
@operation("bible.delete_entity")
def delete(novel_id: str, entity_id: str, if_match: IfMatch = None, json: Json = False) -> None:
    """Delete an entity canon no longer uses."""
    path = f"/v1/novels/{parse_id(novel_id)}/entities/{parse_id(entity_id)}"
    api().write("DELETE", path, if_match=if_match)
    emit({"deleted": entity_id}, as_json=json, text="deleted")


def items_from(item: list[str] | None, file: Path | None, clear: bool) -> list[str]:
    if clear:
        return []
    found = list(item or [])
    if file is not None:
        text = sys.stdin.read() if str(file) == "-" else Path(file).read_text(encoding="utf-8")
        found += [line.strip() for line in text.splitlines() if line.strip()]
    if not found:
        fail("Give --item, --file, or --clear.", INVALID)
    return found


def list_group(group: typer.Typer, name: str, get_op: str, put_op: str) -> None:
    @group.command("show", help=f"The novel's {name}.")
    @operation(get_op)
    def show_items(novel_id: str, json: Json = False) -> None:
        emit(
            api().get(f"/v1/novels/{parse_id(novel_id)}/{name}"),
            as_json=json,
            text=lambda d: "\n".join(d["items"]),
        )

    @group.command("set", help=f"Replace the novel's {name}.")
    @operation(put_op)
    def set_items(
        novel_id: str,
        item: Annotated[list[str] | None, typer.Option(help="One entry. Repeatable.")] = None,
        file: Annotated[
            Path | None, typer.Option(help="One entry per line; - for standard input.")
        ] = None,
        clear: Annotated[bool, typer.Option(help="Remove them all.")] = False,
        if_match: IfMatch = None,
        json: Json = False,
    ) -> None:
        path = f"/v1/novels/{parse_id(novel_id)}/{name}"
        emit(
            api().write("PUT", path, {"items": items_from(item, file, clear)}, if_match=if_match),
            as_json=json,
        )


list_group(rules, "rules", "bible.get_rules", "bible.put_rules")
list_group(arcs, "arcs", "bible.get_arcs", "bible.put_arcs")
