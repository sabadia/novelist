"""SQLAlchemy table definitions. These are storage shapes; the domain models are in ``domain``."""

from __future__ import annotations

import datetime as dt
from decimal import Decimal
from typing import Any

from sqlalchemy import (
    BigInteger,
    Boolean,
    CheckConstraint,
    Computed,
    DateTime,
    ForeignKey,
    Identity,
    Index,
    Integer,
    LargeBinary,
    Numeric,
    PrimaryKeyConstraint,
    Text,
    UniqueConstraint,
    Uuid,
    func,
)
from sqlalchemy import text as sql_text
from sqlalchemy.dialects.postgresql import ARRAY, JSONB, TSVECTOR
from sqlalchemy.orm import DeclarativeBase, Mapped, mapped_column

from novelist.adapters.db.vector import Vector
from novelist.domain.manuscript import EMBEDDING_DIMENSIONS

ID = Uuid(as_uuid=False)


class Base(DeclarativeBase):
    pass


def _created() -> Mapped[dt.datetime]:
    return mapped_column(DateTime(timezone=True), server_default=func.now())


class NovelRow(Base):
    __tablename__ = "novels"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    title: Mapped[str] = mapped_column(Text)
    language: Mapped[str] = mapped_column(Text)
    premise: Mapped[str] = mapped_column(Text, server_default="")
    style_guide: Mapped[str] = mapped_column(Text, server_default="")
    world_rules: Mapped[list[str]] = mapped_column(ARRAY(Text), server_default="{}")
    arcs: Mapped[list[str]] = mapped_column(ARRAY(Text), server_default="{}")
    version: Mapped[int] = mapped_column(Integer, server_default="1")
    usd_budget: Mapped[Decimal | None] = mapped_column(Numeric(12, 6), nullable=True)
    role_tiers: Mapped[dict[str, str]] = mapped_column(JSONB, server_default="{}")
    content: Mapped[dict[str, Any]] = mapped_column(JSONB, server_default="{}")
    created_at: Mapped[dt.datetime] = _created()

    __table_args__ = (CheckConstraint("language in ('en', 'bn')", name="novels_language"),)


class BranchRow(Base):
    __tablename__ = "branches"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    novel_id: Mapped[str] = mapped_column(ID, ForeignKey("novels.id", ondelete="CASCADE"))
    name: Mapped[str] = mapped_column(Text)
    parent_id: Mapped[str | None] = mapped_column(ID, ForeignKey("branches.id"), nullable=True)
    forked_at: Mapped[int | None] = mapped_column(Integer, nullable=True)
    created_at: Mapped[dt.datetime] = _created()

    __table_args__ = (UniqueConstraint("novel_id", "name", name="branches_novel_name"),)


class BranchSummaryRow(Base):
    """A chapter's summary on a branch other than main (main's lives on the chapter)."""

    __tablename__ = "branch_summaries"

    branch_id: Mapped[str] = mapped_column(ID, ForeignKey("branches.id", ondelete="CASCADE"))
    chapter_id: Mapped[str] = mapped_column(ID, ForeignKey("chapters.id", ondelete="CASCADE"))
    summary: Mapped[str] = mapped_column(Text)

    __table_args__ = (PrimaryKeyConstraint("branch_id", "chapter_id"),)


class EntityRow(Base):
    __tablename__ = "entities"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    novel_id: Mapped[str] = mapped_column(ID, ForeignKey("novels.id", ondelete="CASCADE"))
    kind: Mapped[str] = mapped_column(Text)
    name: Mapped[str] = mapped_column(Text)
    aliases: Mapped[list[str]] = mapped_column(ARRAY(Text), server_default="{}")
    description: Mapped[str] = mapped_column(Text, server_default="")
    version: Mapped[int] = mapped_column(Integer, server_default="1")
    created_at: Mapped[dt.datetime] = _created()

    __table_args__ = (
        CheckConstraint("kind in ('character', 'location', 'item', 'group')", name="entities_kind"),
        Index("entities_novel_kind", "novel_id", "kind"),
    )


class ChapterRow(Base):
    __tablename__ = "chapters"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    novel_id: Mapped[str] = mapped_column(ID, ForeignKey("novels.id", ondelete="CASCADE"))
    ordinal: Mapped[int] = mapped_column(Integer)
    title: Mapped[str] = mapped_column(Text, server_default="")
    outline: Mapped[str] = mapped_column(Text, server_default="")
    summary: Mapped[str] = mapped_column(Text, server_default="")
    version: Mapped[int] = mapped_column(Integer, server_default="1")

    __table_args__ = (UniqueConstraint("novel_id", "ordinal", name="chapters_novel_ordinal"),)


class SceneRow(Base):
    __tablename__ = "scenes"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    novel_id: Mapped[str] = mapped_column(ID, ForeignKey("novels.id", ondelete="CASCADE"))
    chapter_id: Mapped[str] = mapped_column(ID, ForeignKey("chapters.id", ondelete="CASCADE"))
    ordinal: Mapped[int] = mapped_column(Integer)
    brief: Mapped[str] = mapped_column(Text, server_default="")
    heat: Mapped[int | None] = mapped_column(Integer, nullable=True)
    version: Mapped[int] = mapped_column(Integer, server_default="1")

    __table_args__ = (
        UniqueConstraint("novel_id", "ordinal", name="scenes_novel_ordinal"),
        CheckConstraint("heat is null or heat between 0 and 4", name="scenes_heat"),
    )


class SceneRevisionRow(Base):
    """Immutable: a database trigger refuses UPDATE and DELETE (see the baseline migration)."""

    __tablename__ = "scene_revisions"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    scene_id: Mapped[str] = mapped_column(ID, ForeignKey("scenes.id", ondelete="CASCADE"))
    branch_id: Mapped[str] = mapped_column(ID, ForeignKey("branches.id", ondelete="CASCADE"))
    parent_id: Mapped[str | None] = mapped_column(
        ID, ForeignKey("scene_revisions.id"), nullable=True
    )
    text: Mapped[str] = mapped_column(Text)
    language: Mapped[str] = mapped_column(Text)
    author: Mapped[str] = mapped_column(Text)
    # No foreign key: the table is append-only, and a job's deletion must not touch it.
    job_id: Mapped[str | None] = mapped_column(ID, nullable=True)
    # The same for the token of an outside agent that wrote the revision (see ADR 0013).
    token_id: Mapped[str | None] = mapped_column(ID, nullable=True)
    step: Mapped[int] = mapped_column(Integer, server_default="0")
    created_at: Mapped[dt.datetime] = _created()

    __table_args__ = (
        CheckConstraint("author in ('model', 'human')", name="revisions_author"),
        Index("revisions_scene_branch", "scene_id", "branch_id"),
        Index(
            "revisions_one_per_job_scene",
            "job_id",
            "scene_id",
            "branch_id",
            "step",
            unique=True,
            postgresql_where=sql_text("job_id is not null"),
        ),
    )


class BranchHeadRow(Base):
    """Which revision is current for a scene on a branch."""

    __tablename__ = "branch_heads"

    branch_id: Mapped[str] = mapped_column(ID, ForeignKey("branches.id", ondelete="CASCADE"))
    scene_id: Mapped[str] = mapped_column(ID, ForeignKey("scenes.id", ondelete="CASCADE"))
    revision_id: Mapped[str] = mapped_column(ID, ForeignKey("scene_revisions.id"))

    __table_args__ = (PrimaryKeyConstraint("branch_id", "scene_id"),)


class CanonEventRow(Base):
    """The append-only canon log. ``seq`` is the order events were recorded in."""

    __tablename__ = "canon_events"

    seq: Mapped[int] = mapped_column(BigInteger, Identity(always=True), primary_key=True)
    novel_id: Mapped[str] = mapped_column(ID, ForeignKey("novels.id", ondelete="CASCADE"))
    branch_id: Mapped[str] = mapped_column(ID, ForeignKey("branches.id", ondelete="CASCADE"))
    type: Mapped[str] = mapped_column(Text)
    assertion_id: Mapped[str] = mapped_column(ID)
    payload: Mapped[dict[str, Any]] = mapped_column(JSONB)
    created_at: Mapped[dt.datetime] = _created()

    __table_args__ = (Index("canon_events_branch", "novel_id", "branch_id", "seq"),)


class AssertionRow(Base):
    """Current canon, kept equal to folding ``canon_events`` and written in the same transaction."""

    __tablename__ = "assertions"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    novel_id: Mapped[str] = mapped_column(ID, ForeignKey("novels.id", ondelete="CASCADE"))
    branch_id: Mapped[str] = mapped_column(ID, ForeignKey("branches.id", ondelete="CASCADE"))
    subject: Mapped[str] = mapped_column(Text)
    predicate: Mapped[str] = mapped_column(Text)
    object_entity: Mapped[str | None] = mapped_column(Text, nullable=True)
    object_value: Mapped[str | None] = mapped_column(Text, nullable=True)
    kind: Mapped[str] = mapped_column(Text)
    valid_from: Mapped[int] = mapped_column(Integer)
    valid_to: Mapped[int | None] = mapped_column(Integer, nullable=True)
    story_time: Mapped[int | None] = mapped_column(BigInteger, nullable=True)
    known_to: Mapped[list[str] | None] = mapped_column(ARRAY(Text), nullable=True)
    status: Mapped[str] = mapped_column(Text)
    origin: Mapped[str] = mapped_column(Text)
    evidence: Mapped[list[dict[str, Any]]] = mapped_column(JSONB)
    seq: Mapped[int] = mapped_column(BigInteger)

    __table_args__ = (
        CheckConstraint(
            "(object_entity is null) <> (object_value is null)", name="assertions_one_object"
        ),
        Index("assertions_subject", "novel_id", "branch_id", "subject"),
        Index("assertions_predicate", "novel_id", "branch_id", "predicate"),
    )


class JobRow(Base):
    """A unit of long-running work. The lease columns fence publishing: see ``JobRepository``."""

    __tablename__ = "jobs"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    novel_id: Mapped[str] = mapped_column(ID, ForeignKey("novels.id", ondelete="CASCADE"))
    kind: Mapped[str] = mapped_column(Text)
    status: Mapped[str] = mapped_column(Text)
    usd_budget: Mapped[Decimal | None] = mapped_column(Numeric(12, 6), nullable=True)
    params: Mapped[dict[str, Any]] = mapped_column(JSONB, server_default="{}")
    created_at: Mapped[dt.datetime] = _created()
    finished_at: Mapped[dt.datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    workflow_id: Mapped[str | None] = mapped_column(Text, nullable=True)
    error_code: Mapped[str | None] = mapped_column(Text, nullable=True)
    lease_owner: Mapped[str | None] = mapped_column(Text, nullable=True)
    lease_fence: Mapped[int] = mapped_column(BigInteger, server_default="0")
    lease_expires_at: Mapped[dt.datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )

    __table_args__ = (
        CheckConstraint(
            "status in ('queued', 'running', 'waiting_for_approval', 'paused_for_budget', "
            "'succeeded', 'failed', 'cancelled')",
            name="jobs_status",
        ),
        Index("jobs_novel_id", "novel_id", sql_text("id DESC")),
    )


class JobEventRow(Base):
    __tablename__ = "job_events"

    id: Mapped[int] = mapped_column(BigInteger, Identity(always=True), primary_key=True)
    job_id: Mapped[str] = mapped_column(ID, ForeignKey("jobs.id", ondelete="CASCADE"))
    type: Mapped[str] = mapped_column(Text)
    data: Mapped[dict[str, Any]] = mapped_column(JSONB, server_default="{}")
    created_at: Mapped[dt.datetime] = _created()

    __table_args__ = (Index("job_events_job", "job_id", "id"),)


class UsageEntryRow(Base):
    """Money and tokens per model call: reserved before the call, settled after it."""

    __tablename__ = "usage_entries"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    novel_id: Mapped[str] = mapped_column(ID, ForeignKey("novels.id", ondelete="CASCADE"))
    job_id: Mapped[str | None] = mapped_column(ID, ForeignKey("jobs.id"), nullable=True)
    role: Mapped[str] = mapped_column(Text)
    model: Mapped[str] = mapped_column(Text)
    input_tokens: Mapped[int | None] = mapped_column(Integer, nullable=True)
    output_tokens: Mapped[int | None] = mapped_column(Integer, nullable=True)
    usd_reserved: Mapped[Decimal] = mapped_column(Numeric(12, 6))
    usd_settled: Mapped[Decimal | None] = mapped_column(Numeric(12, 6), nullable=True)
    created_at: Mapped[dt.datetime] = _created()

    __table_args__ = (Index("usage_entries_novel_job", "novel_id", "job_id"),)


class ApiTokenRow(Base):
    """Only a digest of the token is stored, never the token."""

    __tablename__ = "api_tokens"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    name: Mapped[str] = mapped_column(Text)
    digest: Mapped[bytes] = mapped_column(LargeBinary, unique=True)
    role: Mapped[str] = mapped_column(Text)
    revoked: Mapped[bool] = mapped_column(Boolean, server_default="false")
    created_at: Mapped[dt.datetime] = _created()
    expires_at: Mapped[dt.datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    adult_content_at: Mapped[dt.datetime | None] = mapped_column(
        DateTime(timezone=True), nullable=True
    )  # when the owner allowed explicit novels
    agent: Mapped[bool] = mapped_column(Boolean, server_default="false")  # an outside LLM agent

    __table_args__ = (CheckConstraint("role in ('owner', 'editor', 'viewer')", name="tokens_role"),)


class OAuthClientRow(Base):
    """A client (claude.ai, ChatGPT...) that registered itself to sign people in."""

    __tablename__ = "oauth_clients"

    client_id: Mapped[str] = mapped_column(Text, primary_key=True)
    info: Mapped[dict[str, Any]] = mapped_column(JSONB)
    created_at: Mapped[dt.datetime] = _created()


class OAuthGrantRow(Base):
    """A step of a sign-in, kept by digest: the request the client made, the ticket a person's
    approval earns, the code the client swaps for a token, and the refresh token."""

    __tablename__ = "oauth_grants"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    kind: Mapped[str] = mapped_column(Text)
    digest: Mapped[bytes] = mapped_column(LargeBinary, unique=True)
    client_id: Mapped[str] = mapped_column(
        Text, ForeignKey("oauth_clients.client_id", ondelete="CASCADE")
    )
    data: Mapped[dict[str, Any]] = mapped_column(JSONB)
    expires_at: Mapped[dt.datetime] = mapped_column(DateTime(timezone=True))
    used_at: Mapped[dt.datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)
    created_at: Mapped[dt.datetime] = _created()

    __table_args__ = (
        CheckConstraint("kind in ('request', 'ticket', 'code', 'refresh')", name="oauth_kind"),
    )


class PairingCodeRow(Base):
    """A one-time code, kept as a digest, that an app swaps for a token while it is still fresh."""

    __tablename__ = "pairing_codes"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    digest: Mapped[bytes] = mapped_column(LargeBinary, unique=True)
    name: Mapped[str] = mapped_column(Text)
    role: Mapped[str] = mapped_column(Text)
    token_days: Mapped[int | None] = mapped_column(Integer, nullable=True)
    grants: Mapped[dict[str, str]] = mapped_column(JSONB, server_default="{}")
    adult_content: Mapped[bool] = mapped_column(Boolean, server_default="false")
    agent: Mapped[bool] = mapped_column(Boolean, server_default="false")
    created_by: Mapped[str | None] = mapped_column(
        ID, ForeignKey("api_tokens.id", ondelete="SET NULL"), nullable=True
    )
    created_at: Mapped[dt.datetime] = _created()
    expires_at: Mapped[dt.datetime] = mapped_column(DateTime(timezone=True))
    used_at: Mapped[dt.datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)

    __table_args__ = (
        CheckConstraint("role in ('owner', 'editor', 'viewer')", name="pairing_role"),
        Index("pairing_codes_expires", "expires_at"),
    )


class WorkerHeartbeatRow(Base):
    """A worker says it is alive by updating its row every few seconds."""

    __tablename__ = "worker_heartbeats"

    id: Mapped[str] = mapped_column(Text, primary_key=True)
    version: Mapped[str] = mapped_column(Text)
    started_at: Mapped[dt.datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now()
    )
    beat_at: Mapped[dt.datetime] = mapped_column(DateTime(timezone=True))

    __table_args__ = (Index("worker_heartbeats_beat", "beat_at"),)


class MembershipRow(Base):
    __tablename__ = "memberships"

    token_id: Mapped[str] = mapped_column(ID, ForeignKey("api_tokens.id", ondelete="CASCADE"))
    novel_id: Mapped[str] = mapped_column(ID, ForeignKey("novels.id", ondelete="CASCADE"))
    role: Mapped[str] = mapped_column(Text)

    __table_args__ = (
        PrimaryKeyConstraint("token_id", "novel_id"),
        CheckConstraint("role in ('owner', 'editor', 'viewer')", name="memberships_role"),
    )


class PassageRow(Base):
    """Indexed prose for recall. Searches join ``branch_heads`` so only current text is found.

    There is no Bengali text-search configuration in PostgreSQL, so every language uses
    ``simple``; trigram matching on ``text`` covers inflected and misspelt forms.
    """

    __tablename__ = "passages"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    novel_id: Mapped[str] = mapped_column(ID, ForeignKey("novels.id", ondelete="CASCADE"))
    branch_id: Mapped[str] = mapped_column(ID, ForeignKey("branches.id", ondelete="CASCADE"))
    scene_id: Mapped[str] = mapped_column(ID, ForeignKey("scenes.id", ondelete="CASCADE"))
    revision_id: Mapped[str] = mapped_column(
        ID, ForeignKey("scene_revisions.id", ondelete="CASCADE")
    )
    scene_ordinal: Mapped[int] = mapped_column(Integer)
    start_offset: Mapped[int] = mapped_column(Integer)
    end_offset: Mapped[int] = mapped_column(Integer)
    text: Mapped[str] = mapped_column(Text)
    language: Mapped[str] = mapped_column(Text)
    fts: Mapped[str] = mapped_column(
        TSVECTOR, Computed("to_tsvector('simple', text)", persisted=True)
    )
    # The vector and the model that made it travel together; see ADR 0008 for the width.
    embedding: Mapped[Any | None] = mapped_column(Vector(EMBEDDING_DIMENSIONS), nullable=True)
    embedding_model: Mapped[str | None] = mapped_column(Text, nullable=True)

    __table_args__ = (
        CheckConstraint(
            "(embedding IS NULL) = (embedding_model IS NULL)", name="passages_embedding_model"
        ),
        UniqueConstraint(
            "branch_id", "revision_id", "start_offset", "end_offset", name="passages_span"
        ),
        Index("passages_scope", "novel_id", "branch_id", "scene_ordinal"),
        Index("passages_fts", "fts", postgresql_using="gin"),
        Index(
            "passages_trgm",
            "text",
            postgresql_using="gin",
            postgresql_ops={"text": "gin_trgm_ops"},
        ),
    )


class StaleMarkRow(Base):
    """A later scene that an edit may have left out of step. Cleared when the scene is rewritten."""

    __tablename__ = "stale_marks"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    novel_id: Mapped[str] = mapped_column(ID, ForeignKey("novels.id", ondelete="CASCADE"))
    branch_id: Mapped[str] = mapped_column(ID, ForeignKey("branches.id", ondelete="CASCADE"))
    scene_id: Mapped[str] = mapped_column(ID, ForeignKey("scenes.id", ondelete="CASCADE"))
    cause_scene_id: Mapped[str] = mapped_column(ID)
    cause_revision_id: Mapped[str] = mapped_column(ID)
    reasons: Mapped[list[dict[str, Any]]] = mapped_column(JSONB)
    created_at: Mapped[dt.datetime] = _created()
    cleared_at: Mapped[dt.datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)

    __table_args__ = (
        UniqueConstraint("branch_id", "scene_id", "cause_revision_id", name="stale_marks_cause"),
        Index(
            "stale_marks_open",
            "novel_id",
            "branch_id",
            "scene_id",
            postgresql_where=sql_text("cleared_at is null"),
        ),
    )


class RepairProposalRow(Base):
    """New text for a stale scene. Nothing here is published until a person approves it."""

    __tablename__ = "repair_proposals"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    novel_id: Mapped[str] = mapped_column(ID, ForeignKey("novels.id", ondelete="CASCADE"))
    branch_id: Mapped[str] = mapped_column(ID, ForeignKey("branches.id", ondelete="CASCADE"))
    scene_id: Mapped[str] = mapped_column(ID, ForeignKey("scenes.id", ondelete="CASCADE"))
    base_revision_id: Mapped[str] = mapped_column(ID)
    text: Mapped[str] = mapped_column(Text)
    unresolved: Mapped[int] = mapped_column(Integer, server_default="0")
    status: Mapped[str] = mapped_column(Text, server_default="proposed")
    job_id: Mapped[str | None] = mapped_column(ID, nullable=True)
    published_revision_id: Mapped[str | None] = mapped_column(ID, nullable=True)
    created_at: Mapped[dt.datetime] = _created()
    decided_at: Mapped[dt.datetime | None] = mapped_column(DateTime(timezone=True), nullable=True)

    __table_args__ = (
        CheckConstraint(
            "status in ('proposed', 'approved', 'rejected', 'superseded')", name="repairs_status"
        ),
        Index("repairs_novel_scene", "novel_id", "scene_id", "status"),
        Index(
            "repairs_one_open",
            "branch_id",
            "scene_id",
            "base_revision_id",
            unique=True,
            postgresql_where=sql_text("status = 'proposed'"),
        ),
    )


class ExportRow(Base):
    """A rendered manuscript, kept until ``expires_at`` so it can be downloaded."""

    __tablename__ = "exports"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    novel_id: Mapped[str] = mapped_column(ID, ForeignKey("novels.id", ondelete="CASCADE"))
    branch_id: Mapped[str] = mapped_column(ID, ForeignKey("branches.id", ondelete="CASCADE"))
    format: Mapped[str] = mapped_column(Text)
    filename: Mapped[str] = mapped_column(Text)
    words: Mapped[int] = mapped_column(Integer)
    size_bytes: Mapped[int] = mapped_column(Integer)
    content: Mapped[bytes] = mapped_column(LargeBinary, deferred=True)
    job_id: Mapped[str | None] = mapped_column(ID, nullable=True)
    created_at: Mapped[dt.datetime] = _created()
    expires_at: Mapped[dt.datetime] = mapped_column(DateTime(timezone=True))

    __table_args__ = (
        CheckConstraint("format in ('markdown', 'epub', 'docx')", name="exports_format"),
        Index("exports_novel", "novel_id", sql_text("id DESC")),
        Index("exports_expires", "expires_at"),
    )


class IdempotencyKeyRow(Base):
    """What a request with an Idempotency-Key did, so a repeat gets the same answer."""

    __tablename__ = "idempotency_keys"

    principal: Mapped[str] = mapped_column(Text)
    key: Mapped[str] = mapped_column(Text)
    request_hash: Mapped[bytes] = mapped_column(LargeBinary)
    status_code: Mapped[int | None] = mapped_column(Integer, nullable=True)
    response: Mapped[dict[str, Any] | None] = mapped_column(JSONB, nullable=True)
    created_at: Mapped[dt.datetime] = _created()

    __table_args__ = (
        PrimaryKeyConstraint("principal", "key"),
        Index("idempotency_created", "created_at"),
    )


class ProviderConnectionRow(Base):
    """A named connection to a model provider. The key is sealed (AES-GCM) and never read back
    except by the code that signs in with it."""

    __tablename__ = "provider_connections"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    name: Mapped[str] = mapped_column(Text)
    provider: Mapped[str] = mapped_column(Text)
    base_url: Mapped[str | None] = mapped_column(Text, nullable=True)
    key_blob: Mapped[bytes | None] = mapped_column(LargeBinary, nullable=True)
    key_last4: Mapped[str | None] = mapped_column(Text, nullable=True)
    version: Mapped[int] = mapped_column(Integer, server_default="1")
    created_by: Mapped[str | None] = mapped_column(
        ID, ForeignKey("api_tokens.id", ondelete="SET NULL"), nullable=True
    )
    created_at: Mapped[dt.datetime] = _created()
    updated_at: Mapped[dt.datetime] = mapped_column(
        DateTime(timezone=True), server_default=func.now(), onupdate=func.now()
    )

    __table_args__ = (Index("provider_connections_name", func.lower(name), unique=True),)


class AdminAuditRow(Base):
    """Who changed the configuration, when and what: field names only, never values."""

    __tablename__ = "admin_audit"

    id: Mapped[str] = mapped_column(ID, primary_key=True)
    at: Mapped[dt.datetime] = _created()
    token_id: Mapped[str | None] = mapped_column(
        ID, ForeignKey("api_tokens.id", ondelete="SET NULL"), nullable=True
    )
    token_name: Mapped[str] = mapped_column(Text)
    action: Mapped[str] = mapped_column(Text)
    target_kind: Mapped[str] = mapped_column(Text)
    target_id: Mapped[str | None] = mapped_column(Text, nullable=True)
    fields: Mapped[list[str]] = mapped_column(JSONB, server_default="[]")


class ConfigStateRow(Base):
    """One row whose version goes up with every change to the database configuration."""

    __tablename__ = "config_state"

    id: Mapped[int] = mapped_column(Integer, primary_key=True)
    version: Mapped[int] = mapped_column(BigInteger, server_default="1")

    __table_args__ = (CheckConstraint("id = 1", name="config_state_single"),)


class ConfigDocumentRow(Base):
    """A JSON document of the owner's configuration, with a version for If-Match."""

    __tablename__ = "config_documents"

    name: Mapped[str] = mapped_column(Text, primary_key=True)
    body: Mapped[dict[str, Any]] = mapped_column(JSONB)
    version: Mapped[int] = mapped_column(Integer, server_default="1")
    updated_at: Mapped[dt.datetime] = _created()
