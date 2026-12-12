import json

import pytest
from logfire.testing import CaptureLogfire

from novelist.application.telemetry import metadata, span

PROSE = "Mara walked to the harbor and counted the ropes by the lamp. " * 4


def test_only_numbers_booleans_and_short_labels_are_kept() -> None:
    kept, dropped = metadata(
        {
            "job_id": "01a2",
            "words": 712,
            "ok": True,
            "ratio": 0.5,
            "scene": PROSE,
            "x": {"a": 1},
            "l": [1],
        }
    )
    assert kept == {"job_id": "01a2", "words": 712, "ok": True, "ratio": 0.5}
    assert dropped == 3


def test_a_span_exports_its_metadata_and_never_the_prose(capfire: CaptureLogfire) -> None:
    with span("scene.write", scene_id="s1", words=700, draft=PROSE):
        pass
    exported = json.dumps(capfire.exporter.exported_spans_as_dict(), default=str)
    assert "scene.write" in exported and "s1" in exported
    assert "Mara walked" not in exported
    assert '"telemetry.dropped_attributes": 1' in exported or "dropped_attributes" in exported


@pytest.mark.parametrize("value", [None, b"bytes", ("a", "b")])
def test_other_types_are_dropped_too(value: object) -> None:
    assert metadata({"k": value}) == ({}, 1)
