"""The impact-analysis evaluation: the labelled chronologies are sound and the numbers hold."""

import json

import pytest

from evaluation.impact_eval import CHRONOLOGIES, DATA, evaluate
from novelist.domain.impact import SUFFIXES, _mentions


def test_the_chronologies_are_well_formed() -> None:
    for name in CHRONOLOGIES:
        data = json.loads((DATA / name).read_text(encoding="utf-8"))
        numbers = [s["n"] for s in data["scenes"]]
        assert numbers == list(range(1, len(numbers) + 1)) and len(numbers) >= 30
        for edit in data["edits"]:
            assert 1 <= edit["scene"] <= len(numbers)
            assert all(n > edit["scene"] for n in edit["affected"])  # only later scenes
            assert set(map(str, edit["affected"])) == set(edit["why"])  # every label has a reason
        assert {s["facts"][0]["subject"] for s in data["scenes"] if s["facts"]} <= set(
            data["entities"]
        )


def test_measured_numbers_are_the_ones_the_docs_report() -> None:
    report = evaluate()
    en, bn, both = (report.micro(k) for k in ("lantern-ferry-en", "lantern-ferry-bn", None))
    assert [round(x, 2) for x in en] == [0.31, 0.92]
    assert [round(x, 2) for x in bn] == [0.32, 0.91]
    assert [round(x, 2) for x in both] == [0.32, 0.91]
    assert len(report.scores) == 8


def test_no_edit_is_missed_except_through_a_pronoun() -> None:
    missed = {(s.chronology, s.edit): s.missed for s in evaluate().scores if s.missed}
    assert missed == {("lantern-ferry-en", "E1"): (25,), ("lantern-ferry-bn", "E1"): (25,)}


@pytest.mark.parametrize(
    ("text", "expected"),
    [
        ("ইনেস মারাকে জিজ্ঞেস করল", True),  # মারা + কে
        ("রক্ষকের কুটির", True),  # রক্ষক + ের
        ("মারার কাছে", True),
        ("যা পেলাম তাতেই চলবে", False),  # starts with পেল but is another word
        ("পেলরা এল", True),
    ],
)
def test_bangla_names_match_with_their_case_endings_but_not_longer_words(text, expected) -> None:
    name = "পেল" if "পেল" in text else "মারা" if "মারা" in text else "রক্ষক"
    assert _mentions(text, [name], SUFFIXES["bn"]) is expected


def test_english_matching_is_still_by_whole_word() -> None:
    assert _mentions("Keepers of old tales", ["Keeper"]) is False
    assert _mentions("The Keeper's cottage", ["Keeper"]) is True


def test_the_quality_page_reports_the_measured_table() -> None:
    from pathlib import Path

    page = (Path(__file__).resolve().parent.parent / "documentation" / "quality.md").read_text(
        encoding="utf-8"
    )
    report = evaluate()
    for label, key in (
        ("English", "lantern-ferry-en"),
        ("Bangla", "lantern-ferry-bn"),
        ("Both", None),
    ):
        precision, recall = report.micro(key)
        rows = report.of(key)
        row = (
            f"| {label} | {precision:.2f} | {recall:.2f} | {sum(len(r.found) for r in rows)} | "
            f"{sum(len(r.affected) for r in rows)} |"
        )
        assert row in page, row
