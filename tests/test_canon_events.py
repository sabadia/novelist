"""What canon_events records when earlier facts were retracted (found by the long soak run)."""

from novelist.domain.canon import Asserted, Assertion, AssertionStatus, Closed
from novelist.workflows.claims import canon_events


def located(id_, where, start, status=AssertionStatus.ACTIVE) -> Assertion:
    return Assertion(
        id=id_,
        subject="mara",
        predicate="located_at",
        object_value=where,
        valid_from=start,
        origin="author",
        status=status,
    )


def test_a_retracted_value_is_not_closed() -> None:
    old = located("a", "harbor", 1, AssertionStatus.RETRACTED)
    events = canon_events([old], [located("b", "quay", 4)], ordinal=4)
    assert [type(e) for e in events] == [Asserted]  # no Closed event for a retracted assertion


def test_a_fact_that_was_retracted_can_be_stated_again() -> None:
    old = located("a", "harbor", 1, AssertionStatus.RETRACTED)
    events = canon_events([old], [located("b", "harbor", 4)], ordinal=4)
    assert [type(e) for e in events] == [Asserted]


def test_a_live_value_is_still_closed_by_a_new_one() -> None:
    events = canon_events([located("a", "harbor", 1)], [located("b", "quay", 4)], ordinal=4)
    assert [type(e) for e in events] == [Closed, Asserted]
    assert isinstance(events[0], Closed) and events[0].assertion_id == "a"


def test_a_value_stated_in_an_earlier_scene_holds_only_until_the_next_one_that_moves_it() -> None:
    later = located("b", "quay", 5)
    closed_later = located("c", "mill", 9)
    events = canon_events([later, closed_later], [located("n", "harbor", 2)], ordinal=2)
    assert [type(e) for e in events] == [Asserted]
    assert isinstance(events[0], Asserted) and events[0].assertion.valid_to == 5


def test_a_value_with_nothing_after_it_stays_open() -> None:
    events = canon_events([located("a", "harbor", 1)], [located("b", "quay", 4)], ordinal=4)
    assert isinstance(events[1], Asserted) and events[1].assertion.valid_to is None
