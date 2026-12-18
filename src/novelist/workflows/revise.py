"""Bring canon in line with a scene's current text after a person changed it.

A scene's prose can be replaced by hand (a new revision, by a human). The facts the old text
established are then wrong, and nothing has re-read the new text. This reads it, retracts what the
earlier revisions of that scene established, records what the new text establishes, and indexes the
passages for recall. It never rewrites the text: the person's words stand, and problems the
validators find are reported as a count, not repaired.
"""

from __future__ import annotations

from pydantic import BaseModel, ConfigDict

from novelist.agents.roles import Review
from novelist.application.telemetry import span
from novelist.domain.canon import Assertion
from novelist.domain.jobs import Lease
from novelist.domain.validation import Violation
from novelist.workflows.budget import retrying_when_funded
from novelist.workflows.publish import read_head_revision
from novelist.workflows.scene import (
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
        read = await read_head_revision(
            uow,
            novel=inputs.novel,
            scene=scene,
            branch_id=inputs.branch_id,
            assertions=assertions,
        )
        head, applied = read.head, read.applied
        if applied is None:  # this revision was already read: a replay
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
        marks = read.marked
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
            retracted=applied.retracted,
            added=applied.added,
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
                "retracted": len(applied.retracted),
                "added": len(applied.added),
                "marked_stale": marks,
            },
        )
        await uow.commit()
        return outcome
