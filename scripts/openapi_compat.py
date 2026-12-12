"""Find changes to an OpenAPI document that would break an existing client.

    uv run python scripts/openapi_compat.py OLD.json NEW.json

Exits 1 and lists each breaking change, 0 if there are none. ``ALLOW_BREAKING=1`` lists them and
exits 0, for a pull request that is meant to break the contract and says so.

What counts as breaking, from a client's side:

* an operation, or its ``operationId`` (generated clients are named after it), is gone;
* a request that worked is no longer accepted: a new required parameter or body property, a body
  that became required, a narrower type, a removed enum value, a tighter length or range;
* a response a client relied on changed: a success status, a content type or a property is gone,
  a property became optional or changed type, or an enum gained a value (a generated client with
  a closed enum cannot read it).

Things that are not breaking: new operations, new optional parameters and properties, new response
properties, new error responses, and loosened request constraints.
"""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path
from typing import Any

HTTP_METHODS = {"get", "put", "post", "delete", "patch", "options", "head", "trace"}
Schema = dict[str, Any]


class Document:
    def __init__(self, data: dict[str, Any]) -> None:
        self.data = data

    def resolve(self, node: Any) -> Any:
        seen: set[str] = set()
        while isinstance(node, dict) and "$ref" in node:
            ref = node["$ref"]
            if ref in seen or not ref.startswith("#/"):
                return {}
            seen.add(ref)
            target: Any = self.data
            for part in ref[2:].split("/"):
                target = target.get(part, {}) if isinstance(target, dict) else {}
            node = target
        return node if isinstance(node, dict) else {}


def types_of(doc: Document, schema: Schema) -> set[str]:
    """The JSON types a schema allows; ``anyOf`` and ``oneOf`` are the union of their branches."""
    schema = doc.resolve(schema)
    found: set[str] = set()
    declared = schema.get("type")
    if isinstance(declared, str):
        found.add(declared)
    elif isinstance(declared, list):
        found.update(declared)
    for key in ("anyOf", "oneOf"):
        for branch in schema.get(key, []) or []:
            found |= types_of(doc, branch)
    if "properties" in schema and not found:
        found.add("object")
    if "const" in schema and not found:
        found.add(type(schema["const"]).__name__)
    return found or {"any"}


def enum_of(doc: Document, schema: Schema) -> set[str] | None:
    schema = doc.resolve(schema)
    if "enum" in schema:
        return {json.dumps(v) for v in schema["enum"]}
    if "const" in schema:
        return {json.dumps(schema["const"])}
    branches = [b for key in ("anyOf", "oneOf") for b in schema.get(key, []) or []]
    values: set[str] = set()
    for branch in branches:
        if types_of(doc, branch) == {"null"}:
            continue
        sub = enum_of(doc, branch)
        if sub is None:
            return None
        values |= sub
    return values or None


def real(doc: Document, schema: Schema) -> Schema:
    """The schema itself, looking through ``anyOf: [X, null]`` to X."""
    schema = doc.resolve(schema)
    branches = [b for key in ("anyOf", "oneOf") for b in schema.get(key, []) or []]
    kept = [b for b in branches if types_of(doc, b) != {"null"}]
    return doc.resolve(kept[0]) if len(kept) == 1 and branches else schema


def compare(
    old_doc: Document,
    new_doc: Document,
    old: Schema,
    new: Schema,
    *,
    request: bool,
    where: str,
    out: list[str],
    seen: set[tuple[int, int]] | None = None,
) -> None:
    """Compare two schemas. ``request``: what the old clients send must still be accepted.
    Otherwise: what the new server sends must still be readable by the old clients."""
    seen = seen if seen is not None else set()
    old, new = real(old_doc, old), real(new_doc, new)
    key = (id(old), id(new))
    if key in seen:
        return
    seen.add(key)
    old_types, new_types = types_of(old_doc, old), types_of(new_doc, new)
    if "any" not in old_types | new_types:
        narrower, wider = (old_types, new_types) if request else (new_types, old_types)
        if not narrower <= wider and not (narrower <= {"integer"} and "number" in wider):
            out.append(f"{where}: type changed from {sorted(old_types)} to {sorted(new_types)}")
            return
    old_enum, new_enum = enum_of(old_doc, old), enum_of(new_doc, new)
    if request and old_enum is not None and (new_enum is not None) and not old_enum <= new_enum:
        out.append(f"{where}: enum values removed: {sorted(old_enum - new_enum)}")
    elif request and old_enum is None and new_enum is not None:
        out.append(f"{where}: now limited to an enum")
    elif not request and old_enum is not None and new_enum is not None and not new_enum <= old_enum:
        out.append(f"{where}: enum values added: {sorted(new_enum - old_enum)}")
    elif not request and old_enum is not None and new_enum is None:
        out.append(f"{where}: no longer limited to an enum")
    _constraints(old, new, request=request, where=where, out=out)
    old_props, new_props = old.get("properties", {}), new.get("properties", {})
    old_required, new_required = set(old.get("required", [])), set(new.get("required", []))
    if request:
        for name in sorted(new_required - old_required):
            out.append(f"{where}: property '{name}' is now required")
    else:
        for name in sorted(old_props.keys() - new_props.keys()):
            out.append(f"{where}: property '{name}' removed")
        for name in sorted((old_required - new_required) & old_props.keys()):
            out.append(f"{where}: property '{name}' is no longer always present")
    for name in sorted(old_props.keys() & new_props.keys()):
        compare(
            old_doc, new_doc, old_props[name], new_props[name],
            request=request, where=f"{where}.{name}", out=out, seen=seen,
        )  # fmt: skip
    if "items" in old and "items" in new:
        compare(
            old_doc, new_doc, old["items"], new["items"],
            request=request, where=f"{where}[]", out=out, seen=seen,
        )  # fmt: skip


def _constraints(old: Schema, new: Schema, *, request: bool, where: str, out: list[str]) -> None:
    if not request:
        return  # a response that satisfies fewer limits is still readable
    for field, tighter in (
        ("maxLength", lambda a, b: b < a), ("maxItems", lambda a, b: b < a),
        ("maximum", lambda a, b: b < a), ("exclusiveMaximum", lambda a, b: b < a),
        ("minLength", lambda a, b: b > a), ("minItems", lambda a, b: b > a),
        ("minimum", lambda a, b: b > a), ("exclusiveMinimum", lambda a, b: b > a),
    ):  # fmt: skip
        if field in new and (field not in old or tighter(old[field], new[field])):
            out.append(f"{where}: {field} is now {new[field]}")
    if "pattern" in new and new["pattern"] != old.get("pattern"):
        out.append(f"{where}: pattern changed")


def operations(doc: Document) -> dict[tuple[str, str], dict[str, Any]]:
    found = {}
    for path, item in doc.data.get("paths", {}).items():
        for method, operation in item.items():
            if method in HTTP_METHODS:
                found[(method.upper(), path)] = operation
    return found


def parameters(doc: Document, operation: dict[str, Any]) -> dict[tuple[str, str], dict[str, Any]]:
    result = {}
    for raw in operation.get("parameters", []) or []:
        parameter = doc.resolve(raw)
        result[(parameter.get("in", ""), parameter.get("name", "").lower())] = parameter
    return result


def json_schema(doc: Document, container: dict[str, Any]) -> tuple[str, Schema] | None:
    content = doc.resolve(container).get("content", {})
    for media in content:
        return media, content[media].get("schema", {})
    return None


def breaking_changes(old_data: dict[str, Any], new_data: dict[str, Any]) -> list[str]:
    old_doc, new_doc = Document(old_data), Document(new_data)
    out: list[str] = []
    old_ops, new_ops = operations(old_doc), operations(new_doc)
    for (method, path), old in sorted(old_ops.items()):
        name = f"{method} {path}"
        new = new_ops.get((method, path))
        if new is None:
            out.append(f"{name}: operation removed")
            continue
        if old.get("operationId") != new.get("operationId"):
            before, after = old.get("operationId"), new.get("operationId")
            out.append(f"{name}: operationId changed from {before} to {after}")
        if not old.get("security") and new.get("security"):
            out.append(f"{name}: now requires authentication")
        _parameters(old_doc, new_doc, old, new, name, out)
        _body(old_doc, new_doc, old, new, name, out)
        _responses(old_doc, new_doc, old, new, name, out)
    return out


def _parameters(
    od: Document, nd: Document, old: dict, new: dict, name: str, out: list[str]
) -> None:
    old_params, new_params = parameters(od, old), parameters(nd, new)
    for key, parameter in sorted(new_params.items()):
        label = f"{name} {key[0]} parameter '{key[1]}'"
        if key not in old_params:
            if parameter.get("required"):
                out.append(f"{label}: new and required")
            continue
        before = old_params[key]
        if parameter.get("required") and not before.get("required"):
            out.append(f"{label}: now required")
        compare(
            od,
            nd,
            before.get("schema", {}),
            parameter.get("schema", {}),
            request=True,
            where=label,
            out=out,
        )


def _body(od: Document, nd: Document, old: dict, new: dict, name: str, out: list[str]) -> None:
    old_body, new_body = (
        od.resolve(old.get("requestBody", {})),
        nd.resolve(new.get("requestBody", {})),
    )
    if not new_body:
        return
    if not old_body:
        if new_body.get("required"):
            out.append(f"{name} request body: new and required")
        return
    if new_body.get("required") and not old_body.get("required"):
        out.append(f"{name} request body: now required")
    before, after = json_schema(od, old_body), json_schema(nd, new_body)
    if before and after:
        compare(od, nd, before[1], after[1], request=True, where=f"{name} request body", out=out)
    elif before and not after:
        out.append(f"{name} request body: content type {before[0]} no longer accepted")


def _responses(od: Document, nd: Document, old: dict, new: dict, name: str, out: list[str]) -> None:
    old_responses, new_responses = old.get("responses", {}), new.get("responses", {})
    for status, response in sorted(old_responses.items()):
        if not status.startswith("2"):
            continue
        if status not in new_responses:
            out.append(f"{name} {status} response: removed")
            continue
        before = json_schema(od, response)
        after = json_schema(nd, new_responses[status])
        if before and not after:
            out.append(f"{name} {status} response: content removed")
        elif before and after:
            if before[0] != after[0]:
                out.append(
                    f"{name} {status} response: content type changed from {before[0]} to {after[0]}"
                )
            compare(
                od,
                nd,
                before[1],
                after[1],
                request=False,
                where=f"{name} {status} response",
                out=out,
            )


def main(argv: list[str]) -> int:
    if len(argv) != 2:
        print("usage: openapi_compat.py OLD.json NEW.json", file=sys.stderr)
        return 2
    old = json.loads(Path(argv[0]).read_text(encoding="utf-8"))
    new = json.loads(Path(argv[1]).read_text(encoding="utf-8"))
    changes = breaking_changes(old, new)
    for change in changes:
        print(f"BREAKING {change}")
    if not changes:
        print("no breaking changes")
        return 0
    if os.environ.get("ALLOW_BREAKING") == "1":
        print(f"{len(changes)} breaking change(s), allowed by ALLOW_BREAKING")
        return 0
    return 1


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
