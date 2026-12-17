"""Provider connections and the audit trail over the API (an owner token).

A key is never a command-line argument, which would show in the process list and in shell history:
give it in an environment variable (`--from-env NAME`), on standard input (`--stdin`), or type it
when asked.
"""

from __future__ import annotations

import os
import sys
from typing import Annotated

import typer

from novelist.cli.client import Json, api, emit, fail, operation, parse_id
from novelist.cli.common import INVALID

app = typer.Typer(help="Provider connections for the models (owner token).", no_args_is_help=True)

FromEnv = Annotated[
    str | None,
    typer.Option(help="Read the key from this environment variable."),
]
Stdin = Annotated[bool, typer.Option("--stdin", help="Read the key from standard input.")]
IfMatch = Annotated[str | None, typer.Option(help="The version you read; default: current.")]


def _line(p: dict) -> str:
    key = (
        f"key ...{p['key_last4']}"
        if p["key_last4"]
        else ("key stored" if p["has_key"] else "no key")
    )
    if p["key_readable"] is False:
        key += " (UNREADABLE: enter it again)"
    return f"{p['id']}  {p['name']}  {p['provider']}  {p['base_url'] or '-'}  {key}"


def _read_key(from_env: str | None, stdin: bool, *, required: bool) -> str | None:
    """The key from the place the person named; ``None`` when none was asked for."""
    if from_env and stdin:
        fail("Give --from-env or --stdin, not both.", INVALID)
    if from_env:
        value = os.environ.get(from_env, "")
        if not value:
            fail(f"The environment variable {from_env} is not set.", INVALID)
        return value
    if stdin:
        value = sys.stdin.read().strip()
        if not value:
            fail("Standard input held no key.", INVALID)
        return value
    if required:
        return typer.prompt("Key", hide_input=True)
    return None


@app.command("list")
@operation("admin.list_providers")
def list_providers(json: Json = False) -> None:
    """The provider connections. A key is never shown, only whether one is stored."""
    data = api().get("/v1/admin/providers")
    emit(data, as_json=json, text=lambda d: "\n".join(_line(p) for p in d["items"]) or "none")


@app.command("add")
@operation("admin.create_provider")
def add(
    name: Annotated[str, typer.Argument(help="A name for the connection (unique).")],
    provider: Annotated[str, typer.Option(help="anthropic, gemini, openai-compatible or ollama.")],
    base_url: Annotated[
        str | None, typer.Option(help="Where it is: HTTPS, or HTTP to localhost.")
    ] = None,
    from_env: FromEnv = None,
    stdin: Stdin = False,
    json: Json = False,
) -> None:
    """Add a connection. Give a key with --from-env or --stdin to store it sealed."""
    body: dict[str, object] = {"name": name, "provider": provider, "base_url": base_url}
    key = _read_key(from_env, stdin, required=False)
    if key is not None:
        body["api_key"] = key
    emit(api().request("POST", "/v1/admin/providers", body=body).json(), as_json=json, text=_line)


@app.command("show")
@operation("admin.get_provider")
def show(provider_id: str, json: Json = False) -> None:
    """One connection."""
    emit(api().get(f"/v1/admin/providers/{parse_id(provider_id)}"), as_json=json, text=_line)


@app.command("update")
@operation("admin.patch_provider")
def update(
    provider_id: str,
    name: Annotated[str | None, typer.Option(help="A new name.")] = None,
    base_url: Annotated[str | None, typer.Option(help="A new base URL.")] = None,
    if_match: IfMatch = None,
    json: Json = False,
) -> None:
    """Rename a connection or change where it points."""
    body = {k: v for k, v in {"name": name, "base_url": base_url}.items() if v is not None}
    if not body:
        fail("Give --name or --base-url.", INVALID)
    emit(
        api().write(
            "PATCH", f"/v1/admin/providers/{parse_id(provider_id)}", body, if_match=if_match
        ),
        as_json=json,
        text=_line,
    )


@app.command("delete")
@operation("admin.delete_provider")
def delete(provider_id: str, json: Json = False) -> None:
    """Remove a connection and its stored key."""
    api().request("DELETE", f"/v1/admin/providers/{parse_id(provider_id)}")
    emit({"deleted": provider_id}, as_json=json, text="deleted")


@app.command("set-key")
@operation("admin.set_provider_key")
def set_key(
    provider_id: str,
    from_env: FromEnv = None,
    stdin: Stdin = False,
    json: Json = False,
) -> None:
    """Store or replace a connection's key (from --from-env, --stdin, or typed when asked)."""
    key = _read_key(from_env, stdin, required=True)
    emit(
        api()
        .request("PUT", f"/v1/admin/providers/{parse_id(provider_id)}/key", body={"api_key": key})
        .json(),
        as_json=json,
        text=_line,
    )


@app.command("clear-key")
@operation("admin.clear_provider_key")
def clear_key(provider_id: str, json: Json = False) -> None:
    """Forget a connection's stored key."""
    emit(
        api().request("DELETE", f"/v1/admin/providers/{parse_id(provider_id)}/key").json(),
        as_json=json,
        text=_line,
    )


@operation("admin.secret_store_status")
def secret_store(json: Json = False) -> None:
    """Whether the server can store provider keys, and whether the stored ones can be read."""
    emit(
        api().get("/v1/admin/secret-store"),
        as_json=json,
        text=lambda d: (
            f"{'ready' if d['configured'] else 'NO NOVELIST_SECRET_KEY: keys cannot be stored'}; "
            f"{d['stored_keys']} stored, {d['unreadable_keys']} unreadable"
        ),
    )


@operation("admin.list_audit")
def audit(
    limit: Annotated[int, typer.Option(min=1, max=200, help="How many entries.")] = 20,
    json: Json = False,
) -> None:
    """Who changed the configuration, newest first (field names only)."""
    data = api().get("/v1/admin/audit", params={"limit": limit})
    emit(
        data,
        as_json=json,
        text=lambda d: (
            "\n".join(
                f"{e['at']}  {e['token_name']}  {e['action']}  {e['target_id'] or ''}  "
                f"{','.join(e['fields'])}"
                for e in d["items"]
            )
            or "none"
        ),
    )
