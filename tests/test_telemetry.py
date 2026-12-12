import json

import pytest
from logfire.testing import CaptureLogfire

from novelist.application.telemetry import metadata, span
from tests.support.scripted import Script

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


async def test_embedding_calls_are_traced_without_headers_or_bodies(
    capfire: CaptureLogfire,
) -> None:
    import httpx2
    from pydantic import SecretStr

    from novelist.adapters.embeddings.gateway import GatewayEmbedder
    from novelist.adapters.telemetry import instrument_libraries

    instrument_libraries()

    def reply(request: httpx2.Request) -> httpx2.Response:
        data = [{"index": 0, "embedding": [1.0, 0.0], "note": "RESPONSE_CANARY"}]
        return httpx2.Response(200, json={"data": data}, headers={"X-Note": "HEADER_CANARY"})

    embedder = GatewayEmbedder(
        "m",
        base_url="https://gateway.test/v1",
        api_key=SecretStr("KEY_CANARY"),
        dimension=2,
        transport=httpx2.MockTransport(reply),
    )
    await embedder.embed_documents([PROSE])
    await embedder.aclose()
    spans = capfire.exporter.exported_spans_as_dict()
    dump = json.dumps(spans, default=str)
    assert any("gateway.test/v1/embeddings" in json.dumps(s, default=str) for s in spans)
    for canary in ("Mara walked", "KEY_CANARY", "RESPONSE_CANARY", "HEADER_CANARY"):
        assert canary not in dump, canary


async def test_an_agent_built_outside_our_runner_records_no_content(
    capfire: CaptureLogfire,
) -> None:
    from pydantic_ai import Agent
    from pydantic_ai.models.test import TestModel

    from novelist.adapters.telemetry import instrument_libraries

    instrument_libraries()
    agent = Agent(TestModel(custom_output_text="REPLY_CANARY"), instructions="INSTRUCTION_CANARY")
    await agent.run(PROSE)
    spans = capfire.exporter.exported_spans_as_dict()
    dump = json.dumps(spans, default=str)
    assert any("chat" in s["name"] or "agent" in s["name"] for s in spans)  # it was traced
    for canary in ("Mara walked", "REPLY_CANARY", "INSTRUCTION_CANARY"):
        assert canary not in dump, canary


async def test_each_role_run_is_traced_once_not_twice(sessions, capfire: CaptureLogfire) -> None:
    from novelist.adapters.telemetry import instrument_libraries

    instrument_libraries()
    from tests.integration.test_pipeline import run_setup

    await run_setup(sessions, Script())
    names = [s["name"] for s in capfire.exporter.exported_spans_as_dict()]
    assert names.count("invoke_agent architect-en") == 1
    assert names.count("invoke_agent outliner-en") == 1
