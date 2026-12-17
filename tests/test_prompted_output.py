"""A model that ignores tool definitions can still return structured output: as prompted JSON."""

import json
import threading
from collections.abc import Iterator
from http.server import BaseHTTPRequestHandler, ThreadingHTTPServer

import pytest
from pydantic import SecretStr

from novelist.adapters.model_config import ModelConfigError, load_registry
from novelist.adapters.model_registry import ModelSpec, Provider, build_model
from novelist.agents.roles import Draft, RoleDeps, role_agent
from novelist.application.routing import Role

PROSE = "The lamp went out and Dana laughed."


class _Endpoint(BaseHTTPRequestHandler):
    """An OpenAI-style chat endpoint that, like some agent wrappers, ignores tool definitions: it
    answers in text, as JSON only when the prompt asked for it."""

    seen: list[dict] = []  # noqa: RUF012

    def do_POST(self) -> None:
        body = json.loads(self.rfile.read(int(self.headers["Content-Length"])))
        type(self).seen.append(body)
        text = json.dumps({"prose": PROSE})
        reply = {
            "id": "x",
            "object": "chat.completion",
            "created": 0,
            "model": body["model"],
            "choices": [
                {
                    "index": 0,
                    "finish_reason": "stop",
                    "message": {"role": "assistant", "content": text},
                }
            ],
            "usage": {"prompt_tokens": 5, "completion_tokens": 5, "total_tokens": 10},
        }
        payload = json.dumps(reply).encode()
        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(payload)))
        self.end_headers()
        self.wfile.write(payload)

    def log_message(self, format: str, *args: object) -> None:  # noqa: A002  (the base's name)
        # keep the test output quiet
        pass


@pytest.fixture
def endpoint() -> Iterator[str]:
    _Endpoint.seen = []
    server = ThreadingHTTPServer(("127.0.0.1", 0), _Endpoint)
    threading.Thread(target=server.serve_forever, daemon=True).start()
    yield f"http://127.0.0.1:{server.server_address[1]}/v1"
    server.shutdown()


async def write(spec: ModelSpec) -> Draft:
    agent = role_agent(Role.NOVELIST, "en", model=build_model(spec))
    result = await agent.run("Write the scene.", deps=RoleDeps(addendum=""))
    assert isinstance(result.output, Draft)
    return result.output


async def test_prompted_output_puts_the_schema_in_the_prompt_and_reads_the_reply(
    endpoint: str,
) -> None:
    spec = ModelSpec(
        Provider.OPENAI_COMPATIBLE, "m", endpoint, SecretStr("k"), structured_output="prompted"
    )
    draft = await write(spec)
    assert draft.prose == PROSE
    request = _Endpoint.seen[0]
    assert "tools" not in request and "tool_choice" not in request
    assert request["response_format"] == {"type": "json_object"}
    assert "prose" in json.dumps(request["messages"])  # the schema travels in the instructions


async def test_the_default_still_asks_for_a_tool_call(endpoint: str) -> None:
    await write(ModelSpec(Provider.OPENAI_COMPATIBLE, "m", endpoint, SecretStr("k")))
    request = _Endpoint.seen[0]
    assert request["tools"] and request["tool_choice"]
    assert "response_format" not in request


def test_prompted_output_is_only_for_models_that_can_take_it() -> None:
    with pytest.raises(ValueError, match="Prompted output"):
        ModelSpec(Provider.ANTHROPIC, "m", structured_output="prompted")
    with pytest.raises(ValueError, match="structured_output"):
        ModelSpec(Provider.OLLAMA, "m", structured_output="json")


def test_the_models_file_reads_the_option_and_refuses_a_wrong_value(tmp_path) -> None:
    def load(value: str):
        path = tmp_path / "models.toml"
        path.write_text(
            f'[[tiers.premium]]\nprovider = "ollama"\nmodel = "m"\nstructured_output = "{value}"\n'
        )
        return load_registry(path, {})

    from novelist.application.routing import Tier

    assert load("prompted").candidates(Role.NOVELIST, "en")[0].structured_output == "prompted"
    assert Tier.PREMIUM
    with pytest.raises(ModelConfigError, match="structured_output"):
        load("json")
