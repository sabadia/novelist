"""What a fork keeps of its parent's canon."""

from __future__ import annotations

from collections.abc import Callable, Iterable

from novelist.domain.canon import Asserted, Assertion, AssertionStatus, CanonEvent, Origin


def fork_canon(
    parent: Iterable[Assertion], at: int | None, new_id: Callable[[], str]
) -> list[CanonEvent]:
    """Events that give a new branch the canon its parent had after scene ``at``.

    A fact the parent's later scenes established is left behind, a fact that stopped holding only
    after ``at`` holds on, and a retracted fact is not carried. What the author stated is kept
    whatever its range, since it was never read out of a scene. ``at=None`` copies everything.
    """
    events: list[CanonEvent] = []
    for a in parent:
        if a.status is AssertionStatus.RETRACTED:
            continue
        if at is not None and a.origin is not Origin.AUTHOR and a.valid_from > at:
            continue
        ends_later = at is not None and a.valid_to is not None and a.valid_to > at
        events.append(
            Asserted(
                assertion=a.model_copy(
                    update={
                        "id": new_id(),
                        "valid_to": None if ends_later else a.valid_to,
                        "seq": 0,
                    }
                )
            )
        )
    return events
