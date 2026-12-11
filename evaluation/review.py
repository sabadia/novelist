"""Blinded human review: pair the arms anonymously, then score the returned ratings.

Reviewers receive only ``review.json`` and their own rows of ``ratings-template.json``. The
coordinator keeps ``private-key.json`` (which sample is which arm) until ratings are in.
"""

import json
import random
from collections import defaultdict
from pathlib import Path
from statistics import median
from typing import Any

from pydantic import BaseModel, ValidationError

from evaluation.arms import ARMS
from evaluation.fixtures import load_fixtures

DIMENSIONS = ("voice", "dialogue", "pacing", "emotion", "prose", "brief")


class OutputRow(BaseModel):
    case: str
    arm: str
    text: str
    impact: str
    settled_usd: float | None = None


class Rating(BaseModel):
    sample: str
    reviewer: str
    scores: dict[str, int]
    critical_defect: str = ""
    continuity_notes: str = ""
    impact_notes: str = ""


class KeyEntry(BaseModel):
    arm: str
    language: str
    settled_usd: float | None


def _read(path: Path) -> Any:
    return json.loads(path.read_text(encoding="utf-8"))


def _write(path: Path, value: Any) -> None:
    path.write_text(json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8")


def blind(run_dir: Path, seed: int) -> None:
    """Create review.json, private-key.json and ratings-template.json from outputs.json."""
    fixtures = {fixture.id: fixture for fixture in load_fixtures()}
    rows = [OutputRow.model_validate(row) for row in _read(run_dir / "outputs.json")]
    expected = {(case, arm) for case in fixtures for arm in ARMS}
    if {(row.case, row.arm) for row in rows} != expected or len(rows) != len(expected):
        raise ValueError("Expected exactly one output for each fixture and arm.")
    if any(not row.text.strip() or not row.impact.strip() for row in rows):
        raise ValueError("Every output requires final prose and an impact assessment.")
    rng = random.Random(seed)  # noqa: S311 - shuffling for blinding, not security
    pairs, key = [], {}
    for case, fixture in fixtures.items():
        matching = sorted((row for row in rows if row.case == case), key=lambda row: row.arm)
        rng.shuffle(matching)
        samples = {}
        for letter, row in zip(("A", "B"), matching, strict=True):
            sample_id = f"{case}-{letter}"
            samples[sample_id] = {"text": row.text, "impact": row.impact}
            key[sample_id] = KeyEntry(
                arm=row.arm, language=fixture.language, settled_usd=row.settled_usd
            ).model_dump()
        pairs.append({"fixture": fixture.model_dump(), "samples": samples})
    _write(run_dir / "review.json", pairs)
    _write(run_dir / "private-key.json", key)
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


def score(run_dir: Path) -> list[dict[str, Any]]:
    """Validate ratings.json and write summary.json: per-language, per-arm medians and defects."""
    key = {
        name: KeyEntry.model_validate(value)
        for name, value in _read(run_dir / "private-key.json").items()
    }
    seen: dict[str, set[str]] = defaultdict(set)
    groups: dict[tuple[str, str], list[Rating]] = defaultdict(list)
    for raw in _read(run_dir / "ratings.json"):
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
    if set(seen) != set(key) or any(len(reviewers) != 2 for reviewers in seen.values()):
        raise ValueError("Exactly two independent reviews per sample are required.")
    report = []
    for (language, arm), ratings in sorted(groups.items()):
        costs = [e.settled_usd for e in key.values() if (e.language, e.arm) == (language, arm)]
        report.append(
            {
                "language": language,
                "arm": arm,
                "medians": {d: median(r.scores[d] for r in ratings) for d in DIMENSIONS},
                "reviews_with_critical_defects": sum(
                    bool(r.critical_defect.strip()) for r in ratings
                ),
                "settled_usd": None if None in costs else sum(c for c in costs if c is not None),
            }
        )
    _write(run_dir / "summary.json", report)
    return report
