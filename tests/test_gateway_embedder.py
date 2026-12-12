import json
import math

import httpx2
import pytest
from pydantic import SecretStr

from novelist.adapters.embeddings.gateway import EmbeddingRequestError, GatewayEmbedder

KEY = SecretStr("KEY_CANARY_55")


def embedder(handler, **kwargs) -> GatewayEmbedder:
    return GatewayEmbedder(
        "vendor/embed-model",
        base_url="https://gateway.test/v1",
        api_key=KEY,
        dimension=4,
        transport=httpx2.MockTransport(handler),
        **kwargs,
    )


def reply(vectors: list[list[float]], *, shuffle: bool = False) -> httpx2.Response:
    rows = [{"index": i, "embedding": v} for i, v in enumerate(vectors)]
    return httpx2.Response(200, json={"data": rows[::-1] if shuffle else rows})


async def test_requests_fixed_width_with_the_key_and_returns_unit_vectors() -> None:
    seen: dict = {}

    def handler(request: httpx2.Request) -> httpx2.Response:
        seen.update(json.loads(request.content), auth=request.headers["authorization"])
        return reply([[3, 4, 0, 0], [0, 0, 0, 2]], shuffle=True)

    out = await embedder(handler).embed_documents(["a", "b"])
    assert seen["model"] == "vendor/embed-model" and seen["dimensions"] == 4
    assert seen["auth"] == "Bearer KEY_CANARY_55"
    assert out == [[0.6, 0.8, 0, 0], [0, 0, 0, 1]]
    assert all(math.isclose(sum(x * x for x in v), 1) for v in out)


async def test_name_pins_the_model_and_width_so_vectors_are_never_mixed() -> None:
    assert embedder(lambda r: reply([])).name == "vendor/embed-model@4"


async def test_large_inputs_are_split_into_batches() -> None:
    sizes: list[int] = []

    def handler(request: httpx2.Request) -> httpx2.Response:
        count = len(json.loads(request.content)["input"])
        sizes.append(count)
        return reply([[1, 0, 0, 0]] * count)

    await embedder(handler, batch_size=2).embed_documents(["a", "b", "c", "d", "e"])
    assert sizes == [2, 2, 1]


@pytest.mark.parametrize(
    "response",
    [
        reply([[1, 0, 0]]),  # wrong width
        reply([[1, 0, 0, 0], [1, 0, 0, 0]]),  # wrong count
        reply([[0, 0, 0, 0]]),  # zero vector
        reply([[1e308, 0, 0, 0]]),
        httpx2.Response(200, json={"unexpected": True}),
        httpx2.Response(200, content=b"<html>"),
    ],
)
async def test_a_bad_response_is_an_error_not_stored_data(response: httpx2.Response) -> None:
    with pytest.raises(EmbeddingRequestError):
        await embedder(lambda r: response).embed_query("x")


async def test_transient_status_is_retried_but_a_client_error_is_not() -> None:
    calls = {"n": 0}

    def flaky(request: httpx2.Request) -> httpx2.Response:
        calls["n"] += 1
        return httpx2.Response(503) if calls["n"] < 2 else reply([[1, 0, 0, 0]])

    assert await embedder(flaky).embed_query("x") == [1, 0, 0, 0]
    assert calls["n"] == 2

    calls["n"] = 0

    def rejected(request: httpx2.Request) -> httpx2.Response:
        calls["n"] += 1
        return httpx2.Response(401, text="PROVIDER_BODY_ECHOES_INPUT_PRIVATE_TEXT")

    with pytest.raises(EmbeddingRequestError) as error:
        await embedder(rejected).embed_query("PRIVATE_TEXT")
    assert calls["n"] == 1
    assert "PROVIDER_BODY" not in str(error.value) and "PRIVATE_TEXT" not in str(error.value)
    assert "KEY_CANARY" not in repr(error.value) and "KEY_CANARY" not in repr(KEY)


async def test_a_connection_failure_gives_a_clean_error() -> None:
    def down(request: httpx2.Request) -> httpx2.Response:
        raise httpx2.ConnectError("boom KEY_CANARY_55", request=request)

    with pytest.raises(EmbeddingRequestError) as error:
        await embedder(down, attempts=2).embed_query("x")
    assert "KEY_CANARY" not in str(error.value) and error.value.__cause__ is None


@pytest.mark.parametrize(
    "url", ["http://remote.test/v1", "https://u:p@gw.test/v1", "https://gw.test/v1?k=1"]
)
def test_unsafe_endpoints_are_refused_before_a_key_is_used(url: str) -> None:
    with pytest.raises(ValueError, match="HTTPS"):
        GatewayEmbedder("m", base_url=url, api_key=KEY)
