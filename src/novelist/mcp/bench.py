"""Calling a catalog operation: the path filled in, ``If-Match`` found, a failure made readable."""

from __future__ import annotations

import base64
import json
from typing import Any
from urllib.parse import quote

import httpx2
from mcp.server.mcpserver.exceptions import ToolError

from novelist.mcp.catalog import Catalog, Operation
from novelist.mcp.rest import Rest

MAX_BINARY = 5_000_000
_SKIP = {"type", "instance", "request_id", "status", "title", "code"}


def problem_text(response: httpx2.Response) -> str:
    """What went wrong, from the problem document. It never repeats what the caller sent."""
    try:
        problem = response.json()
        code, title = problem.get("code", "error"), problem.get("title", "")
        extra = {k: v for k, v in problem.items() if k not in _SKIP}
    except ValueError:
        return f"{response.status_code}: the server did not answer with a problem document"
    detail = f" {json.dumps(extra, ensure_ascii=False)[:800]}" if extra else ""
    return f"{response.status_code} {code}: {title}.{detail}"


class Workbench:
    def __init__(self, rest: Rest, catalog: Catalog) -> None:
        self.rest, self.catalog = rest, catalog

    def operation(self, operation_id: str) -> Operation:
        op = self.catalog.get(operation_id)
        if op is None:
            raise ToolError(
                f"There is no operation {operation_id!r} for an outside agent. "
                "Use novelist_find_operations to see the ones there are."
            )
        return op

    @staticmethod
    def _path(op: Operation, values: dict[str, Any]) -> str:
        missing = [name for name in op.path_params if name not in values]
        if missing:
            raise ToolError(f"{op.id} needs the path parameters {missing}.")
        path = op.path
        for name in op.path_params:
            path = path.replace("{" + name + "}", quote(str(values[name]), safe=""))
        return path

    async def _etag(self, op: Operation, path: str, values: dict[str, Any]) -> str:
        """The tag the object has now. The prose of a scene is tagged by its head revision."""
        where = path
        if op.id == "agent.commit_scene":
            where = path.removesuffix("/agent/commit") + "/text"
        response = await self.rest.send("GET", where, params={"branch": values.get("branch")})
        if response.status_code == 404 and where.endswith("/text"):
            return '"none"'
        if response.status_code >= 400:
            raise ToolError(problem_text(response))
        tag = response.headers.get("ETag")
        if tag is None:
            raise ToolError(f"{op.id} needs If-Match and the server gave no tag to use.")
        return tag

    async def call(
        self,
        operation_id: str,
        *,
        path: dict[str, Any] | None = None,
        query: dict[str, Any] | None = None,
        body: Any = None,
        if_match: str | None = None,
    ) -> Any:
        op = self.operation(operation_id)
        values = {**(path or {}), **(query or {})}
        url = self._path(op, values)
        headers: dict[str, str] = {}
        if op.needs_if_match:
            headers["If-Match"] = if_match or await self._etag(op, url, values)
        elif if_match:
            headers["If-Match"] = if_match
        response = await self.rest.send(
            op.method.upper(), url, params=query, body=body, headers=headers
        )
        if response.status_code >= 400:
            raise ToolError(problem_text(response))
        return self._result(response)

    @staticmethod
    def _result(response: httpx2.Response) -> Any:
        if not response.content:
            return {"ok": True}
        kind = response.headers.get("content-type", "")
        if "json" in kind:
            return response.json()
        if kind.startswith("text/"):
            return {"content_type": kind, "text": response.text}
        if len(response.content) > MAX_BINARY:
            raise ToolError("The file is too large to return here.")
        return {
            "content_type": kind,
            "bytes": len(response.content),
            "content_base64": base64.b64encode(response.content).decode(),
        }
