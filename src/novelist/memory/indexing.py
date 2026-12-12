"""Turning a scene revision into indexed passages."""

from __future__ import annotations

import uuid

from novelist.domain.manuscript import Passage, SceneRevision
from novelist.memory.text import split_passages

# Passage ids derive from the revision and span, so indexing a revision twice yields the same ids
# and the store can ignore the repeat.
_NAMESPACE = uuid.UUID("5f2a8c0e-6f0e-4b53-9f43-4e7c8a1d2b11")


def passages_for_revision(
    revision: SceneRevision, *, novel_id: str, scene_ordinal: int
) -> list[Passage]:
    """Split a revision's text into passages whose offsets point back into that revision."""
    return [
        Passage(
            id=str(uuid.uuid5(_NAMESPACE, f"{revision.id}:{start}:{end}")),
            novel_id=novel_id,
            branch_id=revision.branch_id,
            scene_id=revision.scene_id,
            revision_id=revision.id,
            scene_ordinal=scene_ordinal,
            start=start,
            end=end,
            text=revision.text[start:end],
            language=revision.language,
        )
        for start, end in split_passages(revision.text)
    ]
