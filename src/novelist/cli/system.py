"""Who you are talking to, and as whom: login, logout, health, identity and model tiers."""

from __future__ import annotations

import sys
from typing import Annotated

import typer

from novelist.cli.client import (
    DEFAULT_URL,
    Api,
    Json,
    emit,
    fail,
    forget_credentials,
    operation,
    resolve_credentials,
    save_credentials,
)
from novelist.cli.common import DENIED, INVALID

health = typer.Typer(help="Is the server up and ready.", no_args_is_help=True)


@health.command("live")
@operation("health.healthz")
def live(json: Json = False) -> None:
    """The server process is running."""
    emit(Api(authenticated=False).get("/healthz"), as_json=json, text=lambda d: d["status"])


@health.command("ready")
@operation("health.readyz")
def ready(json: Json = False) -> None:
    """The server can serve requests: its database answers and its schema is current."""
    emit(Api(authenticated=False).get("/readyz"), as_json=json, text=lambda d: d["status"])


server = typer.Typer(help="What the server is and can do.", no_args_is_help=True)


@server.command("info")
@operation("server.info")
def info(json: Json = False) -> None:
    """The server's version, limits, languages and optional features (no token needed)."""
    emit(
        Api(authenticated=False).get("/v1/info"),
        as_json=json,
        text=lambda d: f"{d['name']} {d['version']} (API {d['api_version']})",
    )


@server.command("worker")
@operation("server.worker_status")
def worker_status(json: Json = False) -> None:
    """Whether a worker is running and how many jobs are waiting (owner token)."""
    emit(
        Api().get("/v1/admin/worker"),
        as_json=json,
        text=lambda d: (
            f"{'worker running' if d['alive'] else 'NO WORKER RUNNING'}; "
            f"{d['queued_jobs']} queued, {d['running_jobs']} running"
        ),
    )


def whoami(json: Json = False) -> None:
    """The token's name, role and the novels it may reach."""
    emit(Api().get("/v1/me"), as_json=json)


def models(json: Json = False) -> None:
    """The model tiers the worker can run (owner token)."""
    emit(Api().get("/v1/models"), as_json=json)


def login(
    url: Annotated[str, typer.Option(help="The API's address.")] = "",
) -> None:
    """Save a token so later commands can use it.

    The token is read from the hidden prompt, or from standard input when it is piped, and kept in
    a file only you can read. It is never taken from an argument.
    """
    token = (
        sys.stdin.read() if not sys.stdin.isatty() else typer.prompt("Token", hide_input=True)
    ).strip()
    if not token:
        fail("No token given.", INVALID)
    base = (url or resolve_credentials()[0] or DEFAULT_URL).rstrip("/")
    path = save_credentials(base, token)
    typer.echo(f"saved to {path}")


def redeem_pairing(
    url: Annotated[str, typer.Option(help="The API's address.")] = "",
    json: Json = False,
) -> None:
    """Swap a pairing code for a token and save it, as `login` would.

    The code is read from the hidden prompt, or from standard input when it is piped. It works
    once and only for ten minutes.
    """
    code = (
        sys.stdin.read()
        if not sys.stdin.isatty()
        else typer.prompt("Pairing code", hide_input=True)
    ).strip()
    if not code:
        fail("No code given.", INVALID)
    base = (url or resolve_credentials()[0] or DEFAULT_URL).rstrip("/")
    result = (
        Api(authenticated=False, url=base)
        .request("POST", "/v1/pair/redeem", body={"code": code})
        .json()
    )
    path = save_credentials(base, result["token"])
    emit({"saved": str(path), "role": result["role"]}, as_json=json, text=f"saved to {path}")


def logout() -> None:
    """Forget the saved token."""
    typer.echo("signed out" if forget_credentials() else "nothing was saved")


def register(app: typer.Typer) -> None:
    app.add_typer(health, name="health")
    app.add_typer(server, name="server")
    app.command("whoami")(operation("tokens.me")(whoami))
    app.command("models")(operation("usage.get_models")(models))
    app.command("login")(login)
    app.command("pair")(operation("tokens.redeem_pairing")(redeem_pairing))
    app.command("logout")(logout)


__all__ = ["DENIED", "register"]
