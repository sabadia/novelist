"""Canon: assertions about the story world, and the event log that changes them.

An *assertion* is one claim about the story ("Mara has lost her right hand") with the range of
scenes it holds for, who in the story knows it, and the prose spans that support it. Canon is
never held in a model's memory: it is the fold of an append-only log of events.

Conventions used throughout:

* A **scene ordinal** is a scene's position in manuscript order, counted from 0.
* A validity range is **half-open**: an assertion holds at ordinal ``o`` when
  ``valid_from <= o < valid_to``; ``valid_to is None`` means it is still open.
* **Story time** is an integer count of minutes from the story's own epoch (0), negative for
  backstory. It orders events inside the fiction and is independent of manuscript order.
* **Evidence offsets** count Unicode code points in the revision text, ``start`` inclusive and
  ``end`` exclusive. Bangla conjuncts are several code points, so offsets are never grapheme counts.
"""

from __future__ import annotations

import re
from collections.abc import Iterable
from enum import StrEnum
from typing import Annotated, Literal, Self

from pydantic import BaseModel, ConfigDict, Field, field_validator, model_validator

_PREDICATE = re.compile(r"^[a-z][a-z0-9_]*$")


class AssertionKind(StrEnum):
    """What sort of claim an assertion is."""

    FACT = "fact"  # true in the story world
    BELIEF = "belief"  # something a character holds to be true; may be false
    PLAN = "plan"  # something a character or the author intends
    RULE = "rule"  # a hard constraint: a world rule, or a physical state that must not be broken
    FORESHADOW = "foreshadow"  # something planted that the story must pay off


class AssertionStatus(StrEnum):
    """Whether an assertion may still be relied on."""

    ACTIVE = "active"
    STALE = "stale"  # its supporting prose was revised; needs re-checking before use
    RETRACTED = "retracted"


class Origin(StrEnum):
    """Who put an assertion into canon."""

    EXTRACTED = "extracted"  # read out of prose, so it must cite evidence
    AUTHOR = "author"  # stated by the author, for example in the story bible


class CanonErrorCode(StrEnum):
    """Stable machine-readable reasons a canon change is refused."""

    DUPLICATE_ASSERTION = "canon.duplicate_assertion"
    UNKNOWN_ASSERTION = "canon.unknown_assertion"
    INVALID_CLOSE = "canon.invalid_close"
    ALREADY_RETRACTED = "canon.already_retracted"


class CanonError(ValueError):
    """A canon event cannot be applied to the current state."""

    def __init__(self, code: CanonErrorCode, message: str) -> None:
        super().__init__(f"{code.value}: {message}")
        self.code = code


class EvidenceSpan(BaseModel):
    """A passage of one scene revision that supports an assertion."""

    model_config = ConfigDict(frozen=True)

    revision_id: str = Field(min_length=1)
    start: int = Field(ge=0)
    end: int = Field(ge=1)

    @model_validator(mode="after")
    def _non_empty(self) -> Self:
        if self.end <= self.start:
            raise ValueError("an evidence span must end after it starts")
        return self


class Assertion(BaseModel):
    """One claim about the story world."""

    model_config = ConfigDict(frozen=True)

    id: str = Field(min_length=1)
    subject: str = Field(
        min_length=1, description="Id of the character, place or thing it is about."
    )
    predicate: str
    object_entity: str | None = Field(default=None, description="Id of the entity it points to.")
    object_value: str | None = Field(default=None, description="Literal value, when no entity.")
    kind: AssertionKind = AssertionKind.FACT
    valid_from: int = Field(ge=0)
    valid_to: int | None = Field(default=None, ge=1)
    story_time: int | None = None
    known_to: tuple[str, ...] | None = Field(
        default=None,
        description="Ids of the characters who know it; None means everyone does.",
    )
    status: AssertionStatus = AssertionStatus.ACTIVE
    origin: Origin = Origin.EXTRACTED
    evidence: tuple[EvidenceSpan, ...] = ()
    seq: int = Field(default=0, ge=0, description="Position in the canon log, set when folded.")

    @field_validator("predicate")
    @classmethod
    def _predicate_shape(cls, value: str) -> str:
        if not _PREDICATE.match(value):
            raise ValueError("a predicate is lower snake_case, for example 'located_at'")
        return value

    @field_validator("known_to")
    @classmethod
    def _normalise_known_to(cls, value: tuple[str, ...] | None) -> tuple[str, ...] | None:
        if value is None:
            return None
        if any(not name for name in value):
            raise ValueError("character ids must not be empty")
        return tuple(sorted(set(value)))

    @model_validator(mode="after")
    def _consistent(self) -> Self:
        if (self.object_entity is None) == (self.object_value is None):
            raise ValueError("give exactly one of object_entity and object_value")
        if self.valid_to is not None and self.valid_to <= self.valid_from:
            raise ValueError("valid_to must be after valid_from")
        if (
            self.origin is Origin.EXTRACTED
            and self.status is not AssertionStatus.RETRACTED
            and not self.evidence
        ):
            raise ValueError("an extracted assertion must cite evidence")
        return self

    @property
    def object(self) -> str:
        """The object as text, whichever form it takes."""
        return self.object_entity if self.object_entity is not None else str(self.object_value)

    def holds_at(self, ordinal: int, *, include_stale: bool = False) -> bool:
        """Whether this assertion is part of canon at the given scene ordinal."""
        if self.status is AssertionStatus.RETRACTED:
            return False
        if self.status is AssertionStatus.STALE and not include_stale:
            return False
        return self.valid_from <= ordinal and (self.valid_to is None or ordinal < self.valid_to)

    def visible_to(self, viewer: str | None) -> bool:
        """Whether a character knows this. ``viewer=None`` is the author's omniscient view."""
        return viewer is None or self.known_to is None or viewer in self.known_to


class Asserted(BaseModel):
    """A new assertion enters canon."""

    model_config = ConfigDict(frozen=True)

    type: Literal["asserted"] = "asserted"
    assertion: Assertion


class Closed(BaseModel):
    """An assertion stops holding at ``valid_to`` (exclusive), for example after a change."""

    model_config = ConfigDict(frozen=True)

    type: Literal["closed"] = "closed"
    assertion_id: str
    valid_to: int = Field(ge=1)


class Retracted(BaseModel):
    """An assertion was wrong, or its supporting prose was removed."""

    model_config = ConfigDict(frozen=True)

    type: Literal["retracted"] = "retracted"
    assertion_id: str


class MarkedStale(BaseModel):
    """The prose supporting an assertion was revised, so it needs re-checking."""

    model_config = ConfigDict(frozen=True)

    type: Literal["marked_stale"] = "marked_stale"
    assertion_id: str


class Reaffirmed(BaseModel):
    """A stale assertion was re-checked against the revised prose and still stands."""

    model_config = ConfigDict(frozen=True)

    type: Literal["reaffirmed"] = "reaffirmed"
    assertion_id: str


CanonEvent = Annotated[
    Asserted | Closed | Retracted | MarkedStale | Reaffirmed,
    Field(discriminator="type"),
]


def apply_event(canon: dict[str, Assertion], event: CanonEvent, position: int) -> None:
    """Apply one event to ``canon`` in place. ``position`` is the event's place in the log.

    This is the single definition of what each event means: :func:`fold` replays a log through it,
    and the database applies new events through it before writing them.
    """
    if isinstance(event, Asserted):
        if event.assertion.id in canon:
            raise CanonError(
                CanonErrorCode.DUPLICATE_ASSERTION,
                f"assertion {event.assertion.id!r} is already in canon",
            )
        canon[event.assertion.id] = event.assertion.model_copy(update={"seq": position})
        return
    current = _existing(canon, event.assertion_id)
    if current.status is AssertionStatus.RETRACTED:
        raise CanonError(
            CanonErrorCode.ALREADY_RETRACTED,
            f"assertion {current.id!r} was retracted and cannot change",
        )
    if isinstance(event, Closed):
        if event.valid_to <= current.valid_from or (
            current.valid_to is not None and event.valid_to > current.valid_to
        ):
            raise CanonError(
                CanonErrorCode.INVALID_CLOSE,
                f"cannot close {current.id!r} at {event.valid_to}: it holds from "
                f"{current.valid_from} to {current.valid_to}",
            )
        update: dict[str, object] = {"valid_to": event.valid_to}
    elif isinstance(event, Retracted):
        update = {"status": AssertionStatus.RETRACTED}
    elif isinstance(event, MarkedStale):
        update = {"status": AssertionStatus.STALE}
    else:
        update = {"status": AssertionStatus.ACTIVE}
    canon[current.id] = current.model_copy(update=update)


def fold(events: Iterable[CanonEvent]) -> dict[str, Assertion]:
    """Rebuild canon by applying events in order.

    Each assertion's ``seq`` becomes the 1-based position of the event that introduced it, so the
    same log always produces the same canon, in the same order.
    """
    canon: dict[str, Assertion] = {}
    for position, event in enumerate(events, start=1):
        apply_event(canon, event, position)
    return canon


def _existing(canon: dict[str, Assertion], assertion_id: str) -> Assertion:
    try:
        return canon[assertion_id]
    except KeyError:
        raise CanonError(
            CanonErrorCode.UNKNOWN_ASSERTION, f"no assertion {assertion_id!r} in canon"
        ) from None
