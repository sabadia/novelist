"""Write the scenes of a novel chapter by chapter: loop, summarize, and polish where needed."""

from __future__ import annotations

from dataclasses import dataclass

from pydantic import BaseModel, ConfigDict

from novelist.agents.roles import Summary
from novelist.application.routing import Role
from novelist.application.spend import PAUSED_FOR_BUDGET, BudgetExceededError
from novelist.domain.jobs import JobStatus, Lease
from novelist.workflows import prompts
from novelist.workflows.scene import (
    SceneOutcome,
    commit_scene,
    embed_new_passages,
    gather,
    refine,
    write_scene,
)
from novelist.workflows.services import Gates, Services, Steps


@dataclass(frozen=True)
class GenerateParams:
    chapters: tuple[int, ...] | None = None  # chapter ordinals; None means all
    force_editor: bool = False  # run the editor pass even when quality is acceptable


class _Plan(BaseModel):
    model_config = ConfigDict(frozen=True)

    chapters: tuple[tuple[str, tuple[str, ...]], ...]  # chapter id with its scene ids, in order


async def _plan(services: Services, novel_id: str, params: GenerateParams) -> _Plan:
    async with services.uow() as uow:
        chapters = await uow.manuscript.chapters(novel_id)
        scenes = await uow.manuscript.scenes(novel_id)
    wanted = [c for c in chapters if params.chapters is None or c.ordinal in params.chapters]
    return _Plan(
        chapters=tuple((c.id, tuple(s.id for s in scenes if s.chapter_id == c.id)) for c in wanted)
    )


async def _set_status(services: Services, job_id: str, status: JobStatus) -> None:
    async with services.uow() as uow:
        await uow.jobs.transition(job_id, status)
        await uow.commit()


async def _write_with_budget(
    services: Services,
    steps: Steps,
    gates: Gates,
    *,
    job_id: str,
    lease: Lease,
    novel_id: str,
    scene_id: str,
) -> SceneOutcome | None:
    """Write one scene. When the budget refuses, wait for a person to raise it or give up."""
    while True:
        try:
            return await write_scene(
                services, steps, job_id=job_id, lease=lease, novel_id=novel_id, scene_id=scene_id
            )
        except BudgetExceededError:
            async with services.uow() as uow:
                status = (await uow.jobs.get(job_id)).status
            if status.value != PAUSED_FOR_BUDGET:
                raise
            if not await gates.approve("budget"):
                return None
            await _set_status(services, job_id, JobStatus.RUNNING)


async def _summarize(
    services: Services, steps: Steps, *, job_id: str, novel_id: str, chapter_id: str
) -> None:
    async with services.uow() as uow:
        chapter = next(c for c in await uow.manuscript.chapters(novel_id) if c.id == chapter_id)
        novel = await uow.manuscript.get_novel(novel_id)
        branch = await uow.manuscript.main_branch(novel_id)
        scenes = [s for s in await uow.manuscript.scenes(novel_id) if s.chapter_id == chapter_id]
        texts = []
        for scene in scenes:
            head = await uow.manuscript.head_revision(branch.id, scene.id)
            if head is not None:
                texts.append(head.text)
    if chapter.summary or novel is None or not texts:
        return
    result = await services.runner.run_as(
        Summary,
        Role.SUMMARIZER,
        novel.language,
        prompts.summarize(chapter, texts, novel.language),
        novel_id=novel_id,
        job_id=job_id,
    )

    async def save() -> None:
        async with services.uow() as uow:
            await uow.manuscript.set_chapter_summary(chapter_id, result.summary)
            await uow.commit()

    await steps.step(f"summary:{chapter_id}", save)


async def _edit(
    services: Services,
    steps: Steps,
    *,
    job_id: str,
    lease: Lease,
    novel_id: str,
    outcome: SceneOutcome,
) -> None:
    """The editor pass for one scene: validate and repair the committed text again."""
    inputs = await steps.step(
        f"edit-gather:{outcome.scene_id}", lambda: gather(services, novel_id, outcome.scene_id)
    )
    revision_id = await steps.new_id()
    from novelist.workflows.scene import on_stage

    ids = on_stage(inputs, inputs.scene.brief + "\n" + inputs.head_text)
    refined = await refine(services, inputs, inputs.head_text, ids, revision_id, job_id)
    await steps.step(
        f"edit-commit:{outcome.scene_id}",
        lambda: commit_scene(
            services,
            job_id=job_id,
            lease=lease,
            inputs=inputs,
            revision_id=revision_id,
            refined=refined,
            step_no=1,
        ),
    )
    await steps.step(
        f"edit-embed:{outcome.scene_id}", lambda: embed_new_passages(services, novel_id)
    )


async def run_generate(
    services: Services,
    steps: Steps,
    gates: Gates,
    *,
    job_id: str,
    lease: Lease,
    novel_id: str,
    params: GenerateParams,
) -> list[SceneOutcome]:
    plan = await steps.step("plan", lambda: _plan(services, novel_id, params))
    done: list[SceneOutcome] = []
    for chapter_id, scene_ids in plan.chapters:
        outcomes: list[SceneOutcome] = []
        for scene_id in scene_ids:
            # Re-check the job before spending on a scene, so a cancel stops the next one.
            async with services.uow() as uow:
                await uow.jobs.assert_lease(lease)
            outcome = await _write_with_budget(
                services,
                steps,
                gates,
                job_id=job_id,
                lease=lease,
                novel_id=novel_id,
                scene_id=scene_id,
            )
            if outcome is None:
                return done
            outcomes.append(outcome)
        await _summarize(services, steps, job_id=job_id, novel_id=novel_id, chapter_id=chapter_id)
        flagged = [o for o in outcomes if o.unresolved > 0 and o.committed]
        share = len(flagged) / len(outcomes) if outcomes else 0.0
        if flagged and (params.force_editor or share > services.config.editor_unresolved_threshold):
            for outcome in flagged:
                await _edit(
                    services, steps, job_id=job_id, lease=lease, novel_id=novel_id, outcome=outcome
                )
        done.extend(outcomes)
    return done
