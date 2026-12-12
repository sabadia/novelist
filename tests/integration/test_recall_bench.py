"""The benchmark's lexical side runs against the product's real channels."""

from __future__ import annotations

from typing import Literal

import pytest

from evaluation.recall_bench import fuse_lexical, judgements, lexical_rankings, load_corpus
from evaluation.recall_metrics import summarise

pytestmark = pytest.mark.integration


@pytest.mark.parametrize("lang", ["en", "bn"])
async def test_lexical_ranking_runs_end_to_end_and_finds_the_easy_cases(
    database_url: str, engine: object, lang: Literal["en", "bn"]
) -> None:
    data = load_corpus()[lang]
    channels = await lexical_rankings(database_url, lang, data)
    ranked = fuse_lexical(channels)
    assert set(ranked) == {q["id"] for q in data["queries"]}
    scores = summarise(ranked, judgements(data))
    assert scores["queries"] == 20
    # Lexical search finds some queries and misses others (paraphrases share few words),
    # which is the headroom the vector channel is meant to fill.
    assert 0.3 < scores["recall@5"] < 0.9
    assert ranked[f"{lang}-q04"][0] in {f"{lang}-p16", f"{lang}-p07", f"{lang}-p17"}
