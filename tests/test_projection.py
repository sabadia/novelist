import random

from novelist.domain.canon import (
    Asserted,
    Assertion,
    AssertionKind,
    AssertionStatus,
    CanonEvent,
    Closed,
    EvidenceSpan,
    MarkedStale,
    Origin,
    fold,
)
from novelist.domain.projection import (
    CORE_VOCABULARY as VOCAB,
)
from novelist.domain.projection import (
    Cardinality,
    PredicateSpec,
    entering,
    entity_state,
    locations,
    occupants,
    open_foreshadowing,
    relationships,
    timeline,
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
    end: int | None = None,
    **extra: object,
) -> Assertion:
    fields: dict[str, object] = {
        "id": id_,
        "subject": subject,
        "predicate": predicate,
        "valid_from": start,
        "valid_to": end,
        "evidence": EVIDENCE,
        "object_value": value if entity is None else None,
        "object_entity": entity,
    }
    fields.update(extra)
    return Assertion.model_validate(fields)


def canon_of(*assertions: Assertion) -> dict[str, Assertion]:
    return fold([Asserted(assertion=a) for a in assertions])


def test_an_injury_in_chapter_12_is_still_active_in_chapter_87() -> None:
    canon = canon_of(fact("i1", "mara", "injury", "right_hand:lost", start=12))
    assert entity_state(canon, "mara", 11).values("injury") == ()
    for scene in (12, 40, 87):
        state = entity_state(canon, "mara", scene)
        assert [a.object for a in state.values("injury")] == ["right_hand:lost"]


def test_state_entering_a_scene_excludes_that_scenes_own_changes() -> None:
    canon = canon_of(fact("i1", "mara", "injury", "right_hand:lost", start=12))
    assert entity_state(canon, "mara", entering(12)).values("injury") == ()
    assert entity_state(canon, "mara", entering(13)).values("injury") != ()
    assert entity_state(canon, "mara", entering(0)).facts == ()


def test_a_changed_one_valued_fact_shows_only_the_current_value() -> None:
    canon = fold(
        [
            Asserted(assertion=fact("l1", "mara", "located_at", entity="harbour", start=0)),
            Closed(assertion_id="l1", valid_to=5),
            Asserted(assertion=fact("l2", "mara", "located_at", entity="lighthouse", start=5)),
        ]
    )
    before = entity_state(canon, "mara", 4).current("located_at")
    after = entity_state(canon, "mara", 5).current("located_at")
    assert before is not None and before.object == "harbour"
    assert after is not None and after.object == "lighthouse"
    assert entity_state(canon, "mara", 5).conflicts == ()


def test_overlapping_one_valued_facts_resolve_to_the_latest_and_are_reported() -> None:
    canon = canon_of(
        fact("l1", "mara", "located_at", entity="harbour", start=0),
        fact("l2", "mara", "located_at", entity="lighthouse", start=5),
    )
    state = entity_state(canon, "mara", 6)
    assert [a.id for a in state.values("located_at")] == ["l2"]
    assert [[a.id for a in group] for group in state.conflicts] == [["l1", "l2"]]


def test_many_valued_facts_all_show() -> None:
    canon = canon_of(
        fact("i1", "mara", "injury", "right_hand:lost", start=1),
        fact("i2", "mara", "injury", "left_knee:sprained", start=2),
    )
    assert len(entity_state(canon, "mara", 3).values("injury")) == 2


def test_unknown_predicates_default_to_many_and_can_be_registered_as_one() -> None:
    canon = canon_of(
        fact("m1", "mara", "mood", "calm", start=0), fact("m2", "mara", "mood", "angry", start=3)
    )
    assert len(entity_state(canon, "mara", 4).values("mood")) == 2
    one = VOCAB.with_predicates(PredicateSpec("mood", Cardinality.ONE))
    state = entity_state(canon, "mara", 4, vocabulary=one)
    assert [a.object for a in state.values("mood")] == ["angry"]


def test_death_is_detected_from_status() -> None:
    canon = canon_of(fact("s1", "pell", "status", "dead", start=30))
    assert not entity_state(canon, "pell", 29).is_dead
    assert entity_state(canon, "pell", 30).is_dead


def test_the_viewer_sees_only_what_they_know() -> None:
    canon = canon_of(
        fact("s1", "letter", "written_by", "teacher", start=1, known_to=("teacher",)),
        fact("s2", "letter", "weight", "light", start=1),
    )
    assert len(entity_state(canon, "letter", 2).facts) == 2
    boatman = entity_state(canon, "letter", 2, viewer="boatman")
    assert [a.predicate for a in boatman.facts] == ["weight"]
    assert len(entity_state(canon, "letter", 2, viewer="teacher").facts) == 2


def test_stale_and_retracted_assertions_are_not_state() -> None:
    stale = fold(
        [
            Asserted(assertion=fact("i1", "mara", "injury", "x", start=1)),
            MarkedStale(assertion_id="i1"),
        ]
    )
    assert entity_state(stale, "mara", 5).facts == ()


def test_beliefs_plans_and_foreshadowing_are_kept_apart_from_facts() -> None:
    canon = canon_of(
        fact("f1", "mara", "alive", "yes", start=0),
        fact("b1", "boatman", "believes_sender", "priest", start=2, kind=AssertionKind.BELIEF),
        fact("p1", "boatman", "plans", "tell the mayor", start=2, kind=AssertionKind.PLAN),
        fact("w1", "bell", "will_ring", "at dusk", start=2, kind=AssertionKind.FORESHADOW),
    )
    boatman = entity_state(canon, "boatman", 3)
    assert boatman.facts == ()
    assert [a.id for a in boatman.beliefs] == ["b1"]
    assert [a.id for a in boatman.plans] == ["p1"]
    assert [a.id for a in entity_state(canon, "bell", 3).foreshadowing] == ["w1"]


def test_open_foreshadowing_ends_when_it_is_closed() -> None:
    canon = fold(
        [
            Asserted(
                assertion=fact(
                    "w1", "bell", "will_ring", "at dusk", start=2, kind=AssertionKind.FORESHADOW
                )
            ),
            Closed(assertion_id="w1", valid_to=9),
        ]
    )
    assert [a.id for a in open_foreshadowing(canon, 8)] == ["w1"]
    assert open_foreshadowing(canon, 9) == ()


def test_relationships_come_from_entity_valued_relational_predicates() -> None:
    canon = canon_of(
        fact("r1", "mara", "sibling_of", entity="dov", start=0),
        fact("r2", "mara", "ally_of", entity="pell", start=4),
        fact("r3", "mara", "located_at", entity="harbour", start=0),
        fact("r4", "mara", "sibling_of", "twin", start=0),
    )
    assert [(r.predicate, r.target) for r in relationships(canon, 1)] == [("sibling_of", "dov")]
    assert [(r.predicate, r.target) for r in relationships(canon, 5)] == [
        ("ally_of", "pell"),
        ("sibling_of", "dov"),
    ]
    assert [r.source for r in relationships(canon, 5, entity="dov")] == ["mara"]
    assert relationships(canon, 5, entity="nobody") == ()


def test_locations_and_occupants() -> None:
    canon = fold(
        [
            Asserted(assertion=fact("l1", "mara", "located_at", entity="harbour", start=0)),
            Closed(assertion_id="l1", valid_to=4),
            Asserted(assertion=fact("l2", "mara", "located_at", entity="lighthouse", start=4)),
            Asserted(assertion=fact("l3", "pell", "located_at", entity="lighthouse", start=2)),
        ]
    )
    assert locations(canon, 3) == {"mara": "harbour", "pell": "lighthouse"}
    assert occupants(canon, "lighthouse", 3) == ("pell",)
    assert occupants(canon, "lighthouse", 4) == ("mara", "pell")
    assert occupants(canon, "harbour", 4) == ()


def test_timeline_orders_by_story_time_not_manuscript_order() -> None:
    canon = canon_of(
        fact("e1", "pell", "arrived", "port", start=1, story_time=500),
        fact("e2", "pell", "was_born", "1", start=7, story_time=-10_000),
        fact("e3", "pell", "left", "port", start=3, story_time=900),
        fact("e4", "pell", "undated", "x", start=2),
    )
    assert [e.assertion.id for e in timeline(canon)] == ["e2", "e1", "e3"]
    assert [e.assertion.id for e in timeline(canon, as_of=3)] == ["e1", "e3"]


def test_projections_do_not_depend_on_input_order() -> None:
    canon = canon_of(
        *[fact(f"a{i}", "mara", "injury", f"v{i}", start=i % 4, story_time=i) for i in range(12)]
    )
    items = list(canon.values())
    expected = entity_state(items, "mara", 10)
    for seed in range(5):
        shuffled = items[:]
        random.Random(seed).shuffle(shuffled)  # noqa: S311
        assert entity_state(shuffled, "mara", 10) == expected
        assert timeline(shuffled) == timeline(items)
        assert relationships(shuffled, 10) == relationships(items, 10)


def test_author_rules_project_as_facts_with_their_kind_preserved() -> None:
    rule = fact(
        "r1",
        "mara",
        "injury",
        "right_hand:lost",
        start=12,
        kind=AssertionKind.RULE,
        origin=Origin.AUTHOR,
        evidence=(),
    )
    state = entity_state(canon_of(rule), "mara", 20)
    assert state.facts[0].kind is AssertionKind.RULE
    assert state.facts[0].status is AssertionStatus.ACTIVE


def test_events_type_is_exported_for_callers() -> None:
    events: list[CanonEvent] = [Asserted(assertion=fact("a", "x", "y", "z"))]
    assert fold(events)["a"].seq == 1


def test_a_belief_about_a_relationship_is_not_a_relationship() -> None:
    canon = canon_of(
        fact("b1", "boatman", "enemy_of", entity="teacher", start=2, kind=AssertionKind.BELIEF)
    )
    assert relationships(canon, 3) == ()
