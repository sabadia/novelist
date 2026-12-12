import json

from novelist.domain.canon import Asserted, Assertion, AssertionKind, EvidenceSpan, fold
from novelist.domain.validation import (
    Appearance,
    Disclosure,
    SceneDelta,
    Use,
    Violation,
    ViolationCode,
    validate_scene,
)

EVIDENCE = (EvidenceSpan(revision_id="rev", start=0, end=5),)


def fact(
    id_: str,
    subject: str,
    predicate: str,
    value: str | None = None,
    *,
    entity: str | None = None,
    start: int = 0,
    **extra: object,
) -> Assertion:
    fields: dict[str, object] = {
        "id": id_,
        "subject": subject,
        "predicate": predicate,
        "valid_from": start,
        "evidence": EVIDENCE,
        "object_value": None if entity else value,
        "object_entity": entity,
    }
    fields.update(extra)
    return Assertion.model_validate(fields)


def canon_of(*assertions: Assertion) -> dict[str, Assertion]:
    return fold([Asserted(assertion=a) for a in assertions])


def codes(violations: tuple[Violation, ...]) -> list[str]:
    return [v.code.value for v in violations]


def test_a_clean_scene_has_no_violations() -> None:
    canon = canon_of(fact("l1", "mara", "located_at", entity="harbour"))
    delta = SceneDelta(ordinal=3, location="harbour", appearances=(Appearance(character="mara"),))
    assert validate_scene(canon, delta) == ()


def test_a_dead_character_cannot_appear_on_stage_but_can_be_remembered() -> None:
    canon = canon_of(fact("s1", "pell", "status", "dead", start=10))
    on_stage = SceneDelta(ordinal=11, appearances=(Appearance(character="pell"),))
    found = validate_scene(canon, on_stage)
    assert codes(found) == ["continuity.character_dead"]
    assert found[0].assertion_ids == ("s1",)
    remembered = SceneDelta(ordinal=11, appearances=(Appearance(character="pell", present=False),))
    assert validate_scene(canon, remembered) == ()


def test_a_character_is_alive_in_the_scene_where_they_die() -> None:
    canon = canon_of(fact("s1", "pell", "status", "dead", start=10))
    assert (
        validate_scene(canon, SceneDelta(ordinal=10, appearances=(Appearance(character="pell"),)))
        == ()
    )


def test_a_missing_character_is_absent() -> None:
    canon = canon_of(fact("s1", "dov", "status", "imprisoned", start=2))
    delta = SceneDelta(ordinal=5, appearances=(Appearance(character="dov"),))
    assert codes(validate_scene(canon, delta)) == ["continuity.character_absent"]


def test_a_character_cannot_be_somewhere_canon_does_not_put_them() -> None:
    canon = canon_of(fact("l1", "mara", "located_at", entity="harbour"))
    delta = SceneDelta(
        ordinal=4, location="lighthouse", appearances=(Appearance(character="mara"),)
    )
    assert codes(validate_scene(canon, delta)) == ["continuity.location_mismatch"]


def test_arriving_in_the_scene_explains_a_new_location() -> None:
    canon = canon_of(fact("l1", "mara", "located_at", entity="harbour"))
    delta = SceneDelta(
        ordinal=4, location="lighthouse", appearances=(Appearance(character="mara", arrives=True),)
    )
    assert validate_scene(canon, delta) == ()


def test_unlocated_characters_and_unlocated_scenes_are_not_flagged() -> None:
    canon = canon_of(fact("l1", "mara", "located_at", entity="harbour"))
    assert (
        validate_scene(canon, SceneDelta(ordinal=4, appearances=(Appearance(character="mara"),)))
        == ()
    )
    other = SceneDelta(ordinal=4, location="lighthouse", appearances=(Appearance(character="dov"),))
    assert validate_scene(canon, other) == ()


def test_using_a_lost_hand_contradicts_the_injury() -> None:
    canon = canon_of(fact("i1", "mara", "injury", "right_hand:lost", start=12))
    delta = SceneDelta(ordinal=87, uses=(Use(character="mara", uses="right_hand"),))
    found = validate_scene(canon, delta)
    assert codes(found) == ["continuity.injury_contradicted"]
    assert found[0].assertion_ids == ("i1",)
    assert (
        validate_scene(
            canon, SceneDelta(ordinal=87, uses=(Use(character="mara", uses="left_hand"),))
        )
        == ()
    )
    assert (
        validate_scene(
            canon, SceneDelta(ordinal=12, uses=(Use(character="mara", uses="right_hand"),))
        )
        == ()
    )


def test_a_healed_or_minor_injury_does_not_forbid_use() -> None:
    canon = canon_of(fact("i1", "mara", "injury", "right_hand:bruised", start=3))
    delta = SceneDelta(ordinal=9, uses=(Use(character="mara", uses="right_hand"),))
    assert validate_scene(canon, delta) == ()


def test_speaking_a_secret_the_character_does_not_know_is_a_leak() -> None:
    canon = canon_of(fact("k1", "letter", "written_by", "teacher", known_to=("teacher",)))
    leak = SceneDelta(ordinal=5, disclosures=(Disclosure(character="boatman", assertion_id="k1"),))
    found = validate_scene(canon, leak)
    assert codes(found) == ["continuity.knowledge_leak"]
    assert found[0].character == "boatman"
    ok = SceneDelta(ordinal=5, disclosures=(Disclosure(character="teacher", assertion_id="k1"),))
    assert validate_scene(canon, ok) == ()


def test_learning_it_in_the_scene_is_not_a_leak() -> None:
    canon = canon_of(fact("k1", "letter", "written_by", "teacher", known_to=("teacher",)))
    delta = SceneDelta(
        ordinal=5,
        disclosures=(Disclosure(character="boatman", assertion_id="k1", learned_here=True),),
    )
    assert validate_scene(canon, delta) == ()


def test_citing_an_assertion_that_does_not_exist_is_reported() -> None:
    delta = SceneDelta(ordinal=1, disclosures=(Disclosure(character="a", assertion_id="ghost"),))
    assert codes(validate_scene({}, delta)) == ["continuity.unknown_assertion"]


def test_going_back_in_story_time_is_flagged_unless_it_is_a_flashback() -> None:
    canon = canon_of(fact("e1", "pell", "arrived", "port", start=2, story_time=900))
    back = SceneDelta(ordinal=5, story_time=400)
    assert codes(validate_scene(canon, back)) == ["continuity.timeline_order"]
    assert validate_scene(canon, back.model_copy(update={"flashback": True})) == ()
    assert validate_scene(canon, SceneDelta(ordinal=5, story_time=900)) == ()
    assert validate_scene(canon, SceneDelta(ordinal=5)) == ()


def test_story_time_is_judged_against_what_has_been_told_so_far() -> None:
    canon = canon_of(fact("e1", "pell", "arrived", "port", start=8, story_time=900))
    assert validate_scene(canon, SceneDelta(ordinal=5, story_time=400)) == ()


def test_overlapping_one_valued_facts_are_reported_as_a_canon_conflict() -> None:
    canon = canon_of(
        fact("l1", "mara", "located_at", entity="harbour", start=0),
        fact("l2", "mara", "located_at", entity="lighthouse", start=2),
    )
    delta = SceneDelta(ordinal=5, appearances=(Appearance(character="mara", present=False),))
    found = validate_scene(canon, delta)
    assert codes(found) == ["continuity.canon_conflict"]
    assert found[0].assertion_ids == ("l1", "l2")


def test_results_are_deterministic_and_carry_no_prose() -> None:
    canon = canon_of(
        fact("s1", "pell", "status", "dead", start=1),
        fact("i1", "mara", "injury", "right_hand:lost", start=1),
        fact("k1", "letter", "written_by", "teacher", known_to=("teacher",)),
    )
    delta = SceneDelta(
        ordinal=9,
        appearances=(Appearance(character="pell"),),
        uses=(Use(character="mara", uses="right_hand"),),
        disclosures=(Disclosure(character="boatman", assertion_id="k1"),),
    )
    first = validate_scene(canon, delta)
    assert first == validate_scene(list(reversed(list(canon.values()))), delta)
    assert codes(first) == sorted(codes(first))
    assert len(first) == 3
    blob = json.dumps([v.model_dump(mode="json") for v in first])
    assert "right_hand:lost" not in blob, "messages must not echo canon values"


def test_codes_are_stable_strings() -> None:
    assert {c.value for c in ViolationCode} == {
        "continuity.character_dead",
        "continuity.character_absent",
        "continuity.location_mismatch",
        "continuity.injury_contradicted",
        "continuity.timeline_order",
        "continuity.knowledge_leak",
        "continuity.unknown_assertion",
        "continuity.canon_conflict",
    }


def test_beliefs_do_not_count_as_a_fact_about_where_someone_is() -> None:
    canon = canon_of(fact("l1", "mara", "located_at", entity="harbour", kind=AssertionKind.BELIEF))
    delta = SceneDelta(
        ordinal=4, location="lighthouse", appearances=(Appearance(character="mara"),)
    )
    assert validate_scene(canon, delta) == ()
