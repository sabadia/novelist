"""Projections: what is true about the story at a given point, derived from canon.

Nothing here is stored. Character state, relationships, locations and the timeline are all
computed from assertions, so they can never drift from the evidence behind them.

``as_of`` is the scene ordinal after which the state is read: an assertion counts when it holds
at that ordinal. A scene's *starting* state is therefore ``as_of = scene - 1``; use
:func:`entering` so the intent is visible at the call site. Ordinal ``-1`` is the state before
the first scene and is always empty.

Results are ordered deterministically, so the same canon always yields the same projection.
"""

from __future__ import annotations

from collections.abc import Iterable, Mapping
from dataclasses import dataclass, field
from enum import StrEnum
from typing import Self

from pydantic import BaseModel, ConfigDict

from novelist.domain.canon import Assertion, AssertionKind, AssertionStatus, Origin


class Cardinality(StrEnum):
    """How many assertions may hold at once for one subject and predicate."""

    ONE = "one"  # a single current value; the latest assertion wins
    MANY = "many"  # any number may hold together


@dataclass(frozen=True)
class PredicateSpec:
    name: str
    cardinality: Cardinality
    relational: bool = False  # links two entities and shows up as a relationship


@dataclass(frozen=True)
class Vocabulary:
    """The predicates the system understands. Unknown predicates are treated as ``MANY``."""

    specs: Mapping[str, PredicateSpec] = field(default_factory=dict)

    def get(self, predicate: str) -> PredicateSpec:
        return self.specs.get(predicate) or PredicateSpec(predicate, Cardinality.MANY)

    def with_predicates(self, *extra: PredicateSpec) -> Self:
        return type(self)({**self.specs, **{spec.name: spec for spec in extra}})


def _core() -> Vocabulary:
    one = [PredicateSpec("status", Cardinality.ONE), PredicateSpec("located_at", Cardinality.ONE)]
    many = [PredicateSpec(name, Cardinality.MANY) for name in ("injury", "possesses", "knows")]
    relational = [
        PredicateSpec(name, Cardinality.MANY, relational=True)
        for name in (
            "parent_of",
            "child_of",
            "sibling_of",
            "spouse_of",
            "ally_of",
            "enemy_of",
            "employs",
        )
    ]
    return Vocabulary({spec.name: spec for spec in [*one, *many, *relational]})


CORE_VOCABULARY = _core()

STATUS_DEAD = "dead"


def entering(scene_ordinal: int) -> int:
    """The ``as_of`` that gives the state a scene starts from."""
    return scene_ordinal - 1


class EntityState(BaseModel):
    """Everything canon says about one entity as of a scene."""

    model_config = ConfigDict(frozen=True)

    entity: str
    as_of: int
    facts: tuple[Assertion, ...] = ()
    beliefs: tuple[Assertion, ...] = ()
    plans: tuple[Assertion, ...] = ()
    foreshadowing: tuple[Assertion, ...] = ()
    conflicts: tuple[tuple[Assertion, ...], ...] = ()

    def values(self, predicate: str) -> tuple[Assertion, ...]:
        """Every fact (or rule) that holds for this predicate."""
        return tuple(a for a in self.facts if a.predicate == predicate)

    def current(self, predicate: str) -> Assertion | None:
        """The single current value of a one-valued predicate, if there is one."""
        held = self.values(predicate)
        return held[-1] if held else None

    @property
    def is_dead(self) -> bool:
        status = self.current("status")
        return status is not None and status.object == STATUS_DEAD


class Relationship(BaseModel):
    model_config = ConfigDict(frozen=True)

    source: str
    predicate: str
    target: str
    since: int
    assertion_id: str


class TimelineEvent(BaseModel):
    model_config = ConfigDict(frozen=True)

    story_time: int
    assertion: Assertion


def _assertions(canon: Mapping[str, Assertion] | Iterable[Assertion]) -> list[Assertion]:
    items = canon.values() if isinstance(canon, Mapping) else canon
    return sorted(items, key=lambda a: (a.seq, a.id))


def _order(a: Assertion) -> tuple[str, int, int, str]:
    return (a.predicate, a.valid_from, a.seq, a.id)


def entity_state(
    canon: Mapping[str, Assertion] | Iterable[Assertion],
    entity: str,
    as_of: int,
    *,
    viewer: str | None = None,
    vocabulary: Vocabulary = CORE_VOCABULARY,
) -> EntityState:
    """The state of one entity. With ``viewer`` set, only what that character knows."""
    held = [
        a
        for a in _assertions(canon)
        if a.subject == entity and a.holds_at(as_of) and a.visible_to(viewer)
    ]
    facts: list[Assertion] = []
    conflicts: list[tuple[Assertion, ...]] = []
    by_predicate: dict[str, list[Assertion]] = {}
    for a in sorted(held, key=_order):
        if a.kind in (AssertionKind.FACT, AssertionKind.RULE):
            by_predicate.setdefault(a.predicate, []).append(a)
    for predicate, group in by_predicate.items():
        if vocabulary.get(predicate).cardinality is Cardinality.ONE and len(group) > 1:
            conflicts.append(tuple(group))
            facts.append(group[-1])
        else:
            facts.extend(group)
    of_kind = {
        kind: tuple(sorted((a for a in held if a.kind is kind), key=_order))
        for kind in (AssertionKind.BELIEF, AssertionKind.PLAN, AssertionKind.FORESHADOW)
    }
    return EntityState(
        entity=entity,
        as_of=as_of,
        facts=tuple(facts),
        beliefs=of_kind[AssertionKind.BELIEF],
        plans=of_kind[AssertionKind.PLAN],
        foreshadowing=of_kind[AssertionKind.FORESHADOW],
        conflicts=tuple(conflicts),
    )


def relationships(
    canon: Mapping[str, Assertion] | Iterable[Assertion],
    as_of: int,
    *,
    entity: str | None = None,
    viewer: str | None = None,
    vocabulary: Vocabulary = CORE_VOCABULARY,
) -> tuple[Relationship, ...]:
    """Relationships holding as of a scene, optionally only those involving ``entity``."""
    found = [
        Relationship(
            source=a.subject,
            predicate=a.predicate,
            target=a.object,
            since=a.valid_from,
            assertion_id=a.id,
        )
        for a in _assertions(canon)
        if a.object_entity is not None
        and a.kind in (AssertionKind.FACT, AssertionKind.RULE)
        and vocabulary.get(a.predicate).relational
        and a.holds_at(as_of)
        and a.visible_to(viewer)
        and (entity is None or entity in (a.subject, a.object_entity))
    ]
    return tuple(sorted(found, key=lambda r: (r.source, r.predicate, r.target, r.since)))


def locations(
    canon: Mapping[str, Assertion] | Iterable[Assertion],
    as_of: int,
    *,
    viewer: str | None = None,
) -> dict[str, str]:
    """Where each entity is, for every entity with a ``located_at`` fact."""
    placed: dict[str, Assertion] = {}
    for a in sorted(_assertions(canon), key=_order):
        if (
            a.predicate == "located_at"
            and a.object_entity is not None
            and a.kind in (AssertionKind.FACT, AssertionKind.RULE)
            and a.holds_at(as_of)
            and a.visible_to(viewer)
        ):
            placed[a.subject] = a  # later valid_from wins, as for any one-valued predicate
    return {subject: a.object for subject, a in sorted(placed.items())}


def occupants(
    canon: Mapping[str, Assertion] | Iterable[Assertion],
    place: str,
    as_of: int,
    *,
    viewer: str | None = None,
) -> tuple[str, ...]:
    """The entities located at ``place``."""
    return tuple(s for s, where in locations(canon, as_of, viewer=viewer).items() if where == place)


def timeline(
    canon: Mapping[str, Assertion] | Iterable[Assertion],
    *,
    as_of: int | None = None,
    viewer: str | None = None,
) -> tuple[TimelineEvent, ...]:
    """Dated assertions in story-time order. With ``as_of``, only those introduced by then."""
    events = [
        TimelineEvent(story_time=a.story_time, assertion=a)
        for a in _assertions(canon)
        if a.story_time is not None
        and a.status is AssertionStatus.ACTIVE
        and (as_of is None or a.valid_from <= as_of)
        and a.visible_to(viewer)
    ]
    return tuple(sorted(events, key=lambda e: (e.story_time, e.assertion.seq, e.assertion.id)))


def open_foreshadowing(
    canon: Mapping[str, Assertion] | Iterable[Assertion],
    as_of: int,
    *,
    viewer: str | None = None,
) -> tuple[Assertion, ...]:
    """Planted foreshadowing not yet paid off (closed) as of a scene."""
    return tuple(
        a
        for a in sorted(_assertions(canon), key=_order)
        if a.kind is AssertionKind.FORESHADOW and a.holds_at(as_of) and a.visible_to(viewer)
    )


THREAD_PREDICATE = "thread"
"""The predicate of a plot thread the author added (``POST /v1/novels/{id}/threads``)."""


def open_threads(
    canon: Mapping[str, Assertion] | Iterable[Assertion],
    as_of: int,
    *,
    viewer: str | None = None,
) -> tuple[Assertion, ...]:
    """Plot threads the author added that are not yet resolved as of a scene."""
    return tuple(
        a
        for a in sorted(_assertions(canon), key=_order)
        if a.kind is AssertionKind.PLAN
        and a.predicate == THREAD_PREDICATE
        and a.origin is Origin.AUTHOR
        and a.holds_at(as_of)
        and a.visible_to(viewer)
    )
