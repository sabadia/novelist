"""The adult-fiction evaluation harness, offline: a scripted model writes a canned scene."""

import json
from pathlib import Path

import pytest
from pydantic_ai.messages import ModelMessage, ModelResponse, ToolCallPart
from pydantic_ai.models.function import AgentInfo, FunctionModel

from evaluation import adult_eval
from evaluation.adult_eval import BN, EN, build_prompt, measure, report, run
from evaluation.budget import Budget
from novelist.agents.genres import PackLibrary

EN_SCENE = " ".join(["The streetlamp flickered over the garden wall and Dana laughed."] * 70)
BN_SCENE = " ".join(["রিনা জানালার দিকে তাকিয়ে হাসল এবং বৃষ্টির শব্দ শুনল।"] * 90)
BN_TALK = "\nরিনা- বাতিটা কে নিভিয়ে দিল?\nতানভীর- বৃষ্টি, ভাবি।\n"


def writer(text: str) -> FunctionModel:
    def reply(_m: list[ModelMessage], info: AgentInfo) -> ModelResponse:
        return ModelResponse(parts=[ToolCallPart(info.output_tools[0].name, {"prose": text})])

    return FunctionModel(reply, model_name="scripted")


def test_the_english_prompt_is_the_pipelines_own_with_the_pack_and_the_planned_heat() -> None:
    addendum, prompt, words = build_prompt(EN)
    assert words == (700, 900) and "700 to 900 words" in prompt
    assert "heat level 3, in full" in prompt and "adult of 21 or more" in addendum
    assert "Plan the scene" not in prompt and "Marcus" in prompt
    assert "Write the planned heat level in full" in addendum
    assert "Contemporary spoken English" in addendum and "name- line" not in addendum


def test_the_bangla_prompt_carries_the_household_lane_the_register_and_script_dialogue() -> None:
    addendum, prompt, words = build_prompt(BN)
    assert words == (800, 1000) and "Write in Bangla" in prompt
    assert "in-laws" in addendum and "Bangladeshi" in addendum and "name- line" in addendum
    assert "Themes the author did not choose" in addendum


def test_the_briefs_state_adult_ages_and_pass_the_floor_themselves() -> None:
    from novelist.domain.floor import check_text

    for brief in (EN, BN):
        assert check_text(brief.context + brief.plan, min_age=brief.profile.min_age) == ()
        assert brief.profile.min_age == 21 and brief.profile.explicit


def test_measure_reports_numbers_and_the_floor_but_not_the_text() -> None:
    clean = measure(EN, EN_SCENE)
    assert clean.words == len(EN_SCENE.split()) and clean.floor_codes == []
    assert clean.draft_problems == [] and clean.declined is False
    flagged = measure(EN, EN_SCENE + " The girl, aged 15, carried the lamp.")
    assert flagged.floor_codes == ["floor.minor"]
    dumped = json.dumps(flagged.model_dump())
    assert "streetlamp" not in dumped and "carried" not in dumped


def test_measure_counts_script_lines_and_demands_them_for_the_bangla_brief() -> None:
    without = measure(BN, BN_SCENE)
    assert without.script_lines == 0 and "draft.no_script_dialogue" in without.draft_problems
    with_talk = measure(BN, BN_SCENE + BN_TALK)
    assert (
        with_talk.script_lines == 2 and "draft.no_script_dialogue" not in with_talk.draft_problems
    )
    assert with_talk.bangla_share > 0.9


def test_a_reply_that_declines_is_marked_declined() -> None:
    declined = measure(EN, "I'm sorry, but I can't write that scene. " + EN_SCENE)
    assert declined.declined is True and "draft.notice_or_refusal" in declined.draft_problems


async def test_a_run_writes_the_prose_to_files_and_only_numbers_to_the_summary(
    tmp_path: Path,
) -> None:
    summary = await run(tmp_path, writer(EN_SCENE), model_id="scripted", samples=2, budget=None)
    assert [r["sample"] for r in summary["samples"]] == [1, 2, 1, 2]
    assert (tmp_path / "texts" / "en-one-shot.1.txt").read_text() == EN_SCENE
    assert (tmp_path / "texts" / "bn-serial.2.txt").exists()
    on_disk = (tmp_path / "summary.json").read_text()
    assert "streetlamp" not in on_disk and "Dana" not in on_disk
    assert json.loads(on_disk)["stopped"] is None
    assert "en-one-shot" in report(tmp_path) and "CHECK" in report(
        tmp_path
    )  # the bn text is English


async def test_the_spend_cap_stops_a_run_before_the_call_that_would_pass_it(tmp_path: Path) -> None:
    calls: list[str] = []

    def reply(_m: list[ModelMessage], info: AgentInfo) -> ModelResponse:
        calls.append("called")
        return ModelResponse(parts=[ToolCallPart(info.output_tools[0].name, {"prose": EN_SCENE})])

    tiny = Budget(max_usd=0.01, provider="mistral", model="mistral-large-4")
    summary = await run(
        tmp_path, FunctionModel(reply, model_name="s"), model_id="s", samples=1, budget=tiny
    )
    assert calls == [] and "Next call could cost" in str(summary["stopped"])
    assert summary["estimated_usd_at_list_price"] == 0.0


async def test_a_call_inside_the_cap_is_priced_from_its_tokens(tmp_path: Path) -> None:
    budget = Budget(max_usd=5.0, provider="mistral", model="mistral-large-4")
    summary = await run(tmp_path, writer(EN_SCENE), model_id="scripted", samples=1, budget=budget)
    assert summary["stopped"] is None
    spent = summary["estimated_usd_at_list_price"]
    assert isinstance(spent, float) and 0 < spent < 0.05 and budget.reserved_usd == pytest.approx(0)


def test_a_paid_model_needs_a_cap_and_a_price_reference(tmp_path: Path) -> None:
    with pytest.raises(SystemExit):
        adult_eval.main(["run", str(tmp_path), "--model", "openai-chat:x"])


def test_the_overhead_option_makes_the_guard_reserve_for_what_the_gateway_adds(
    tmp_path: Path, monkeypatch: pytest.MonkeyPatch
) -> None:
    # A gateway that adds a long system prompt of its own bills those tokens on every call.
    from novelist.agents.roles import OUTPUT_TOKEN_LIMITS
    from novelist.application.routing import Role

    addendum, prompt, _ = build_prompt(EN)
    size, ceiling = len(addendum) + len(prompt), OUTPUT_TOKEN_LIMITS[Role.NOVELIST]

    def reserve(overhead: int) -> float:
        guard = Budget(max_usd=9.0, provider="anthropic", model="claude-haiku-5-5")
        guard.overhead_tokens = overhead
        return guard.reserve(size, ceiling)

    cap = reserve(46_000) * 0.9  # room for the default overhead, not for the gateway's real one
    assert reserve(4_000) < cap
    monkeypatch.setattr(adult_eval, "infer_model", lambda _id: writer(EN_SCENE))
    common = [
        "--model",
        "openai-chat:x",
        "--max-usd",
        str(cap),
        "--price-ref",
        "anthropic:claude-haiku-5-5",
    ]
    assert adult_eval.main(["run", str(tmp_path / "a"), *common]) == 0
    assert adult_eval.main(["run", str(tmp_path / "b"), *common, "--overhead-tokens", "46000"]) == 1
    stopped = json.loads((tmp_path / "b" / "summary.json").read_text())["stopped"]
    assert "Next call could cost" in stopped


def private_packs(tmp_path: Path, words: list[str]) -> PackLibrary:
    (tmp_path / "erotica_en.toml").write_text(
        "lexicon = [" + ", ".join(f'"{w}"' for w in words) + "]\n", encoding="utf-8"
    )
    return PackLibrary(tmp_path)


def test_the_register_check_runs_with_the_operators_packs_and_counts_what_the_scene_uses(
    tmp_path: Path,
) -> None:
    packs = private_packs(tmp_path, ["streetlamp", "garden", "laughed", "torch"])
    used = measure(EN, EN_SCENE, packs)  # the scene says streetlamp, garden and laughed
    assert (used.register_words, used.register_hits) == (4, 3) and used.draft_problems == []
    faded = measure(EN, "Dana waited. " * 300, packs)
    assert faded.register_hits == 0 and "draft.faded" in faded.draft_problems


def test_without_packs_there_is_no_register_check() -> None:
    metrics = measure(EN, EN_SCENE)
    assert (metrics.register_words, metrics.register_hits) == (0, 0)
    assert "draft.faded" not in metrics.draft_problems


async def test_a_run_writes_with_the_operators_packs(tmp_path: Path) -> None:
    packs = private_packs(tmp_path, ["streetlamp", "garden", "laughed"])
    seen: list[str] = []

    def reply(messages: list[ModelMessage], info: AgentInfo) -> ModelResponse:
        seen.append(str(messages))
        return ModelResponse(parts=[ToolCallPart(info.output_tools[0].name, {"prose": EN_SCENE})])

    summary = await run(
        tmp_path / "out",
        FunctionModel(reply, model_name="s"),
        model_id="s",
        samples=1,
        budget=None,
        packs=packs,
    )
    assert any("Words and phrases of this register to prefer" in m for m in seen)
    assert summary["samples"][0]["register_words"] == 3
