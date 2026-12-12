"""Impact: scenes an edit may have left out of step."""

from __future__ import annotations

import typer

from novelist.cli.client import Json, api, emit, operation, parse_id

app = typer.Typer(help="Scenes an edit may have left out of step.", no_args_is_help=True)


def _render(data: dict) -> str:
    if not data["scenes"]:
        return "nothing is out of step"
    rows = []
    for scene in data["scenes"]:
        why = ", ".join(
            f"{r['entity_name'] or r['entity_id']}"
            + (
                f" ({r['predicate']} changed)"
                if r["kind"] == "changed_fact"
                else f" ({r['predicate']} changed, named)"
            )
            for r in scene["reasons"]
        )
        causes = ", ".join(str(c["ordinal"]) for c in scene["caused_by"])
        rows.append(
            f"scene {scene['ordinal']}  {scene['scene_id']}  because {why}; edit at {causes}"
        )
    return "\n".join(rows)


@app.command("list")
@operation("impact.get_impact")
def list_impact(novel_id: str, json: Json = False) -> None:
    """The scenes an edit may have left out of step, and why."""
    emit(api().get(f"/v1/novels/{parse_id(novel_id)}/impact"), as_json=json, text=_render)


@app.command("dismiss")
@operation("impact.dismiss")
def dismiss(novel_id: str, scene_id: str, json: Json = False) -> None:
    """Say a scene was looked at and is fine as it is."""
    api().request("DELETE", f"/v1/novels/{parse_id(novel_id)}/impact/{parse_id(scene_id)}")
    emit({"dismissed": scene_id}, as_json=json, text="dismissed")
