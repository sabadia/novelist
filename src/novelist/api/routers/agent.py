"""The agent workspace: what an outside LLM agent needs to do the roles of Novelist's own agents.

An agent (Claude, Codex, Hermes and others) asks for a role's task and context, does the role
itself, and sends back its answer. Nothing it sends is trusted: a commit runs the draft guard, the
safety floor, the finding of each quote and the continuity validators here, and publishes through
the same transaction as the scene loop. The API calls no model for this, and an agent token cannot
start Novelist's own agents (ADR 0013).
"""

from __future__ import annotations

from typing import Annotated

from fastapi import APIRouter, Depends, Query, Response
from pydantic import BaseModel, Field, model_validator

from novelist.agents.roles import ChapterOutline, Outline, ScenePlan, StoryBible
from novelist.api.deps import AgentServices, Uow, novel_role
from novelist.api.etags import if_match_revision, revision_tag
from novelist.api.models import BranchName, IdPath, RequestModel
from novelist.api.problems import ApiError, problem_responses
from novelist.api.routers.manuscript import branch_id_of, chapter_of, scene_of
from novelist.api.routers.novels import load
from novelist.application.ports import StaleRevisionError
from novelist.application.routing import Role as AgentRole
from novelist.application.spend import BudgetExceededError
from novelist.domain.auth import Principal
from novelist.domain.auth import Role as Access
from novelist.workflows import external
from novelist.workflows.floor import ClassifierUnavailableError, FloorViolationError
from novelist.workflows.publish import WritingJobActiveError
from novelist.workflows.scene import gather
from novelist.workflows.setup import BibleRejectedError

router = APIRouter(prefix="/v1/novels/{novel_id}", tags=["agent"])
_ERRORS = problem_responses(401, 403, 404, 409, 412, 422, 428)
Viewer = Annotated[Principal, Depends(novel_role(Access.VIEWER))]
Editor = Annotated[Principal, Depends(novel_role(Access.EDITOR))]


def _refuse(error: Exception) -> ApiError:
    """A refusal from the workflow as the problem a client reads. None of them carries text."""
    if isinstance(error, StaleRevisionError):
        return ApiError(
            412,
            "manuscript.stale_revision",
            "The scene's prose changed since it was read",
        )
    if isinstance(error, WritingJobActiveError):
        return ApiError(
            409, "novel.has_active_jobs", "A job is writing to this novel; wait for it to finish"
        )
    if isinstance(error, external.AlreadyThereError):
        return ApiError(409, "agent.already_there", "The novel has this already")
    if isinstance(error, ClassifierUnavailableError):
        return ApiError(
            409,
            "floor.classifier_unavailable",
            "The safety classifier did not answer, so nothing was saved",
        )
    if isinstance(error, BudgetExceededError):
        return ApiError(409, error.code, "The novel's spending cap blocks the safety check")
    if isinstance(error, FloorViolationError):
        return ApiError(
            422, "floor.violation", "The text broke the safety floor", codes=error.codes
        )
    if isinstance(error, BibleRejectedError):
        return ApiError(
            422, "floor.violation", "The bible breaks the content rules", codes=error.codes
        )
    if isinstance(error, external.SubmissionRefusedError):
        return ApiError(
            422,
            error.code,
            "The submission cannot be committed; check it first",
            draft_problems=error.draft_problems,
            floor_codes=error.floor_codes,
            unresolved=error.unresolved,
            accept_unresolved=error.accepted,
        )
    if isinstance(error, external.NoProseError):
        return ApiError(404, "manuscript.no_prose", "This scene has no prose yet")
    raise error


@router.get(
    "/agent/playbook",
    summary="A role's instructions, genre guidance and output schema",
    responses=_ERRORS,
)
async def get_playbook(
    novel_id: IdPath,
    _: Viewer,
    uow: Uow,
    services: AgentServices,
    role: Annotated[AgentRole, Query(description="The role to play.")],
    chapters: Annotated[int, Query(ge=1, le=200, description="For the outliner.")] = 10,
    scenes_per_chapter: Annotated[int, Query(ge=1, le=50, description="For the outliner.")] = 3,
) -> external.Playbook:
    """What the internal agent of this role is told, in the novel's language. The architect and
    outliner also get their task; the scene roles get theirs from the scene endpoints."""
    novel = await load(uow, novel_id)
    return external.playbook(
        services, novel, role, chapters=chapters, scenes_per_chapter=scenes_per_chapter
    )


class BibleSubmission(RequestModel, StoryBible):
    """The architect's answer, as the API takes it (text with a NUL character is refused)."""


class SceneSubmission(RequestModel, external.Submission):
    """An outside agent's prose and what it read from it (a NUL character is refused)."""


class BibleStored(BaseModel):
    facts: int = Field(description="Author facts recorded in canon.")


@router.post(
    "/agent/bible",
    status_code=201,
    summary="Store the story bible you wrote",
    responses=_ERRORS,
)
async def submit_bible(
    novel_id: IdPath, body: BibleSubmission, _: Editor, uow: Uow, services: AgentServices
) -> BibleStored:
    """The architect's answer: premise, voice, characters, places, rules, arcs and hard facts.
    Refused if the novel has a bible already, or the content rules or the floor refuse it."""
    await load(uow, novel_id)
    try:
        return BibleStored(facts=await external.submit_bible(services, novel_id, body))
    except Exception as error:
        raise _refuse(error) from None


class ChapterSubmission(ChapterOutline):
    """A chapter as an outside agent outlines it. The rule that ``scene_heat`` has a level per scene
    cannot be written in the contract, so the route checks it."""

    @model_validator(mode="after")
    def _one_heat_per_scene(self) -> ChapterSubmission:  # replaces the parent's check
        return self


class OutlineSubmission(RequestModel):
    """The outliner's answer. Named apart from the outline the API returns."""

    chapters: Annotated[list[ChapterSubmission], Field(min_length=1, max_length=200)]


class OutlineStored(BaseModel):
    scenes: int


@router.post(
    "/agent/outline",
    status_code=201,
    summary="Create the chapters and scenes you outlined",
    responses=_ERRORS,
)
async def submit_outline(
    novel_id: IdPath, body: OutlineSubmission, _: Editor, uow: Uow, services: AgentServices
) -> OutlineStored:
    """The outliner's answer. Refused if the novel has chapters already (add more with the
    chapter and scene endpoints)."""
    await load(uow, novel_id)
    if any(c.scene_heat is not None and len(c.scene_heat) != len(c.scenes) for c in body.chapters):
        raise ApiError(409, "agent.invalid_outline", "scene_heat needs one level per scene")
    try:
        outline = Outline.model_validate(body.model_dump())
        return OutlineStored(scenes=await external.submit_outline(services, novel_id, outline))
    except Exception as error:
        raise _refuse(error) from None


@router.get(
    "/scenes/{scene_id}/agent/brief",
    summary="What the planner is told about a scene",
    responses=_ERRORS,
)
async def get_scene_brief(
    novel_id: IdPath,
    scene_id: IdPath,
    _: Viewer,
    uow: Uow,
    services: AgentServices,
    response: Response,
    branch_name: BranchName = None,
) -> external.SceneBrief:
    await scene_of(uow, novel_id, scene_id)
    branch_id = await branch_id_of(uow, novel_id, branch_name)
    inputs = await gather(services, novel_id, scene_id, branch_id)
    response.headers["ETag"] = revision_tag(inputs.head_id)
    return external.scene_brief(services, inputs)


@router.post(
    "/scenes/{scene_id}/agent/context",
    summary="The context and the task for drafting a planned scene",
    responses=_ERRORS,
)
async def build_context(
    novel_id: IdPath,
    scene_id: IdPath,
    body: ScenePlan,
    _: Editor,
    uow: Uow,
    services: AgentServices,
    branch_name: BranchName = None,
) -> external.DraftPacket:
    """Send the plan you made. The context is built within the token budget, most important
    first: canon for the characters on stage, due rules, recalled passages, summaries and the end of
    the previous scene."""
    await scene_of(uow, novel_id, scene_id)
    branch_id = await branch_id_of(uow, novel_id, branch_name)
    inputs = await gather(services, novel_id, scene_id, branch_id)
    return external.draft_packet(services, inputs, body)


@router.post(
    "/scenes/{scene_id}/agent/check",
    summary="Check a scene's prose and what you read from it, without saving",
    responses=_ERRORS,
)
async def check_scene(
    novel_id: IdPath,
    scene_id: IdPath,
    body: SceneSubmission,
    _: Editor,
    uow: Uow,
    services: AgentServices,
    branch_name: BranchName = None,
) -> external.Report:
    """A dry run. Send the prose alone to get the extractor and validator tasks; send what you read
    from it to get the violations. ``ready`` says a commit would be accepted."""
    await scene_of(uow, novel_id, scene_id)
    branch_id = await branch_id_of(uow, novel_id, branch_name)
    try:
        return await external.check(services, novel_id, scene_id, branch_id, body)
    except Exception as error:
        raise _refuse(error) from None


@router.post(
    "/scenes/{scene_id}/agent/commit",
    summary="Publish a scene's prose and the facts it establishes",
    responses=_ERRORS,
)
async def commit_scene(
    novel_id: IdPath,
    scene_id: IdPath,
    body: SceneSubmission,
    principal: Editor,
    uow: Uow,
    services: AgentServices,
    base: Annotated[str | None, Depends(if_match_revision)],
    response: Response,
    branch_name: BranchName = None,
    accept_unresolved: Annotated[
        int,
        Query(
            ge=0,
            le=100,
            description="Commit with up to this many unresolved problems, as the scene loop does "
            "after its repairs. Default: none.",
        ),
    ] = 0,
) -> external.Submitted:
    """Runs the same checks as ``check`` and publishes in one transaction: the revision, the
    facts it establishes (what the old text established is retracted), the passages for recall and,
    for an edit, the marks on later scenes it leaves out of step. ``If-Match`` is the revision you
    built on. Without ``prose`` it reads the scene's current text into canon and rewrites
    nothing."""
    await scene_of(uow, novel_id, scene_id)
    branch_id = await branch_id_of(uow, novel_id, branch_name)
    try:
        done = await external.commit(
            services,
            novel_id,
            scene_id,
            branch_id,
            body,
            base_revision_id=base,
            token_id=principal.token_id,
            accept_unresolved=accept_unresolved,
        )
    except StaleRevisionError:
        head = await uow.manuscript.head_revision(branch_id, scene_id)
        raise ApiError(
            412,
            "manuscript.stale_revision",
            "The scene's prose changed since it was read",
            headers={"ETag": revision_tag(head.id if head else None)},
            current_revision=head.id if head else None,
        ) from None
    except Exception as error:
        raise _refuse(error) from None
    response.headers["ETag"] = revision_tag(done.published.revision_id)
    return done


@router.get(
    "/scenes/{scene_id}/agent/repair-brief",
    summary="What changed under a stale scene, and the task to repair it",
    responses=_ERRORS,
)
async def get_repair_brief(
    novel_id: IdPath,
    scene_id: IdPath,
    _: Viewer,
    uow: Uow,
    services: AgentServices,
    branch_name: BranchName = None,
) -> external.RepairBrief:
    """For a scene an edit elsewhere left out of step. Rewrite it and commit it: a new revision
    clears the mark. A scene that is fine as it is is cleared with ``DELETE /impact/{scene_id}``."""
    await scene_of(uow, novel_id, scene_id)
    branch_id = await branch_id_of(uow, novel_id, branch_name)
    inputs = await gather(services, novel_id, scene_id, branch_id)
    return await external.repair_brief(services, inputs)


class SummaryBody(RequestModel):
    summary: str = Field(
        min_length=1, max_length=20_000, description="The chapter in a short paragraph."
    )


class SummaryStored(BaseModel):
    chapter_id: str


@router.put(
    "/chapters/{chapter_id}/agent/summary",
    summary="Save the summary of a finished chapter",
    responses=_ERRORS,
)
async def put_chapter_summary(
    novel_id: IdPath,
    chapter_id: IdPath,
    body: SummaryBody,
    _: Editor,
    uow: Uow,
    services: AgentServices,
    branch_name: BranchName = None,
) -> SummaryStored:
    """The summarizer's answer: what later scenes are told about this chapter."""
    await chapter_of(uow, novel_id, chapter_id)
    branch_id = await branch_id_of(uow, novel_id, branch_name)
    await external.save_summary(services, novel_id, chapter_id, branch_id, body.summary)
    return SummaryStored(chapter_id=chapter_id)


@router.get(
    "/agent/recall",
    summary="Earlier passages that bear on a question",
    responses=_ERRORS,
)
async def recall_passages(
    novel_id: IdPath,
    _: Viewer,
    uow: Uow,
    services: AgentServices,
    q: Annotated[str, Query(min_length=1, max_length=2000, description="What to look for.")],
    before: Annotated[
        int, Query(ge=0, description="Only scenes with an ordinal before this one.")
    ] = 1_000_000,
    limit: Annotated[int, Query(ge=1, le=50)] = 8,
    branch_name: BranchName = None,
) -> list[external.RecalledPassage]:
    await load(uow, novel_id)
    branch_id = await branch_id_of(uow, novel_id, branch_name)
    return await external.recall(
        services, novel_id, branch_id, q, before_ordinal=before, limit=limit
    )
