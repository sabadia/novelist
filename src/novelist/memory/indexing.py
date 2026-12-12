"""Turning a scene revision into indexed passages."""

from __future__ import annotations

import uuid

from novelist.application.ports import Embedder, PassageStore
from novelist.domain.manuscript import EMBEDDING_DIMENSIONS, Passage, SceneRevision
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


async def embed_pending(
    store: PassageStore, embedder: Embedder, novel_id: str, *, batch_size: int = 32
) -> int:
    """Give every current passage of the novel a vector from ``embedder``. Returns how many.

    Resumable and idempotent: it only touches passages without a vector from this model, so an
    interrupted run, or a change of model, simply picks up what is missing. The caller commits.
    """
    if embedder.dimension != EMBEDDING_DIMENSIONS:
        raise ValueError(
            f"{embedder.name} makes {embedder.dimension}-number vectors, "
            f"the column holds {EMBEDDING_DIMENSIONS}"
        )
    done = 0
    while batch := await store.unembedded(novel_id, embedder.name, limit=batch_size):
        vectors = await embedder.embed_documents([p.text for p in batch])
        if len(vectors) != len(batch):
            raise ValueError(f"asked for {len(batch)} vectors, got {len(vectors)}")
        await store.store_embeddings(
            embedder.name, {p.id: v for p, v in zip(batch, vectors, strict=True)}
        )
        done += len(batch)
    return done
