"""Ports: what the application needs from storage, without saying how it is provided."""

from __future__ import annotations

from collections.abc import Mapping, Sequence
from types import TracebackType
from typing import Protocol, Self

from novelist.domain.canon import Assertion, CanonEvent
from novelist.domain.manuscript import (
    Branch,
    Chapter,
    Entity,
    Novel,
    Passage,
    Scene,
    SceneRevision,
)


class StaleRevisionError(Exception):
    """A new revision was based on a scene head that has since moved."""

    code = "manuscript.stale_revision"


class NotFoundError(Exception):
    code = "storage.not_found"


class ManuscriptRepository(Protocol):
    async def create_novel(self, novel: Novel) -> Branch:
        """Store a novel and its ``main`` branch, returning the branch."""
        ...

    async def get_novel(self, novel_id: str) -> Novel | None: ...

    async def main_branch(self, novel_id: str) -> Branch: ...

    async def add_entity(self, entity: Entity) -> None: ...

    async def entities(self, novel_id: str) -> list[Entity]: ...

    async def add_chapter(self, chapter: Chapter) -> None: ...

    async def add_scene(self, scene: Scene) -> None: ...

    async def scenes(self, novel_id: str) -> list[Scene]:
        """Every scene of the novel in manuscript order."""
        ...

    async def add_revision(self, revision: SceneRevision) -> None:
        """Store a revision and move the branch's head for that scene to it.

        ``revision.parent_id`` must be the current head (``None`` for a first revision), or
        :class:`StaleRevisionError` is raised and nothing changes.
        """
        ...

    async def head_revision(self, branch_id: str, scene_id: str) -> SceneRevision | None: ...

    async def revision(self, revision_id: str) -> SceneRevision | None: ...


class CanonRepository(Protocol):
    async def append(self, novel_id: str, branch_id: str, events: Sequence[CanonEvent]) -> None:
        """Apply events to a branch's canon, all or none.

        An event the domain refuses (a duplicate, an unknown id, a bad close) raises
        :class:`novelist.domain.canon.CanonError` and nothing is written.
        """
        ...

    async def events(self, novel_id: str, branch_id: str) -> list[CanonEvent]:
        """The branch's full event log, oldest first."""
        ...

    async def assertions(
        self,
        novel_id: str,
        branch_id: str,
        *,
        subject: str | None = None,
        predicate: str | None = None,
    ) -> list[Assertion]:
        """Current canon, optionally narrowed, ordered by log position."""
        ...


class PassageStore(Protocol):
    """Indexed prose, searched by lexical channels. All searches cover only the branch's current
    revisions and only scenes **before** ``before_ordinal``, so recall never shows the future."""

    async def index(self, passages: Sequence[Passage]) -> None:
        """Store the passages of one revision. Indexing the same revision again is a no-op."""
        ...

    async def by_entity_names(
        self,
        novel_id: str,
        branch_id: str,
        names: Sequence[str],
        *,
        before_ordinal: int,
        limit: int,
    ) -> list[Passage]:
        """Passages mentioning the names, most distinct names first, then most recent."""
        ...

    async def by_fulltext(
        self,
        novel_id: str,
        branch_id: str,
        terms: Sequence[str],
        *,
        before_ordinal: int,
        limit: int,
    ) -> list[Passage]:
        """Passages containing any of the terms, best text-search rank first."""
        ...

    async def by_similar_words(
        self,
        novel_id: str,
        branch_id: str,
        terms: Sequence[str],
        *,
        before_ordinal: int,
        limit: int,
    ) -> list[Passage]:
        """Passages with a word close to any term (handles Bangla inflection and typos)."""
        ...

    async def unembedded(self, novel_id: str, model: str, *, limit: int) -> list[Passage]:
        """Current passages of the novel with no vector from ``model`` yet, oldest scene first."""
        ...

    async def store_embeddings(self, model: str, vectors: Mapping[str, Sequence[float]]) -> None:
        """Save one vector per passage id, replacing any from another model."""
        ...

    async def by_vector(
        self,
        novel_id: str,
        branch_id: str,
        model: str,
        vector: Sequence[float],
        *,
        before_ordinal: int,
        limit: int,
    ) -> list[Passage]:
        """Passages nearest to ``vector`` by cosine distance. Only vectors from ``model`` count."""
        ...


class Embedder(Protocol):
    """Turns text into vectors. Vectors from different ``name``s are never compared."""

    name: str
    dimension: int

    async def embed_documents(self, texts: Sequence[str]) -> list[list[float]]: ...

    async def embed_query(self, text: str) -> list[float]: ...


class UnitOfWork(Protocol):
    """One transaction. Leaving the block without ``commit()`` rolls everything back."""

    manuscript: ManuscriptRepository
    canon: CanonRepository
    passages: PassageStore

    async def __aenter__(self) -> Self: ...

    async def __aexit__(
        self,
        exc_type: type[BaseException] | None,
        exc: BaseException | None,
        tb: TracebackType | None,
    ) -> None: ...

    async def commit(self) -> None: ...
