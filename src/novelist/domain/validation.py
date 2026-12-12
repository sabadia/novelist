"""Deterministic continuity checks that run before any model-based check.

A scene's *delta* is what a draft says happened, already read out of the prose by the extractor:
who appears, where it is set, which body parts or things characters use, which known facts they
speak or act on, and when it takes place. :func:`validate_scene` compares that against canon as it
stood when the scene started and reports violations.

Violations carry a stable ``code`` and only ids, never prose, so they are safe to log and to send
to a repair step. The same delta and canon always give the same violations in the same order.

Injury convention: an ``injury`` assertion's value is ``<part>:<condition>``, for example
``right_hand:lost``. A part is unusable when its condition is in ``DISABLING_CONDITIONS``.
"""

from __future__ import annotations

from collections.abc import Iterable, Mapping
from enum import StrEnum

from pydantic import BaseModel, ConfigDict, Field

from novelist.domain.canon import Assertion, AssertionKind
from novelist.domain.projection import (
    CORE_VOCABULARY,
    EntityState,
    Vocabulary,
    entering,
    entity_state,
)

DISABLING_CONDITIONS = frozenset({"lost", "severed", "broken", "paralysed", "paralyzed", "blind"})
UNAVAILABLE_STATUSES = frozenset({"missing", "imprisoned", "absent", "comatose"})


class ViolationCode(StrEnum):
    """Stable identifiers for the checks. These are part of the public contract."""

    CHARACTER_DEAD = "continuity.character_dead"
    CHARACTER_ABSENT = "continuity.character_absent"
    LOCATION_MISMATCH = "continuity.location_mismatch"
    INJURY_CONTRADICTED = "continuity.injury_contradicted"
    TIMELINE_ORDER = "continuity.timeline_order"
    KNOWLEDGE_LEAK = "continuity.knowledge_leak"
    UNKNOWN_ASSERTION = "continuity.unknown_assertion"
    CANON_CONFLICT = "continuity.canon_conflict"


class Appearance(BaseModel):
    """A character in the scene. ``present`` means on stage; a mention is only remembered."""

    model_config = ConfigDict(frozen=True)

    character: str
    present: bool = True
    arrives: bool = False  # the scene itself brings them here, so their old location is fine


class Use(BaseModel):
    """A character uses a body part or an item, for example ``right_hand``."""

    model_config = ConfigDict(frozen=True)

    character: str
    uses: str


class Disclosure(BaseModel):
    """A character states, or acts on, a fact that canon already holds."""

    model_config = ConfigDict(frozen=True)

    character: str
    assertion_id: str
    learned_here: bool = False  # the scene is how they come to know it, so it is not a leak


class SceneDelta(BaseModel):
    """What a draft says happened, in the form the validators check."""

    model_config = ConfigDict(frozen=True)

    ordinal: int = Field(ge=0)
    location: str | None = None
    story_time: int | None = None
    flashback: bool = False
    appearances: tuple[Appearance, ...] = ()
    uses: tuple[Use, ...] = ()
    disclosures: tuple[Disclosure, ...] = ()


class Violation(BaseModel):
    """One broken continuity rule. Ids only: no prose."""

    model_config = ConfigDict(frozen=True)

    code: ViolationCode
    character: str | None = None
    assertion_ids: tuple[str, ...] = ()
    message: str


def validate_scene(
    canon: Mapping[str, Assertion] | Iterable[Assertion],
    delta: SceneDelta,
    *,
    vocabulary: Vocabulary = CORE_VOCABULARY,
    disabling_conditions: frozenset[str] = DISABLING_CONDITIONS,
    unavailable_statuses: frozenset[str] = UNAVAILABLE_STATUSES,
) -> tuple[Violation, ...]:
    """Check a scene against canon as it stood when the scene began."""
    items = list(canon.values() if isinstance(canon, Mapping) else canon)
    by_id = {a.id: a for a in items}
    as_of = entering(delta.ordinal)
    found: list[Violation] = []
    states: dict[str, EntityState] = {}

    def state_of(character: str) -> EntityState:
        if character not in states:
            states[character] = entity_state(items, character, as_of, vocabulary=vocabulary)
        return states[character]

    for appearance in delta.appearances:
        state = state_of(appearance.character)
        if state.conflicts:
            ids = tuple(a.id for group in state.conflicts for a in group)
            found.append(
                Violation(
                    code=ViolationCode.CANON_CONFLICT,
                    character=appearance.character,
                    assertion_ids=ids,
                    message="canon holds overlapping values for a one-valued predicate",
                )
            )
        if not appearance.present:
            continue
        status = state.current("status")
        if state.is_dead and status is not None:
            found.append(
                Violation(
                    code=ViolationCode.CHARACTER_DEAD,
                    character=appearance.character,
                    assertion_ids=(status.id,),
                    message="a dead character appears on stage",
                )
            )
            continue
        if status is not None and status.object in unavailable_statuses:
            found.append(
                Violation(
                    code=ViolationCode.CHARACTER_ABSENT,
                    character=appearance.character,
                    assertion_ids=(status.id,),
                    message=f"the character is {status.object} and cannot be on stage",
                )
            )
            continue
        where = state.current("located_at")
        if (
            where is not None
            and delta.location is not None
            and where.object != delta.location
            and not appearance.arrives
        ):
            found.append(
                Violation(
                    code=ViolationCode.LOCATION_MISMATCH,
                    character=appearance.character,
                    assertion_ids=(where.id,),
                    message="canon places the character elsewhere and the scene does not move them",
                )
            )

    for use in delta.uses:
        for injury in state_of(use.character).values("injury"):
            part, _, condition = injury.object.partition(":")
            if part == use.uses and condition in disabling_conditions:
                found.append(
                    Violation(
                        code=ViolationCode.INJURY_CONTRADICTED,
                        character=use.character,
                        assertion_ids=(injury.id,),
                        message=f"the character uses {use.uses} but canon says it is {condition}",
                    )
                )

    for disclosure in delta.disclosures:
        known = by_id.get(disclosure.assertion_id)
        if known is None:
            found.append(
                Violation(
                    code=ViolationCode.UNKNOWN_ASSERTION,
                    character=disclosure.character,
                    assertion_ids=(disclosure.assertion_id,),
                    message="the scene cites an assertion that is not in canon",
                )
            )
        elif not disclosure.learned_here and not known.visible_to(disclosure.character):
            found.append(
                Violation(
                    code=ViolationCode.KNOWLEDGE_LEAK,
                    character=disclosure.character,
                    assertion_ids=(known.id,),
                    message="the character speaks or acts on something they do not know",
                )
            )

    if delta.story_time is not None and not delta.flashback:
        dated = [
            a
            for a in items
            if a.story_time is not None
            and a.kind is AssertionKind.FACT
            and a.holds_at(as_of, include_stale=False)
        ]
        latest = max(dated, key=lambda a: (a.story_time or 0, a.seq, a.id), default=None)
        if (
            latest is not None
            and latest.story_time is not None
            and delta.story_time < latest.story_time
        ):
            found.append(
                Violation(
                    code=ViolationCode.TIMELINE_ORDER,
                    assertion_ids=(latest.id,),
                    message="the scene is set earlier in story time than events already told",
                )
            )

    return tuple(sorted(found, key=lambda v: (v.code.value, v.character or "", v.assertion_ids)))
