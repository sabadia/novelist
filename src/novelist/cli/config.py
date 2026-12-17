"""The model configuration and the system limits over the API (an owner token)."""

from __future__ import annotations

import json as jsonlib
from pathlib import Path
from typing import Annotated

import typer

from novelist.cli.client import Json, api, emit, fail, operation, read_text_arg
from novelist.cli.common import INVALID

app = typer.Typer(
    help="The model configuration kept in the database (owner token).", no_args_is_help=True
)
limits = typer.Typer(
    help="Limits the API applies to every caller (owner token).", no_args_is_help=True
)

File = Annotated[
    Path | None,
    typer.Option("--file", help="A JSON file, or - for standard input."),
]
IfMatch = Annotated[str | None, typer.Option(help="The version you read; default: current.")]


def _issues(data: dict) -> str:
    lines = [
        f"{i['severity'].upper():<7} {i['code']}  {i['path']}  {i['message']}"
        for i in data["issues"]
    ]
    return "\n".join([*lines, "ok" if data["ok"] else "NOT OK: there are errors"])


def _json_from(file: Path | None) -> dict:
    try:
        body = jsonlib.loads(read_text_arg(file))
    except jsonlib.JSONDecodeError:
        fail("That is not valid JSON.", INVALID)
    if not isinstance(body, dict):
        fail("Expected a JSON object.", INVALID)
    return body


@app.command("show")
@operation("admin.get_models_config")
def show(json: Json = False) -> None:
    """The saved model configuration, and where the worker's models come from."""
    emit(
        api().get("/v1/admin/models"),
        as_json=json,
        text=lambda d: (
            f"source: {d['source']}, version {d['version']}"
            + ("\n" + jsonlib.dumps(d["models"], indent=2) if d["models"] else "")
        ),
    )


@app.command("set")
@operation("admin.put_models_config")
def set_(file: File = None, if_match: IfMatch = None, json: Json = False) -> None:
    """Save the model configuration from a JSON file; one that cannot work is refused."""
    body = _json_from(file)
    emit(
        api().write("PUT", "/v1/admin/models", body, if_match=if_match), as_json=json, text="saved"
    )


@app.command("reset")
@operation("admin.delete_models_config")
def reset(json: Json = False) -> None:
    """Forget the saved configuration; the worker goes back to the models file."""
    api().request("DELETE", "/v1/admin/models")
    emit({"reset": True}, as_json=json, text="reset")


@app.command("check")
@operation("admin.validate_config")
def check(file: File = None, json: Json = False) -> None:
    """Check a configuration (--file) or the saved one; nothing is saved or sent to a provider."""
    body = {"models": _json_from(file)} if file is not None else {}
    emit(
        api().request("POST", "/v1/admin/config/validate", body=body).json(),
        as_json=json,
        text=_issues,
    )


@app.command("import")
@operation("admin.import_models")
def import_(
    overwrite: Annotated[
        bool, typer.Option("--overwrite", help="Replace a saved configuration.")
    ] = False,
    json: Json = False,
) -> None:
    """Bring the server's models file into the database, with the keys its variables hold."""
    emit(
        api().request("POST", "/v1/admin/models/import", body={"overwrite": overwrite}).json(),
        as_json=json,
        text=lambda d: (
            f"{d['connections_created']} connection(s) created, {d['connections_reused']} reused, "
            f"{d['keys_stored']} key(s) stored" + "".join(f"\n{n}" for n in d["notes"])
        ),
    )


@limits.command("show")
@operation("admin.get_system")
def limits_show(json: Json = False) -> None:
    """The rate limits."""
    emit(
        api().get("/v1/admin/system"),
        as_json=json,
        text=lambda d: (
            f"{d['settings']['rate_limit_per_minute']} requests a minute, "
            f"{d['settings']['auth_failures_per_minute']} failed sign-ins a minute ({d['source']})"
        ),
    )


@limits.command("set")
@operation("admin.put_system")
def limits_set(
    requests_per_minute: Annotated[
        int | None, typer.Option(min=0, help="Requests per caller per minute; 0 for no limit.")
    ] = None,
    failed_sign_ins_per_minute: Annotated[
        int | None, typer.Option(min=0, help="Failed sign-ins per address per minute; 0 for none.")
    ] = None,
    if_match: IfMatch = None,
    json: Json = False,
) -> None:
    """Change the rate limits; what you leave out stays as it is."""
    if requests_per_minute is None and failed_sign_ins_per_minute is None:
        fail("Give --requests-per-minute or --failed-sign-ins-per-minute.", INVALID)
    current = api().get("/v1/admin/system")["settings"]
    body = {
        "rate_limit_per_minute": current["rate_limit_per_minute"]
        if requests_per_minute is None
        else requests_per_minute,
        "auth_failures_per_minute": current["auth_failures_per_minute"]
        if failed_sign_ins_per_minute is None
        else failed_sign_ins_per_minute,
    }
    emit(
        api().write("PUT", "/v1/admin/system", body, if_match=if_match), as_json=json, text="saved"
    )
