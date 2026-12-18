"""API tokens over the API (an owner token). The first one is made with `novelist admin token`."""

from __future__ import annotations

from typing import Annotated

import typer

from novelist.cli.client import Json, api, emit, fail, operation, parse_id
from novelist.cli.common import INVALID

app = typer.Typer(help="Manage API tokens (owner token).", no_args_is_help=True)


@app.command("create")
@operation("tokens.create_token")
def create(
    name: Annotated[str, typer.Argument(help="What the token is for.")],
    role: Annotated[str, typer.Option(help="viewer, editor or owner.")] = "editor",
    novel: Annotated[
        list[str] | None, typer.Option(help="NOVEL_ID or NOVEL_ID:role. Repeatable.")
    ] = None,
    expires_in_days: Annotated[
        int | None,
        typer.Option(
            min=1, max=3650, help="Days until the token stops working. Default: it does not expire."
        ),
    ] = None,
    adult_content: Annotated[
        bool, typer.Option("--adult-content", help="Let the token see and write explicit novels.")
    ] = False,
    agent: Annotated[
        bool,
        typer.Option(
            "--agent",
            help="For an outside LLM agent (Claude, Codex, Hermes...): it can do everything a "
            "person can, except start or steer Novelist's own agents.",
        ),
    ] = False,
    json: Json = False,
) -> None:
    """Make a token. The secret is printed once and cannot be shown again."""
    grants = []
    for entry in novel or []:
        novel_id, _, grant_role = entry.partition(":")
        grants.append({"novel_id": parse_id(novel_id), "role": grant_role or "editor"})
    body = {
        "name": name,
        "role": role,
        "grants": grants,
        "expires_in_days": expires_in_days,
        "adult_content": adult_content,
        "agent": agent,
    }
    emit(
        api().request("POST", "/v1/tokens", body=body).json(),
        as_json=json,
        text=lambda d: d["token"],
    )


@app.command("pair")
@operation("tokens.create_pairing")
def pair(
    name: Annotated[str, typer.Argument(help="What the token is for.")],
    role: Annotated[str, typer.Option(help="viewer, editor or owner.")] = "editor",
    novel: Annotated[
        list[str] | None, typer.Option(help="NOVEL_ID or NOVEL_ID:role. Repeatable.")
    ] = None,
    expires_in_days: Annotated[
        int | None,
        typer.Option(
            min=1, max=3650, help="Days until the token stops working. Default: it does not expire."
        ),
    ] = None,
    adult_content: Annotated[
        bool, typer.Option("--adult-content", help="Let the token see and write explicit novels.")
    ] = False,
    agent: Annotated[
        bool,
        typer.Option(
            "--agent",
            help="For an outside LLM agent (Claude, Codex, Hermes...): it can do everything a "
            "person can, except start or steer Novelist's own agents.",
        ),
    ] = False,
    json: Json = False,
) -> None:
    """Make a one-time pairing code (ten minutes, works once) for a new token.

    Give the code to the person; their app or `novelist pair` swaps it for the token, so the long
    secret never has to be typed or sent.
    """
    grants = []
    for entry in novel or []:
        novel_id, _, grant_role = entry.partition(":")
        grants.append({"novel_id": parse_id(novel_id), "role": grant_role or "editor"})
    body = {
        "name": name,
        "role": role,
        "grants": grants,
        "expires_in_days": expires_in_days,
        "adult_content": adult_content,
        "agent": agent,
    }
    emit(
        api().request("POST", "/v1/pairing-codes", body=body).json(),
        as_json=json,
        text=lambda d: d["code"],
    )


@app.command("list")
@operation("tokens.list_tokens")
def list_tokens(
    cursor: Annotated[str | None, typer.Option(help="The previous page's next cursor.")] = None,
    limit: Annotated[int, typer.Option(min=1, max=200, help="Items per page.")] = 50,
    json: Json = False,
) -> None:
    """Tokens, never their secrets."""
    emit(api().get("/v1/tokens", params={"cursor": cursor, "limit": limit}), as_json=json)


@app.command("show")
@operation("tokens.get_token")
def show(token_id: str, json: Json = False) -> None:
    """One token."""
    emit(api().get(f"/v1/tokens/{parse_id(token_id)}"), as_json=json)


@app.command("revoke")
@operation("tokens.revoke_token")
def revoke(token_id: str, json: Json = False) -> None:
    """Stop a token working, at once."""
    api().request("DELETE", f"/v1/tokens/{parse_id(token_id)}")
    emit({"revoked": token_id}, as_json=json, text="revoked")


@app.command("grant")
@operation("tokens.grant_novel")
def grant(
    token_id: str,
    novel_id: str,
    role: Annotated[str, typer.Option(help="viewer, editor or owner.")] = "editor",
    json: Json = False,
) -> None:
    """Let a token reach a novel, or change how far."""
    if role not in {"viewer", "editor", "owner"}:
        fail("The role is viewer, editor or owner.", INVALID)
    path = f"/v1/tokens/{parse_id(token_id)}/grants/{parse_id(novel_id)}"
    emit(api().request("PUT", path, body={"role": role}).json(), as_json=json)


@app.command("ungrant")
@operation("tokens.ungrant_novel")
def ungrant(token_id: str, novel_id: str, json: Json = False) -> None:
    """Take a novel away from a token."""
    api().request("DELETE", f"/v1/tokens/{parse_id(token_id)}/grants/{parse_id(novel_id)}")
    emit({"removed": novel_id}, as_json=json, text="removed")


@app.command("adult-content")
@operation("tokens.set_adult_content")
def adult_content_for(
    token_id: str,
    allow: Annotated[
        bool, typer.Option("--allow/--withdraw", help="Allow explicit novels, or take it back.")
    ] = True,
    json: Json = False,
) -> None:
    """Let a token see and write explicit novels (or take that back). Owner token."""
    path = f"/v1/tokens/{parse_id(token_id)}/adult-content"
    emit(api().request("PUT", path, body={"allowed": allow}).json(), as_json=json)
