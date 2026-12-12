import json
from collections import Counter
from pathlib import Path

import pytest
from pydantic_ai.messages import ModelMessage, ModelResponse, TextPart, ToolCallPart, UserPromptPart
from pydantic_ai.models.function import AgentInfo, FunctionModel

from evaluation.__main__ import main
from evaluation.budget import Budget, BudgetExceededError
from evaluation.evals import (
    SceneLengthInRange,
    WritesInRequestedLanguage,
    run_comparison,
    script_ratio,
)
from evaluation.fixtures import load_fixtures
from evaluation.review import DIMENSIONS, blind, score
from evaluation.review_page import build_review_page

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
    assert len(fixtures) == 18
    assert Counter(f.language for f in fixtures) == {"en": 12, "bn": 6}
    assert len({f.id for f in fixtures}) == 18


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
    assert len(rows) == 36
    assert {row["settled_usd"] for row in rows} == {None}
    requests = {(row["arm"]): row["requests"] for row in rows}
    assert requests == {"direct": 2, "structured": 5}  # plan, draft, review, rewrite, impact
    assert all(report.failures == [] for report in reports.values())

    blind(run_dir, seed=19)
    key = json.loads((run_dir / "private-key.json").read_text("utf-8"))
    assert len(key) == 36
    assert Counter(entry["arm"] for entry in key.values()) == {"direct": 18, "structured": 18}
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
    result = score(run_dir)
    assert result["reviewers_per_sample"] == 2 and result["single_reviewer"] is False
    summary = result["groups"]
    assert {(row["language"], row["arm"]) for row in summary} == {
        ("en", "direct"),
        ("en", "structured"),
        ("bn", "direct"),
        ("bn", "structured"),
    }
    assert all(row["medians"]["voice"] == 4 for row in summary)
    assert all(row["impact_check_median"] is None for row in summary)  # nobody supplied one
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
    with pytest.raises(ValueError, match="Exactly 2"):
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


def _blinded_run(tmp_path: Path) -> tuple[Path, dict]:
    run_dir = tmp_path / "run"
    run_dir.mkdir()
    rows = [
        {
            "case": fixture.id,
            "arm": arm,
            "text": f"{arm} scene for {fixture.id}",
            "impact": '{"passages": []}',
            "settled_usd": None,
            "estimated_usd": 0.01 if arm == "direct" else 0.03,
        }
        for fixture in load_fixtures()
        for arm in ("direct", "structured")
    ]
    (run_dir / "outputs.json").write_text(json.dumps(rows), encoding="utf-8")
    blind(run_dir, seed=3)
    return run_dir, json.loads((run_dir / "private-key.json").read_text("utf-8"))


def test_single_reviewer_scoring_is_flagged_and_counts_preferences(tmp_path: Path) -> None:
    run_dir, key = _blinded_run(tmp_path)
    ratings = [
        {
            "sample": s,
            "reviewer": "me",
            "scores": dict.fromkeys(DIMENSIONS, 5 if "structured" in str(key[s]) else 3),
        }
        for s in key
    ]
    preferences = {}
    for case in {sample.rsplit("-", 1)[0] for sample in key}:
        structured = next(s for s in (f"{case}-A", f"{case}-B") if key[s]["arm"] == "structured")
        preferences[case] = structured.rsplit("-", 1)[1]
    (run_dir / "ratings.json").write_text(
        json.dumps({"ratings": ratings, "preferences": preferences}), encoding="utf-8"
    )
    with pytest.raises(ValueError, match="Exactly 2"):
        score(run_dir)  # the protocol default still demands two reviewers
    result = score(run_dir, reviewers_per_sample=1)
    assert result["single_reviewer"] is True
    by_arm = {(g["language"], g["arm"]): g for g in result["groups"]}
    assert by_arm["en", "structured"]["preferred"] == 12
    assert by_arm["en", "direct"]["preferred"] == 0
    assert by_arm["bn", "structured"]["medians"]["voice"] == 5
    assert by_arm["en", "direct"]["estimated_usd_at_list_price"] == pytest.approx(0.12)
    assert by_arm["en", "direct"]["settled_usd"] is None


def test_review_page_is_blind_and_offline(tmp_path: Path) -> None:
    run_dir, _ = _blinded_run(tmp_path)
    page = build_review_page(run_dir).read_text("utf-8")
    # The synthetic sample text contains the arm names, so inspect only the page chrome:
    chrome = page.split('<script id="data"')[0] + page.split("</script>", 1)[1]
    assert "direct" not in chrome and "structured" not in chrome
    assert "http://" not in page and "https://" not in page  # no network resources
    assert "private-key" not in page


def test_budget_reserves_before_the_call_and_blocks_overspend() -> None:
    budget = Budget(max_usd=0.01, provider="anthropic", model="claude-sonnet-5-5")
    with pytest.raises(BudgetExceededError):
        budget.reserve(prompt_chars=2_000, max_output_tokens=4_500)
    assert budget.reserved_usd == 0 and budget.spent_usd == 0  # nothing reserved when refused

    roomy = Budget(max_usd=5.0, provider="anthropic", model="claude-sonnet-5-5")
    reservation = roomy.reserve(prompt_chars=2_000, max_output_tokens=4_500)
    assert reservation > 0
    assert roomy.reserved_usd == pytest.approx(reservation)
    cost = roomy.settle(reservation, input_tokens=3_000, output_tokens=1_000)
    assert roomy.reserved_usd == pytest.approx(0)
    assert roomy.spent_usd == pytest.approx(cost)
    assert cost < reservation  # the reservation is a worst case; real spend is lower


def test_budget_applies_the_higher_tier_when_reserving_and_settling(monkeypatch) -> None:
    from types import SimpleNamespace

    def tiered(usage, **_kwargs):
        multiplier = 5 if usage.input_tokens >= 100_000 else 1
        input_price = usage.input_tokens * multiplier / 1_000_000
        output_price = usage.output_tokens * multiplier * 2 / 1_000_000
        return SimpleNamespace(
            input_price=input_price,
            output_price=output_price,
            total_price=input_price + output_price,
        )

    monkeypatch.setattr("evaluation.budget.calc_price", tiered)
    budget = Budget(max_usd=0.034, provider="test", model="test", overhead_tokens=0)
    with pytest.raises(BudgetExceededError):
        budget.reserve(prompt_chars=5_000, max_output_tokens=1_000)
    held = budget.reserve(prompt_chars=4_000, max_output_tokens=1_000)
    assert held == pytest.approx(0.03)
    assert budget.settle(held, input_tokens=3_000, output_tokens=500) == pytest.approx(0.02)


def test_failed_call_keeps_its_reservation_as_spent() -> None:
    budget = Budget(max_usd=5.0, provider="anthropic", model="claude-sonnet-5-5")
    reservation = budget.reserve(prompt_chars=1_000, max_output_tokens=1_000)
    budget.keep_unsettled(reservation)
    assert budget.reserved_usd == pytest.approx(0)
    assert budget.spent_usd == pytest.approx(reservation)


def test_unknown_price_fails_at_startup() -> None:
    with pytest.raises(Exception):  # noqa: B017 - any lookup failure is acceptable here
        Budget(max_usd=1.0, provider="anthropic", model="no-such-model-9000")


async def test_run_stops_at_the_cap_and_writes_partial_results(tmp_path: Path) -> None:
    budget = Budget(max_usd=0.05, provider="anthropic", model="claude-sonnet-5-5")
    run_dir = tmp_path / "run"
    with pytest.raises(RuntimeError, match="failed"):
        await run_comparison(synthetic_model(), run_dir, budget=budget, max_concurrency=1)
    usage = json.loads((run_dir / "usage.json").read_text("utf-8"))
    assert usage["failures"], "the cap must produce failures, not silent success"
    assert usage["estimated_usd_at_list_price"] <= usage["cap_usd"]
    assert (run_dir / "outputs.json").exists()


async def test_subset_runs_blinds_and_scores(tmp_path: Path) -> None:
    chosen = [f for f in load_fixtures() if f.id in {"en-01", "bn-01"}]
    run_dir = tmp_path / "run"
    await run_comparison(synthetic_model(), run_dir, fixtures=chosen)
    blind(run_dir, seed=1)
    key = json.loads((run_dir / "private-key.json").read_text("utf-8"))
    assert sorted(key) == ["bn-01-A", "bn-01-B", "en-01-A", "en-01-B"]
    ratings = [{"sample": s, "reviewer": "me", "scores": dict.fromkeys(DIMENSIONS, 4)} for s in key]
    (run_dir / "ratings.json").write_text(json.dumps({"ratings": ratings}), encoding="utf-8")
    result = score(run_dir, reviewers_per_sample=1)
    assert {(g["language"], g["arm"]) for g in result["groups"]} == {
        ("en", "direct"),
        ("en", "structured"),
        ("bn", "direct"),
        ("bn", "structured"),
    }


def test_run_rejects_unknown_or_duplicate_fixture_ids(tmp_path: Path) -> None:
    for bad in ("en-99", "en-01,en-01", ","):
        with pytest.raises(SystemExit) as exit_info:
            main(["run", str(tmp_path / "r"), "--model", "test", "--fixtures", bad])
        assert exit_info.value.code == 2
    assert not (tmp_path / "r").exists()


def test_blind_rejects_outputs_for_unknown_fixture(tmp_path: Path) -> None:
    run_dir = tmp_path / "run"
    run_dir.mkdir()
    rows = [
        {"case": "zz-01", "arm": arm, "text": "x", "impact": "{}"}
        for arm in ("direct", "structured")
    ]
    (run_dir / "outputs.json").write_text(json.dumps(rows), encoding="utf-8")
    with pytest.raises(ValueError, match="known fixture"):
        blind(run_dir, seed=1)


def test_shared_impact_scores_are_summarised_only_when_every_review_has_one(tmp_path: Path) -> None:
    run_dir, key = _blinded_run(tmp_path)

    def ratings(impact: int | None) -> list[dict]:
        return [
            {
                "sample": sample,
                "reviewer": reviewer,
                "scores": dict.fromkeys(DIMENSIONS, 4),
                "impact_score": impact,
            }
            for sample in key
            for reviewer in ("r1", "r2")
        ]

    (run_dir / "ratings.json").write_text(json.dumps(ratings(3)), encoding="utf-8")
    assert {g["impact_check_median"] for g in score(run_dir)["groups"]} == {3}
    (run_dir / "ratings.json").write_text(json.dumps(ratings(6)), encoding="utf-8")
    with pytest.raises(ValueError, match="Malformed rating"):
        score(run_dir)
