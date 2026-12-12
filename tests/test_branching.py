"""What a fork keeps of its parent's canon."""

from itertools import count

from novelist.domain.branching import fork_canon
from novelist.domain.canon import Asserted, Assertion, AssertionStatus, EvidenceSpan


def fact(id_, start, end=None, *, origin="extracted", status=AssertionStatus.ACTIVE):
    return Assertion(
        id=id_,
        subject="e1",
        predicate="state",
        object_value=id_,
        valid_from=start,
        valid_to=end,
        status=status,
        origin=origin,
        evidence=[EvidenceSpan(revision_id="r", start=0, end=3)] if origin == "extracted" else [],
    )


def forked(parent, at):
    ids = (f"n{i}" for i in count())
    events = fork_canon(parent, at, lambda: next(ids))
    assert all(isinstance(e, Asserted) for e in events)
    return {e.assertion.object_value: e.assertion for e in events if isinstance(e, Asserted)}


def test_later_scenes_facts_are_left_behind_and_ids_are_new() -> None:
    kept = forked([fact("early", 1), fact("late", 5)], at=3)
    assert set(kept) == {"early"} and kept["early"].id.startswith("n")


def test_a_fact_that_ended_after_the_fork_still_holds_on_the_branch() -> None:
    kept = forked([fact("long", 1, end=9), fact("short", 1, end=2)], at=3)
    assert kept["long"].valid_to is None and kept["short"].valid_to == 2


def test_retracted_facts_are_not_carried_but_author_facts_always_are() -> None:
    parent = [
        fact("gone", 1, status=AssertionStatus.RETRACTED),
        fact("plan", 8, origin="author"),
    ]
    assert set(forked(parent, at=2)) == {"plan"}


def test_forking_without_a_point_copies_everything_live() -> None:
    assert set(forked([fact("a", 1), fact("b", 50, end=60)], at=None)) == {"a", "b"}
    assert forked([fact("b", 50, end=60)], at=None)["b"].valid_to == 60


def test_evidence_still_points_at_the_shared_revision() -> None:
    kept = forked([fact("a", 1)], at=1)
    assert kept["a"].evidence[0].revision_id == "r"
