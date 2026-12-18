"""Ports: what the application needs from storage, without saying how it is provided."""

from __future__ import annotations

import datetime as dt
from collections.abc import Collection, Mapping, Sequence
from decimal import Decimal
from types import TracebackType
from typing import Any, Protocol, Self

from novelist.domain.admin import AuditEntry, ProviderRecord
from novelist.domain.auth import Role, TokenRecord
from novelist.domain.canon import (
    Assertion,
    AssertionKind,
    AssertionStatus,
    CanonEvent,
    Origin,
)
from novelist.domain.content import ContentProfile
from novelist.domain.documents import ExportFile
from novelist.domain.idempotency import Outcome
from novelist.domain.impact import StaleMark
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
from novelist.domain.pairing import PairingSpec
from novelist.domain.repairs import RepairProposal, RepairStatus


class Unset:
    """The marker for "not given", for a field whose value may be ``None`` on purpose."""

    def __repr__(self) -> str:
        return "UNSET"


UNSET = Unset()


class StaleRevisionError(Exception):
    """A new revision was based on a scene head that has since moved."""

    code = "manuscript.stale_revision"


class NotFoundError(Exception):
    code = "storage.not_found"


class StaleVersionError(Exception):
    """An edit was based on a version that has since changed. Carries the current version."""

    code = "manuscript.stale_version"

    def __init__(self, current: int) -> None:
        super().__init__("The object changed since it was read.")
        self.current = current

    def __reduce__(self) -> tuple[object, ...]:
        return (type(self), (self.current,))


class SecretStoreNotConfiguredError(Exception):
    """A key was to be stored or read but the server has no ``NOVELIST_SECRET_KEY``."""

    code = "secret_store.not_configured"


class SecretUnreadableError(Exception):
    """A stored key cannot be opened: the secret key changed, or the stored value was altered."""

    code = "secret_store.unreadable"


class ProviderNameTakenError(Exception):
    code = "provider.name_taken"


class ProviderInUseError(Exception):
    code = "provider.in_use"


class EntityInUseError(Exception):
    """An entity that canon still refers to cannot be deleted."""

    code = "manuscript.entity_in_use"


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

    async def explicit_novels(self) -> list[str]:
        """The ids of the novels rated explicit."""
        ...

    async def list_novels(
        self,
        *,
        after: str | None = None,
        limit: int = 50,
        only: Collection[str] | None = None,
        exclude: Collection[str] = (),
    ) -> list[Novel]:
        """Novels in id order, after the given id: a cursor for paging. ``only`` limits the list to
        those ids (the novels a token may reach); ``exclude`` leaves those ids out."""
        ...

    async def update_novel(
        self,
        novel_id: str,
        *,
        expected_version: int,
        title: str | None = None,
        premise: str | None = None,
        style_guide: str | None = None,
        world_rules: Sequence[str] | None = None,
        arcs: Sequence[str] | None = None,
        content: ContentProfile | None = None,
    ) -> Novel:
        """Change the given fields. Raises :class:`StaleVersionError` unless the novel is still at
        ``expected_version``, and :class:`NotFoundError` if there is no such novel."""
        ...

    async def set_novel_settings(
        self,
        novel_id: str,
        *,
        expected_version: int,
        usd_budget: Decimal | None,
        role_tiers: Mapping[str, str],
    ) -> Novel:
        """Replace the spending cap and the per-role tier choices together. Raises
        :class:`StaleVersionError` or :class:`NotFoundError`."""
        ...

    async def delete_novel(self, novel_id: str) -> None:
        """Remove the novel and everything under it. Raises :class:`NotFoundError`."""
        ...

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

    async def get_entity(self, entity_id: str) -> Entity | None: ...

    async def update_entity(
        self,
        entity_id: str,
        *,
        expected_version: int,
        name: str | None = None,
        aliases: Sequence[str] | None = None,
        description: str | None = None,
    ) -> Entity:
        """Raises :class:`StaleVersionError` or :class:`NotFoundError`."""
        ...

    async def delete_entity(self, entity_id: str, *, expected_version: int) -> None:
        """Raises :class:`EntityInUseError` while canon refers to the entity."""
        ...

    async def add_chapter(self, chapter: Chapter) -> None: ...

    async def get_chapter(self, chapter_id: str) -> Chapter | None: ...

    async def update_chapter(
        self,
        chapter_id: str,
        *,
        expected_version: int,
        title: str | None = None,
        outline: str | None = None,
    ) -> Chapter: ...

    async def add_scene(self, scene: Scene) -> None: ...

    async def get_scene(self, scene_id: str) -> Scene | None: ...

    async def update_scene(
        self,
        scene_id: str,
        *,
        expected_version: int,
        brief: str | None = None,
        heat: int | Unset | None = UNSET,
    ) -> Scene:
        """Change the given fields. ``heat`` is changed only when given; ``None`` clears it."""
        ...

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

    async def heads(self, branch_id: str) -> dict[str, str]:
        """Scene id to the id of its head revision, for every scene that has prose on the branch."""
        ...

    async def revision(self, revision_id: str) -> SceneRevision | None: ...

    async def revisions(
        self, branch_id: str, scene_id: str, *, after: str | None = None, limit: int = 50
    ) -> list[SceneRevision]:
        """A scene's revisions on a branch, oldest first, after the given id."""
        ...


class CanonRepository(Protocol):
    async def search(
        self,
        novel_id: str,
        branch_id: str,
        *,
        text: str | None = None,
        subject: str | None = None,
        predicate: str | None = None,
        kind: AssertionKind | None = None,
        status: AssertionStatus | None = None,
        origin: Origin | None = None,
        as_of: int | None = None,
        after_seq: int | None = None,
        limit: int = 50,
    ) -> list[Assertion]:
        """Assertions matching every given filter, in log order. ``text`` is a case-insensitive
        substring of the predicate or the value; ``as_of`` keeps those valid at that scene
        ordinal; ``after_seq`` is the last position already seen."""
        ...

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


class SafetyClassifierError(RuntimeError):
    """The classifier could not give an answer. The safety floor treats that as a refusal."""

    code = "floor.classifier_unavailable"


class SafetyClassifier(Protocol):
    """Second layer of the safety floor: a model that reads a text and names the floor codes it
    trips (``floor.minor``, ``floor.age_vague``, ``floor.bestiality``, ``floor.real_person``).
    It is charged to the novel and job it is given, raises :class:`SafetyClassifierError` when it
    cannot answer, and never returns the text."""

    async def classify(
        self, text: str, *, novel_id: str, job_id: str | None
    ) -> tuple[str, ...]: ...


class Embedder(Protocol):
    """Turns text into vectors. Vectors from different ``name``s are never compared."""

    name: str
    dimension: int

    async def embed_documents(self, texts: Sequence[str]) -> list[list[float]]: ...

    async def embed_query(self, text: str) -> list[float]: ...


class JobRepository(Protocol):
    async def create(self, job: Job) -> None: ...

    async def by_novel(
        self,
        novel_id: str,
        *,
        status: JobStatus | None = None,
        after: str | None = None,
        limit: int = 50,
    ) -> list[Job]:
        """A novel's jobs by id, descending: newest first to the millisecond (ids are time-ordered;
        two made in the same millisecond have no defined order). ``after`` is the last id seen."""
        ...

    async def get(self, job_id: str) -> Job:
        """Raises :class:`NotFoundError`."""
        ...

    async def transition(
        self,
        job_id: str,
        target: JobStatus,
        *,
        error_code: str | None = None,
        gate: str | None = None,
    ) -> Job:
        """Move the job along the status machine and log it, or raise :class:`JobStateError`.
        ``gate`` names the gate a job opens when it becomes ``waiting_for_approval``; it is put in
        the status event so a client can tell which approval is wanted."""
        ...

    async def waiting_gate(self, job_id: str) -> str | None:
        """The gate the job is waiting at: what its latest status event named when it began to
        wait, or ``None`` (not waiting, or an older job whose event named none)."""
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


class TokenRepository(Protocol):
    async def create(self, record: TokenRecord, digest: bytes) -> None:
        """Store a token by its digest, with its grants."""
        ...

    async def find(self, digest: bytes) -> TokenRecord | None: ...

    async def get(self, token_id: str) -> TokenRecord | None: ...

    async def page(self, *, after: str | None = None, limit: int = 50) -> list[TokenRecord]: ...

    async def revoke(self, token_id: str) -> None:
        """Raises :class:`NotFoundError`."""
        ...

    async def grant(self, token_id: str, novel_id: str, role: Role) -> None: ...

    async def ungrant(self, token_id: str, novel_id: str) -> None: ...


class PairingStore(Protocol):
    async def create(
        self,
        digest: bytes,
        spec: PairingSpec,
        *,
        created_by: str,
        expires_at: dt.datetime,
        now: dt.datetime,
    ) -> str:
        """Keep a one-time code (by digest) and drop long-expired ones."""
        ...

    async def redeem(self, digest: bytes, *, now: dt.datetime) -> PairingSpec | None:
        """Use a fresh, unused code once; ``None`` if it is unknown, used or expired."""
        ...


class SecretBox(Protocol):
    """Seals a secret so it can be kept in the database, and opens it again. The ``context`` names
    what the secret belongs to; a sealed value opens only under the context it was sealed for."""

    @property
    def configured(self) -> bool: ...

    def seal(self, plaintext: str, context: str) -> bytes:
        """Raises :class:`SecretStoreNotConfiguredError`."""
        ...

    def open(self, blob: bytes, context: str) -> str:
        """Raises :class:`SecretUnreadableError` for anything that does not open."""
        ...


class ProviderStore(Protocol):
    async def all(self) -> list[ProviderRecord]: ...

    async def get(self, provider_id: str) -> ProviderRecord | None: ...

    async def create(
        self,
        *,
        name: str,
        provider: str,
        base_url: str | None,
        key_blob: bytes | None,
        key_last4: str | None,
        created_by: str | None,
    ) -> ProviderRecord:
        """Raises :class:`ProviderNameTakenError`."""
        ...

    async def update(
        self, provider_id: str, *, version: int, name: str | None, base_url: str | None
    ) -> ProviderRecord:
        """Raises :class:`NotFoundError`, :class:`StaleVersionError` and
        :class:`ProviderNameTakenError`."""
        ...

    async def set_key(
        self, provider_id: str, *, blob: bytes | None, last4: str | None
    ) -> ProviderRecord:
        """Store a sealed key, or remove it with ``None``. Raises :class:`NotFoundError`."""
        ...

    async def delete(self, provider_id: str) -> None:
        """Raises :class:`NotFoundError`."""
        ...


class AuditStore(Protocol):
    async def record(
        self,
        *,
        token_id: str | None,
        token_name: str,
        action: str,
        target_kind: str,
        target_id: str | None,
        fields: Sequence[str] = (),
    ) -> None: ...

    async def page(self, *, before: str | None = None, limit: int = 50) -> list[AuditEntry]:
        """Newest first."""
        ...


class ConfigDocuments(Protocol):
    """Named JSON documents the owner edits (the model configuration, the system settings), each
    with a version for If-Match."""

    async def get(self, name: str) -> tuple[dict[str, Any], int] | None: ...

    async def put(self, name: str, body: dict[str, Any], *, version: int) -> int:
        """Save ``body`` if the document is still at ``version`` (0 when there is none yet) and
        return the new version. Raises :class:`StaleVersionError`."""
        ...

    async def delete(self, name: str) -> bool:
        """Whether there was one to delete."""
        ...


class ConfigState(Protocol):
    """A counter that goes up whenever the database configuration changes, so a worker can tell
    that what it loaded is out of date."""

    async def version(self) -> int: ...

    async def bump(self) -> int: ...


class WorkerStatusStore(Protocol):
    async def beat(self, worker_id: str, version: str, *, now: dt.datetime) -> None: ...

    async def recent(self, *, since: dt.datetime) -> Sequence[Any]:
        """Workers that sent a heartbeat since then, newest first."""
        ...

    async def queue_depth(self) -> dict[str, int]:
        """``{"queued": n, "running": n}``."""
        ...


class JobControl(Protocol):
    """What the API needs to start and steer jobs; the durable client implements it."""

    async def enqueue(self, job: Job) -> None:
        """Queue a job whose row exists. Safe to repeat: the workflow id is the job id."""
        ...

    async def set_budget(self, job_id: str, usd_budget: Decimal | None) -> None: ...

    async def approve(self, job_id: str, gate: str, *, approved: bool = True) -> None: ...

    async def resume(self, job_id: str) -> str: ...

    async def cancel(self, job_id: str) -> None: ...


class ImpactStore(Protocol):
    """Scenes an edit may have left out of step."""

    async def mark(self, novel_id: str, branch_id: str, marks: Sequence[StaleMark]) -> int: ...

    async def open_marks(self, novel_id: str, branch_id: str) -> list[StaleMark]: ...

    async def clear(self, branch_id: str, scene_id: str) -> int: ...


class RepairStore(Protocol):
    """Repair proposals for stale scenes."""

    async def propose(self, branch_id: str, proposal: RepairProposal) -> bool: ...

    async def get(self, proposal_id: str) -> RepairProposal | None: ...

    async def proposals(
        self,
        novel_id: str,
        branch_id: str,
        *,
        status: RepairStatus | None = None,
        scene_id: str | None = None,
    ) -> list[RepairProposal]: ...

    async def decide(
        self, proposal_id: str, status: RepairStatus, *, published_revision_id: str | None = None
    ) -> bool: ...

    async def supersede(self, branch_id: str, scene_id: str) -> int: ...


class BranchStore(Protocol):
    """Branches of a novel: forks that share revisions with their parent."""

    async def for_novel(self, novel_id: str) -> list[Branch]: ...

    async def by_name(self, novel_id: str, name: str) -> Branch | None: ...

    async def get(self, branch_id: str) -> Branch | None: ...

    async def fork(
        self, novel_id: str, parent: Branch, name: str, *, at_ordinal: int | None
    ) -> Branch: ...

    async def summaries(self, branch_id: str) -> dict[str, str]: ...

    async def set_summary(self, branch_id: str, chapter_id: str, summary: str) -> None: ...


class ExportStore(Protocol):
    """Rendered manuscripts kept for a while so they can be downloaded."""

    async def add(self, export: ExportFile, content: bytes, *, ttl_seconds: int) -> None: ...

    async def get(self, export_id: str) -> ExportFile | None: ...

    async def content(self, export_id: str) -> bytes | None: ...

    async def for_novel(
        self, novel_id: str, *, after: str | None = None, limit: int = 50
    ) -> list[ExportFile]: ...

    async def purge_expired(self) -> int: ...


class IdempotencyRepository(Protocol):
    async def begin(
        self,
        principal: str,
        key: str,
        request_hash: bytes,
        *,
        abandoned_after_seconds: int = 300,
    ) -> Outcome:
        """Claim a key. ``Fresh`` means do the work; the others say what to answer instead. A claim
        that was never completed is taken over after ``abandoned_after_seconds``."""
        ...

    async def complete(
        self, principal: str, key: str, *, status_code: int, response: dict[str, Any]
    ) -> None: ...

    async def purge(self, *, older_than_seconds: int) -> int:
        """Forget keys older than this. Returns how many."""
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

    @property
    def idempotency(self) -> IdempotencyRepository: ...

    @property
    def impact(self) -> ImpactStore: ...

    @property
    def repairs(self) -> RepairStore: ...

    @property
    def branches(self) -> BranchStore: ...

    @property
    def exports(self) -> ExportStore: ...

    @property
    def tokens(self) -> TokenRepository: ...

    @property
    def pairing(self) -> PairingStore: ...

    @property
    def workers(self) -> WorkerStatusStore: ...

    @property
    def providers(self) -> ProviderStore: ...

    @property
    def audit(self) -> AuditStore: ...

    @property
    def config(self) -> ConfigState: ...

    @property
    def documents(self) -> ConfigDocuments: ...

    async def __aenter__(self) -> Self: ...

    async def __aexit__(
        self,
        exc_type: type[BaseException] | None,
        exc: BaseException | None,
        tb: TracebackType | None,
    ) -> None: ...

    async def commit(self) -> None: ...
