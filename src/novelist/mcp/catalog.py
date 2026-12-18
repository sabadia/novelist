"""The operations an outside agent may call, read from the API's OpenAPI document."""

from __future__ import annotations

from dataclasses import dataclass
from typing import Any

_METHODS = ("get", "post", "put", "patch", "delete")
# Not usable through a tool: a stream that never ends, and a call that needs no token.
_HIDDEN = frozenset({"jobs.stream_events", "tokens.redeem_pairing"})
_DEPTH = 6


@dataclass(frozen=True)
class Operation:
    id: str
    method: str
    path: str
    summary: str
    path_params: tuple[str, ...]
    query: tuple[str, ...]
    needs_if_match: bool
    body_schema: dict[str, Any] | None
    marker: str | None  # ``x-novelist-agent``: ``denied`` or ``exports-only``

    def brief(self) -> dict[str, Any]:
        return {
            "operation": self.id,
            "method": self.method.upper(),
            "path": self.path,
            "summary": self.summary,
        }

    def detail(self) -> dict[str, Any]:
        found: dict[str, Any] = {
            **self.brief(),
            "path_params": list(self.path_params),
            "query": list(self.query),
            "needs_if_match": self.needs_if_match,
            "body": self.body_schema,
        }
        if self.marker == "exports-only":
            found["note"] = "An agent token may use this on an export job only."
        return found


class Catalog:
    """The operations of one OpenAPI document that an outside agent may call."""

    def __init__(self, spec: dict[str, Any]) -> None:
        self._spec = spec
        self._ops: dict[str, Operation] = {}
        for path, item in spec.get("paths", {}).items():
            for method in _METHODS:
                raw = item.get(method)
                if raw is None:
                    continue
                op = self._operation(path, method, raw)
                if op.marker != "denied" and op.id not in _HIDDEN:
                    self._ops[op.id] = op

    def _operation(self, path: str, method: str, raw: dict[str, Any]) -> Operation:
        params = raw.get("parameters", [])
        body = raw.get("requestBody", {}).get("content", {}).get("application/json", {})
        return Operation(
            id=raw["operationId"],
            method=method,
            path=path,
            summary=raw.get("summary", ""),
            path_params=tuple(p["name"] for p in params if p["in"] == "path"),
            query=tuple(p["name"] for p in params if p["in"] == "query"),
            needs_if_match=any(
                p["in"] == "header" and p["name"].lower() == "if-match" and p.get("required")
                for p in params
            ),
            body_schema=self._resolve(body["schema"], 0) if "schema" in body else None,
            marker=raw.get("x-novelist-agent"),
        )

    def _resolve(self, schema: Any, depth: int) -> Any:
        """The schema with its ``$ref``s followed, so a model sees the whole shape."""
        if isinstance(schema, list):
            return [self._resolve(item, depth) for item in schema]
        if not isinstance(schema, dict):
            return schema
        if "$ref" in schema:
            if depth >= _DEPTH:
                return {"$ref": schema["$ref"]}
            target: Any = self._spec
            for part in schema["$ref"].removeprefix("#/").split("/"):
                target = target[part]
            return self._resolve(target, depth + 1)
        found: dict[str, Any] = {}
        for key, value in schema.items():
            if key == "title" and isinstance(value, str):
                continue  # a heading, not a property called "title"
            if key == "properties" and isinstance(value, dict):
                found[key] = {name: self._resolve(sub, depth) for name, sub in value.items()}
            else:
                found[key] = self._resolve(value, depth)
        return found

    def get(self, operation_id: str) -> Operation | None:
        return self._ops.get(operation_id)

    def all(self) -> list[Operation]:
        return sorted(self._ops.values(), key=lambda op: op.id)

    def find(self, query: str) -> list[Operation]:
        words = query.casefold().split()
        return [
            op
            for op in self.all()
            if all(w in f"{op.id} {op.path} {op.summary}".casefold() for w in words)
        ]
