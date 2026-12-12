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


@app.command("show")
@operation("canon.get_assertion")
def show(novel_id: str, assertion_id: str, json: Json = False) -> None:
    """One assertion, with its evidence."""
    emit(api().get(f"/v1/novels/{parse_id(novel_id)}/canon/{parse_id(assertion_id)}"), as_json=json)


@app.command("add")
@operation("canon.add_assertion")
def add(
    novel_id: str,
    subject: Annotated[str, typer.Option(help="The entity it is about (an id).")],
    predicate: Annotated[str, typer.Option(help="What is said of it, in lower snake case.")],
    object_entity: Annotated[
        str | None, typer.Option(help="The entity it points to (an id).")
    ] = None,
    value: Annotated[
        str | None, typer.Option(help="A literal value, if it points to no entity.")
    ] = None,
    kind: Annotated[str, typer.Option(help="fact, belief, plan, rule or foreshadow.")] = "fact",
    valid_from: Annotated[int, typer.Option(min=0, help="The scene it starts to hold at.")] = 0,
    valid_to: Annotated[
        int | None, typer.Option(min=1, help="The scene it stops holding at.")
    ] = None,
    known_to: Annotated[
        list[str] | None, typer.Option(help="A character who knows it (an id). Repeatable.")
    ] = None,
    json: Json = False,
) -> None:
    """State a fact the story must keep to."""
    body = {
        "subject": parse_id(subject),
        "predicate": predicate,
        "object_entity": parse_id(object_entity) if object_entity else None,
        "object_value": value,
        "kind": kind,
        "valid_from": valid_from,
        "valid_to": valid_to,
        "known_to": [parse_id(k) for k in known_to] if known_to else None,
    }
    result = api().request("POST", f"/v1/novels/{parse_id(novel_id)}/canon", body=body).json()
    emit(result, as_json=json, text=lambda d: d["id"])


@app.command("close")
@operation("canon.close_assertion")
def close(
    novel_id: str,
    assertion_id: str,
    at: Annotated[int, typer.Option(min=1, help="The scene it stops holding at (exclusive).")],
    json: Json = False,
) -> None:
    """Say a fact stops holding at a scene."""
    path = f"/v1/novels/{parse_id(novel_id)}/canon/{parse_id(assertion_id)}/close"
    emit(api().request("POST", path, body={"at": at}).json(), as_json=json)


@app.command("retract")
@operation("canon.retract_assertion")
def retract(novel_id: str, assertion_id: str, json: Json = False) -> None:
    """Take back a fact that was wrong."""
    api().request("DELETE", f"/v1/novels/{parse_id(novel_id)}/canon/{parse_id(assertion_id)}")
    emit({"retracted": assertion_id}, as_json=json, text="retracted")
