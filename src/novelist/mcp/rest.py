"""How the tools reach the REST API: over HTTP, or in the same process."""

from __future__ import annotations

from collections.abc import Callable
from typing import Any

import httpx2

TIMEOUT = 60.0


class Rest:
    """An HTTP client that sends the caller's token. The token is read for each request, so a
    server shared by many callers (the remote endpoint) sends each caller's own."""

    def __init__(self, client: httpx2.AsyncClient, token: Callable[[], str | None]) -> None:
        self._client = client
        self._token = token

    @classmethod
    def over_http(cls, url: str, token: str) -> Rest:
        return cls(httpx2.AsyncClient(base_url=url.rstrip("/"), timeout=TIMEOUT), lambda: token)

    @classmethod
    def in_process(cls, app: Any, token: Callable[[], str | None]) -> Rest:
        transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
        return cls(httpx2.AsyncClient(transport=transport, base_url="http://novelist.local"), token)

    async def send(
        self,
        method: str,
        path: str,
        *,
        params: dict[str, Any] | None = None,
        body: Any = None,
        headers: dict[str, str] | None = None,
    ) -> httpx2.Response:
        token = self._token()
        sent = {"Authorization": f"Bearer {token}"} if token else {}
        sent.update(headers or {})
        query = {k: v for k, v in (params or {}).items() if v is not None}
        return await self._client.request(method, path, params=query, json=body, headers=sent)

    async def aclose(self) -> None:
        await self._client.aclose()
