"""How well does impact analysis find the scenes an edit affects?

Two hand-labelled chronologies (English and Bangla) of 30+ scenes each, with edits annotated with
the later scenes that depend on them. The labels were written from the story before the detector
was run. ``evaluate`` runs ``novelist.domain.impact.find_dependents`` on each edit, as the revise
job does, and scores it against the labels.

Precision is the share of scenes marked stale that really depend on the edit; recall is the share
of scenes that depend on it that were marked. Both are reported per edit, per language (pooled: all
edits together; mean per edit: the average of each edit's score) and overall.
"""

from __future__ import annotations

import json
from dataclasses import dataclass, field
from pathlib import Path

from novelist.domain.canon import Assertion, EvidenceSpan
from novelist.domain.impact import SceneText, effective_changes, find_dependents

DATA = Path(__file__).parent / "impact"
CHRONOLOGIES = ("chronology_en.json", "chronology_bn.json")


@dataclass(frozen=True)
class EditScore:
    chronology: str
    edit: str
    found: tuple[int, ...]
    affected: tuple[int, ...]

    @property
    def true_positives(self) -> int:
        return len(set(self.found) & set(self.affected))

    @property
    def precision(self) -> float:
        return self.true_positives / len(self.found) if self.found else 1.0

    @property
    def recall(self) -> float:
        return self.true_positives / len(self.affected) if self.affected else 1.0

    @property
    def false_positives(self) -> tuple[int, ...]:
        return tuple(sorted(set(self.found) - set(self.affected)))

    @property
    def missed(self) -> tuple[int, ...]:
        return tuple(sorted(set(self.affected) - set(self.found)))


@dataclass(frozen=True)
class Report:
    scores: tuple[EditScore, ...] = field(default_factory=tuple)

    def of(self, chronology: str | None = None) -> tuple[EditScore, ...]:
        return tuple(s for s in self.scores if chronology in (None, s.chronology))

    def micro(self, chronology: str | None = None) -> tuple[float, float]:
        rows = self.of(chronology)
        tp = sum(r.true_positives for r in rows)
        found, affected = sum(len(r.found) for r in rows), sum(len(r.affected) for r in rows)
        return (tp / found if found else 1.0, tp / affected if affected else 1.0)

    def macro(self, chronology: str | None = None) -> tuple[float, float]:
        rows = self.of(chronology)
        return (
            sum(r.precision for r in rows) / len(rows),
            sum(r.recall for r in rows) / len(rows),
        )


def _assertion(index: int, fact: dict, scene: int, *, revision: str | None) -> Assertion:
    return Assertion(
        id=f"a{index}",
        subject=fact["subject"],
        predicate=fact["predicate"],
        object_value=fact["value"],
        valid_from=scene,
        evidence=[EvidenceSpan(revision_id=revision, start=0, end=5)] if revision else [],
        origin="extracted" if revision else "author",
    )


def evaluate_chronology(path: Path) -> list[EditScore]:
    data = json.loads(path.read_text(encoding="utf-8"))
    names = {key: tuple(labels) for key, labels in data["entities"].items()}
    scenes = {s["n"]: s for s in data["scenes"]}
    canon: list[Assertion] = []
    for scene in data["scenes"]:
        for fact in scene["facts"]:
            canon.append(_assertion(len(canon), fact, scene["n"], revision=f"r{scene['n']}"))
    results = []
    for edit in data["edits"]:
        number = edit["scene"]
        removed = [
            _assertion(1000 + i, f, number, revision=f"r{number}-old")
            for i, f in enumerate(edit["removed"])
        ]
        added = [
            _assertion(2000 + i, f, number, revision=f"r{number}-new")
            for i, f in enumerate(edit["added"])
        ]
        later = [
            SceneText(scene_id=f"s{n}", ordinal=n, revision_id=f"r{n}", text=s["text"])
            for n, s in scenes.items()
            if n > number
        ]
        found = find_dependents(
            cause_ordinal=number,
            changes=effective_changes(removed, added),
            canon=[*canon, *removed, *added],
            later=later,
            names=names,
            language=data["language"],
        )
        results.append(
            EditScore(
                chronology=data["id"],
                edit=edit["id"],
                found=tuple(d.ordinal for d in found),
                affected=tuple(edit["affected"]),
            )
        )
    return results


def evaluate() -> Report:
    scores: list[EditScore] = []
    for name in CHRONOLOGIES:
        scores.extend(evaluate_chronology(DATA / name))
    return Report(tuple(scores))


def render(report: Report) -> str:
    lines = ["chronology        edit  precision  recall  marked stale -> wrongly / missed"]
    for s in report.scores:
        lines.append(
            f"{s.chronology:<17} {s.edit:<4}  {s.precision:9.2f}  {s.recall:6.2f}  "
            f"{len(s.found)} -> wrongly {list(s.false_positives)} / missed {list(s.missed)}"
        )
    for label, key in (
        ("English", "lantern-ferry-en"),
        ("Bangla", "lantern-ferry-bn"),
        ("All", None),
    ):
        mp, mr = report.micro(key)
        ap, ar = report.macro(key)
        lines.append(
            f"{label:<8} pooled precision {mp:.2f} recall {mr:.2f};"
            f" mean-per-edit precision {ap:.2f} recall {ar:.2f}"
        )
    return "\n".join(lines)
