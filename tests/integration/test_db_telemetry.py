"""Database telemetry is quiet (no span per statement) and private (no SQL values, no messages)."""

import json

import pytest
from logfire.testing import CaptureLogfire
from sqlalchemy import text
from sqlalchemy.exc import DBAPIError
from sqlalchemy.ext.asyncio import create_async_engine

from novelist.adapters.db.telemetry import statement_shape, watch_statements
from novelist.application.telemetry import span

CANARY = "PROSE_CANARY Mara walked to the harbor"


@pytest.mark.parametrize(
    ("sql", "shape"),
    [
        ("SELECT id FROM passages WHERE novel_id = $1", ("SELECT", "passages")),
        ("INSERT INTO scene_revisions (id) VALUES ($1)", ("INSERT", "scene_revisions")),
        ("UPDATE jobs SET status = $1", ("UPDATE", "jobs")),
        ("BEGIN;", ("BEGIN", "")),
        ("", ("OTHER", "")),
    ],
)
def test_a_statement_is_reduced_to_a_kind_and_a_table(sql: str, shape: tuple[str, str]) -> None:
    assert statement_shape(sql) == shape


async def test_routine_statements_make_no_spans_but_are_timed(
    database_url: str, capfire: CaptureLogfire
) -> None:
    engine = create_async_engine(database_url)
    watch_statements(engine, slow_ms=10_000)
    async with engine.connect() as connection:
        for _ in range(5):
            await connection.execute(text("select :v"), {"v": CANARY})
    await engine.dispose()
    assert capfire.exporter.exported_spans_as_dict() == []  # nothing per statement
    metrics = json.dumps(capfire.get_collected_metrics(), default=str)
    assert "novelist.db.statement.duration" in metrics and '"kind": "SELECT"' in metrics
    assert CANARY not in metrics


async def test_a_slow_statement_is_logged_with_its_shape_and_no_values(
    database_url: str, capfire: CaptureLogfire
) -> None:
    engine = create_async_engine(database_url)
    watch_statements(engine, slow_ms=20)
    async with engine.connect() as connection:
        await connection.execute(text("select pg_sleep(0.08), :v"), {"v": CANARY})
    await engine.dispose()
    spans = capfire.exporter.exported_spans_as_dict()
    slow = [s for s in spans if s["name"] == "db.slow_statement"]
    assert len(slow) == 1 and slow[0]["attributes"]["kind"] == "SELECT"
    assert slow[0]["attributes"]["ms"] >= 20
    assert CANARY not in json.dumps(spans, default=str)


async def test_a_failed_statement_is_logged_without_its_message_or_values(
    database_url: str, capfire: CaptureLogfire
) -> None:
    engine = create_async_engine(database_url)
    watch_statements(engine)
    with pytest.raises(DBAPIError), span("scene.write", scene_id="s1"):
        async with engine.connect() as connection:
            await connection.execute(text("select cast(:v as integer)"), {"v": CANARY})
    await engine.dispose()
    spans = capfire.exporter.exported_spans_as_dict()
    by_name = {s["name"]: s for s in spans}
    assert by_name["db.statement_failed"]["attributes"]["error_type"]
    assert by_name["scene.write"]["attributes"]["error.type"] == "DataError"
    assert CANARY not in json.dumps(spans, default=str)  # not in the log, not in the span either
    assert CANARY not in json.dumps(capfire.get_collected_metrics(), default=str)
