"""Publishing prose and canon, shared by Novelist's own jobs and by outside agents.

Two writes make a scene's text canonical: the scene loop commits a new scene or an edit
(``scene.commit_scene``), and the revise job reads text a person changed
(``revise.commit_revision``). Both do the same thing to canon: retract what earlier text
established, record what the new text establishes, and index the passages for recall. That part
lives here, once, so an outside agent (ADR 0013) publishes through exactly the code the internal
jobs use.

``publish_agent_revision`` is the outside agent's write: one transaction, no job and no lease. It
is guarded by compare-and-swap on the scene's head revision and refused while an internal job is
writing to the same branch.
"""

from __future__ import annotations

from collections.abc import Collection, Sequence
from dataclasses import dataclass

from pydantic import BaseModel, ConfigDict

from novelist.application.ports import StaleRevisionError, UnitOfWork
from novelist.domain.canon import Asserted, Assertion, AssertionStatus, CanonEvent, Retracted
from novelist.domain.ids import new_id
from novelist.domain.impact import SceneText, StaleMark, effective_changes, find_dependents
from novelist.domain.jobs import JobKind, JobStatus
from novelist.domain.manuscript import Author, Language, Novel, Scene, SceneRevision
from novelist.memory.indexing import passages_for_revision
from novelist.workflows.claims import canon_events


@dataclass(frozen=True)
class Applied:
    """What a write did to canon."""

    retracted: tuple[str, ...]  # ids of assertions the retired text established
    removed: tuple[Assertion, ...]  # the same, whole
    fresh: tuple[CanonEvent, ...]  # events for what the new text establishes

    @property
    def added(self) -> tuple[str, ...]:
        return tuple(e.assertion.id for e in self.fresh if isinstance(e, Asserted))


async def apply_canon(
    uow: UnitOfWork,
    *,
    novel_id: str,
    branch_id: str,
    ordinal: int,
    assertions: Sequence[Assertion],
    retire: Collection[str],
) -> Applied:
    """Retract the assertions whose evidence is in a ``retire`` revision, then record
    ``assertions``. One call appends to the log once. A fact a later scene closed (a person moved
    on) is retracted too: the words that established it are gone."""
    existing = await uow.canon.assertions(novel_id, branch_id)
    removed = [
        a
        for a in existing
        if a.status is not AssertionStatus.RETRACTED
        and any(span.revision_id in retire for span in a.evidence)
    ]
    gone = {a.id for a in removed}
    live = [a for a in existing if a.id not in gone and a.status is not AssertionStatus.RETRACTED]
    fresh = canon_events(live, assertions, ordinal=ordinal)
    events: list[CanonEvent] = [Retracted(assertion_id=a.id) for a in removed]
    events.extend(fresh)
    if events:
        await uow.canon.append(novel_id, branch_id, events)
    return Applied(
        retracted=tuple(a.id for a in removed), removed=tuple(removed), fresh=tuple(fresh)
    )


async def mark_dependents(
    uow: UnitOfWork,
    *,
    novel_id: str,
    language: Language,
    branch_id: str,
    scene: Scene,
    cause_revision_id: str,
    applied: Applied,
) -> int:
    """Find the later scenes a change reaches and mark them stale. Returns how many were marked."""
    added = [e.assertion for e in applied.fresh if isinstance(e, Asserted)]
    changes = effective_changes(list(applied.removed), added)
    if not changes:
        return 0
    later: list[SceneText] = []
    for s in await uow.manuscript.scenes(novel_id):
        if s.ordinal <= scene.ordinal:
            continue
        revision = await uow.manuscript.head_revision(branch_id, s.id)
        if revision is not None:
            later.append(
                SceneText(
                    scene_id=s.id, ordinal=s.ordinal, revision_id=revision.id, text=revision.text
                )
            )
    entities = await uow.manuscript.entities(novel_id)
    canon = await uow.canon.assertions(novel_id, branch_id)
    found = find_dependents(
        cause_ordinal=scene.ordinal,
        changes=changes,
        canon=canon,
        later=later,
        names={e.id: (e.name, *e.aliases) for e in entities},
        language=language,
    )
    return await uow.impact.mark(
        novel_id,
        branch_id,
        [
            StaleMark(
                id=new_id(),
                scene_id=d.scene_id,
                cause_scene_id=scene.id,
                cause_revision_id=cause_revision_id,
                reasons=d.reasons,
            )
            for d in found
        ],
    )


class WritingJobActiveError(Exception):
    """An internal job is writing to this branch, so an outside agent must wait."""

    code = "novel.has_active_jobs"


_ACTIVE = (
    JobStatus.QUEUED,
    JobStatus.RUNNING,
    JobStatus.WAITING_FOR_APPROVAL,
    JobStatus.PAUSED_FOR_BUDGET,
)


async def ensure_no_writing_job(uow: UnitOfWork, novel_id: str, branch_id: str) -> None:
    """Raise :class:`WritingJobActiveError` while a job that writes (anything but an export) is
    queued, running, waiting or paused on ``branch_id``. A job with no branch writes to main."""
    main = (await uow.manuscript.main_branch(novel_id)).id
    for status in _ACTIVE:
        for job in await uow.jobs.by_novel(novel_id, status=status, limit=100):
            if (
                job.kind is not JobKind.EXPORT
                and (job.params.get("branch_id") or main) == branch_id
            ):
                raise WritingJobActiveError


class Published(BaseModel):
    model_config = ConfigDict(frozen=True)

    scene_id: str
    ordinal: int
    revision_id: str
    words: int
    claims: int
    retracted: tuple[str, ...]  # assertions the previous text established and this one does not
    added: tuple[str, ...]  # assertions this text establishes
    marked: int  # later scenes marked stale by the change


async def publish_agent_revision(
    uow: UnitOfWork,
    *,
    novel: Novel,
    scene: Scene,
    branch_id: str,
    base_revision_id: str | None,
    revision_id: str,
    text: str,
    assertions: Sequence[Assertion],
    token_id: str,
) -> Published:
    """Publish an outside agent's scene text and the canon it establishes, in the caller's
    transaction (the caller commits).

    ``revision_id`` is allocated by the caller, because the assertions' evidence points at it.
    ``base_revision_id`` is the head the agent built on (``None`` for a scene with no prose yet).
    If the head has moved, :class:`StaleRevisionError` is raised and nothing is written. An edit
    retracts what the old text established and marks the later scenes it reaches, as a person's
    edit followed by a revise job would.
    """
    await ensure_no_writing_job(uow, novel.id, branch_id)
    head = await uow.manuscript.head_revision(branch_id, scene.id)
    if (head.id if head else None) != base_revision_id:
        raise StaleRevisionError(f"scene {scene.id} changed since it was read")
    revision = SceneRevision(
        id=revision_id,
        scene_id=scene.id,
        branch_id=branch_id,
        parent_id=base_revision_id,
        text=text,
        language=novel.language,
        author=Author.MODEL,
        token_id=token_id,
    )
    await uow.manuscript.add_revision(revision)
    applied = await apply_canon(
        uow,
        novel_id=novel.id,
        branch_id=branch_id,
        ordinal=scene.ordinal,
        assertions=assertions,
        retire={head.id} if head else set(),
    )
    marked = 0
    if head is not None:
        marked = await mark_dependents(
            uow,
            novel_id=novel.id,
            language=novel.language,
            branch_id=branch_id,
            scene=scene,
            cause_revision_id=revision.id,
            applied=applied,
        )
    await uow.passages.index(
        passages_for_revision(revision, novel_id=novel.id, scene_ordinal=scene.ordinal)
    )
    return Published(
        scene_id=scene.id,
        ordinal=scene.ordinal,
        revision_id=revision.id,
        words=len(text.split()),
        claims=len(assertions),
        retracted=applied.retracted,
        added=applied.added,
        marked=marked,
    )


@dataclass(frozen=True)
class HeadRead:
    """The result of reading a scene's current text into canon."""

    head: SceneRevision
    applied: Applied | None  # ``None``: this revision was read already, so nothing was written
    marked: int


async def read_head_revision(
    uow: UnitOfWork,
    *,
    novel: Novel,
    scene: Scene,
    branch_id: str,
    assertions: Sequence[Assertion],
) -> HeadRead:
    """Bring canon in line with the scene's current text, which is not rewritten: retract what the
    earlier revisions established, record ``assertions``, mark the later scenes the change reaches
    and index the passages. Used when a person changed the text. A revision already read is a
    replay and writes nothing. The caller commits."""
    head = await uow.manuscript.head_revision(branch_id, scene.id)
    if head is None:
        raise ValueError("The scene has no prose to read.")
    existing = await uow.canon.assertions(novel.id, branch_id)
    if any(span.revision_id == head.id for a in existing for span in a.evidence):
        return HeadRead(head, None, 0)
    earlier = {
        r.id
        for r in await uow.manuscript.revisions(branch_id, scene.id, limit=10_000)
        if r.id != head.id
    }
    applied = await apply_canon(
        uow,
        novel_id=novel.id,
        branch_id=branch_id,
        ordinal=scene.ordinal,
        assertions=assertions,
        retire=earlier,
    )
    marked = await mark_dependents(
        uow,
        novel_id=novel.id,
        language=novel.language,
        branch_id=branch_id,
        scene=scene,
        cause_revision_id=head.id,
        applied=applied,
    )
    await uow.passages.index(
        passages_for_revision(head, novel_id=novel.id, scene_ordinal=scene.ordinal)
    )
    return HeadRead(head, applied, marked)
