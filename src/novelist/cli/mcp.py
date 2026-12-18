"""``novelist mcp``: Novelist for an LLM agent that speaks the Model Context Protocol (ADR 0013).

The agent starts this command and talks to it over standard input and output. It signs in with the
token of `novelist login` or NOVELIST_API_TOKEN, never one given here, and calls the API like any
other client, so what the token may do is decided by the API.
"""

from __future__ import annotations

from typing import Annotated

import httpx2
import typer

from novelist.cli.client import fail, resolve_credentials
from novelist.cli.common import DENIED, FAILED
from novelist.mcp.bench import Workbench
from novelist.mcp.catalog import Catalog
from novelist.mcp.rest import Rest
from novelist.mcp.server import build_server


def register(app: typer.Typer) -> None:
    @app.command("mcp")
    def serve_mcp(
        url: Annotated[
            str | None, typer.Option(help="The API's address. Default: the saved login.")
        ] = None,
    ) -> None:
        """Serve Novelist to an LLM agent over MCP, on standard input and output.

        Add it to the agent's MCP settings as the command `novelist mcp`. Standard output is the
        protocol, so nothing else is printed there.
        """
        saved_url, token = resolve_credentials()
        if token is None:
            fail("No token. Run `novelist login`, or set NOVELIST_API_TOKEN.", DENIED)
        base = (url or saved_url).rstrip("/")
        try:
            spec = httpx2.get(f"{base}/openapi.json", timeout=30).raise_for_status().json()
        except (httpx2.HTTPError, ValueError):
            fail(f"Cannot read the API's description at {base}/openapi.json.", FAILED)
        bench = Workbench(Rest.over_http(base, token), Catalog(spec))
        build_server(lambda: bench).run(transport="stdio")
