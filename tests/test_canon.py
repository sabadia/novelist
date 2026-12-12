import pytest
from pydantic import TypeAdapter, ValidationError

from novelist.domain.canon import (
    Asserted,
    Assertion,
    AssertionKind,
    AssertionStatus,
    CanonError,
    CanonErrorCode,
    CanonEvent,
    Closed,
    EvidenceSpan,
    MarkedStale,
    Origin,
    Reaffirmed,
    Retracted,
    fold,
)


def span(revision: str = "rev-1", start: int = 0, end: int = 10) -> EvidenceSpan:
    return EvidenceSpan(revision_id=revision, start=start, end=end)


def make(id_: str = "a1", /, **overrides: object) -> Assertion:
    fields: dict[str, object] = {
        "id": id_,
        "subject": "mara",
        "predicate": "injury",
        "object_value": "right_hand:lost",
        "valid_from": 12,
        "evidence": (span(),),
    }
    fields.update(overrides)
    return Assertion.model_validate(fields)


def test_validity_range_is_half_open() -> None:
    a = make(valid_from=5, valid_to=9)
    assert [a.holds_at(o) for o in (4, 5, 8, 9, 10)] == [False, True, True, False, False]


def test_open_range_holds_forever_after_it_starts() -> None:
    a = make(valid_from=12)
    assert not a.holds_at(11)
    assert a.holds_at(12)
    assert a.holds_at(10_000)


def test_stale_assertions_are_excluded_unless_asked_for() -> None:
    a = make(status=AssertionStatus.STALE)
    assert not a.holds_at(20)
    assert a.holds_at(20, include_stale=True)


def test_retracted_assertions_never_hold() -> None:
    a = make(status=AssertionStatus.RETRACTED)
    assert not a.holds_at(20, include_stale=True)


def test_visibility() -> None:
    public = make()
    secret = make(known_to=("teacher",))
    assert public.visible_to("boatman") and public.visible_to(None)
    assert secret.visible_to("teacher")
    assert not secret.visible_to("boatman")
    assert secret.visible_to(None), "the author's view is omniscient"


def test_known_to_is_sorted_and_deduplicated() -> None:
    assert make(known_to=("zed", "amy", "zed")).known_to == ("amy", "zed")


def test_nobody_knowing_it_is_different_from_everybody_knowing_it() -> None:
    narrator_only = make(known_to=())
    assert narrator_only.known_to == ()
    assert not narrator_only.visible_to("mara")
    assert make().known_to is None


@pytest.mark.parametrize(
    "overrides",
    [
        {"object_value": None},
        {"object_entity": "bell"},
        {"valid_to": 12},
        {"predicate": "Located At"},
        {"predicate": "1st"},
        {"evidence": ()},
        {"known_to": ("",)},
    ],
)
def test_invalid_assertions_are_rejected(overrides: dict[str, object]) -> None:
    with pytest.raises(ValidationError):
        make(**overrides)


def test_author_assertions_need_no_evidence() -> None:
    a = make(origin=Origin.AUTHOR, evidence=(), kind=AssertionKind.RULE)
    assert a.kind is AssertionKind.RULE


def test_retracted_extracted_assertion_may_lose_its_evidence() -> None:
    assert make(evidence=(), status=AssertionStatus.RETRACTED).status is AssertionStatus.RETRACTED


def test_entity_objects_and_literal_objects() -> None:
    assert make(object_value=None, object_entity="bell").object == "bell"
    assert make().object == "right_hand:lost"


@pytest.mark.parametrize("start,end", [(5, 5), (6, 5), (-1, 4)])
def test_bad_evidence_spans_are_rejected(start: int, end: int) -> None:
    with pytest.raises(ValidationError):
        span(start=start, end=end)


def test_assertions_are_immutable() -> None:
    with pytest.raises(ValidationError):
        make().__setattr__("subject", "someone-else")


def test_fold_assigns_sequence_by_log_position() -> None:
    canon = fold([Asserted(assertion=make("a1")), Asserted(assertion=make("a2"))])
    assert [(a.id, a.seq) for a in canon.values()] == [("a1", 1), ("a2", 2)]


def test_closing_an_assertion_ends_its_validity() -> None:
    canon = fold([Asserted(assertion=make(valid_from=3)), Closed(assertion_id="a1", valid_to=8)])
    assert canon["a1"].holds_at(7)
    assert not canon["a1"].holds_at(8)


def test_close_may_shorten_but_not_extend() -> None:
    log = [Asserted(assertion=make(valid_from=3, valid_to=8))]
    assert fold([*log, Closed(assertion_id="a1", valid_to=6)])["a1"].valid_to == 6
    with pytest.raises(CanonError) as err:
        fold([*log, Closed(assertion_id="a1", valid_to=9)])
    assert err.value.code is CanonErrorCode.INVALID_CLOSE


def test_close_must_come_after_the_start() -> None:
    with pytest.raises(CanonError) as err:
        fold([Asserted(assertion=make(valid_from=3)), Closed(assertion_id="a1", valid_to=3)])
    assert err.value.code is CanonErrorCode.INVALID_CLOSE


def test_stale_then_reaffirmed() -> None:
    log: list[CanonEvent] = [Asserted(assertion=make()), MarkedStale(assertion_id="a1")]
    assert fold(log)["a1"].status is AssertionStatus.STALE
    log.append(Reaffirmed(assertion_id="a1"))
    assert fold(log)["a1"].status is AssertionStatus.ACTIVE


def test_retracted_assertions_cannot_change_again() -> None:
    log = [Asserted(assertion=make()), Retracted(assertion_id="a1")]
    assert fold(log)["a1"].status is AssertionStatus.RETRACTED
    for later in (MarkedStale(assertion_id="a1"), Closed(assertion_id="a1", valid_to=30)):
        with pytest.raises(CanonError) as err:
            fold([*log, later])
        assert err.value.code is CanonErrorCode.ALREADY_RETRACTED


def test_duplicate_and_unknown_ids_are_refused_with_stable_codes() -> None:
    with pytest.raises(CanonError) as dup:
        fold([Asserted(assertion=make()), Asserted(assertion=make())])
    assert dup.value.code is CanonErrorCode.DUPLICATE_ASSERTION
    with pytest.raises(CanonError) as unknown:
        fold([Retracted(assertion_id="ghost")])
    assert unknown.value.code is CanonErrorCode.UNKNOWN_ASSERTION
    assert str(unknown.value).startswith("canon.unknown_assertion:")


def test_fold_is_deterministic_and_does_not_mutate_its_input() -> None:
    original = make()
    log = [Asserted(assertion=original), MarkedStale(assertion_id="a1")]
    assert fold(log) == fold(log)
    assert original.status is AssertionStatus.ACTIVE
    assert original.seq == 0


def test_events_round_trip_through_json_by_their_type_tag() -> None:
    adapter: TypeAdapter[CanonEvent] = TypeAdapter(CanonEvent)
    events: list[CanonEvent] = [
        Asserted(assertion=make(known_to=("b", "a"), story_time=-60)),
        Closed(assertion_id="a1", valid_to=20),
        MarkedStale(assertion_id="a1"),
        Reaffirmed(assertion_id="a1"),
        Retracted(assertion_id="a1"),
    ]
    for event in events:
        assert adapter.validate_json(adapter.dump_json(event)) == event
