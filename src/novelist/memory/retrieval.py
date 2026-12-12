"""Hybrid recall: several ways of finding earlier passages, merged into one ranking.

Each channel is good at something the others miss: entity mentions find scenes about the people
on stage; vector similarity finds paraphrases that share few words; full-text search finds shared
vocabulary; similar-word matching finds inflected or
misspelt forms (Bangla attaches case endings to words, so ``ঘণ্টাঘর`` must find ``ঘণ্টাঘরে``).
Reciprocal rank fusion merges the rankings without needing their scores to be comparable.

Recall only ever looks at scenes before the one being written.
"""

from __future__ import annotations

from collections.abc import Mapping, Sequence
from dataclasses import dataclass

from novelist.application.ports import Embedder, PassageStore
from novelist.domain.manuscript import Passage
from novelist.memory.text import STOPWORDS, words

# The vector channel's weight is provisional: see ADR 0008 for the sweep and its limits.
DEFAULT_WEIGHTS = {"entities": 1.0, "fulltext": 1.0, "similar": 0.5, "vector": 2.0}
RRF_K = 60  # the conventional constant: it damps the lead of the very top ranks
MAX_TERMS = 24
MIN_TERM_LENGTH = 3


def reciprocal_rank_fusion(
    rankings: Sequence[Sequence[str]], *, k: int = RRF_K, weights: Sequence[float] | None = None
) -> list[tuple[str, float]]:
    """Merge ranked lists of ids. An id's score is the sum of ``weight / (k + rank)``.

    Ties break by id, so the result is deterministic.
    """
    scores: dict[str, float] = {}
    for index, ranking in enumerate(rankings):
        weight = 1.0 if weights is None else weights[index]
        for rank, item in enumerate(ranking, start=1):
            scores[item] = scores.get(item, 0.0) + weight / (k + rank)
    return sorted(scores.items(), key=lambda pair: (-pair[1], pair[0]))


def query_terms(text: str) -> list[str]:
    """The distinct words worth searching for, longest first (longer words are rarer)."""
    seen: dict[str, None] = {}
    for word in words(text):
        if len(word) >= MIN_TERM_LENGTH and word not in STOPWORDS:
            seen.setdefault(word)
    return sorted(seen, key=lambda w: (-len(w), w))[:MAX_TERMS]


@dataclass(frozen=True)
class RecallRequest:
    novel_id: str
    branch_id: str
    query: str  # usually the scene plan
    before_ordinal: int
    entity_names: Sequence[str] = ()
    limit: int = 8


@dataclass(frozen=True)
class Recalled:
    passage: Passage
    score: float
    channels: tuple[str, ...]  # which channels found it, for auditing


class Retriever:
    """Runs the channels together and fuses them."""

    def __init__(
        self,
        store: PassageStore,
        *,
        embedder: Embedder | None = None,
        weights: Mapping[str, float] | None = None,
    ) -> None:
        self._store = store
        self._embedder = embedder
        self._weights = {**DEFAULT_WEIGHTS, **(weights or {})}

    async def recall(self, request: RecallRequest) -> list[Recalled]:
        terms = query_terms(request.query)
        pool = request.limit * 4
        common = {
            "before_ordinal": request.before_ordinal,
            "limit": pool,
        }
        n, b = request.novel_id, request.branch_id
        # One after another: the channels share a session, which runs one statement at a time.
        entity_hits = (
            await self._store.by_entity_names(n, b, list(request.entity_names), **common)
            if request.entity_names
            else []
        )
        text_hits = await self._store.by_fulltext(n, b, terms, **common) if terms else []
        similar_hits = await self._store.by_similar_words(n, b, terms, **common) if terms else []
        channels = {"entities": entity_hits, "fulltext": text_hits, "similar": similar_hits}
        if self._embedder is not None and request.query.strip():
            query_vector = await self._embedder.embed_query(request.query)
            channels["vector"] = await self._store.by_vector(
                n, b, self._embedder.name, query_vector, **common
            )
        by_id = {p.id: p for hits in channels.values() for p in hits}
        names = list(channels)
        fused = reciprocal_rank_fusion(
            [[p.id for p in channels[name]] for name in names],
            weights=[self._weights[name] for name in names],
        )
        return [
            Recalled(
                passage=by_id[passage_id],
                score=score,
                channels=tuple(
                    name for name in names if any(p.id == passage_id for p in channels[name])
                ),
            )
            for passage_id, score in fused[: request.limit]
        ]
