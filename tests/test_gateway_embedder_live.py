"""Opt-in check against a real gateway. It sends two short synthetic sentences and nothing else.

    set -a; . ./.env; set +a
    uv run pytest tests/test_gateway_embedder_live.py

Needs OPENAI_BASE_URL, OPENAI_API_KEY and NOVELIST_TEST_GATEWAY_EMBEDDING_MODEL.
"""

import math
import os

import pytest
from pydantic import SecretStr

from novelist.adapters.embeddings.gateway import GatewayEmbedder

MODEL = os.environ.get("NOVELIST_TEST_GATEWAY_EMBEDDING_MODEL")
URL, KEY = os.environ.get("OPENAI_BASE_URL"), os.environ.get("OPENAI_API_KEY")


@pytest.mark.skipif(not (MODEL and URL and KEY), reason="set the gateway variables to run")
async def test_a_real_gateway_returns_unit_vectors_in_both_scripts() -> None:
    assert MODEL and URL and KEY
    embedder = GatewayEmbedder(MODEL, base_url=URL, api_key=SecretStr(KEY))
    try:
        english, bangla = await embedder.embed_documents(
            ["The boat drifted past the breakwater at dawn.", "ঘণ্টাঘরে মারা একা দাঁড়িয়ে ছিল।"]
        )
        query = await embedder.embed_query("a boat at dawn")
    finally:
        await embedder.aclose()
    for vector in (english, bangla, query):
        assert len(vector) == 1024 and math.isclose(sum(x * x for x in vector), 1, rel_tol=1e-6)
    similarity = lambda a, b: sum(x * y for x, y in zip(a, b, strict=True))  # noqa: E731
    assert similarity(query, english) > similarity(query, bangla)
