import traceback

import pytest
from opentelemetry.sdk.trace import TracerProvider
from opentelemetry.sdk.trace.export import SimpleSpanProcessor
from opentelemetry.sdk.trace.export.in_memory_span_exporter import InMemorySpanExporter
from pydantic_ai.exceptions import ModelHTTPError
from pydantic_ai.messages import ModelMessage, ModelResponse
from pydantic_ai.models.function import AgentInfo, FunctionModel
from pydantic_ai.models.test import TestModel

from novelist.agents.roles import role_agent
from novelist.agents.telemetry import ModelRunFailedError, private_errors, private_instrumentation
from novelist.application.routing import Role


async def test_private_role_agent_does_not_expose_payloads(
    caplog: pytest.LogCaptureFixture,
) -> None:
    prompt, output, provider_body = "PRIVATE_PROMPT_431", "PRIVATE_PROSE_431", "PRIVATE_BODY_431"
    exporter = InMemorySpanExporter()
    provider = TracerProvider()
    provider.add_span_processor(SimpleSpanProcessor(exporter))
    agent = role_agent(Role.NOVELIST, "en")

    def fail(_messages: list[ModelMessage], _info: AgentInfo) -> ModelResponse:
        raise ModelHTTPError(400, "test-model", body={"detail": provider_body})

    try:
        # Override just the tracer destination, not any of the privacy settings or the error hook.
        with agent.override(capabilities=[private_errors(), private_instrumentation(provider)]):
            with agent.override(model=TestModel(custom_output_args={"prose": output})):
                await agent.run(prompt)
            with (
                agent.override(model=FunctionModel(fail)),
                pytest.raises(ModelRunFailedError) as error,
            ):
                await agent.run(prompt)
        spans = exporter.get_finished_spans()
        assert len(spans) >= 2 and any(span.attributes for span in spans)
        surfaces = "\n".join(span.to_json() for span in spans)
        surfaces += caplog.text + "".join(traceback.format_exception(error.value))
        assert error.value.__context__ is None
        for private in (prompt, output, provider_body):
            assert private not in surfaces
    finally:
        provider.shutdown()
