"""The judge evaluation's agreement statistics."""

import json
from pathlib import Path

from evaluation.judge_eval import (
    DIMENSIONS,
    Rated,
    Scored,
    by_language,
    compare,
    judge_prompt,
    load_rated,
    pearson,
    spearman,
)


def rated(language="en", human=((3,) * 6, (3,) * 6), name="s") -> Rated:
    return Rated(
        run="r",
        sample=name,
        fixture="f",
        language=language,
        brief="a brief",
        canon="a canon",
        text="the scene",
        human=tuple(dict(zip(DIMENSIONS, h, strict=True)) for h in human),
    )


def scored(item: Rated, judge) -> Scored:
    return Scored(item, dict(zip(DIMENSIONS, judge, strict=True)))


def test_correlations() -> None:
    assert round(pearson([1, 2, 3, 4], [2, 4, 6, 8]) or 0, 6) == 1.0
    assert round(spearman([1, 2, 3, 4], [1, 4, 9, 16]) or 0, 6) == 1.0  # monotone, not linear
    assert round(spearman([1, 2, 3], [3, 2, 1]) or 0, 6) == -1.0
    assert spearman([1, 1, 1], [1, 2, 3]) is None  # no variation, no correlation
    assert pearson([1, 2], [1, 2]) is None  # too few to say anything


def test_ties_share_a_rank() -> None:
    assert round(spearman([1, 1, 2, 3], [1, 1, 2, 3]) or 0, 6) == 1.0


def test_agreement_with_humans_and_between_humans() -> None:
    items = [
        scored(rated(human=((3, 3, 3, 3, 3, 3), (4, 4, 4, 4, 4, 4)), name="a"), (3, 3, 3, 3, 3, 3)),
        scored(rated(human=((2, 2, 2, 2, 2, 2), (2, 2, 2, 2, 2, 2)), name="b"), (4, 4, 4, 4, 4, 4)),
    ]
    out = compare(items)
    # judge against each human score: a: 6 exact + 6 within one; b: 12 two-point misses
    assert out["judge_vs_human"] == {"pairs": 24, "exact": 0.25, "within_one": 0.5}
    # humans against each other: a: 6 within one; b: 6 exact
    assert out["human_vs_human"] == {"pairs": 12, "exact": 0.5, "within_one": 1.0}
    assert out["per_dimension"]["voice"]["mean_error"] == round(((3 - 3.5) + (4 - 2)) / 2, 3)


def test_a_single_reviewer_has_no_human_baseline() -> None:
    out = compare([scored(rated(human=((3,) * 6,)), (3,) * 6)])
    assert out["human_vs_human"] is None and out["judge_vs_human"]["exact"] == 1.0


def test_reports_split_by_language() -> None:
    items = [scored(rated("en", name="e"), (3,) * 6), scored(rated("bn", name="b"), (3,) * 6)]
    report = by_language(items)
    assert [report[k]["samples"] for k in ("all", "en", "bn")] == [2, 1, 1]


def test_the_prompt_carries_the_rubric_but_no_human_score() -> None:
    prompt = judge_prompt(rated(human=((5,) * 6,)))
    assert all(d in prompt for d in DIMENSIONS) and "a brief" in prompt and "the scene" in prompt
    assert "human" not in prompt.lower()


def test_loading_reads_only_samples_a_human_rated(tmp_path: Path) -> None:
    review = [
        {
            "fixture": {"id": "en-01", "language": "en", "brief": "b", "canon": "c"},
            "samples": {"en-01-A": {"text": "one"}, "en-01-B": {"text": "two"}},
        }
    ]
    scores = {d: 4 for d in DIMENSIONS}
    ratings = {
        "ratings": [
            {"sample": "en-01-A", "reviewer": "r1", "scores": scores},
            {"sample": "en-01-A", "reviewer": "r2", "scores": scores},
        ]
    }
    (tmp_path / "review.json").write_text(json.dumps(review))
    (tmp_path / "ratings.json").write_text(json.dumps(ratings))
    found = load_rated([tmp_path])
    assert [(r.sample, len(r.human), r.text) for r in found] == [("en-01-A", 2, "one")]


def test_the_quality_page_reports_the_recorded_judge_run() -> None:
    root = Path(__file__).resolve().parent.parent
    record = json.loads(
        (root / "evaluation" / "results" / "judge-2026-12-13.json").read_text(encoding="utf-8")
    )
    page = (root / "documentation" / "quality.md").read_text(encoding="utf-8")
    for label, key in (("English", "en"), ("Bangla", "bn"), ("Both", "all")):
        r = record["report"][key]
        row = (
            f"| {label} | {r['samples']} | {r['judge_vs_human']['exact']:.2f} | "
            f"{r['judge_vs_human']['within_one']:.2f} | {r['overall_spearman']:.2f} | "
            f"{r['human_vs_human']['exact']:.2f} / {r['human_vs_human']['within_one']:.2f} |"
        )
        assert row in page, row
    assert f"USD {record['spent_usd']:.2f}" in page
    assert all(set(s) == {"run", "sample", "language", "judge", "human"} for s in record["scores"])


def test_the_quality_page_reports_the_recorded_editor_run() -> None:
    root = Path(__file__).resolve().parent.parent
    record = json.loads(
        (root / "evaluation" / "results" / "editor-2026-12-13.json").read_text(encoding="utf-8")
    )
    page = (root / "documentation" / "quality.md").read_text(encoding="utf-8")
    s = record["summary"]
    assert (
        f"| Mean change in the judge's score (five-point scale) | {s['mean_change']:+.2f} |" in page
    )
    worse = s["worse"]
    assert f"| {s['improved']} / {worse} / {s['scenes'] - s['improved'] - worse} |" in page
    for key, label in (("voice", "voice"), ("dialogue", "dialogue"), ("pacing", "pacing")):
        assert f"{label} {s['per_dimension'][key]:+.2f}" in page
    assert f"USD {record['spent_usd']:.2f} for {s['scenes']} scenes" in page
    assert all(
        set(p) == {"run", "sample", "language", "before", "after", "words"} for p in record["pairs"]
    )
