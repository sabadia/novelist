"""The local embedder. The real-model test needs the weights, so it only runs on request:

    NOVELIST_TEST_EMBEDDING_MODEL=BAAI/bge-m3 \\
        uv run --with sentence-transformers pytest tests/test_local_embedder.py
"""

import importlib.util
import math
import os
import sys

import pytest

from novelist.adapters.embeddings.local import SentenceTransformerEmbedder


async def test_a_missing_library_gives_an_instruction_not_a_traceback(
    monkeypatch: pytest.MonkeyPatch,
) -> None:
    monkeypatch.setitem(sys.modules, "sentence_transformers", None)  # makes the import fail
    with pytest.raises(RuntimeError, match="pip install sentence-transformers"):
        await SentenceTransformerEmbedder("anything").embed_query("hello")


def test_creating_the_embedder_loads_nothing() -> None:
    embedder = SentenceTransformerEmbedder("BAAI/bge-m3")
    assert embedder.name == "BAAI/bge-m3" and embedder.dimension == 1024
    assert embedder._model is None


MODEL = os.environ.get("NOVELIST_TEST_EMBEDDING_MODEL")
HAS_LIBRARY = importlib.util.find_spec("sentence_transformers") is not None


@pytest.mark.skipif(
    MODEL is None or not HAS_LIBRARY,
    reason="set NOVELIST_TEST_EMBEDDING_MODEL and run with --with sentence-transformers",
)
async def test_the_real_model_embeds_english_and_bangla_into_unit_vectors() -> None:
    assert MODEL is not None
    embedder = SentenceTransformerEmbedder(MODEL)
    docs = [
        "The boat drifted past the breakwater at dawn.",
        "Nobody remembered the winter market.",
        "ঘণ্টাঘরে মারা একা দাঁড়িয়ে ছিল।",
    ]
    vectors = await embedder.embed_documents(docs)
    assert [len(v) for v in vectors] == [1024] * 3
    assert all(math.isclose(math.sqrt(sum(x * x for x in v)), 1.0, abs_tol=1e-3) for v in vectors)

    def cosine(a: list[float], b: list[float]) -> float:
        return sum(x * y for x, y in zip(a, b, strict=True))

    ship = await embedder.embed_query("a vessel at sea")
    assert cosine(ship, vectors[0]) > cosine(ship, vectors[1]), "meaning, not shared words"
    bell = await embedder.embed_query("মারা ঘণ্টাঘরে")
    assert cosine(bell, vectors[2]) > cosine(bell, vectors[1])
