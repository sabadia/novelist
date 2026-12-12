"""Shared pieces of the commands: exit codes, output, and running async code."""

from __future__ import annotations

import asyncio
import json
from collections.abc import Callable, Coroutine
from typing import Any, NoReturn

import typer
from sqlalchemy.exc import SQLAlchemyError

from novelist.adapters.model_config import ModelConfigError
from novelist.application.ports import JobStateError, NotFoundError

OK, FAILED, INVALID, DENIED, CONFLICT = 0, 1, 2, 3, 4


def run[T](fn: Callable[[], Coroutine[Any, Any, T]]) -> T:
    try:
        return asyncio.run(fn())
    except NotFoundError as error:
        fail(str(error), FAILED)
    except (JobStateError, ValueError) as error:
        fail(str(error), CONFLICT if isinstance(error, JobStateError) else INVALID)
    except (ModelConfigError, RuntimeError) as error:
        fail(str(error), INVALID)
    except SQLAlchemyError:
        # The driver's message can carry query parameters, which can hold the author's text.
        fail("The database refused the request.", FAILED)


def fail(message: str, code: int) -> NoReturn:
    typer.echo(message, err=True)
    raise typer.Exit(code)


def emit(value: Any, *, as_json: bool, text: str) -> None:
    typer.echo(json.dumps(value, default=str, ensure_ascii=False) if as_json else text)


def parse_id(value: str) -> str:
    """An id is a UUID; anything else is a mistake to report, not a query to send."""
    import uuid

    try:
        return str(uuid.UUID(value))
    except ValueError:
        fail(f"{value!r} is not an id.", INVALID)
