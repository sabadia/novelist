"""Which later scenes depend on a change to an earlier one.

Nothing here reads a database or a model. Given the facts an edit removed and added, it finds the
later scenes that rely on them, by two kinds of link:

* **changed fact**: the later scene's own extracted facts are about the same subject and predicate,
  so they were written against the old value (an injury that was healed, a place someone had left);
* **mentions entity**: the later scene's text names an entity the change is about, at a point where
  the changed fact would have held.

A change that removes a fact and puts back the same fact (same subject, predicate and object) is not
a change, so an edit that keeps the story's facts marks nothing.
"""

from __future__ import annotations

import datetime as dt
import re
from collections.abc import Iterable, Mapping, Sequence
from enum import StrEnum

from pydantic import BaseModel, ConfigDict

from novelist.domain.canon import Assertion


class ReasonKind(StrEnum):
    CHANGED_FACT = "changed_fact"
    MENTIONS_ENTITY = "mentions_entity"


class Reason(BaseModel):
    model_config = ConfigDict(frozen=True)

    kind: ReasonKind
    entity_id: str  # the entity the change is about
    predicate: str | None = None  # the predicate of the fact that changed


class SceneText(BaseModel):
    """A later scene as impact analysis sees it."""

    model_config = ConfigDict(frozen=True)

    scene_id: str
    ordinal: int
    revision_id: str
    text: str


class Dependent(BaseModel):
    model_config = ConfigDict(frozen=True)

    scene_id: str
    ordinal: int
    reasons: tuple[Reason, ...]


class StaleMark(BaseModel):
    """A scene that an edit to an earlier one may have left out of step."""

    model_config = ConfigDict(frozen=True)

    id: str
    scene_id: str
    cause_scene_id: str
    cause_revision_id: str
    reasons: tuple[Reason, ...]
    created_at: dt.datetime | None = None


def _key(a: Assertion) -> tuple[str, str, str, str | None]:
    return (a.subject, a.predicate, a.object_entity or "", a.object_value)


def effective_changes(
    removed: Iterable[Assertion], added: Iterable[Assertion]
) -> tuple[Assertion, ...]:
    """The facts that really differ: removed and not put back, or added and not already there."""
    removed, added = tuple(removed), tuple(added)
    kept = {_key(a) for a in removed} & {_key(a) for a in added}
    return tuple(a for a in (*removed, *added) if _key(a) not in kept)


def _spans(a: Assertion, ordinal: int) -> bool:
    """Whether the fact's validity range covers the scene, whatever its status."""
    return a.valid_from <= ordinal and (a.valid_to is None or ordinal < a.valid_to)


def _names(entity_id: str, names: Mapping[str, Sequence[str]]) -> list[str]:
    return [n for n in names.get(entity_id, ()) if n]


# Bangla attaches case endings to a name (মারাকে, মারার, মারারা), so a whole-word match misses
# most mentions. These are the common endings; a longer word that merely starts with the name
# (পেলাম, "I got", against the name পেল) is still not a mention.
SUFFIXES: dict[str, tuple[str, ...]] = {
    "bn": (
        "র",
        "কে",
        "দের",
        "রা",
        "তে",
        "ে",
        "ের",
        "য়",
        "ও",
        "ই",
        "টি",
        "টা",
        "টির",
        "টার",
        "টিকে",
        "টাকে",
        "গুলো",
        "গুলি",
        "েরা",
        "য়ের",
        "ের",
        "রই",
        "কেও",
        "রও",
    )
}


# A letter, or a Bengali vowel sign: `\w` alone treats the sign in পেলাম as a boundary after পেল.
_LETTER = r"[\w\u0980-\u09ff]"


def _mentions(text: str, labels: Sequence[str], suffixes: Sequence[str] = ()) -> bool:
    ending = "|".join(re.escape(s) for s in sorted(suffixes, key=len, reverse=True))
    tail = rf"(?:{ending})?" if ending else ""
    for label in labels:
        pattern = rf"(?<!{_LETTER}){re.escape(label)}{tail}(?!{_LETTER})"
        if re.search(pattern, text, flags=re.IGNORECASE):
            return True
    return False


def find_dependents(
    *,
    cause_ordinal: int,
    changes: Sequence[Assertion],
    canon: Iterable[Assertion],
    later: Sequence[SceneText],
    names: Mapping[str, Sequence[str]],
    language: str = "en",
) -> tuple[Dependent, ...]:
    """The later scenes that rely on ``changes``, in story order, each with why.

    ``canon`` is every assertion on the branch (the changed ones included); ``names`` maps an
    entity id to its name and aliases.
    """
    if not changes:
        return ()
    changed_ids = {a.id for a in changes}
    moved = {(a.subject, a.predicate) for a in changes}
    about = {a.subject for a in changes} | {a.object_entity for a in changes if a.object_entity}
    by_revision: dict[str, list[Assertion]] = {}
    for a in canon:
        if a.id in changed_ids:
            continue
        for span in a.evidence:
            by_revision.setdefault(span.revision_id, []).append(a)
    found: list[Dependent] = []
    for scene in sorted(later, key=lambda s: s.ordinal):
        if scene.ordinal <= cause_ordinal:
            continue
        reasons: list[Reason] = []
        for a in by_revision.get(scene.revision_id, ()):
            if (a.subject, a.predicate) in moved:
                reasons.append(
                    Reason(kind=ReasonKind.CHANGED_FACT, entity_id=a.subject, predicate=a.predicate)
                )
        seen = {(r.kind, r.entity_id, r.predicate) for r in reasons}
        for entity_id in sorted(about):
            relevant = [
                c
                for c in changes
                if entity_id in (c.subject, c.object_entity) and _spans(c, scene.ordinal)
            ]
            if not relevant:
                continue
            if not _mentions(scene.text, _names(entity_id, names), SUFFIXES.get(language, ())):
                continue
            for predicate in sorted({c.predicate for c in relevant}):
                if (ReasonKind.MENTIONS_ENTITY, entity_id, predicate) not in seen:
                    reasons.append(
                        Reason(
                            kind=ReasonKind.MENTIONS_ENTITY,
                            entity_id=entity_id,
                            predicate=predicate,
                        )
                    )
        if reasons:
            unique = tuple(dict.fromkeys(reasons))
            found.append(Dependent(scene_id=scene.scene_id, ordinal=scene.ordinal, reasons=unique))
    return tuple(found)
