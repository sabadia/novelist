import json
from pathlib import Path

import pytest

from evaluation.arms import check_rewrite
from evaluation.review import blind


def test_blind_normalizes_only_review_copy_and_records_changes(tmp_path: Path) -> None:
    raw = tmp_path / "outputs.json"
    raw.write_text(
        json.dumps(
            [
                {
                    "case": "en-01",
                    "arm": "direct",
                    "text": "**Title**\n\nScene.\n---\nEnd.",
                    "impact": "[]",
                },
                {"case": "en-01", "arm": "structured", "text": "Other scene.", "impact": "[]"},
            ]
        )
    )
    before = raw.read_bytes()
    blind(tmp_path, 19)
    pairs = json.loads((tmp_path / "review.json").read_text())
    notes = json.loads((tmp_path / "normalization-note.json").read_text())
    assert raw.read_bytes() == before
    assert (
        pairs[0]["samples"][next(key for key, n in notes.items() if n["leading_bold_title"])][
            "text"
        ]
        == "Scene.\nEnd."
    )
    assert sum(n["standalone_rules"] for n in notes.values()) == 1


@pytest.mark.parametrize("prefix", ["**Editor's note:**", "## সংশোধিত দৃশ্য:"])
def test_rewrite_flags_commentary_and_gross_length_changes(prefix: str) -> None:
    draft = "The tide came in before daylight."
    with pytest.raises(ValueError, match="editorial commentary"):
        check_rewrite(draft, f"{prefix} {draft}")
    with pytest.raises(ValueError, match="length"):
        check_rewrite(draft, draft * 3)
    check_rewrite(draft, "The river rose just before daylight.")
