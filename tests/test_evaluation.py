import json
from collections import Counter
from pathlib import Path

import pytest
from pydantic_ai.messages import ModelMessage, ModelResponse, TextPart, ToolCallPart, UserPromptPart
from pydantic_ai.models.function import AgentInfo, FunctionModel

from evaluation.__main__ import main
from evaluation.evals import (
    SceneLengthInRange,
    WritesInRequestedLanguage,
    run_comparison,
    script_ratio,
)
from evaluation.fixtures import load_fixtures
from evaluation.review import DIMENSIONS, blind, score

EN_SCENE = " ".join(["lantern"] * 600)
BN_SCENE = " ".join(["আলো"] * 600)


def synthetic_model() -> FunctionModel:
    """A model that answers in the requested language and cites one defect when asked to review."""

    def respond(messages: list[ModelMessage], info: AgentInfo) -> ModelResponse:
        if info.output_tools:
            tool = info.output_tools[0]
            properties = tool.parameters_json_schema["properties"]
            args = (
                {"defects": ["The keeper uses both hands."]}
                if "defects" in properties
                else {"passages": [{"quote": "before dawn", "reason": "relies on the deadline"}]}
            )
            return ModelResponse(parts=[ToolCallPart(tool.name, args)])
        prompt = "".join(
            str(part.content)
            for message in messages
            for part in message.parts
            if isinstance(part, UserPromptPart)
        )
        return ModelResponse(
            parts=[TextPart(BN_SCENE if "Write in Bangla" in prompt else EN_SCENE)]
        )

    return FunctionModel(respond)


def test_fixtures_are_balanced_and_unique() -> None:
    fixtures = load_fixtures()
    assert len(fixtures) == 12
    assert Counter(f.language for f in fixtures) == {"en": 6, "bn": 6}
    assert len({f.id for f in fixtures}) == 12


def test_script_ratio_detects_wrong_language() -> None:
    assert script_ratio(EN_SCENE, "en") == 1.0
    assert script_ratio(BN_SCENE, "bn") == 1.0
    assert script_ratio(EN_SCENE, "bn") == 0.0
    assert script_ratio("", "en") == 0.0


async def test_deterministic_evaluators_flag_wrong_language_and_length(tmp_path: Path) -> None:
    from evaluation.arms import ArmOutput
    from evaluation.evals import build_dataset

    fixtures = [f for f in load_fixtures() if f.id in {"en-01", "bn-01"}]

    async def task(fixture):  # en-01 gets Bangla text, bn-01 gets a short Bangla text
        text = BN_SCENE if fixture.id == "en-01" else "আলো " * 10
        return ArmOutput(text=text, impact="{}", requests=1, input_tokens=1, output_tokens=1)

    report = await build_dataset(fixtures).evaluate(task, progress=False)
    verdicts = {
        case.name: {name: result.value for name, result in case.assertions.items()}
        for case in report.cases
    }
    assert verdicts["en-01"][WritesInRequestedLanguage.__name__] is False
    assert verdicts["en-01"][SceneLengthInRange.__name__] is True
    assert verdicts["bn-01"][WritesInRequestedLanguage.__name__] is True
    assert verdicts["bn-01"][SceneLengthInRange.__name__] is False


async def test_offline_comparison_blind_and_score_end_to_end(tmp_path: Path) -> None:
    run_dir = tmp_path / "run"
    reports = await run_comparison(synthetic_model(), run_dir)

    rows = json.loads((run_dir / "outputs.json").read_text("utf-8"))
    assert len(rows) == 24
    assert {row["settled_usd"] for row in rows} == {None}
    requests = {(row["arm"]): row["requests"] for row in rows}
    assert requests == {"direct": 2, "structured": 5}  # plan, draft, review, rewrite, impact
    assert all(report.failures == [] for report in reports.values())

    blind(run_dir, seed=19)
    key = json.loads((run_dir / "private-key.json").read_text("utf-8"))
    assert len(key) == 24
    assert Counter(entry["arm"] for entry in key.values()) == {"direct": 12, "structured": 12}
    review = (run_dir / "review.json").read_text("utf-8")
    assert '"arm"' not in review  # the review file must not reveal which sample is which arm

    ratings = [
        {
            "sample": sample,
            "reviewer": reviewer,
            "scores": dict.fromkeys(DIMENSIONS, 4),
            "critical_defect": "",
            "continuity_notes": "",
            "impact_notes": "",
        }
        for sample in key
        for reviewer in ("r1", "r2")
    ]
    (run_dir / "ratings.json").write_text(json.dumps(ratings), encoding="utf-8")
    summary = score(run_dir)
    assert {(row["language"], row["arm"]) for row in summary} == {
        ("en", "direct"),
        ("en", "structured"),
        ("bn", "direct"),
        ("bn", "structured"),
    }
    assert all(row["medians"]["voice"] == 4 for row in summary)
    assert all(row["settled_usd"] is None for row in summary)


async def test_run_directory_is_created_once(tmp_path: Path) -> None:
    fixtures = load_fixtures()[:1]
    await run_comparison(synthetic_model(), tmp_path / "run", fixtures=fixtures)
    with pytest.raises(FileExistsError):
        await run_comparison(synthetic_model(), tmp_path / "run", fixtures=fixtures)


def test_score_requires_two_distinct_reviewers(tmp_path: Path) -> None:
    run_dir = tmp_path / "run"
    run_dir.mkdir()
    (run_dir / "private-key.json").write_text(
        json.dumps({"en-01-A": {"arm": "direct", "language": "en", "settled_usd": None}}),
        encoding="utf-8",
    )
    one_reviewer = [{"sample": "en-01-A", "reviewer": "r1", "scores": dict.fromkeys(DIMENSIONS, 3)}]
    (run_dir / "ratings.json").write_text(json.dumps(one_reviewer), encoding="utf-8")
    with pytest.raises(ValueError, match="Exactly two"):
        score(run_dir)
    duplicate = one_reviewer * 2
    (run_dir / "ratings.json").write_text(json.dumps(duplicate), encoding="utf-8")
    with pytest.raises(ValueError, match="distinct reviewers"):
        score(run_dir)


def test_paid_model_requires_a_token_ceiling(tmp_path: Path) -> None:
    with pytest.raises(SystemExit) as exit_info:
        main(["run", str(tmp_path / "run"), "--model", "anthropic:claude-sonnet-5-5"])
    assert exit_info.value.code == 2
    assert not (tmp_path / "run").exists()
