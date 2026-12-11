"""Prepare and score an offline M0 evaluation workspace."""

import argparse
import json
import random
from collections import defaultdict
from pathlib import Path
from statistics import median

FIXTURES = Path(__file__).with_name("fixtures.json")
ARMS = ("direct", "structured")
SCORES = ("voice", "dialogue", "pacing", "emotion", "prose", "brief")


def load(path):
    return json.loads(path.read_text(encoding="utf-8"))


def write(path, value):
    path.write_text(
        json.dumps(value, ensure_ascii=False, indent=2) + "\n", encoding="utf-8"
    )


def prepare(root):
    fixtures = load(FIXTURES)
    cases = []
    for fixture in fixtures:
        brief = f"Write in language {fixture['language']}. {fixture['brief']}"
        context = (
            f"Canon and visibility constraints: {fixture['canon']}\n"
            f"Earlier event: {fixture['past']}\nScene intent: {fixture['scene']}"
        )
        cases.append(
            {
                "id": fixture["id"],
                "language": fixture["language"],
                "direct": f"{brief}\n{context}\nWrite a 500–800 word scene.",
                "structured": {
                    "plan": f"{brief}\n{context}\nPropose three scene beats and list constraints.",
                    "draft": f"{brief}\n{context}\nUse the supplied plan to write a 500–800 word scene.",
                    "review": f"{context}\nReview the supplied draft. Cite specific defects and suggest one bounded repair.",
                },
                "impact": (
                    f"Original event: {fixture['past']}\nEdit: {fixture['revision']}\n"
                    "Given the final scene, list affected passages with quotes and explain why. "
                    "Return an empty list when the edit has no effect."
                ),
            }
        )
    root.mkdir(parents=True, exist_ok=False)
    write(root / "prompts.json", cases)
    write(
        root / "outputs-template.json",
        [
            {
                "case": case["id"],
                "arm": arm,
                "text": "",
                "impact": "",
                "settled_usd": None,
            }
            for case in cases
            for arm in ARMS
        ],
    )


def blind(root, seed):
    fixtures = {fixture["id"]: fixture for fixture in load(FIXTURES)}
    outputs = load(root / "outputs.json")
    expected = {(case, arm) for case in fixtures for arm in ARMS}
    actual = {(row["case"], row["arm"]) for row in outputs}
    if actual != expected or len(outputs) != len(expected):
        raise ValueError("Expected exactly one output for each fixture and arm.")
    if any(not row["text"].strip() or not row["impact"].strip() for row in outputs):
        raise ValueError("Every output requires final prose and an impact assessment.")
    rng = random.Random(seed)
    pairs = []
    key = {}
    for case, fixture in fixtures.items():
        matching = sorted(
            (row for row in outputs if row["case"] == case), key=lambda row: row["arm"]
        )
        rng.shuffle(matching)
        samples = {}
        for letter, row in zip(("A", "B"), matching, strict=True):
            sample_id = f"{case}-{letter}"
            samples[sample_id] = {"text": row["text"], "impact": row["impact"]}
            key[sample_id] = {
                "arm": row["arm"],
                "language": fixture["language"],
                "settled_usd": row["settled_usd"],
            }
        pairs.append({"fixture": fixture, "samples": samples})
    write(root / "review.json", pairs)
    write(root / "private-key.json", key)
    write(
        root / "ratings-template.json",
        [
            {
                "sample": sample,
                "reviewer": "",
                "scores": dict.fromkeys(SCORES),
                "critical_defect": "",
                "continuity_notes": "",
                "impact_notes": "",
            }
            for sample in key
            for _ in range(2)
        ],
    )


def score(root):
    key = load(root / "private-key.json")
    ratings = load(root / "ratings.json")
    seen = defaultdict(set)
    groups = defaultdict(list)
    for row in ratings:
        sample = row["sample"]
        reviewer = row["reviewer"].strip()
        scores = row["scores"]
        if not reviewer or reviewer in seen[sample] or sample not in key:
            raise ValueError("Ratings require distinct reviewers and known sample IDs.")
        if set(scores) != set(SCORES) or any(
            type(n) is not int or not 1 <= n <= 5 for n in scores.values()
        ):
            raise ValueError(
                "Each rubric dimension requires an integer score from 1 to 5."
            )
        seen[sample].add(reviewer)
        item = key[sample]
        groups[item["language"], item["arm"]].append(row)
    if set(seen) != set(key) or any(len(reviewers) != 2 for reviewers in seen.values()):
        raise ValueError("Exactly two independent reviews per sample are required.")
    report = []
    for (language, arm), rows in sorted(groups.items()):
        costs = [
            item["settled_usd"]
            for item in key.values()
            if (item["language"], item["arm"]) == (language, arm)
        ]
        report.append(
            {
                "language": language,
                "arm": arm,
                "medians": {
                    dimension: median(row["scores"][dimension] for row in rows)
                    for dimension in SCORES
                },
                "reviews_with_critical_defects": sum(
                    bool(row["critical_defect"].strip()) for row in rows
                ),
                "settled_usd": None if None in costs else sum(costs),
            }
        )
    write(root / "summary.json", report)


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("action", choices=("prepare", "blind", "score"))
    parser.add_argument("directory", type=Path)
    parser.add_argument("--seed", type=int, default=0)
    args = parser.parse_args()
    try:
        if args.action == "prepare":
            prepare(args.directory)
        elif args.action == "blind":
            blind(args.directory, args.seed)
        else:
            score(args.directory)
    except (OSError, ValueError, KeyError, TypeError, AttributeError) as error:
        parser.exit(1, f"Evaluation input error: {error}\n")


if __name__ == "__main__":
    main()
