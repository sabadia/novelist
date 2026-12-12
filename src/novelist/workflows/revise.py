"""Bring canon in line with a scene's current text after a person changed it.

A scene's prose can be replaced by hand (a new revision, by a human). The facts the old text
established are then wrong, and nothing has re-read the new text. This reads it, retracts what the
earlier revisions of that scene established, records what the new text establishes, and indexes the
passages for recall. It never rewrites the text: the person's words stand, and problems the
validators find are reported as a count, not repaired.
"""

from __future__ import annotations

from collections.abc import Sequence

from pydantic import BaseModel, ConfigDict

from novelist.agents.roles import Review
from novelist.application.ports import UnitOfWork
from novelist.application.telemetry import span
from novelist.domain.canon import Asserted, Assertion, AssertionStatus, CanonEvent, Retracted
from novelist.domain.ids import new_id
from novelist.domain.impact import SceneText, StaleMark, effective_changes, find_dependents
from novelist.domain.jobs import Lease
from novelist.domain.manuscript import SceneRevision
from novelist.domain.validation import Violation
from novelist.memory.indexing import passages_for_revision
from novelist.workflows.budget import retrying_when_funded
from novelist.workflows.claims import canon_events
from novelist.workflows.scene import (
    SceneInputs,
    _check,
    embed_new_passages,
    gather,
    on_stage,
)
from novelist.workflows.services import Gates, Services, Steps


class RevisionOutcome(BaseModel):
    model_config = ConfigDict(frozen=True)

    scene_id: str
    ordinal: int
    revision_id: str
    words: int
    claims: int
    dropped_claims: int
    unresolved: int
    advisory: int
    marked: int = 0  # later scenes marked stale
    retracted: tuple[str, ...]  # assertions the earlier text established and this text does not
    added: tuple[str, ...]  # assertions this text establishes
    applied: bool  # False when this revision had already been read (a replay)


async def revise_scene(
    services: Services,
    steps: Steps,
    gates: Gates,
    *,
    job_id: str,
    lease: Lease,
    novel_id: str,
    scene_id: str,
    branch_id: str | None = None,
) -> RevisionOutcome:
    with span("scene.revise", job_id=job_id, novel_id=novel_id, scene_id=scene_id):
        return await _revise(
            services,
            steps,
            gates,
            job_id=job_id,
            lease=lease,
            novel_id=novel_id,
            scene_id=scene_id,
            branch_id=branch_id,
        )


async def _revise(
    services: Services,
    steps: Steps,
    gates: Gates,
    *,
    job_id: str,
    lease: Lease,
    novel_id: str,
    scene_id: str,
    branch_id: str | None = None,
) -> RevisionOutcome:
    inputs = await steps.step(
        f"gather:{scene_id}", lambda: gather(services, novel_id, scene_id, branch_id)
    )
    if inputs.head_id is None:
        raise ValueError("The scene has no prose to read.")
    text, revision_id = inputs.head_text, inputs.head_id
    ids = on_stage(inputs, f"{inputs.scene.brief}\n{text}")

    async def check() -> tuple[tuple[Assertion, ...], list[Violation], Review | None, int, int]:
        return await _check(services, inputs, text, ids, revision_id, job_id)

    assertions, blocking, review, dropped, advisory = await retrying_when_funded(
        services, steps, gates, job_id, check
    )
    unresolved = len(blocking) + (len(review.findings) if review else 0)

    async def apply() -> RevisionOutcome:
        return await commit_revision(
            services,
            job_id=job_id,
            lease=lease,
            inputs=inputs,
            assertions=assertions,
            dropped=dropped,
            unresolved=unresolved,
            advisory=advisory,
        )

    outcome = await steps.step(f"revise:{scene_id}", apply)
    await steps.step(f"embed:{scene_id}", lambda: embed_new_passages(services, novel_id))
    return outcome


async def commit_revision(
    services: Services,
    *,
    job_id: str,
    lease: Lease,
    inputs,
    assertions,
    dropped: int,
    unresolved: int,
    advisory: int,
) -> RevisionOutcome:
    """Record, in one transaction, what the scene's current text establishes."""
    scene = inputs.scene
    async with services.uow() as uow:
        await uow.jobs.assert_lease(lease, ttl_seconds=services.config.lease_ttl_seconds)
        head = await uow.manuscript.head_revision(inputs.branch_id, scene.id)
        if head is None:
            raise ValueError("The scene has no prose to read.")
        existing = await uow.canon.assertions(inputs.novel.id, inputs.branch_id)
        done = any(span.revision_id == head.id for a in existing for span in a.evidence)
        if done:  # this revision was already read: a replay
            return RevisionOutcome(
                scene_id=scene.id,
                ordinal=scene.ordinal,
                revision_id=head.id,
                words=len(head.text.split()),
                claims=0,
                dropped_claims=0,
                unresolved=unresolved,
                advisory=advisory,
                retracted=(),
                added=(),
                applied=False,
            )
        earlier = {
            r.id
            for r in await uow.manuscript.revisions(inputs.branch_id, scene.id, limit=10_000)
            if r.id != head.id
        }
        events: list[CanonEvent] = []
        retracted: list[str] = []
        for old in existing:
            if (
                old.status is not AssertionStatus.RETRACTED
                and old.valid_to is None
                and any(span.revision_id in earlier for span in old.evidence)
            ):
                events.append(Retracted(assertion_id=old.id))
                retracted.append(old.id)
        live = [
            a
            for a in existing
            if a.id not in set(retracted) and a.status is not AssertionStatus.RETRACTED
        ]
        fresh = canon_events(live, assertions, ordinal=scene.ordinal)
        events.extend(fresh)
        if events:
            await uow.canon.append(inputs.novel.id, inputs.branch_id, events)
        marks = await _mark_dependents(
            uow,
            inputs,
            head,
            removed=[a for a in existing if a.id in set(retracted)],
            fresh=fresh,
            assertions=assertions,
        )
        await uow.passages.index(
            passages_for_revision(head, novel_id=inputs.novel.id, scene_ordinal=scene.ordinal)
        )
        added = tuple(e.assertion.id for e in fresh if isinstance(e, Asserted))
        outcome = RevisionOutcome(
            scene_id=scene.id,
            ordinal=scene.ordinal,
            revision_id=head.id,
            words=len(head.text.split()),
            claims=len(assertions),
            dropped_claims=dropped,
            unresolved=unresolved,
            advisory=advisory,
            marked=marks,
            retracted=tuple(retracted),
            added=added,
            applied=True,
        )
        await uow.jobs.append_event(
            job_id,
            "scene.revised",
            {
                "ordinal": scene.ordinal,
                "words": outcome.words,
                "claims": outcome.claims,
                "dropped_claims": dropped,
                "unresolved": unresolved,
                "advisory": advisory,
                "retracted": len(retracted),
                "added": len(added),
                "marked_stale": marks,
            },
        )
        await uow.commit()
        return outcome


async def _mark_dependents(
    uow: UnitOfWork,
    inputs: SceneInputs,
    head: SceneRevision,
    *,
    removed: Sequence[Assertion],
    fresh: Sequence[CanonEvent],
    assertions: Sequence[Assertion],
) -> int:
    """Find the later scenes the change reaches and mark them. Returns how many were marked."""
    added = [e.assertion for e in fresh if isinstance(e, Asserted)]
    changes = effective_changes(removed, added)
    if not changes:
        return 0
    scene = inputs.scene
    scenes = [s for s in await uow.manuscript.scenes(inputs.novel.id) if s.ordinal > scene.ordinal]
    later: list[SceneText] = []
    for s in scenes:
        revision = await uow.manuscript.head_revision(inputs.branch_id, s.id)
        if revision is not None:
            later.append(
                SceneText(
                    scene_id=s.id, ordinal=s.ordinal, revision_id=revision.id, text=revision.text
                )
            )
    entities = await uow.manuscript.entities(inputs.novel.id)
    canon = await uow.canon.assertions(inputs.novel.id, inputs.branch_id)
    found = find_dependents(
        cause_ordinal=scene.ordinal,
        changes=changes,
        canon=canon,
        later=later,
        names={e.id: (e.name, *e.aliases) for e in entities},
        language=inputs.novel.language,
    )
    return await uow.impact.mark(
        inputs.novel.id,
        inputs.branch_id,
        [
            StaleMark(
                id=new_id(),
                scene_id=d.scene_id,
                cause_scene_id=scene.id,
                cause_revision_id=head.id,
                reasons=d.reasons,
            )
            for d in found
        ],
    )
