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


def test_the_continuity_page_reports_the_recorded_run() -> None:
    from pathlib import Path

    root = Path(__file__).resolve().parent.parent
    record = json.loads(
        (root / "evaluation" / "results" / "continuity-2026-12-13.json").read_text(encoding="utf-8")
    )
    page = (root / "documentation" / "quality.md").read_text(encoding="utf-8")
    summary = record["summary"]

    def of(group: str, key: str) -> str:
        hit, total = summary[group][key].split("/")
        return f"{hit} of {total}"

    rows = {
        "| Violating passages flagged": "caught",
        "| Respecting passages wrongly flagged": "false_alarms",
        "| Final texts with a problem the checks still report": "final_unresolved",
        "| Final texts that match the independent regular expression": "final_marker_hits",
        "| Generated drafts that needed repair or kept a problem": "draft_flagged",
    }
    for label, key in rows.items():
        line = next(x for x in page.splitlines() if x.startswith(label))
        cells = [c.strip() for c in line.split("|")[2:5]]
        assert cells == [of("en", key), of("bn", key), of("all", key)], (label, cells)
    assert f"USD {summary['spent_usd']:.2f}" in page
    assert all("prose" not in r and "text" not in r for r in record["results"])


def test_the_quality_page_reports_the_recorded_soak_run() -> None:
    from pathlib import Path

    root = Path(__file__).resolve().parent.parent
    rec = json.loads(
        (root / "evaluation" / "results" / "soak-2026-12-13.json").read_text(encoding="utf-8")
    )
    page = (root / "documentation" / "quality.md").read_text(encoding="utf-8")
    r, q, c = rec["result"], rec["quality"], rec["cost"]
    assert f"| Scenes committed | {r['scenes_committed']} of 80 planned" in page
    assert f"| Words | {r['words']:,} |" in page
    assert f"USD {c['settled_usd']:.2f} for {c['words']:,} words" in page
    assert f"USD {c['usd_per_thousand_words']:.3f} per 1,000 words" in page
    assert f"{q['scenes_with_repairs']} of {r['scenes_committed']} ({q['repairs']} repairs" in page
    done, bad = r["scenes_committed"], q["unresolved_problems_at_commit"]
    assert f"{q['scenes_committed_with_unresolved']} of {done} ({bad} problems)" in page
    assert f"{q['claims_kept']} kept, {q['claims_dropped']} dropped" in page
    total = sum(c["by_role"].values())
    for role in ("extractor", "validator"):
        assert f"{role} {round(100 * c['by_role'][role] / total)}%" in page
