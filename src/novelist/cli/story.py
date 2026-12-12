"""Plot threads and foreshadowing: things the author plants and later pays off."""

from __future__ import annotations

from typing import Annotated

import typer

from novelist.cli.client import Json, api, emit, operation, parse_id

thread = typer.Typer(help="Plot threads.", no_args_is_help=True)
foreshadow = typer.Typer(
    help="Foreshadowing: what is planted and must pay off.", no_args_is_help=True
)


def item_group(group: typer.Typer, path: str, predicate: str) -> None:
    @group.command("add")
    @operation(f"story.create_{predicate}")
    def add(
        novel_id: str,
        text: Annotated[str, typer.Option(help="What it is.")],
        opens_at: Annotated[int, typer.Option(min=0, help="The scene it starts holding at.")] = 0,
        json: Json = False,
    ) -> None:
        """Add one and print its id."""
        body = {"text": text, "opens_at": opens_at}
        result = api().request("POST", f"/v1/novels/{parse_id(novel_id)}/{path}", body=body).json()
        emit(result, as_json=json, text=lambda d: d["id"])

    @group.command("list")
    @operation(f"story.list_{predicate}")
    def list_items(
        novel_id: str,
        state: Annotated[str, typer.Option(help="open, resolved or all.")] = "all",
        cursor: Annotated[int | None, typer.Option(help="The last position seen.")] = None,
        limit: Annotated[int, typer.Option(min=1, max=200, help="Items per page.")] = 50,
        json: Json = False,
    ) -> None:
        """List them."""
        params = {"state": state, "cursor": cursor, "limit": limit}
        emit(api().get(f"/v1/novels/{parse_id(novel_id)}/{path}", params=params), as_json=json)

    @group.command("resolve")
    @operation(f"story.resolve_{predicate}")
    def resolve(
        novel_id: str,
        item_id: str,
        at: Annotated[int, typer.Option(min=1, help="The scene it stops holding at.")],
        json: Json = False,
    ) -> None:
        """Resolve one at a scene."""
        url = f"/v1/novels/{parse_id(novel_id)}/{path}/{parse_id(item_id)}/resolve"
        emit(api().request("POST", url, body={"at": at}).json(), as_json=json)

    @group.command("delete")
    @operation(f"story.delete_{predicate}")
    def delete(novel_id: str, item_id: str, json: Json = False) -> None:
        """Remove one that was a mistake."""
        api().request("DELETE", f"/v1/novels/{parse_id(novel_id)}/{path}/{parse_id(item_id)}")
        emit({"deleted": item_id}, as_json=json, text="deleted")


item_group(thread, "threads", "thread")
item_group(foreshadow, "foreshadowing", "foreshadow")
