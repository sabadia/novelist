"""Propose repairs for scenes an edit left stale. Nothing is published here.

Each stale scene gets at most one proposal per revision: the editor is told which facts changed and
to rewrite only the sentences that conflict, the result must keep the scene's length (a repair is
not a rewrite) and pass the draft guard, and the validators then count what is still wrong with it.
A person approves a proposal through the API; only then does it become a revision.
"""

from __future__ import annotations

from collections.abc import Sequence

from pydantic import BaseModel, ConfigDict

from novelist.agents.roles import Draft
from novelist.application.routing import Role
from novelist.application.telemetry import span
from novelist.domain.canon import Assertion
from novelist.domain.ids import new_id
from novelist.domain.impact import StaleMark
from novelist.domain.jobs import Lease
from novelist.domain.projection import entering
from novelist.domain.repairs import RepairProposal, within_bounds
from novelist.workflows import floor, genre, prompts
from novelist.workflows.budget import retrying_when_funded
from novelist.workflows.scene import (
    SceneInputs,
    _branch,
    _check,
    _render,
    draft_problems,
    gather,
    on_stage,
)
from novelist.workflows.services import Gates, Services, Steps


class RepairOutcome(BaseModel):
    model_config = ConfigDict(frozen=True)

    scene_id: str
    ordinal: int
    proposal_id: str | None  # None when nothing was proposed
    skipped: str | None = None  # why, when nothing was proposed
    unresolved: int = 0


def change_lines(inputs: SceneInputs, marks: Sequence[StaleMark]) -> list[str]:
    """What the edit changed, as the editor is told: what holds now and what no longer does."""
    ordinal = entering(inputs.scene.ordinal)
    wanted = {(r.entity_id, r.predicate) for m in marks for r in m.reasons if r.predicate}
    lines: list[str] = []
    for entity_id, predicate in sorted(wanted, key=lambda w: (str(w[0]), str(w[1]))):
        same: list[Assertion] = [
            a for a in inputs.canon if a.subject == entity_id and a.predicate == predicate
        ]
        now = [a for a in same if a.holds_at(ordinal)]
        gone = [a for a in same if a.status.value == "retracted"]
        lines.extend(f"Now true: {_render(a, inputs.entities)}" for a in now)
        lines.extend(f"No longer true: {_render(a, inputs.entities)}" for a in gone)
    return lines


async def propose_repairs(
    services: Services,
    steps: Steps,
    gates: Gates,
    *,
    job_id: str,
    lease: Lease,
    novel_id: str,
    scene_ids: tuple[str, ...] | None,
    branch_id: str | None = None,
) -> list[RepairOutcome]:
    async def plan() -> list[str]:
        async with services.uow() as uow:
            branch = (
                await uow.manuscript.main_branch(novel_id)
                if branch_id is None
                else await _branch(uow, novel_id, branch_id)
            )
            marks = await uow.impact.open_marks(novel_id, branch.id)
            scenes = {s.id: s for s in await uow.manuscript.scenes(novel_id)}
        stale = sorted({m.scene_id for m in marks}, key=lambda i: scenes[i].ordinal)
        return [i for i in stale if scene_ids is None or i in scene_ids]

    targets = await steps.step("plan", plan)
    outcomes = []
    for scene_id in targets:
        with span("scene.repair", job_id=job_id, novel_id=novel_id, scene_id=scene_id):
            outcomes.append(
                await retrying_when_funded(
                    services,
                    steps,
                    gates,
                    job_id,
                    lambda scene_id=scene_id: _propose_one(  # type: ignore[misc]
                        services,
                        steps,
                        job_id=job_id,
                        lease=lease,
                        novel_id=novel_id,
                        scene_id=scene_id,
                    ),
                )
            )
    return outcomes


async def _propose_one(
    services: Services,
    steps: Steps,
    *,
    job_id: str,
    lease: Lease,
    novel_id: str,
    scene_id: str,
    branch_id: str | None = None,
) -> RepairOutcome:
    cfg = services.config
    inputs = await steps.step(
        f"gather:{scene_id}", lambda: gather(services, novel_id, scene_id, branch_id)
    )
    ordinal = inputs.scene.ordinal
    if inputs.head_id is None:
        return RepairOutcome(
            scene_id=scene_id, ordinal=ordinal, proposal_id=None, skipped="no_prose"
        )
    async with services.uow() as uow:
        marks = [
            m
            for m in await uow.impact.open_marks(novel_id, inputs.branch_id)
            if m.scene_id == scene_id
        ]
        open_ = await uow.repairs.proposals(novel_id, inputs.branch_id, scene_id=scene_id)
    if any(p.base_revision_id == inputs.head_id and p.status.value == "proposed" for p in open_):
        return RepairOutcome(
            scene_id=scene_id, ordinal=ordinal, proposal_id=None, skipped="already_proposed"
        )
    lines = change_lines(inputs, marks)
    text = inputs.head_text
    proposed: str | None = None
    for _ in range(cfg.max_repairs + 1):
        result = await services.runner.run_as(
            Draft,
            Role.EDITOR,
            inputs.novel.language,
            prompts.repair_for_change(
                text, lines or ["An earlier scene changed."], inputs.novel.language
            ),
            novel_id=novel_id,
            job_id=job_id,
            addendum=genre.addendum(services, inputs.novel, Role.EDITOR),
        )
        if (
            not draft_problems(result.prose, inputs, cfg.draft_limits, services)
            and within_bounds(text, result.prose)
            and result.prose.strip() != text.strip()
            and not await floor.inspect(services, inputs.novel, result.prose, job_id)
        ):
            proposed = result.prose
            break
    if proposed is None:
        return RepairOutcome(
            scene_id=scene_id, ordinal=ordinal, proposal_id=None, skipped="no_usable_repair"
        )
    ids = on_stage(inputs, f"{inputs.scene.brief}\n{proposed}")
    probe_id = await steps.new_id()
    _, blocking, review, _, _ = await _check(services, inputs, proposed, ids, probe_id, job_id)
    unresolved = len(blocking) + (len(review.findings) if review else 0)
    proposal_id = await steps.new_id()

    async def store() -> bool:
        async with services.uow() as uow:
            await uow.jobs.assert_lease(lease, ttl_seconds=cfg.lease_ttl_seconds)
            head = await uow.manuscript.head_revision(inputs.branch_id, scene_id)
            if head is None or head.id != inputs.head_id:
                return False  # the scene changed while the editor worked
            made = await uow.repairs.propose(
                inputs.branch_id,
                RepairProposal(
                    id=proposal_id,
                    novel_id=novel_id,
                    scene_id=scene_id,
                    base_revision_id=head.id,
                    text=proposed,
                    unresolved=unresolved,
                    job_id=job_id,
                ),
            )
            if made:
                await uow.jobs.append_event(
                    job_id,
                    "repair.proposed",
                    {
                        "ordinal": ordinal,
                        "proposal_id": proposal_id,
                        "words": len(proposed.split()),
                        "unresolved": unresolved,
                    },
                )
            await uow.commit()
            return made

    stored = await steps.step(f"store:{scene_id}", store)
    return RepairOutcome(
        scene_id=scene_id,
        ordinal=ordinal,
        proposal_id=proposal_id if stored else None,
        skipped=None if stored else "scene_changed",
        unresolved=unresolved,
    )


__all__ = ["RepairOutcome", "change_lines", "new_id", "propose_repairs"]
