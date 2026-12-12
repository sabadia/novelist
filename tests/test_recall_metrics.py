import pytest

from evaluation.recall_bench import check_corpus, load_corpus
from evaluation.recall_metrics import ndcg_at, recall_at, reciprocal_rank, summarise


def test_recall_counts_relevant_items_in_the_top_k() -> None:
    assert recall_at(["a", "b", "c"], {"a", "c"}, 2) == 0.5
    assert recall_at(["a", "b", "c"], {"a", "c"}, 3) == 1.0
    assert recall_at([], {"a"}, 5) == 0.0
    with pytest.raises(ValueError, match="at least one relevant"):
        recall_at(["a"], set(), 5)


def test_reciprocal_rank_is_the_first_hit() -> None:
    assert reciprocal_rank(["x", "a", "b"], {"a", "b"}) == 0.5
    assert reciprocal_rank(["x", "y"], {"a"}) == 0.0
    assert reciprocal_rank(["x"] * 10 + ["a"], {"a"}, k=10) == 0.0


def test_ndcg_is_one_for_a_perfect_ranking_and_lower_when_hits_sink() -> None:
    assert ndcg_at(["a", "b", "x"], {"a", "b"}) == pytest.approx(1.0)
    worse = ndcg_at(["x", "a", "b"], {"a", "b"})
    assert 0 < worse < 1
    assert ndcg_at(["x", "y"], {"a"}) == 0.0


def test_summarise_averages_over_queries_and_rejects_mismatched_sets() -> None:
    summary = summarise({"q1": ["a"], "q2": ["x", "b"]}, {"q1": {"a"}, "q2": {"b"}})
    assert summary["recall@5"] == 1.0
    assert summary["mrr@10"] == pytest.approx(0.75)
    assert summary["queries"] == 2
    with pytest.raises(ValueError, match="different queries"):
        summarise({"q1": ["a"]}, {"q2": {"a"}})


def test_the_corpus_is_consistent_and_parallel_across_languages() -> None:
    corpus = load_corpus()
    check_corpus(corpus)
    en, bn = corpus["en"], corpus["bn"]
    assert len(en["passages"]) == len(bn["passages"]) == 30
    assert len(en["queries"]) == len(bn["queries"]) == 20
    strip = lambda items: [[r.split("-", 1)[1] for r in q["relevant"]] for q in items]  # noqa: E731
    assert strip(en["queries"]) == strip(bn["queries"]), "same relevance structure in both"
    for lang in (en, bn):
        assert len({p["id"] for p in lang["passages"]}) == 30


def test_a_corpus_judgement_pointing_nowhere_is_caught() -> None:
    corpus = load_corpus()
    corpus["en"]["queries"][0]["relevant"] = ["en-p99"]
    with pytest.raises(ValueError, match="bad judgements"):
        check_corpus(corpus)
