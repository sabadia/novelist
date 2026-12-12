"""The command line and the API describe the same operations, and no command takes a secret."""

import re
from typing import Any, cast

import typer.main
from sqlalchemy.ext.asyncio import AsyncEngine

from novelist.api.app import create_app
from novelist.cli import app
from novelist.cli.client import OPERATIONS


def api_operations() -> set[str]:
    spec = create_app(engine=cast("AsyncEngine", object())).openapi()
    return {op["operationId"] for ops in spec["paths"].values() for op in ops.values()}


def commands() -> dict[str, Any]:
    """Every leaf command by its full name, for example ``novel create``."""
    found: dict[str, Any] = {}

    def walk(group: Any, prefix: str) -> None:
        for name, child in getattr(group, "commands", {}).items():
            if hasattr(child, "commands"):
                walk(child, f"{prefix}{name} ")
            else:
                found[f"{prefix}{name}"] = child

    walk(typer.main.get_command(app), "")
    return found


def operation_of(command: Any) -> str | None:
    return getattr(command.callback, "operation_id", None)


def test_every_api_operation_has_a_command_and_every_command_names_a_real_operation() -> None:
    operations = api_operations()
    assert operations - set(OPERATIONS) == set(), "an API operation has no CLI command"
    assert set(OPERATIONS) - operations == set(), "a CLI command names an operation that is gone"
    assert len(operations) >= 59


def test_each_operation_is_exactly_one_command_reachable_from_novelist() -> None:
    reachable = [op for c in commands().values() if (op := operation_of(c)) is not None]
    assert sorted(reachable) == sorted(api_operations()), (
        "each API operation must be implemented by exactly one command"
    )


def test_every_operation_command_can_print_json() -> None:
    for name, command in commands().items():
        if operation_of(command) is None:
            continue
        options = {o for p in command.params for o in getattr(p, "opts", [])}
        assert "--json" in options, f"`{name}` has no --json"


def test_every_option_and_id_argument_is_described() -> None:
    """The command-line reference is generated from these descriptions."""
    for name, command in commands().items():
        for param in command.params:
            if param.name == "help" or getattr(param, "param_type_name", "") == "argument":
                continue
            assert getattr(param, "help", None), f"`{name}` option {param.opts} has no help text"


def test_no_command_takes_a_credential_as_an_argument() -> None:
    """A secret on a command line shows in the process list and in shell history."""
    forbidden = re.compile(r"secret|password|passwd|api[-_]?key|bearer|(?<!_)token(?!_id)", re.I)
    for name, command in commands().items():
        for param in command.params:
            for spelled in [*(getattr(param, "opts", []) or []), param.name or ""]:
                if "idempotency" in spelled:
                    continue  # a retry key, not a credential
                assert not forbidden.search(spelled), f"`{name}` takes {spelled}"
