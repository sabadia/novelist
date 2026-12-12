"""Blinded human review: pair the arms anonymously, then score the returned ratings.

Reviewers receive only ``review.json`` (or the ``review.html`` page built from it). The coordinator
keeps ``private-key.json``, which says which sample is which arm, until ratings are in.
"""

import json
import random
import re
from collections import Counter, defaultdict
from pathlib import Path
from statistics import median
from typing import Any

from pydantic import BaseModel, Field, ValidationError

from evaluation.arms import ARMS
from evaluation.fixtures import load_fixtures

DIMENSIONS = ("voice", "dialogue", "pacing", "emotion", "prose", "brief")
PREFERENCES = ("A", "B", "tie")


class OutputRow(BaseModel):
    case: str
    arm: str
    text: str
    impact: str
    settled_usd: float | None = None
    estimated_usd: float | None = None


class Rating(BaseModel):
    sample: str
    reviewer: str
    scores: dict[str, int]
    # Impact-check accuracy on one shared 1-5 scale; the first pilot round had it from one person.
    impact_score: int | None = Field(default=None, ge=1, le=5)
    critical_defect: str = ""
    continuity_notes: str = ""
    impact_notes: str = ""


class KeyEntry(BaseModel):
    arm: str
    language: str
    settled_usd: float | None
    estimated_usd: float | None = None


def _read(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def _write(path: Path, value: Any) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def _review_copy(text: str) -> tuple[str, dict[str, int]]:
    lines = text.strip().splitlines()
    title = bool(lines and re.fullmatch(r"\*\*[^*]+\*\*", lines[0].strip()))
    if title:
        lines.pop(0)
    kept = [line for line in lines if line.strip() != "---"]
    copy = "\n".join(kept).strip()
    if not copy:
        raise ValueError("Review copy has no scene prose after removing formatting.")
    return copy, {"leading_bold_title": int(title), "standalone_rules": len(lines) - len(kept)}


def blind(run_dir: Path, seed: int) -> None:
    """Create review.json, private-key.json and ratings-template.json from outputs.json."""
    fixtures = {fixture.id: fixture for fixture in load_fixtures()}
    rows = [OutputRow.model_validate(row) for row in _read(run_dir / "outputs.json")]
    cases = sorted({row.case for row in rows})
    if not cases or set(cases) - fixtures.keys():
        raise ValueError("Outputs must cover at least one known fixture.")
    expected = {(case, arm) for case in cases for arm in ARMS}
    if {(row.case, row.arm) for row in rows} != expected or len(rows) != len(expected):
        raise ValueError("Expected exactly one output for each fixture and arm.")
    if any(not row.text.strip() or not row.impact.strip() for row in rows):
        raise ValueError("Every output requires final prose and an impact assessment.")
    rng = random.Random(seed)  # noqa: S311 - shuffling for blinding, not security
    pairs, key, normalization = [], {}, {}
    for case in cases:
        fixture = fixtures[case]
        matching = sorted((row for row in rows if row.case == case), key=lambda row: row.arm)
        rng.shuffle(matching)
        samples = {}
        for letter, row in zip(("A", "B"), matching, strict=True):
            sample_id = f"{case}-{letter}"
            copy, changes = _review_copy(row.text)
            samples[sample_id] = {"text": copy, "impact": row.impact}
            normalization[sample_id] = changes
            key[sample_id] = KeyEntry(
                arm=row.arm,
                language=fixture.language,
                settled_usd=row.settled_usd,
                estimated_usd=row.estimated_usd,
            ).model_dump()
        pairs.append({"fixture": fixture.model_dump(), "samples": samples})
    _write(run_dir / "review.json", pairs)
    _write(run_dir / "private-key.json", key)
    _write(run_dir / "normalization-note.json", normalization)
    _write(
        run_dir / "ratings-template.json",
        [
            {
                "sample": sample,
                "reviewer": "",
                "scores": dict.fromkeys(DIMENSIONS),
                "critical_defect": "",
                "continuity_notes": "",
                "impact_notes": "",
            }
            for sample in key
            for _ in range(2)
        ],
    )


def _split_ratings(raw: Any) -> tuple[list[Any], dict[str, str]]:
    """Accept a bare list of ratings, or ``{"ratings": [...], "preferences": {...}}``."""
    if isinstance(raw, dict):
        return raw.get("ratings", []), raw.get("preferences", {})
    return raw, {}


def score(run_dir: Path, reviewers_per_sample: int = 2) -> dict[str, Any]:
    """Validate ratings.json and write summary.json.

    The protocol asks for two independent reviewers per sample. With one reviewer there is no
    inter-rater agreement, so the summary says so; treat its medians as weaker evidence.
    """
    key = {
        name: KeyEntry.model_validate(value)
        for name, value in _read(run_dir / "private-key.json").items()
    }
    raw_ratings, preferences = _split_ratings(_read(run_dir / "ratings.json"))
    seen: dict[str, set[str]] = defaultdict(set)
    groups: dict[tuple[str, str], list[Rating]] = defaultdict(list)
    for raw in raw_ratings:
        try:
            rating = Rating.model_validate(raw)
        except ValidationError as error:
            raise ValueError(f"Malformed rating: {error.error_count()} problem(s).") from error
        reviewer = rating.reviewer.strip()
        if not reviewer or reviewer in seen[rating.sample] or rating.sample not in key:
            raise ValueError("Ratings require distinct reviewers and known sample IDs.")
        if set(rating.scores) != set(DIMENSIONS) or any(
            not 1 <= value <= 5 for value in rating.scores.values()
        ):
            raise ValueError("Each rubric dimension requires an integer score from 1 to 5.")
        seen[rating.sample].add(reviewer)
        entry = key[rating.sample]
        groups[entry.language, entry.arm].append(rating)
    if set(seen) != set(key) or any(len(r) != reviewers_per_sample for r in seen.values()):
        raise ValueError(
            f"Exactly {reviewers_per_sample} independent review(s) per sample required."
        )
    wins: dict[tuple[str, str], Counter[str]] = defaultdict(Counter)
    for case, choice in preferences.items():
        if choice not in PREFERENCES or f"{case}-A" not in key:
            raise ValueError(f"Unknown preference for {case!r}: {choice!r}.")
        language = key[f"{case}-A"].language
        if choice == "tie":
            for arm in ARMS:
                wins[language, arm]["tie"] += 1
        else:
            wins[language, key[f"{case}-{choice}"].arm]["win"] += 1
    report = []
    for (language, arm), ratings in sorted(groups.items()):
        entries = [e for e in key.values() if (e.language, e.arm) == (language, arm)]
        settled = [e.settled_usd for e in entries]
        estimates = [e.estimated_usd for e in entries]
        report.append(
            {
                "language": language,
                "arm": arm,
                "medians": {d: median(r.scores[d] for r in ratings) for d in DIMENSIONS},
                "impact_check_median": (
                    median(r.impact_score for r in ratings if r.impact_score is not None)
                    if all(r.impact_score is not None for r in ratings)
                    else None
                ),
                "reviews_with_critical_defects": sum(
                    bool(r.critical_defect.strip()) for r in ratings
                ),
                "preferred": wins[language, arm]["win"],
                "ties": wins[language, arm]["tie"],
                "settled_usd": None
                if None in settled
                else sum(c for c in settled if c is not None),
                "estimated_usd_at_list_price": None
                if None in estimates
                else round(sum(c for c in estimates if c is not None), 4),
            }
        )
    summary = {
        "reviewers_per_sample": reviewers_per_sample,
        "single_reviewer": reviewers_per_sample == 1,
        "groups": report,
    }
    _write(run_dir / "summary.json", summary)
    return summary
