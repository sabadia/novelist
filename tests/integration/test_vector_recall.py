"""Vector recall against a real PostgreSQL with pgvector, using a deterministic fake embedder."""

from __future__ import annotations

import hashlib
import math
import re
from collections.abc import Sequence

import pytest
from sqlalchemy import text
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession, async_sessionmaker

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.domain.manuscript import Language
from novelist.memory.indexing import embed_pending
from novelist.memory.retrieval import RecallRequest, Retriever
from tests.integration.test_recall import World

pytestmark = pytest.mark.integration

# Words that mean the same thing share a feature, so a query can match a passage it shares no
# word with: exactly what a real embedding does and a text search cannot.
SAME = {"vessel": "boat", "ship": "boat", "দাঁড়": "boat"}


class BagOfWords:
    """1024-wide, normalised, deterministic. Not a language model: it only needs to be stable."""

    dimension = 1024

    def __init__(self, name: str = "bag-1") -> None:
        self.name = name

    def _vector(self, body: str) -> list[float]:
        v = [0.0] * self.dimension
        for word in re.findall(r"\w+", body.lower()):
            key = SAME.get(word, word)
            v[int(hashlib.md5(key.encode()).hexdigest(), 16) % self.dimension] += 1.0  # noqa: S324
        norm = math.sqrt(sum(x * x for x in v)) or 1.0
        return [x / norm for x in v]

    async def embed_documents(self, texts: Sequence[str]) -> list[list[float]]:
        return [self._vector(t) for t in texts]

    async def embed_query(self, text: str) -> list[float]:
        return self._vector(text)


async def empty(sessions: async_sessionmaker[AsyncSession], language: Language = "en") -> World:
    world = World(sessions, language)
    await world.create()
    return world


async def nearest(world: World, query: str, *, before: int = 99, model: str = "bag-1") -> list[str]:
    vector = await BagOfWords().embed_query(query)
    async with SqlUnitOfWork(world.sessions) as uow:
        found = await uow.passages.by_vector(
            world.novel_id, world.branch_id, model, vector, before_ordinal=before, limit=10
        )
    return [p.text for p in found]


async def embed(world: World, embedder: BagOfWords | None = None) -> int:
    async with SqlUnitOfWork(world.sessions) as uow:
        done = await embed_pending(uow.passages, embedder or BagOfWords(), world.novel_id)
        await uow.commit()
    return done


async def test_a_passage_with_no_shared_word_is_found_by_meaning(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    world = await empty(sessions)
    await world.write(5, "The boat drifted past the breakwater at dawn.")
    await world.write(6, "Nobody remembered the winter market.")
    await embed(world)
    assert (await nearest(world, "the vessel"))[
        0
    ] == "The boat drifted past the breakwater at dawn."
    assert await world.search("fulltext", ["vessel"]) == [], "the text channels cannot see it"
    assert await world.search("similar", ["vessel"]) == []


async def test_bangla_is_embedded_and_found_like_english(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    world = await empty(sessions, "bn")
    await world.write(1, "ঘণ্টাঘরে মারা একা দাঁড়িয়ে ছিল।")
    await world.write(2, "বাজারে কেউ কিছু কিনল না।")
    await embed(world)
    found = await nearest(world, "ঘণ্টাঘরে মারা")
    assert found[0].startswith("ঘণ্টাঘরে")


async def test_only_current_revisions_are_embedded_and_a_second_run_does_nothing(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    world = await empty(sessions)
    first = await world.write(1, "The old bell rang once.")
    await world.write(1, "The new bell rang twice.", parent=first)
    assert await embed(world) == 1, "the superseded revision's passage is not embedded"
    assert await embed(world) == 0
    assert await nearest(world, "old bell") == ["The new bell rang twice."]


async def test_recall_never_shows_the_future_or_another_models_vectors(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    world = await empty(sessions)
    await world.write(1, "The boat left early.")
    await world.write(9, "The boat returned late.")
    await embed(world)
    assert await nearest(world, "boat", before=5) == ["The boat left early."]
    assert await nearest(world, "boat", model="some-other-model") == []


async def test_changing_the_model_re_embeds_and_the_old_vectors_stop_matching(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    world = await empty(sessions)
    await world.write(1, "The boat left early.")
    await embed(world, BagOfWords("bag-1"))
    assert await embed(world, BagOfWords("bag-2")) == 1
    assert await nearest(world, "boat", model="bag-1") == []
    assert await nearest(world, "boat", model="bag-2") == ["The boat left early."]


async def test_the_database_refuses_a_vector_of_the_wrong_width_or_one_without_a_model(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    world = await empty(sessions)
    await world.write(1, "The boat left early.")
    async with SqlUnitOfWork(sessions) as uow:
        (p,) = await uow.passages.unembedded(world.novel_id, "m", limit=5)
        with pytest.raises(ValueError, match="1024"):
            await uow.passages.store_embeddings("m", {p.id: [0.1, 0.2]})
        await uow.passages.store_embeddings("m", {p.id: [0.0] * 1024})
        with pytest.raises(IntegrityError):
            await uow.passages._s.execute(text("UPDATE passages SET embedding_model = NULL"))


async def test_another_novels_passages_are_never_returned(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    mine, theirs = await empty(sessions), await empty(sessions)
    for i in range(20):
        await theirs.write(i, f"The boat number {i} left the harbour.")
    await mine.write(0, "Unrelated chapter: markets, snow and quiet streets.")
    await embed(theirs)
    await embed(mine)
    assert await nearest(mine, "the boat left the harbour") == [
        "Unrelated chapter: markets, snow and quiet streets."
    ]


async def test_the_retriever_fuses_the_vector_channel_with_the_others(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    world = await empty(sessions)
    await world.write(1, "The boat drifted past the breakwater at dawn.")
    await world.write(2, "The vessel inspector asked about crates in the harbour.")
    await world.write(3, "Nobody remembered the winter market.")
    await embed(world)
    async with SqlUnitOfWork(sessions) as uow:
        found = await Retriever(uow.passages, embedder=BagOfWords()).recall(
            RecallRequest(world.novel_id, world.branch_id, "a ship", before_ordinal=10, limit=3)
        )
    top = found[0]
    assert top.passage.text.startswith("The boat drifted")
    assert top.channels == ("vector",)
