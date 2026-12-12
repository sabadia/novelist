import itertools
from collections.abc import Mapping, Sequence

import pytest

from novelist.domain.manuscript import Author, Passage, SceneRevision
from novelist.memory.indexing import embed_pending, passages_for_revision
from novelist.memory.retrieval import (
    RecallRequest,
    Retriever,
    query_terms,
    reciprocal_rank_fusion,
)
from novelist.memory.text import split_passages, words


def test_bangla_words_are_not_cut_at_vowel_signs_or_the_hasanta() -> None:
    assert words("মারা ঘণ্টাঘরে উঠে, পেলের মুখোমুখি হয়। Hello, World-wide 42!") == [
        "মারা",
        "ঘণ্টাঘরে",
        "উঠে",
        "পেলের",
        "মুখোমুখি",
        "হয়",
        "hello",
        "world",
        "wide",
        "42",
    ]
    assert words("") == [] and words("...") == []


def test_passages_cover_the_text_without_overlap_and_are_never_blank() -> None:
    en = "First para. Short.\n\nSecond para is here.\n\n" + ("A sentence goes here. " * 100)
    bn = "প্রথম অনুচ্ছেদ।\n\n" + ("এটি একটি বাক্য। " * 120)
    for text in (en, bn):
        spans = split_passages(text)
        assert spans, "non-empty text gives passages"
        assert all(text[a:b].strip() for a, b in spans)
        assert all(a1[1] <= a2[0] for a1, a2 in itertools.pairwise(spans))
        assert max(b - a for a, b in spans) <= 1200 + 20
    assert split_passages("") == [] and split_passages("  \n\n  ") == []


def test_long_bangla_paragraphs_are_cut_at_the_danda() -> None:
    text = "এটি একটি বাক্য। " * 120
    spans = split_passages(text)
    assert len(spans) > 1
    assert all(text[a:b].rstrip().endswith("।") for a, b in spans)


def test_a_revision_is_split_into_stable_evidence_linked_passages() -> None:
    revision = SceneRevision(
        id="0197d7a0-0000-7000-8000-000000000001",
        scene_id="0197d7a0-0000-7000-8000-000000000002",
        branch_id="0197d7a0-0000-7000-8000-000000000003",
        text="One.\n\nTwo.",
        language="en",
        author=Author.HUMAN,
    )
    first = passages_for_revision(revision, novel_id="n", scene_ordinal=4)
    again = passages_for_revision(revision, novel_id="n", scene_ordinal=4)
    assert first == again
    assert [revision.text[p.start : p.end] for p in first] == [p.text for p in first]
    assert {p.revision_id for p in first} == {revision.id}


def test_rrf_rewards_agreement_and_is_deterministic() -> None:
    fused = reciprocal_rank_fusion([["a", "b", "c"], ["b", "a", "d"], ["b", "e"]])
    assert [item for item, _ in fused][:2] == ["b", "a"]
    assert fused == reciprocal_rank_fusion([["a", "b", "c"], ["b", "a", "d"], ["b", "e"]])
    assert reciprocal_rank_fusion([]) == []


def test_rrf_breaks_ties_by_id_and_honours_weights() -> None:
    assert [i for i, _ in reciprocal_rank_fusion([["z"], ["a"]])] == ["a", "z"]
    heavy = reciprocal_rank_fusion([["x"], ["y"]], weights=[1.0, 3.0])
    assert next(i for i, _ in heavy) == "y"


def test_query_terms_are_distinct_long_words_longest_first() -> None:
    terms = query_terms("Mara climbs the bell tower; the bell is old. ঘণ্টাঘরে")
    assert terms[0] == "ঘণ্টাঘরে" or len(terms[0]) >= len(terms[-1])
    assert len(terms) == len(set(terms))
    assert "is" not in terms, "two letters is below the floor"
    assert "the" not in terms and "বাক্য" not in query_terms("এবং এই সে"), "stop words are dropped"


class FakeStore:
    def __init__(self, **channels: list[Passage]) -> None:
        self.channels = channels
        self.calls: list[str] = []

    async def _hit(self, name: str) -> list[Passage]:
        self.calls.append(name)
        return self.channels.get(name, [])

    async def by_entity_names(self, *_a: object, **_k: object) -> list[Passage]:
        return await self._hit("entities")

    async def by_fulltext(self, *_a: object, **_k: object) -> list[Passage]:
        return await self._hit("fulltext")

    async def by_similar_words(self, *_a: object, **_k: object) -> list[Passage]:
        return await self._hit("similar")

    async def by_vector(self, *args: object, **_k: object) -> list[Passage]:
        self.vector_model = args[2]
        return await self._hit("vector")

    async def unembedded(self, novel_id: str, model: str, *, limit: int) -> list[Passage]:
        return []

    async def store_embeddings(self, model: str, vectors: Mapping[str, Sequence[float]]) -> None:
        raise AssertionError("not used")

    async def index(self, *_a: object, **_k: object) -> None:
        raise AssertionError("not used")


def passage(id_: str, ordinal: int = 1) -> Passage:
    return Passage(
        id=id_, novel_id="n", branch_id="b", scene_id="s", revision_id="r",
        scene_ordinal=ordinal, start=0, end=5, text=id_, language="en",
    )  # fmt: skip


async def test_the_retriever_fuses_channels_and_reports_who_found_what() -> None:
    a, b, c = passage("a"), passage("b"), passage("c")
    store = FakeStore(entities=[b, a], fulltext=[a, c], similar=[c])
    found = await Retriever(store).recall(
        RecallRequest("n", "b", "bell tower climb", before_ordinal=5, entity_names=["Mara"])
    )
    assert next(r.passage.id for r in found) == "a"
    by_id = {r.passage.id: r for r in found}
    assert by_id["a"].channels == ("entities", "fulltext")
    assert by_id["c"].channels == ("fulltext", "similar")


async def test_channels_with_nothing_to_search_are_not_called() -> None:
    store = FakeStore()
    found = await Retriever(store).recall(RecallRequest("n", "b", "ab", before_ordinal=1))
    assert found == [] and store.calls == []


async def test_the_limit_is_applied_after_fusion() -> None:
    store = FakeStore(fulltext=[passage(f"p{i}") for i in range(10)])
    found = await Retriever(store).recall(
        RecallRequest("n", "b", "bell tower", before_ordinal=9, limit=3)
    )
    assert [r.passage.id for r in found] == ["p0", "p1", "p2"]


@pytest.mark.parametrize("text", ["", "a b"])
def test_short_queries_yield_no_terms(text: str) -> None:
    assert query_terms(text) == []


class FakeEmbedder:
    name = "fake-1"
    dimension = 1024

    def __init__(self) -> None:
        self.queries: list[str] = []

    async def embed_documents(self, texts: Sequence[str]) -> list[list[float]]:
        return [[0.0] * 1024 for _ in texts]

    async def embed_query(self, text: str) -> list[float]:
        self.queries.append(text)
        return [0.0] * 1024


async def test_the_vector_channel_is_fused_in_and_named_when_an_embedder_is_given() -> None:
    a, b = passage("a"), passage("b")
    store = FakeStore(fulltext=[a], vector=[b, a])
    embedder = FakeEmbedder()
    found = await Retriever(store, embedder=embedder).recall(
        RecallRequest("n", "b", "a paraphrase of the scene", before_ordinal=5)
    )
    by_id = {r.passage.id: r for r in found}
    assert by_id["a"].channels == ("fulltext", "vector")
    assert by_id["b"].channels == ("vector",)
    assert embedder.queries == ["a paraphrase of the scene"]
    assert store.vector_model == "fake-1", "vectors are only compared within one model"
    assert found[0].passage.id == "a", "found by both channels beats found by one"


async def test_without_an_embedder_or_a_query_the_vector_channel_does_not_run() -> None:
    store = FakeStore(vector=[passage("a")])
    assert (
        await Retriever(store).recall(RecallRequest("n", "b", "bell tower", before_ordinal=5)) == []
    )
    embedder = FakeEmbedder()
    blank = await Retriever(store, embedder=embedder).recall(
        RecallRequest("n", "b", "   ", before_ordinal=5)
    )
    assert blank == [] and embedder.queries == []


async def test_a_weight_can_silence_the_vector_channel_below_the_others() -> None:
    a, b = passage("a"), passage("b")
    store = FakeStore(fulltext=[a], vector=[b])
    found = await Retriever(store, embedder=FakeEmbedder(), weights={"vector": 0.1}).recall(
        RecallRequest("n", "b", "bell tower", before_ordinal=5)
    )
    assert [r.passage.id for r in found] == ["a", "b"]


class BackfillStore(FakeStore):
    """Holds passages and which model embedded them, like the real store."""

    def __init__(self, count: int) -> None:
        super().__init__()
        self.passages = [passage(f"p{i}", ordinal=i) for i in range(count)]
        self.vectors: dict[str, tuple[str, list[float]]] = {}
        self.batches = 0

    async def unembedded(self, novel_id: str, model: str, *, limit: int) -> list[Passage]:
        todo = [p for p in self.passages if self.vectors.get(p.id, ("", []))[0] != model]
        self.batches += 1
        return todo[:limit]

    async def store_embeddings(self, model: str, vectors: Mapping[str, Sequence[float]]) -> None:
        for pid, vec in vectors.items():
            self.vectors[pid] = (model, list(vec))


async def test_embed_pending_fills_in_batches_and_a_second_run_does_nothing() -> None:
    store = BackfillStore(5)
    assert await embed_pending(store, FakeEmbedder(), "n", batch_size=2) == 5
    assert set(store.vectors) == {p.id for p in store.passages}
    assert store.batches == 4, "three batches of work and the empty one that ends the loop"
    assert await embed_pending(store, FakeEmbedder(), "n", batch_size=2) == 0


async def test_a_new_model_re_embeds_everything() -> None:
    store = BackfillStore(3)
    await embed_pending(store, FakeEmbedder(), "n")
    other = FakeEmbedder()
    other.name = "fake-2"
    assert await embed_pending(store, other, "n") == 3
    assert {m for m, _ in store.vectors.values()} == {"fake-2"}


async def test_embed_pending_refuses_the_wrong_width_and_a_short_answer() -> None:
    narrow = FakeEmbedder()
    narrow.dimension = 384
    with pytest.raises(ValueError, match="384"):
        await embed_pending(BackfillStore(1), narrow, "n")

    class Lossy(FakeEmbedder):
        async def embed_documents(self, texts: Sequence[str]) -> list[list[float]]:
            return [[0.0] * 1024]

    with pytest.raises(ValueError, match="asked for 2"):
        await embed_pending(BackfillStore(2), Lossy(), "n")
