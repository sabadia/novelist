"""Spans that carry metadata only: ids, counts, codes and short labels, never prose.

The pipeline handles an author's text, so telemetry is held to the rule the logs follow. ``span``
keeps an attribute only if it is a number, a boolean or a short string (an id or a code); anything
else is dropped and counted, and a test plants prose in a run and looks for it in every exported
span. With no exporter configured these are no-ops.
"""

from __future__ import annotations

import os
from collections.abc import Generator, Mapping
from contextlib import contextmanager
from typing import Any, Literal

import logfire

# Spans are optional: a process that never configures an exporter (the CLI, a test) should not warn.
os.environ.setdefault("LOGFIRE_IGNORE_NO_CONFIG", "1")

MAX_LABEL = 80  # long enough for an id or a code, too short for a sentence


def metadata(attributes: Mapping[str, Any]) -> tuple[dict[str, Any], int]:
    """The attributes that are safe to export, and how many were dropped."""
    kept: dict[str, Any] = {}
    dropped = 0
    for key, value in attributes.items():
        if isinstance(value, bool | int | float) or (
            isinstance(value, str) and len(value) <= MAX_LABEL
        ):
            kept[key] = value
        else:
            dropped += 1
    return kept, dropped


@contextmanager
def span(name: str, **attributes: Any) -> Generator[Any]:
    """A span named by a fixed label (a name is a code, not a template for prose).

    A failure is recorded as the exception's class and the span's error level, never its message:
    a database error's message carries the bound values, which are the author's text. The exception
    still propagates unchanged.
    """
    kept, dropped = metadata(attributes)
    if dropped:
        kept["telemetry.dropped_attributes"] = dropped
    failure: BaseException | None = None
    with logfire.span(name, **kept) as active:
        try:
            yield active
        except BaseException as error:
            active.set_attribute("error.type", type(error).__name__)
            active.set_level("error")
            failure = error
    if failure is not None:
        raise failure


def event(level: Literal["info", "warn", "error"], name: str, **attributes: Any) -> None:
    """One metadata-only log event (a point in time, no span), for the rare thing worth a line."""
    kept, dropped = metadata(attributes)
    if dropped:
        kept["telemetry.dropped_attributes"] = dropped
    logfire.log(level, name, attributes=kept)
