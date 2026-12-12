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
from typing import Any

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
    """A span named by a fixed label (a name is a code, not a template for prose)."""
    kept, dropped = metadata(attributes)
    if dropped:
        kept["telemetry.dropped_attributes"] = dropped
    with logfire.span(name, **kept) as active:
        yield active
