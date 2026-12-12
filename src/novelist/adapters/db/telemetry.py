"""Database telemetry that stays quiet: a timing metric for every statement, and a log line only
for a slow or failed one.

The generic asyncpg instrumentor makes one span per statement, so a scene produced over a hundred
(``BEGIN``, ``COMMIT``, ``ROLLBACK`` and every read). Nobody reads those; they bury the spans that
matter. Here every statement feeds a duration histogram, so volume and percentiles stay visible,
and only the two things worth a line get one:

- a statement slower than ``slow_ms``: its kind and table, and how long it took;
- a statement that failed: its kind, table and the exception's class.

Neither carries the SQL text, a bound value or an error message: the message of a database error
repeats the bound values, which are the author's text.
"""

from __future__ import annotations

import re
import time
from typing import Any

import logfire
from sqlalchemy import event as sa_event
from sqlalchemy.engine import ExceptionContext
from sqlalchemy.ext.asyncio import AsyncEngine

from novelist.application.telemetry import event

DEFAULT_SLOW_MS = 250.0
_TABLE = re.compile(r"\b(?:from|into|update|join)\s+\"?([a-z_][a-z0-9_]*)", re.IGNORECASE)
_STARTED = "novelist_started"


def statement_shape(statement: str) -> tuple[str, str]:
    """The kind (``SELECT``) and first table of a statement: a label, never the text."""
    words = statement.split(None, 1)
    kind = re.sub(r"[^A-Za-z]", "", words[0]).upper()[:12] if words else ""
    table = _TABLE.search(statement)
    return kind or "OTHER", table.group(1).lower() if table else ""


def watch_statements(engine: AsyncEngine, *, slow_ms: float = DEFAULT_SLOW_MS) -> None:
    """Time every statement the engine runs and report only the slow and the failed."""
    duration = logfire.metric_histogram(
        "novelist.db.statement.duration", unit="ms", description="Database statement duration"
    )
    failures = logfire.metric_counter(
        "novelist.db.statement.errors", description="Database statements that raised"
    )
    target = engine.sync_engine

    @sa_event.listens_for(target, "before_cursor_execute")
    def _start(
        conn: Any, cursor: Any, statement: str, params: Any, context: Any, many: bool
    ) -> None:
        if context is not None:
            setattr(context, _STARTED, time.perf_counter())

    @sa_event.listens_for(target, "after_cursor_execute")
    def _finish(
        conn: Any, cursor: Any, statement: str, params: Any, context: Any, many: bool
    ) -> None:
        started = getattr(context, _STARTED, None)
        if started is None:
            return
        ms = (time.perf_counter() - started) * 1000
        kind, table = statement_shape(statement)
        duration.record(ms, {"kind": kind})
        if ms >= slow_ms:
            event("warn", "db.slow_statement", kind=kind, table=table, ms=round(ms, 1))

    @sa_event.listens_for(target, "handle_error")
    def _failed(context: ExceptionContext) -> None:
        kind, table = statement_shape(context.statement or "")
        error = type(context.original_exception or context.sqlalchemy_exception).__name__
        failures.add(1, {"kind": kind})
        event("error", "db.statement_failed", kind=kind, table=table, error_type=error)
