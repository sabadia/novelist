"""Ports: what the application needs from storage, without saying how it is provided."""

from __future__ import annotations

from collections.abc import Mapping, Sequence
from types import TracebackType
from typing import Protocol, Self

from novelist.domain.canon import Assertion, CanonEvent
from novelist.domain.jobs import Job, JobEvent, JobStatus, Lease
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


class JobStateError(Exception):
    code = "jobs.invalid_state"


class LeaseHeldError(Exception):
    """Another live owner holds the job's lease."""

    code = "jobs.lease_held"


class LeaseLostError(Exception):
    """The caller's lease is out of date, or the job is no longer running. Nothing was written."""

    code = "jobs.lease_lost"


class ManuscriptRepository(Protocol):
    async def create_novel(self, novel: Novel) -> Branch:
        """Store a novel and its ``main`` branch, returning the branch."""
        ...

    async def get_novel(self, novel_id: str) -> Novel | None: ...

    async def main_branch(self, novel_id: str) -> Branch: ...

    async def set_bible(
        self,
        novel_id: str,
        *,
        premise: str,
        style_guide: str,
        world_rules: Sequence[str],
        arcs: Sequence[str],
    ) -> None: ...

    async def chapters(self, novel_id: str) -> list[Chapter]:
        """Every chapter of the novel in order."""
        ...

    async def set_chapter_summary(self, chapter_id: str, summary: str) -> None: ...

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


class JobRepository(Protocol):
    async def create(self, job: Job) -> None: ...

    async def get(self, job_id: str) -> Job:
        """Raises :class:`NotFoundError`."""
        ...

    async def transition(
        self, job_id: str, target: JobStatus, *, error_code: str | None = None
    ) -> Job:
        """Move the job along the status machine and log it, or raise :class:`JobStateError`."""
        ...

    async def set_workflow(self, job_id: str, workflow_id: str) -> None: ...

    async def append_event(self, job_id: str, type: str, data: Mapping[str, object]) -> int:
        """Log metadata (never prose) and return the event id."""
        ...

    async def events(self, job_id: str, *, after: int = 0, limit: int = 200) -> list[JobEvent]: ...

    async def acquire_lease(self, job_id: str, owner: str, *, ttl_seconds: int) -> Lease:
        """Take or renew the lease. The fence goes up by one every time. Another owner holding an
        unexpired lease raises :class:`LeaseHeldError`."""
        ...

    async def assert_lease(
        self, lease: Lease, *, ttl_seconds: int | None = None, waiting_ok: bool = False
    ) -> None:
        """Raise :class:`LeaseLostError` unless ``lease`` is current and the job is running (or,
        with ``waiting_ok``, waiting at a gate). Locks the job row until the transaction ends. A
        ttl also extends the lease."""
        ...


class UnitOfWork(Protocol):
    """One transaction. Leaving the block without ``commit()`` rolls everything back."""

    @property
    def manuscript(self) -> ManuscriptRepository: ...

    @property
    def canon(self) -> CanonRepository: ...

    @property
    def passages(self) -> PassageStore: ...

    @property
    def jobs(self) -> JobRepository: ...

    async def __aenter__(self) -> Self: ...

    async def __aexit__(
        self,
        exc_type: type[BaseException] | None,
        exc: BaseException | None,
        tb: TracebackType | None,
    ) -> None: ...

    async def commit(self) -> None: ...
