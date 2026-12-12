"""Ranking metrics for the recall benchmark. Pure functions, no model or database needed."""

from __future__ import annotations

import math
from collections.abc import Mapping, Sequence


def recall_at(ranked: Sequence[str], relevant: set[str], k: int) -> float:
    """Share of the relevant passages that appear in the top ``k``."""
    if not relevant:
        raise ValueError("a query needs at least one relevant passage")
    return len(relevant & set(ranked[:k])) / len(relevant)


def reciprocal_rank(ranked: Sequence[str], relevant: set[str], k: int = 10) -> float:
    """1 / rank of the first relevant passage in the top ``k``, or 0."""
    for rank, item in enumerate(ranked[:k], start=1):
        if item in relevant:
            return 1.0 / rank
    return 0.0


def ndcg_at(ranked: Sequence[str], relevant: set[str], k: int = 10) -> float:
    """Normalised discounted cumulative gain with binary relevance."""
    gain = sum(
        1.0 / math.log2(rank + 1) for rank, item in enumerate(ranked[:k], 1) if item in relevant
    )
    ideal = sum(1.0 / math.log2(rank + 1) for rank in range(1, min(len(relevant), k) + 1))
    return gain / ideal if ideal else 0.0


def summarise(
    rankings: Mapping[str, Sequence[str]], relevant: Mapping[str, set[str]]
) -> dict[str, float]:
    """Mean metrics over queries. ``rankings`` and ``relevant`` are keyed by query id."""
    queries = sorted(relevant)
    if set(rankings) != set(queries):
        raise ValueError("rankings and relevance judgements cover different queries")
    n = len(queries)
    return {
        "recall@5": sum(recall_at(rankings[q], relevant[q], 5) for q in queries) / n,
        "mrr@10": sum(reciprocal_rank(rankings[q], relevant[q]) for q in queries) / n,
        "ndcg@10": sum(ndcg_at(rankings[q], relevant[q]) for q in queries) / n,
        "queries": float(n),
    }
