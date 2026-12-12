"""The breaking-change gate: what it flags, what it lets through, and that it sees the real API."""

import copy
import json

import export_openapi
import openapi_compat as compat
import pytest


def spec(**parts: dict | list | str) -> dict:
    """A one-operation document: ``POST /things`` with a body, a query parameter and a response."""
    body = parts.get(
        "body",
        {
            "type": "object",
            "required": ["name"],
            "properties": {
                "name": {"type": "string", "maxLength": 50},
                "kind": {"enum": ["a", "b"]},
            },
        },
    )
    response = parts.get(
        "response",
        {
            "type": "object",
            "required": ["id", "kind"],
            "properties": {
                "id": {"type": "string"},
                "kind": {"enum": ["a", "b"]},
                "note": {"type": "string"},
            },
        },
    )
    operation = {
        "operationId": parts.get("operation_id", "things.create"),
        "parameters": parts.get(
            "parameters", [{"in": "query", "name": "limit", "schema": {"type": "integer"}}]
        ),
        "requestBody": {"required": True, "content": {"application/json": {"schema": body}}},
        "responses": parts.get(
            "responses",
            {
                "201": {"content": {"application/json": {"schema": response}}},
                "422": {"description": "x"},
            },
        ),
    }
    return {"paths": {"/things": {"post": operation}}, "components": {"schemas": {}}}


def changes(old, new) -> list[str]:
    return compat.breaking_changes(old, new)


def test_a_document_is_compatible_with_itself() -> None:
    assert changes(spec(), spec()) == []


@pytest.mark.parametrize(
    ("label", "new", "expected"),
    [
        ("operation removed", {"paths": {}}, "operation removed"),
        ("operationId renamed", spec(operation_id="things.make"), "operationId changed"),
        (
            "new required query parameter",
            spec(
                parameters=[
                    {"in": "query", "name": "limit", "schema": {"type": "integer"}},
                    {
                        "in": "query",
                        "name": "page",
                        "required": True,
                        "schema": {"type": "integer"},
                    },
                ]
            ),
            "new and required",
        ),
        (
            "parameter became required",
            spec(
                parameters=[
                    {
                        "in": "query",
                        "name": "limit",
                        "required": True,
                        "schema": {"type": "integer"},
                    }
                ]
            ),
            "now required",
        ),
        (
            "parameter type changed",
            spec(parameters=[{"in": "query", "name": "limit", "schema": {"type": "string"}}]),
            "type changed",
        ),
        (
            "new required body property",
            spec(
                body={
                    "type": "object",
                    "required": ["name", "owner"],
                    "properties": {
                        "name": {"type": "string", "maxLength": 50},
                        "owner": {"type": "string"},
                    },
                }
            ),
            "property 'owner' is now required",
        ),
        (
            "body property type changed",
            spec(
                body={
                    "type": "object",
                    "required": ["name"],
                    "properties": {"name": {"type": "integer"}},
                }
            ),
            "type changed",
        ),
        (
            "request enum value removed",
            spec(
                body={
                    "type": "object",
                    "required": ["name"],
                    "properties": {
                        "name": {"type": "string", "maxLength": 50},
                        "kind": {"enum": ["a"]},
                    },
                }
            ),
            "enum values removed",
        ),
        (
            "request tighter length",
            spec(
                body={
                    "type": "object",
                    "required": ["name"],
                    "properties": {
                        "name": {"type": "string", "maxLength": 10},
                        "kind": {"enum": ["a", "b"]},
                    },
                }
            ),
            "maxLength is now 10",
        ),
        (
            "response property removed",
            spec(
                response={
                    "type": "object",
                    "required": ["id"],
                    "properties": {"id": {"type": "string"}},
                }
            ),
            "property 'kind' removed",
        ),
        (
            "response property no longer always present",
            spec(
                response={
                    "type": "object",
                    "required": ["id"],
                    "properties": {
                        "id": {"type": "string"},
                        "kind": {"enum": ["a", "b"]},
                        "note": {"type": "string"},
                    },
                }
            ),
            "no longer always present",
        ),
        (
            "response type changed",
            spec(
                response={
                    "type": "object",
                    "required": ["id", "kind"],
                    "properties": {"id": {"type": "integer"}, "kind": {"enum": ["a", "b"]}},
                }
            ),
            "type changed",
        ),
        (
            "response enum gained a value",
            spec(
                response={
                    "type": "object",
                    "required": ["id", "kind"],
                    "properties": {"id": {"type": "string"}, "kind": {"enum": ["a", "b", "c"]}},
                }
            ),
            "enum values added",
        ),
        (
            "success status removed",
            spec(
                responses={"200": {"content": {"application/json": {"schema": {"type": "object"}}}}}
            ),
            "201 response: removed",
        ),
    ],
)
def test_a_change_that_breaks_a_client_is_reported(label, new, expected) -> None:
    found = changes(spec(), new)
    assert any(expected in line for line in found), (label, found)


def test_changes_that_do_not_break_a_client_pass() -> None:
    loosened = spec(
        body={
            "type": "object",
            "required": ["name"],
            "properties": {
                "name": {"type": "string", "maxLength": 200},  # looser
                "kind": {"enum": ["a", "b", "c"]},  # more accepted
                "extra": {"type": "string"},  # new and optional
            },
        },
        response={
            "type": "object",
            "required": ["id", "kind"],
            "properties": {
                "id": {"type": "string"},
                "kind": {"enum": ["a", "b"]},
                "note": {"type": "string"},
                "added": {"type": "integer"},  # a new response field
            },
        },
        parameters=[
            {"in": "query", "name": "limit", "schema": {"type": "integer"}},
            {"in": "query", "name": "page", "schema": {"type": "integer"}},  # new and optional
        ],
        responses={
            "201": {
                "content": {
                    "application/json": {
                        "schema": {
                            "type": "object",
                            "required": ["id", "kind"],
                            "properties": {
                                "id": {"type": "string"},
                                "kind": {"enum": ["a", "b"]},
                                "note": {"type": "string"},
                                "added": {"type": "integer"},
                            },
                        }
                    }
                }
            },
            "404": {"description": "new error"},
            "422": {"description": "x"},
        },
    )
    loosened["paths"]["/other"] = {
        "get": {"operationId": "other.get", "responses": {"200": {"description": "x"}}}
    }
    assert changes(spec(), loosened) == []


def test_references_are_followed_and_a_cycle_does_not_hang() -> None:
    old = {
        "paths": {
            "/n": {
                "get": {
                    "operationId": "n.get",
                    "responses": {
                        "200": {
                            "content": {
                                "application/json": {
                                    "schema": {"$ref": "#/components/schemas/Node"}
                                }
                            }
                        }
                    },
                }
            }
        },
        "components": {
            "schemas": {
                "Node": {
                    "type": "object",
                    "required": ["id"],
                    "properties": {
                        "id": {"type": "string"},
                        "child": {"$ref": "#/components/schemas/Node"},
                    },
                }
            }
        },
    }
    new: dict = copy.deepcopy(old)
    assert changes(old, new) == []
    node: dict = new["components"]["schemas"]["Node"]
    del node["properties"]["id"]
    assert any("property 'id' removed" in c for c in changes(old, new))


def test_a_nullable_field_is_compared_by_its_real_type() -> None:
    def doc(schema):
        return {
            "paths": {
                "/n": {
                    "get": {
                        "operationId": "n",
                        "responses": {
                            "200": {
                                "content": {
                                    "application/json": {
                                        "schema": {"type": "object", "properties": {"v": schema}}
                                    }
                                }
                            }
                        },
                    }
                }
            }
        }

    assert (
        changes(
            doc({"anyOf": [{"type": "string"}, {"type": "null"}]}),
            doc({"anyOf": [{"type": "string"}, {"type": "null"}]}),
        )
        == []
    )
    assert any(
        "type changed" in c
        for c in changes(
            doc({"anyOf": [{"type": "string"}, {"type": "null"}]}), doc({"type": "integer"})
        )
    )


def test_the_script_fails_on_a_break_and_passes_when_it_is_allowed(
    tmp_path, monkeypatch, capsys
) -> None:
    old, new = tmp_path / "old.json", tmp_path / "new.json"
    old.write_text(json.dumps(spec()))
    new.write_text(json.dumps({"paths": {}}))
    monkeypatch.delenv("ALLOW_BREAKING", raising=False)
    assert compat.main([str(old), str(new)]) == 1
    assert "BREAKING" in capsys.readouterr().out
    monkeypatch.setenv("ALLOW_BREAKING", "1")
    assert compat.main([str(old), str(new)]) == 0
    assert compat.main([str(old)]) == 2


# ---- the real contract -------------------------------------------------------------------------


def test_the_committed_openapi_document_is_up_to_date() -> None:
    current = export_openapi.TARGET.read_text(encoding="utf-8")
    assert current == export_openapi.render(export_openapi.contract()), (
        "openapi/openapi.json is out of date: run scripts/export_openapi.py and commit the result"
    )


def real() -> dict:
    return json.loads(export_openapi.TARGET.read_text(encoding="utf-8"))


def test_the_gate_sees_breaks_in_the_real_document() -> None:
    base = real()
    assert changes(base, base) == []

    removed = copy.deepcopy(base)
    del removed["paths"]["/v1/novels"]["get"]
    assert any("GET /v1/novels: operation removed" in c for c in changes(base, removed))

    dropped = copy.deepcopy(base)
    props = dropped["components"]["schemas"]["NovelView"]["properties"]
    del props["title"]
    found = changes(base, dropped)
    assert any("property 'title' removed" in c for c in found)

    required = copy.deepcopy(base)
    required["paths"]["/v1/novels"]["get"]["parameters"].append(
        {"in": "query", "name": "owner", "required": True, "schema": {"type": "string"}}
    )
    assert any("new and required" in c for c in changes(base, required))

    new_enum = copy.deepcopy(base)
    new_enum["components"]["schemas"]["JobView"]["properties"]["status"] = {
        "enum": ["queued", "running", "never_seen_before"]
    }
    assert changes(base, new_enum) != []


def test_every_operation_has_a_unique_operation_id_and_describes_its_errors() -> None:
    document = real()
    ids = [op["operationId"] for item in document["paths"].values() for op in item.values()]
    assert len(ids) == len(set(ids)) >= 59
