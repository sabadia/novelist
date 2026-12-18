"""What an outside LLM agent is given, and how its answers are checked (ADR 0013).

An agent plays Novelist's role agents itself. For each role it is given what the internal agent
would have been shown: the task text in the novel's language, the context built within the token
budget, the entity table, the canon, the genre guidance and the shape of the answer. It sends the
answer back, and nothing it says is trusted: the draft guard, the safety floor, the finding of each
quote, the deterministic continuity validators and the publishing transaction all run here, the way
they do for the scene loop. This module never calls a model.
"""

from __future__ import annotations

from dataclasses import dataclass, replace
from typing import Any

from pydantic import BaseModel, ConfigDict, Field

from novelist.agents.roles import (
    Claim,
    Finding,
    Outline,
    Review,
    RoleOutput,
    ScenePlan,
    StoryBible,
    role_brief,
)
from novelist.application.ports import NotFoundError, StaleRevisionError
from novelist.application.routing import Role
from novelist.domain.ids import new_id
from novelist.domain.manuscript import EntityKind, Novel
from novelist.domain.validation import SceneDelta, Violation, validate_scene
from novelist.memory.context import Manifest
from novelist.memory.retrieval import RecallRequest, Retriever
from novelist.workflows import floor, genre, prompts
from novelist.workflows.claims import clean_delta, convert_claims
from novelist.workflows.publish import (
    Published,
    ensure_no_writing_job,
    publish_agent_revision,
    read_head_revision,
)
from novelist.workflows.repair import change_lines
from novelist.workflows.scene import (
    ADVISORY,
    SUSPICIONS,
    SceneInputs,
    _canon_lines,
    _problem_lines,
    _watched_injuries,
    draft_problems,
    embed_new_passages,
    gather,
    on_stage,
    plan_and_context,
    suspicion_lines,
    validation_prompts,
)
from novelist.workflows.services import Services, embedder_for
from novelist.workflows.setup import persist_bible, persist_outline


class _Model(BaseModel):
    model_config = ConfigDict(extra="forbid")


class ReviewFinding(Finding):
    """A validator's finding, as an outside agent sends it. Named apart from the app's own."""


class Task(BaseModel):
    """Instructions to carry out, written out in full."""

    name: str
    task: str


class EntityRef(BaseModel):
    id: str
    name: str
    kind: EntityKind
    aliases: list[str]


def entity_refs(inputs: SceneInputs) -> list[EntityRef]:
    return [
        EntityRef(
            id=entity_id,
            name=name,
            kind=inputs.kinds[entity_id],
            aliases=list(inputs.aliases.get(entity_id, ())),
        )
        for entity_id, name in inputs.entities.items()
    ]


# --- the services an outside agent works through ---------------------------------------------


class NoProseError(ValueError):
    """The scene has no prose yet, so there is nothing to read."""

    code = "manuscript.no_prose"


class ClassifierForAgentsError(Exception):
    """The novel is explicit and the server has a safety classifier. The classifier is a metered
    model call that needs a job to be charged to, so an outside agent cannot use it yet, and a
    text is never published unchecked."""

    code = floor.FloorCode.CLASSIFIER_UNAVAILABLE.value


def agent_services(services: Services, novel: Novel) -> Services:
    """The services for an outside agent's write: no role agent can run, and the classifier is
    refused where the floor would need it."""
    if novel.content.explicit and services.classifier is not None:
        raise ClassifierForAgentsError
    return replace(services, classifier=None)


# --- playbook, brief, context -----------------------------------------------------------------


class Playbook(BaseModel):
    role: Role
    language: str
    instructions: str = Field(description="What the role is told, in the novel's language.")
    addendum: str = Field(description="Craft guidance for this novel's genre; may be empty.")
    task: str | None = Field(
        description="The task text for the roles that need nothing but the novel; the scene roles "
        "get theirs from the scene endpoints."
    )
    output_schema: dict[str, Any] = Field(description="The JSON Schema of the role's answer.")


def playbook(
    services: Services, novel: Novel, role: Role, *, chapters: int, scenes_per_chapter: int
) -> Playbook:
    instructions, schema = role_brief(role, novel.language)
    task = None
    if role is Role.ARCHITECT:
        task = prompts.bible(novel.title, novel.language, novel.premise)
    elif role is Role.OUTLINER:
        task = prompts.outline(
            novel, novel.language, chapters, scenes_per_chapter, explicit=novel.content.explicit
        )
    return Playbook(
        role=role,
        language=novel.language,
        instructions=instructions,
        addendum=genre.addendum(services, novel, role),
        task=task,
        output_schema=_schema(schema),
    )


def _schema(model: type[RoleOutput]) -> dict[str, Any]:
    return model.model_json_schema()


class SceneBrief(BaseModel):
    scene_id: str
    ordinal: int
    language: str
    chapter_title: str
    chapter_outline: str
    scene_brief: str
    heat: int | None
    head_revision_id: str | None = Field(description="Send as If-Match when you write the scene.")
    has_prose: bool
    entities: list[EntityRef]
    plan: Task = Field(description="The planner's task. Answer with a ScenePlan.")
    plan_schema: dict[str, Any]
    addendum: str


def scene_brief(services: Services, inputs: SceneInputs) -> SceneBrief:
    novel, scene = inputs.novel, inputs.scene
    return SceneBrief(
        scene_id=scene.id,
        ordinal=scene.ordinal,
        language=novel.language,
        chapter_title=inputs.chapter.title,
        chapter_outline=inputs.chapter.outline,
        scene_brief=scene.brief,
        heat=scene.heat if novel.content.explicit else None,
        head_revision_id=inputs.head_id,
        has_prose=inputs.head_id is not None,
        entities=entity_refs(inputs),
        plan=Task(
            name="plan",
            task=prompts.plan(
                novel,
                inputs.chapter,
                scene,
                language=novel.language,
                previous_summaries=inputs.summaries,
                previous_tail=inputs.previous_tail,
                heat=scene.heat if novel.content.explicit else None,
            ),
        ),
        plan_schema=_schema(ScenePlan),
        addendum=genre.addendum(services, novel, Role.PLANNER),
    )


class DraftPacket(BaseModel):
    plan: str
    on_stage: list[str] = Field(description="Entity ids of the characters on stage.")
    context_prefix: str = Field(description="The novel's stable foundation.")
    context_body: str
    manifest: Manifest
    draft: Task = Field(description="The novelist's task. Answer with the scene's prose.")
    words: tuple[int, int]
    heat: int | None
    addendum: str
    entities: list[EntityRef]


def draft_packet(services: Services, inputs: SceneInputs, plan: ScenePlan) -> DraftPacket:
    cfg, novel = services.config, inputs.novel
    plan_text, ids, context = plan_and_context(inputs, plan, cfg.context_tokens)
    words = novel.content.scene_words(inputs.chapter_scenes, cfg.scene_words)
    heat = inputs.scene.heat if novel.content.explicit else None
    return DraftPacket(
        plan=plan_text,
        on_stage=ids,
        context_prefix=context.prefix,
        context_body=context.body,
        manifest=context.manifest,
        draft=Task(
            name="draft",
            task=prompts.draft(
                context.body,
                plan_text,
                novel.language,
                words,
                min_age=novel.content.min_age,
                heat=heat,
            ),
        ),
        words=words,
        heat=heat,
        addendum=genre.addendum(services, novel, Role.NOVELIST),
        entities=entity_refs(inputs),
    )


# --- checking a submission --------------------------------------------------------------------


class Submission(_Model):
    """The agent's answers for one scene: the prose, and what it read out of it."""

    prose: str | None = Field(
        default=None,
        max_length=200_000,
        description="The scene's text. Leave it out to read the scene's current text (one a "
        "person changed) into canon without rewriting it.",
    )
    claims: list[Claim] = Field(
        default_factory=list,
        max_length=500,
        description="The extractor's answer: new facts, each with a quote copied from the text.",
    )
    delta: SceneDelta | None = Field(
        default=None, description="The extractor's account of who appears and what is used."
    )
    findings: list[ReviewFinding] | None = Field(
        default=None,
        max_length=200,
        description="The validator's answer to the review tasks; leave out if not reviewed.",
    )
    suspicion_findings: list[ReviewFinding] | None = Field(
        default=None,
        max_length=200,
        description="The answer to the suspicion task. An answer with no contradicting finding "
        "dismisses the suspicions.",
    )


class Report(BaseModel):
    """What the server found, and what to do next. ``ready`` means a commit would be accepted."""

    scene_id: str
    ordinal: int
    reading: bool = Field(description="True when the scene's current text is being read.")
    words: int
    draft_problems: list[str]
    floor_codes: list[str]
    claims_found: int
    claims_dropped: int = Field(
        description="Claims whose quote is not in the text, or that name an unknown entity."
    )
    blocking: list[Violation]
    advisory: list[Violation]
    unresolved: int = Field(description="Blocking violations plus contradicting findings.")
    problems: list[str]
    extract: Task
    reviews: list[Task]
    suspicion_review: Task | None
    repair: Task | None
    ready: bool


@dataclass(frozen=True)
class Examined:
    report: Report
    assertions: tuple
    text: str


async def examine(
    services: Services, inputs: SceneInputs, sub: Submission, *, revision_id: str
) -> Examined:
    """Everything the server checks about a submission. ``services`` must be the agent's
    (:func:`agent_services`)."""
    novel, scene = inputs.novel, inputs.scene
    reading = sub.prose is None
    if sub.prose is None and inputs.head_id is None:
        raise NoProseError("The scene has no prose to read.")
    text = inputs.head_text if sub.prose is None else sub.prose
    language, ordinal = novel.language, scene.ordinal
    # A person's text is theirs: the guard and the floor are for what a model writes.
    problems_found = (
        []
        if reading
        else [p.value for p in draft_problems(text, inputs, services.config.draft_limits, services)]
    )
    floor_codes = [] if reading else list(await floor.inspect(services, novel, text, ""))
    converted = convert_claims(
        sub.claims, text=text, revision_id=revision_id, ordinal=ordinal, entities=inputs.entities
    )
    delta = clean_delta(
        sub.delta or SceneDelta(ordinal=ordinal),
        ordinal=ordinal,
        entities=inputs.entities,
        canon_ids={a.id for a in inputs.canon},
    )
    violations = list(validate_scene(inputs.canon, delta))
    advisory = [v for v in violations if v.code in ADVISORY]
    blocking = [v for v in violations if v.code not in ADVISORY]
    suspected = [v for v in blocking if v.code in SUSPICIONS]
    ids = on_stage(inputs, f"{scene.brief}\n{text}")
    reviewing = services.config.llm_validation
    suspicion_review = None
    if reviewing and suspected:
        lines = suspicion_lines(inputs, suspected)
        if lines:
            suspicion_review = Task(
                name="suspicion_check", task=prompts.suspicion_check(lines, text, language)
            )
            if sub.suspicion_findings is not None:
                blocking = [v for v in blocking if v not in suspected]
                if not any(f.contradicts for f in sub.suspicion_findings):
                    advisory += suspected  # dismissed: noted, not repaired
    given = [*(sub.findings or []), *(sub.suspicion_findings or [])]
    review = Review(findings=[f for f in given if f.contradicts])
    problems = _problem_lines(blocking, review, inputs)
    watched = _watched_injuries(inputs, ids)
    reviews = (
        [
            Task(name="validate" if i == 0 else "injury_check", task=question)
            for i, question in enumerate(validation_prompts(inputs, text, ids))
        ]
        if reviewing
        else []
    )
    unresolved = len(problems)
    report = Report(
        scene_id=scene.id,
        ordinal=ordinal,
        reading=reading,
        words=len(text.split()),
        draft_problems=problems_found,
        floor_codes=floor_codes,
        claims_found=len(converted.assertions),
        claims_dropped=converted.dropped,
        blocking=blocking,
        advisory=advisory,
        unresolved=unresolved,
        problems=problems,
        extract=Task(
            name="extract",
            task=prompts.extract(
                text,
                revision_id="(assigned when the scene is committed)",
                ordinal=ordinal,
                entities=inputs.entities,
                canon_lines=_canon_lines(inputs, list(inputs.entities)),
                watch=[f"{who}: {part}, {condition}" for who, part, condition in watched],
                genre_predicates=novel.content.explicit,
            ),
        ),
        reviews=reviews,
        suspicion_review=suspicion_review,
        repair=(
            Task(name="repair", task=prompts.repair(text, problems, language)) if problems else None
        ),
        ready=not problems_found and not floor_codes and unresolved == 0,
    )
    return Examined(report, converted.assertions, text)


async def check(
    services: Services, novel_id: str, scene_id: str, branch_id: str | None, sub: Submission
) -> Report:
    """A dry run: nothing is written."""
    inputs = await gather(services, novel_id, scene_id, branch_id)
    services = agent_services(services, inputs.novel)
    return (await examine(services, inputs, sub, revision_id=new_id())).report


class SubmissionRefusedError(Exception):
    """The submission cannot be committed. Carries counts and codes, never the text."""

    code = "agent.submission_refused"

    def __init__(self, report: Report, accepted: int) -> None:
        super().__init__("The submission cannot be committed")
        self.draft_problems = report.draft_problems
        self.floor_codes = report.floor_codes
        self.unresolved = report.unresolved
        self.accepted = accepted


class Submitted(BaseModel):
    published: Published
    report: Report


async def commit(
    services: Services,
    novel_id: str,
    scene_id: str,
    branch_id: str | None,
    sub: Submission,
    *,
    base_revision_id: str | None,
    token_id: str,
    accept_unresolved: int = 0,
) -> Submitted:
    """Check, then publish in one transaction. A text that fails the draft guard or the floor is
    refused; so is one with more unresolved problems than ``accept_unresolved``."""
    inputs = await gather(services, novel_id, scene_id, branch_id)
    services = agent_services(services, inputs.novel)
    revision_id = new_id() if sub.prose is not None else (inputs.head_id or new_id())
    examined = await examine(services, inputs, sub, revision_id=revision_id)
    report = examined.report
    if report.draft_problems or report.floor_codes or report.unresolved > accept_unresolved:
        raise SubmissionRefusedError(report, accept_unresolved)
    async with services.uow() as uow:
        if sub.prose is not None:
            published = await publish_agent_revision(
                uow,
                novel=inputs.novel,
                scene=inputs.scene,
                branch_id=inputs.branch_id,
                base_revision_id=base_revision_id,
                revision_id=revision_id,
                text=sub.prose,
                assertions=examined.assertions,
                token_id=token_id,
            )
        else:
            await ensure_no_writing_job(uow, novel_id, inputs.branch_id)
            if inputs.head_id != base_revision_id:
                raise StaleRevisionError(f"scene {scene_id} changed since it was read")
            read = await read_head_revision(
                uow,
                novel=inputs.novel,
                scene=inputs.scene,
                branch_id=inputs.branch_id,
                assertions=examined.assertions,
            )
            applied = read.applied
            published = Published(
                scene_id=scene_id,
                ordinal=inputs.scene.ordinal,
                revision_id=read.head.id,
                words=len(examined.text.split()),
                claims=len(examined.assertions) if applied else 0,
                retracted=applied.retracted if applied else (),
                added=applied.added if applied else (),
                marked=read.marked,
            )
        await uow.commit()
    await embed_new_passages(services, novel_id)
    return Submitted(published=published, report=report)


# --- the bible and the outline ----------------------------------------------------------------


class AlreadyThereError(Exception):
    """The novel has a bible (or an outline) already. Change it with the bible and outline
    endpoints, or add to it."""

    code = "agent.already_there"


async def submit_bible(services: Services, novel_id: str, bible: StoryBible) -> int:
    """Store the bible the agent wrote. Returns how many author facts were recorded."""
    async with services.uow() as uow:
        novel = await uow.manuscript.get_novel(novel_id)
        if novel is None:
            raise NotFoundError(f"novel {novel_id} not found")
        if await uow.manuscript.entities(novel_id):
            raise AlreadyThereError
    services = agent_services(services, novel)
    await floor.require_clean(services, novel, floor.bible_text(bible), "")
    return await persist_bible(services, novel_id, bible)


async def submit_outline(services: Services, novel_id: str, outline: Outline) -> int:
    """Create the chapters and scenes the agent outlined. Returns the scene count."""
    async with services.uow() as uow:
        novel = await uow.manuscript.get_novel(novel_id)
        if novel is None:
            raise NotFoundError(f"novel {novel_id} not found")
        if await uow.manuscript.chapters(novel_id):
            raise AlreadyThereError
    services = agent_services(services, novel)
    await floor.require_clean(services, novel, floor.outline_text(outline), "")
    return await persist_outline(services, novel_id, outline)


# --- repairing, recalling, summarising --------------------------------------------------------


class RepairBrief(BaseModel):
    scene_id: str
    stale: bool = Field(description="An edit elsewhere left this scene out of step with canon.")
    head_revision_id: str | None
    changes: list[str] = Field(description="What changed: what holds now, what no longer does.")
    repair: Task | None = Field(description="The editor's task; answer with the full scene.")


async def repair_brief(services: Services, inputs: SceneInputs) -> RepairBrief:
    async with services.uow() as uow:
        marks = [
            m
            for m in await uow.impact.open_marks(inputs.novel.id, inputs.branch_id)
            if m.scene_id == inputs.scene.id
        ]
    changes = change_lines(inputs, marks)
    return RepairBrief(
        scene_id=inputs.scene.id,
        stale=bool(marks),
        head_revision_id=inputs.head_id,
        changes=changes,
        repair=(
            Task(
                name="repair_for_change",
                task=prompts.repair_for_change(
                    inputs.head_text,
                    changes or ["An earlier scene changed."],
                    inputs.novel.language,
                ),
            )
            if marks and inputs.head_id is not None
            else None
        ),
    )


class RecalledPassage(BaseModel):
    scene_id: str
    revision_id: str
    ordinal: int
    start: int
    end: int
    text: str
    score: float
    channels: list[str]


async def recall(
    services: Services,
    novel_id: str,
    branch_id: str,
    query: str,
    *,
    before_ordinal: int,
    limit: int,
) -> list[RecalledPassage]:
    """Earlier passages that bear on ``query``: by entity, by words, by similar words and, if the
    server has an embedding model, by meaning. Only scenes before ``before_ordinal``."""
    async with services.uow() as uow:
        novel = await uow.manuscript.get_novel(novel_id)
        if novel is None:
            raise NotFoundError(f"novel {novel_id} not found")
        entities = await uow.manuscript.entities(novel_id)
        names = [
            e.name
            for e in entities
            if e.kind is EntityKind.CHARACTER and e.name.casefold() in query.casefold()
        ]
        found = await Retriever(
            uow.passages, embedder=embedder_for(services, novel.content.explicit)
        ).recall(
            RecallRequest(
                novel_id=novel_id,
                branch_id=branch_id,
                query=query,
                before_ordinal=before_ordinal,
                entity_names=names,
                limit=limit,
            )
        )
    return [
        RecalledPassage(
            scene_id=r.passage.scene_id,
            revision_id=r.passage.revision_id,
            ordinal=r.passage.scene_ordinal,
            start=r.passage.start,
            end=r.passage.end,
            text=r.passage.text,
            score=r.score,
            channels=list(r.channels),
        )
        for r in found
    ]


async def save_summary(
    services: Services, novel_id: str, chapter_id: str, branch_id: str, summary: str
) -> None:
    """The summarizer's answer: what later scenes are told about this chapter."""
    async with services.uow() as uow:
        main = await uow.manuscript.main_branch(novel_id)
        if branch_id == main.id:
            await uow.manuscript.set_chapter_summary(chapter_id, summary)
        else:
            await uow.branches.set_summary(branch_id, chapter_id, summary)
        await uow.commit()
