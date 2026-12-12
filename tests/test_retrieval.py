import itertools

import pytest

from novelist.domain.manuscript import Author, Passage, SceneRevision
from novelist.memory.indexing import passages_for_revision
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
    found = await Retriever(store).recall(  # type: ignore[arg-type]
        RecallRequest("n", "b", "bell tower climb", before_ordinal=5, entity_names=["Mara"])
    )
    assert next(r.passage.id for r in found) == "a"
    by_id = {r.passage.id: r for r in found}
    assert by_id["a"].channels == ("entities", "fulltext")
    assert by_id["c"].channels == ("fulltext", "similar")


async def test_channels_with_nothing_to_search_are_not_called() -> None:
    store = FakeStore()
    found = await Retriever(store).recall(RecallRequest("n", "b", "ab", before_ordinal=1))  # type: ignore[arg-type]
    assert found == [] and store.calls == []


async def test_the_limit_is_applied_after_fusion() -> None:
    store = FakeStore(fulltext=[passage(f"p{i}") for i in range(10)])
    found = await Retriever(store).recall(  # type: ignore[arg-type]
        RecallRequest("n", "b", "bell tower", before_ordinal=9, limit=3)
    )
    assert [r.passage.id for r in found] == ["p0", "p1", "p2"]


@pytest.mark.parametrize("text", ["", "a b"])
def test_short_queries_yield_no_terms(text: str) -> None:
    assert query_terms(text) == []
