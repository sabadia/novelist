"""Canon: search what the story has established."""

from __future__ import annotations

from typing import Annotated

import typer

from novelist.cli.client import Json, api, emit, operation, parse_id

app = typer.Typer(help="Search what the story has established.", no_args_is_help=True)


@app.command("search")
@operation("canon.search_canon")
def search(
    novel_id: str,
    text: Annotated[str | None, typer.Option(help="In the predicate or value.")] = None,
    subject: Annotated[str | None, typer.Option(help="An entity id.")] = None,
    predicate: Annotated[
        str | None, typer.Option(help="Only this predicate, for example `injury`.")
    ] = None,
    kind: Annotated[
        str | None, typer.Option(help="fact, belief, plan, rule or foreshadow.")
    ] = None,
    status: Annotated[str | None, typer.Option(help="active, stale or retracted.")] = None,
    origin: Annotated[
        str | None,
        typer.Option(help="extracted (read from prose) or author (stated by the author)."),
    ] = None,
    as_of: Annotated[int | None, typer.Option(min=0, help="Only what holds at this scene.")] = None,
    after: Annotated[int | None, typer.Option(min=0, help="The last position seen.")] = None,
    limit: Annotated[int, typer.Option(min=1, max=200, help="Items per page.")] = 50,
    json: Json = False,
) -> None:
    """Assertions matching every filter you give."""
    params = {
        "text": text, "subject": subject, "predicate": predicate, "kind": kind, "status": status,
        "origin": origin, "as_of": as_of, "after": after, "limit": limit,
    }  # fmt: skip

    def render(data: dict) -> str:
        rows = [
            f"{a['subject_name'] or a['subject']}  {a['predicate']}  "
            f"{a['object_name'] or a['object_value'] or ''}  "
            f"[{a['kind']} {a['valid_from']}-{a['valid_to'] or ''}]"
            for a in data["items"]
        ]
        if data["next_after"] is not None:
            rows.append(f"-- more: --after {data['next_after']}")
        return "\n".join(rows)

    emit(
        api().get(f"/v1/novels/{parse_id(novel_id)}/canon", params=params),
        as_json=json,
        text=render,
    )
