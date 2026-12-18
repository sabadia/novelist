"""The MCP endpoint of the API: ``/mcp``, for agents that connect over HTTP (Claude Code, Codex...).

A request carries a Novelist token as a bearer. The endpoint checks it, runs the MCP server for that
one request and answers; every tool then calls the API in the same process with that caller's token,
so the API's own rules apply. It keeps no session: each request stands alone, so a token is never
confused with another's.
"""

from __future__ import annotations

import asyncio
import datetime as dt
import json
from contextvars import ContextVar
from typing import Any

from mcp.server import MCPServer
from mcp.server.transport_security import TransportSecuritySettings
from starlette.routing import Route
from starlette.types import ASGIApp, Receive, Scope, Send

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.domain.auth import digest, looks_like_a_token
from novelist.mcp.bench import Workbench
from novelist.mcp.catalog import Catalog
from novelist.mcp.rest import Rest
from novelist.mcp.server import build_server

PATH = "/mcp"
_caller: ContextVar[str | None] = ContextVar("novelist_mcp_caller", default=None)


def _bearer(scope: Scope) -> str | None:
    for name, value in scope["headers"]:
        if name == b"authorization":
            kind, _, token = value.decode("latin-1").partition(" ")
            return token.strip() if kind.lower() == "bearer" else None
    return None


async def _refuse(
    send: Send, status: int, code: str, title: str, metadata: str | None = None
) -> None:
    challenge = b"Bearer" if metadata is None else f'Bearer resource_metadata="{metadata}"'.encode()
    body = json.dumps(
        {"type": f"urn:novelist:problem:{code}", "title": title, "status": status, "code": code}
    ).encode()
    await send(
        {
            "type": "http.response.start",
            "status": status,
            "headers": [
                (b"content-type", b"application/problem+json"),
                (b"www-authenticate", challenge),
                (b"content-length", str(len(body)).encode()),
            ],
        }
    )
    await send({"type": "http.response.body", "body": body})


class RemoteMcp:
    """The ASGI app behind ``/mcp``. The MCP machinery is built on the first request and runs in a
    task of its own, so it can be started by one request and stopped by the app's shutdown."""

    def __init__(self, app: Any, metadata: str | None = None) -> None:
        self._app = app
        self._metadata = metadata
        self._lock = asyncio.Lock()
        self._asgi: ASGIApp | None = None
        self._task: asyncio.Task[None] | None = None
        self._stop = asyncio.Event()

    async def _serve(self, server: MCPServer, started: asyncio.Event) -> None:
        async with server.session_manager.run():
            started.set()
            await self._stop.wait()

    async def _ready(self) -> ASGIApp:
        async with self._lock:
            if self._asgi is None:
                rest = Rest.in_process(self._app, _caller.get)
                bench = Workbench(rest, Catalog(self._app.openapi()))
                server = build_server(lambda: bench)
                # Reached by any host name. Every request needs a bearer token, which a web page
                # cannot send to another origin, so the check against a rebound host is not needed.
                inner = server.streamable_http_app(
                    stateless_http=True,
                    json_response=True,
                    transport_security=TransportSecuritySettings(
                        enable_dns_rebinding_protection=False
                    ),
                )
                started = asyncio.Event()
                self._stop = asyncio.Event()
                self._task = asyncio.create_task(self._serve(server, started))
                waiting = asyncio.create_task(started.wait())
                await asyncio.wait({self._task, waiting}, return_when=asyncio.FIRST_COMPLETED)
                if self._task.done():  # it failed to start: say why
                    waiting.cancel()
                    self._task.result()
                self._asgi = inner
            return self._asgi

    async def aclose(self) -> None:
        if self._task is not None:
            self._stop.set()
            await self._task
            self._task = self._asgi = None

    async def _allowed(self, token: str | None) -> bool:
        if token is None or not looks_like_a_token(token):
            return False
        async with SqlUnitOfWork(self._app.state.sessions) as uow:
            record = await uow.tokens.find(digest(token))
        return record is not None and record.usable(dt.datetime.now(dt.UTC))

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] != "http":
            return
        token = _bearer(scope)
        if token is None:
            await _refuse(
                send, 401, "auth.missing_token", "Authentication is required", self._metadata
            )
            return
        if not await self._allowed(token):
            await _refuse(send, 401, "auth.invalid_token", "The token is not valid", self._metadata)
            return
        asgi = await self._ready()
        reset = _caller.set(token)
        try:
            await asgi(scope, receive, send)
        finally:
            _caller.reset(reset)


def install(app: Any, metadata: str | None = None) -> RemoteMcp:
    """Serve ``/mcp`` from ``app``. Returns the endpoint, so the app can close it at shutdown.
    ``metadata`` is the address of the OAuth protected-resource document, if sign-in is on: a 401
    names it, so a chat that is not signed in knows where to start."""
    remote = RemoteMcp(app, metadata)
    app.router.routes.append(Route(PATH, endpoint=remote))
    return remote
