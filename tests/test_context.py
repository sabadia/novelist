import json
import random

import pytest

from novelist.domain.canon import Asserted, Assertion, AssertionKind, EvidenceSpan, fold
from novelist.memory.context import (
    Budget,
    BuiltContext,
    ContextBudgetError,
    ContextErrorCode,
    Passage,
    SceneContextInputs,
    Summary,
    build_scene_context,
)
from novelist.memory.tokens import estimate_tokens

EVIDENCE = (EvidenceSpan(revision_id="rev", start=0, end=5),)
NAMES = {"mara": "Mara", "pell": "Pell", "bell": "the signal bell", "harbour": "the harbour"}


def fact(
    id_: str, subject: str, predicate: str, value: str | None = None, **extra: object
) -> Assertion:
    entity = extra.pop("entity", None)
    fields: dict[str, object] = {
        "id": id_,
        "subject": subject,
        "predicate": predicate,
        "valid_from": extra.pop("start", 0),
        "evidence": EVIDENCE,
        "object_value": None if entity else value,
        "object_entity": entity,
    }
    fields.update(extra)
    return Assertion.model_validate(fields)


def canon() -> tuple[Assertion, ...]:
    items = [
        fact("i1", "mara", "injury", "right_hand:lost", start=12),
        fact("l1", "mara", "located_at", entity="harbour", start=2),
        fact("s1", "pell", "knows", "who rang the bell", start=3, known_to=("pell",)),
        fact("r1", "bell", "must_ring", "at dusk", start=1, kind=AssertionKind.RULE),
        fact("w1", "bell", "will_crack", "in winter", start=4, kind=AssertionKind.FORESHADOW),
    ]
    return tuple(fold([Asserted(assertion=a) for a in items]).values())


def inputs(**overrides: object) -> SceneContextInputs:
    fields: dict[str, object] = {
        "premise": "A harbour town and the bell that governs its tides.",
        "style_guide": "Close third person, past tense, spare and concrete.",
        "world_rules": ("Nobody sails after the bell.",),
        "ordinal": 87,
        "plan": "Mara climbs the bell tower to confront Pell.",
        "on_stage": ("mara", "pell"),
        "pov": "mara",
        "canon": canon(),
        "names": NAMES,
        "recalled": (Passage(source_id="rev-9", text="The rope burned her palm raw."),),
        "summaries": (Summary(level="chapter", label="11", text="The storm took the pier."),),
        "previous_scene_tail": "She let the rope go and listened to the echo fade.",
    }
    fields.update(overrides)
    return SceneContextInputs.model_validate(fields)


BIG = Budget(total_tokens=10_000)


def test_an_injury_from_scene_12_is_in_the_context_for_scene_87() -> None:
    built = build_scene_context(inputs(), BIG)
    assert "Mara injury right_hand:lost" in built.body
    assert (
        "i1" in next(e for e in built.manifest.entries if e.packet == "on_stage_state").source_ids
    )


def test_priority_order_is_fixed() -> None:
    built = build_scene_context(inputs(), BIG)
    order = [
        built.body.index(h)
        for h in (
            "# This scene",
            "# What is true about the characters now",
            "# Rules to keep and threads to honour",
            "# Earlier in the book",
            "# Story so far",
            "# How the previous scene ended",
        )
    ]
    assert order == sorted(order)
    assert built.text.startswith("# Story foundation")


def test_the_same_inputs_give_the_same_context_and_manifest() -> None:
    a = build_scene_context(inputs(), BIG)
    shuffled = list(canon())
    random.Random(3).shuffle(shuffled)  # noqa: S311
    b = build_scene_context(inputs(canon=tuple(shuffled)), BIG)
    assert a == b
    assert a.manifest.digest == b.manifest.digest


def test_the_prefix_is_identical_for_every_scene_so_it_can_be_cached() -> None:
    early = build_scene_context(inputs(ordinal=3, plan="Pell rings the bell."), BIG)
    late = build_scene_context(inputs(ordinal=87), BIG)
    assert early.prefix == late.prefix
    assert early.manifest.prefix_digest == late.manifest.prefix_digest
    assert early.manifest.digest != late.manifest.digest


def test_only_the_characters_on_stage_have_their_state_shown() -> None:
    built = build_scene_context(inputs(on_stage=("pell",)), BIG)
    assert "Mara injury" not in built.body
    assert "Pell knows" in built.body


def test_state_is_as_the_scene_begins_not_as_it_ends() -> None:
    built = build_scene_context(inputs(ordinal=12), BIG)
    assert "right_hand:lost" not in built.body, "the injury happens in scene 12 itself"
    assert "right_hand:lost" in build_scene_context(inputs(ordinal=13), BIG).body


def test_a_secret_the_pov_character_lacks_is_marked_not_hidden() -> None:
    body = build_scene_context(inputs(pov="mara"), BIG).body
    assert "Pell knows who rang the bell [secret: Mara does not know this]" in body
    own = build_scene_context(inputs(pov="pell"), BIG).body
    assert (
        "Pell knows who rang the bell" in own
        and "[secret" not in own.split("Pell knows")[1].split("\n")[0]
    )


def test_rules_and_due_foreshadowing_are_listed() -> None:
    body = build_scene_context(inputs(on_stage=()), BIG).body
    assert "the signal bell must ring at dusk (rule)" in body
    assert "the signal bell will crack in winter (foreshadow)" in body


def test_lowest_priority_material_is_dropped_first() -> None:
    full = build_scene_context(inputs(), BIG, estimate=len)
    sizes = {e.packet: e.tokens for e in full.manifest.entries}
    assert full.manifest.used_tokens <= full.manifest.budget_tokens
    must = len(full.prefix) + sizes["plan"] + 2
    squeezed = build_scene_context(inputs(), Budget(total_tokens=must + 10), estimate=len)
    outcomes = {e.packet: e.outcome for e in squeezed.manifest.entries}
    assert outcomes["plan"] == "included"
    assert outcomes["previous_scene_tail"] in {"trimmed", "omitted"}
    assert outcomes["summaries"] == "omitted"
    assert squeezed.manifest.used_tokens <= must + 10


def test_the_previous_scene_is_cut_from_its_start_so_its_ending_survives() -> None:
    tail = "First sentence. " + "Filler words go here. " * 20 + "THE LAST IMAGE."
    base = build_scene_context(inputs(previous_scene_tail="x"), BIG, estimate=len)
    room = len(base.text) + 80
    built = build_scene_context(
        inputs(previous_scene_tail=tail), Budget(total_tokens=room), estimate=len
    )
    entry = next(e for e in built.manifest.entries if e.packet == "previous_scene_tail")
    assert entry.outcome == "trimmed"
    assert built.body.rstrip().endswith("THE LAST IMAGE.")
    assert "First sentence." not in built.body


def test_the_foundation_and_the_plan_are_never_silently_dropped() -> None:
    with pytest.raises(ContextBudgetError) as foundation:
        build_scene_context(inputs(), Budget(total_tokens=5))
    assert foundation.value.code is ContextErrorCode.REQUIRED_OVER_BUDGET
    prefix_only = len(build_scene_context(inputs(), BIG, estimate=len).prefix)
    with pytest.raises(ContextBudgetError) as plan:
        build_scene_context(inputs(), Budget(total_tokens=prefix_only + 5), estimate=len)
    assert str(plan.value).startswith("context.required_over_budget:")


@pytest.mark.parametrize(
    "language_plan", ["Mara climbs the tower.", "মারা ঘণ্টাঘরে উঠে পেলের মুখোমুখি হয়।"]
)
def test_the_estimated_total_never_exceeds_the_budget(language_plan: str) -> None:
    for tokens in range(60, 1500, 37):
        try:
            built = build_scene_context(inputs(plan=language_plan), Budget(total_tokens=tokens))
        except ContextBudgetError:
            continue
        assert built.manifest.used_tokens <= tokens
        assert estimate_tokens(built.text) <= tokens


def test_bangla_is_counted_as_costlier_than_english() -> None:
    assert estimate_tokens("আলো" * 40) > 2 * estimate_tokens("abc" * 40)
    assert estimate_tokens("") == 0


def test_the_manifest_holds_ids_and_sizes_but_no_prose() -> None:
    built = build_scene_context(inputs(), BIG)
    blob = json.dumps(built.manifest.model_dump(mode="json"), ensure_ascii=False)
    for secret in (
        "harbour town",
        "climbs the bell tower",
        "burned her palm",
        "storm took the pier",
    ):
        assert secret not in blob
    assert "rev-9" in blob


def test_empty_optional_material_is_simply_absent() -> None:
    built: BuiltContext = build_scene_context(
        inputs(recalled=(), summaries=(), previous_scene_tail="", canon=(), on_stage=()), BIG
    )
    assert [e.packet for e in built.manifest.entries] == ["plan"]
    assert "# Earlier in the book" not in built.body


def test_the_budget_holds_exactly_for_any_estimator_including_the_joins() -> None:
    for tokens in range(len(build_scene_context(inputs(), BIG, estimate=len).prefix) + 20, 900, 7):
        try:
            built = build_scene_context(inputs(), Budget(total_tokens=tokens), estimate=len)
        except ContextBudgetError:
            continue
        assert len(built.text) <= tokens


def thread(
    id_: str,
    text: str,
    *,
    start: int = 0,
    end: int | None = None,
    origin: str = "author",
):
    """A plot thread the author added: a plan about the novel itself, as the API stores it."""
    return fact(
        id_,
        "novel",
        "thread",
        text,
        start=start,
        valid_to=end,
        kind=AssertionKind.PLAN,
        origin=origin,
    )


def with_threads(*items: Assertion) -> tuple[Assertion, ...]:
    return tuple(canon()) + tuple(fold([Asserted(assertion=a) for a in items]).values())


def test_an_open_plot_thread_is_shown_to_the_writer() -> None:
    body = build_scene_context(
        inputs(canon=with_threads(thread("t1", "Who rang the bell at dawn?"))), BIG
    ).body
    assert "- Open plot thread: Who rang the bell at dawn?" in body


def test_a_thread_is_shown_after_the_scene_that_opens_it_until_the_scene_that_resolves_it() -> None:
    held = with_threads(thread("t1", "The missing ledger", start=20, end=90))

    def shown(ordinal: int) -> bool:
        return (
            "The missing ledger"
            in build_scene_context(inputs(canon=held, ordinal=ordinal), BIG).body
        )

    # State is as a scene begins (as in the injury test above): opened at 20, so scene 21 is first.
    assert [shown(n) for n in (20, 21, 90, 91)] == [False, True, True, False]


def test_only_the_authors_threads_are_shown_not_a_model_s_plans() -> None:
    model = thread("t2", "A plan the model invented", origin="extracted")
    body = build_scene_context(inputs(canon=with_threads(model)), BIG).body
    assert "A plan the model invented" not in body


def test_threads_do_not_change_the_cached_prefix() -> None:
    plain = build_scene_context(inputs(), BIG)
    threaded = build_scene_context(inputs(canon=with_threads(thread("t1", "x thread"))), BIG)
    assert plain.prefix == threaded.prefix


def test_a_character_s_plan_is_not_a_plot_thread() -> None:
    plan = fact(
        "p1",
        "pell",
        "intends",
        "to ring the bell at dusk",
        kind=AssertionKind.PLAN,
        origin="author",
    )
    body = build_scene_context(inputs(canon=with_threads(plan), on_stage=("mara",)), BIG).body
    assert "Open plot thread" not in body
