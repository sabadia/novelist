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


def target_of(command: Any) -> str:
    callback = command.callback
    return f"{callback.__module__}.{callback.__name__}"


def test_every_api_operation_has_a_command_and_every_command_names_a_real_operation() -> None:
    operations = api_operations()
    assert operations - set(OPERATIONS) == set(), "an API operation has no CLI command"
    assert set(OPERATIONS) - operations == set(), "a CLI command names an operation that is gone"
    assert len(operations) >= 59


def test_each_registered_operation_is_a_command_on_the_command_line() -> None:
    on_the_line = {target_of(c) for c in commands().values() if c.callback is not None}
    missing = {op for op, target in OPERATIONS.items() if target not in on_the_line}
    assert missing == set(), f"registered but not reachable from `novelist`: {sorted(missing)}"


def test_every_operation_command_can_print_json() -> None:
    by_target: dict[str, list[Any]] = {}
    for command in commands().values():
        by_target.setdefault(target_of(command), []).append(command)
    for op, target in OPERATIONS.items():
        for command in by_target[target]:
            options = {o for p in command.params for o in getattr(p, "opts", [])}
            assert "--json" in options, f"{op} ({command.name}) has no --json"


def test_no_command_takes_a_credential_as_an_argument() -> None:
    """A secret on a command line shows in the process list and in shell history."""
    forbidden = re.compile(r"secret|password|passwd|api[-_]?key|bearer|(?<!_)token(?!_id)", re.I)
    for name, command in commands().items():
        for param in command.params:
            for spelled in [*(getattr(param, "opts", []) or []), param.name or ""]:
                if "idempotency" in spelled:
                    continue  # a retry key, not a credential
                assert not forbidden.search(spelled), f"`{name}` takes {spelled}"
