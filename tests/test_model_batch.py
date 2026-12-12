from collections.abc import Sequence
from datetime import timedelta

import pytest
from pydantic_ai.capabilities import Caching
from pydantic_ai.messages import ModelMessage, ModelResponse, ToolCallPart
from pydantic_ai.models.batch import Batch, EncodedBatchRequest
from pydantic_ai.models.function import AgentInfo, FunctionModel
from pydantic_ai.models.test import TestModel

from novelist.agents.batch import run_bulk
from novelist.agents.roles import Summary, role_agent
from novelist.application.routing import Role


async def test_cache_marks_stable_instructions_not_per_scene_messages() -> None:
    def render(_messages: list[ModelMessage], info: AgentInfo) -> ModelResponse:
        assert info.instructions and info.instructions.endswith("Stable story foundation")
        return ModelResponse(parts=[ToolCallPart(info.output_tools[0].name, {"prose": "Scene"})])

    agent = role_agent(Role.NOVELIST, "en", stable_prefix="Stable story foundation")
    assert Caching(messages=False).get_model_settings() == {"cache": {"messages": False}}
    with agent.override(model=FunctionModel(render)):
        await agent.run("Changing scene brief")


async def test_bulk_submits_a_real_in_memory_batch() -> None:
    sizes: list[int] = []

    class Recorder(TestModel):
        async def batch_create(self, requests: Sequence[EncodedBatchRequest]) -> Batch:
            sizes.append(len(requests))
            return await super().batch_create(requests)

    model = Recorder(custom_output_args={"summary": "Rain ended.", "unresolved_threads": []})
    results = await run_bulk(
        Role.SUMMARIZER,
        "en",
        model,
        ["first", "second"],
        max_wait=timedelta(seconds=1),
        poll_interval=timedelta(milliseconds=5),
    )
    assert sizes == [2]
    assert results == [Summary(summary="Rain ended.", unresolved_threads=[])] * 2


async def test_bulk_never_silently_falls_back_to_unbatched_calls() -> None:
    class NoBatch(TestModel):
        @property
        def batch_max_requests(self) -> None:
            return None

    with pytest.raises(ValueError, match="does not support batch"):
        await run_bulk(Role.EXTRACTOR, "bn", NoBatch(), ["synthetic passage"])
