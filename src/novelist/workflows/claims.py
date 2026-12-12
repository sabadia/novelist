"""Turn what the extractor said into canon: locate quotes, drop what cannot be trusted, close
values a scene replaces. Pure functions; the scene loop supplies the data and commits the result.
"""

from __future__ import annotations

from collections.abc import Iterable, Mapping, Sequence
from dataclasses import dataclass

from novelist.agents.roles import Claim
from novelist.domain.canon import (
    Asserted,
    Assertion,
    AssertionKind,
    CanonEvent,
    Closed,
    EvidenceSpan,
    Origin,
)
from novelist.domain.ids import new_id
from novelist.domain.projection import CORE_VOCABULARY, Cardinality, Vocabulary
from novelist.domain.validation import SceneDelta

_HARD_PREDICATES = frozenset({"injury"})


@dataclass(frozen=True)
class Converted:
    assertions: tuple[Assertion, ...]
    dropped: int  # claims discarded: unknown entity, quote not in the draft, malformed


def locate(text: str, quote: str) -> tuple[int, int] | None:
    """Code-point span of ``quote`` in ``text``; whitespace differences are tolerated."""
    start = text.find(quote)
    if start >= 0:
        return start, start + len(quote)
    squeezed = " ".join(quote.split())
    if squeezed:
        start = text.find(squeezed)
        if start >= 0:
            return start, start + len(squeezed)
    return None


def convert_claims(
    claims: Iterable[Claim],
    *,
    text: str,
    revision_id: str,
    ordinal: int,
    entities: Mapping[str, str],
) -> Converted:
    """Claims to assertions. ``entities`` maps entity id to name; anything else is not trusted."""
    out: list[Assertion] = []
    dropped = 0
    for claim in claims:
        span = locate(text, claim.quote)
        known = claim.subject in entities and (
            claim.object_entity is None or claim.object_entity in entities
        )
        has_object = (claim.object_entity is None) != (claim.object_value is None)
        if span is None or not known or not has_object:
            dropped += 1
            continue
        known_to = tuple(k for k in claim.known_to or () if k in entities) or None
        try:
            out.append(
                Assertion(
                    id=new_id(),
                    subject=claim.subject,
                    predicate=claim.predicate,
                    object_entity=claim.object_entity,
                    object_value=claim.object_value,
                    kind=(
                        AssertionKind.RULE
                        if claim.predicate in _HARD_PREDICATES
                        else AssertionKind.FACT
                    ),
                    valid_from=ordinal,
                    known_to=known_to,
                    origin=Origin.EXTRACTED,
                    evidence=(EvidenceSpan(revision_id=revision_id, start=span[0], end=span[1]),),
                )
            )
        except ValueError:
            dropped += 1
    return Converted(tuple(out), dropped)


def clean_delta(
    delta: SceneDelta, *, ordinal: int, entities: Mapping[str, str], canon_ids: set[str]
) -> SceneDelta:
    """Keep only what names real entities and real canon. The ordinal is the program's."""
    return delta.model_copy(
        update={
            "ordinal": ordinal,
            "appearances": tuple(a for a in delta.appearances if a.character in entities),
            "uses": tuple(u for u in delta.uses if u.character in entities),
            "disclosures": tuple(
                d
                for d in delta.disclosures
                if d.character in entities and d.assertion_id in canon_ids
            ),
        }
    )


def canon_events(
    existing: Sequence[Assertion],
    new: Sequence[Assertion],
    *,
    ordinal: int,
    vocabulary: Vocabulary = CORE_VOCABULARY,
) -> list[CanonEvent]:
    """Events to record: skip repeats, and close the old value of a one-valued predicate."""
    events: list[CanonEvent] = []
    live = [a for a in existing if a.valid_to is None]
    seen = {(a.subject, a.predicate, a.object) for a in live}
    for assertion in new:
        key = (assertion.subject, assertion.predicate, assertion.object)
        if key in seen:
            continue
        seen.add(key)
        if vocabulary.get(assertion.predicate).cardinality is Cardinality.ONE:
            for old in live:
                if (
                    old.subject == assertion.subject
                    and old.predicate == assertion.predicate
                    and old.valid_from < ordinal
                ):
                    events.append(Closed(assertion_id=old.id, valid_to=ordinal))
        events.append(Asserted(assertion=assertion))
    return events
