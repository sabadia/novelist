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
    AssertionStatus,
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


_FOLDS = {
    "\u2018": "'", "\u2019": "'", "\u201a": "'", "\u201b": "'",
    "\u201c": '"', "\u201d": '"', "\u201e": '"', "\u00ab": '"', "\u00bb": '"',
    "\u2013": "-", "\u2014": "-", "\u2212": "-",
    "\u2026": "...",
    "\u00a0": " ", "\u2009": " ", "\u202f": " ",
    "\u200c": "", "\u200d": "", "\ufeff": "",  # joiners differ between a model's copy and the text
}  # fmt: skip


def _fold(text: str) -> tuple[str, list[int]]:
    """``text`` with typographic quotes, dashes, joiners and runs of whitespace normalised, and for
    every character of the result the index in ``text`` it came from."""
    out: list[str] = []
    origin: list[int] = []
    previous_space = True  # drops leading whitespace
    for index, char in enumerate(text):
        folded = _FOLDS.get(char, char)
        if folded.isspace():
            folded = " "
            if previous_space:
                continue
        previous_space = folded == " "
        for piece in folded:
            out.append(piece)
            origin.append(index)
    return "".join(out).rstrip(), origin


def locate(text: str, quote: str) -> tuple[int, int] | None:
    """Code-point span of ``quote`` in ``text``. A model copying a quote often swaps curly quotes
    for straight ones, changes a dash or drops a joiner, so those differences, and whitespace, are
    tolerated; the span returned is always the original text's own."""
    if not quote.strip():
        return None  # an empty quote is evidence of nothing
    start = text.find(quote)
    if start >= 0:
        return start, start + len(quote)
    folded_quote, _ = _fold(quote)
    if not folded_quote:
        return None
    folded_text, origin = _fold(text)
    start = folded_text.find(folded_quote)
    if start < 0:
        return None
    return origin[start], origin[start + len(folded_quote) - 1] + 1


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
    # A retracted assertion is gone: it cannot be closed, and its fact may be stated again.
    live = [a for a in existing if a.valid_to is None and a.status is not AssertionStatus.RETRACTED]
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
            # An earlier scene stating the fact (an edit of it) holds only until the next scene
            # that states another value, as the fact it replaces did.
            later = [
                other.valid_from
                for other in existing
                if other.subject == assertion.subject
                and other.predicate == assertion.predicate
                and other.status is not AssertionStatus.RETRACTED
                and other.valid_from > ordinal
            ]
            if later and assertion.valid_to is None:
                assertion = assertion.model_copy(update={"valid_to": min(later)})
        events.append(Asserted(assertion=assertion))
    return events
