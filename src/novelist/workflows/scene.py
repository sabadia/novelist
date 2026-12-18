"""The scene loop: plan, draft, extract, validate, repair, commit.

Gathering and committing are steps (exactly-once, remembered across a restart). The model calls in
between are durable when the role runner is. The commit is the only write that makes a scene
canonical: one transaction holds the revision, its canon events, its indexed passages and the job
event, and it is refused unless the caller still holds the job's lease.
"""

from __future__ import annotations

import logging
from collections.abc import Sequence

from pydantic import BaseModel, ConfigDict

from novelist.agents.roles import Draft, Extraction, Finding, Review, ScenePlan
from novelist.application.ports import NotFoundError, UnitOfWork
from novelist.application.routing import Role
from novelist.application.telemetry import span
from novelist.domain.canon import Assertion
from novelist.domain.content import DialogueFormat
from novelist.domain.drafts import (
    REGISTER_HITS,
    DraftLimits,
    DraftProblem,
    check_draft,
    limits_for,
    register_hits,
)
from novelist.domain.injuries import injury_mentions
from novelist.domain.jobs import Lease
from novelist.domain.manuscript import (
    Branch,
    Chapter,
    EntityKind,
    Novel,
    Scene,
    SceneRevision,
)
from novelist.domain.projection import entering
from novelist.domain.validation import (
    DISABLING_CONDITIONS,
    Violation,
    ViolationCode,
    validate_scene,
)
from novelist.memory.context import (
    Budget,
    BuiltContext,
    SceneContextInputs,
    Summary,
    build_scene_context,
)
from novelist.memory.context import Passage as ContextPassage
from novelist.memory.indexing import embed_pending, passages_for_revision
from novelist.memory.retrieval import RecallRequest, Retriever
from novelist.workflows import floor, genre, prompts
from novelist.workflows.claims import clean_delta, convert_claims
from novelist.workflows.publish import apply_canon
from novelist.workflows.services import Services, Steps, embedder_for

TAIL_WORDS = 600

_log = logging.getLogger("novelist.workflow")


class DraftRejectedError(Exception):
    """No attempt produced a draft that passed the draft guard. The job fails; nothing is saved."""

    code = "draft.rejected"

    def __init__(self, problems: Sequence[str]) -> None:
        super().__init__("The model did not return a usable scene: " + ", ".join(problems))
        self.problems = tuple(problems)

    def __reduce__(self) -> tuple[object, ...]:
        return (type(self), (self.problems,))


class _Model(BaseModel):
    model_config = ConfigDict(frozen=True)


class SceneInputs(_Model):
    """Everything read from storage for one scene. Serialisable, so a step can remember it."""

    novel: Novel
    chapter: Chapter
    scene: Scene
    branch_id: str
    entities: dict[str, str]  # id to name
    kinds: dict[str, EntityKind]
    aliases: dict[str, tuple[str, ...]]
    canon: tuple[Assertion, ...]
    recalled: tuple[ContextPassage, ...]
    summaries: tuple[str, ...]
    previous_tail: str
    head_id: str | None
    head_text: str
    chapter_scenes: int = 1  # how many scenes the scene's chapter has


class Refined(_Model):
    text: str
    assertions: tuple[Assertion, ...]
    repairs: int
    unresolved: int
    dropped: int
    advisory: int = 0  # violations noted but not repaired (see ADVISORY)


class SceneOutcome(_Model):
    scene_id: str
    ordinal: int
    revision_id: str
    words: int
    repairs: int
    unresolved: int
    committed: bool


def _tail(text: str) -> str:
    return " ".join(text.split()[-TAIL_WORDS:])


def _render(a: Assertion, names: dict[str, str]) -> str:
    who = names.get(a.subject, a.subject)
    value = names.get(a.object, a.object) if a.object_entity else a.object
    secret = (
        ""
        if a.known_to is None
        else " (secret: known to " + ", ".join(names.get(k, k) for k in a.known_to) + ")"
    )
    return f"{who} {a.predicate} {value}{secret}"


def on_stage(inputs: SceneInputs, text: str) -> list[str]:
    """Characters named in the scene brief or plan, by name or alias."""
    haystack = text.casefold()
    found = []
    for entity_id, name in inputs.entities.items():
        if inputs.kinds.get(entity_id) is not EntityKind.CHARACTER:
            continue
        labels = (name, *inputs.aliases.get(entity_id, ()))
        if any(label.casefold() in haystack for label in labels if label):
            found.append(entity_id)
    return found


async def gather(
    services: Services, novel_id: str, scene_id: str, branch_id: str | None = None
) -> SceneInputs:
    async with services.uow() as uow:
        novel = await uow.manuscript.get_novel(novel_id)
        branch = (
            await uow.manuscript.main_branch(novel_id)
            if branch_id is None
            else await _branch(uow, novel_id, branch_id)
        )
        chapters = await uow.manuscript.chapters(novel_id)
        scenes = await uow.manuscript.scenes(novel_id)
        entities = await uow.manuscript.entities(novel_id)
        canon = await uow.canon.assertions(novel_id, branch.id)
        kept = await uow.branches.summaries(branch.id)
        scene = next(s for s in scenes if s.id == scene_id)
        chapter = next(c for c in chapters if c.id == scene.chapter_id)
        before = [s for s in scenes if s.ordinal < scene.ordinal]
        tail = ""
        if before:
            previous = await uow.manuscript.head_revision(branch.id, before[-1].id)
            tail = _tail(previous.text) if previous else ""
        head = await uow.manuscript.head_revision(branch.id, scene.id)
        by_name = {e.id: e for e in entities}
        mentioned = [
            e.name
            for e in entities
            if e.kind is EntityKind.CHARACTER and e.name.casefold() in scene.brief.casefold()
        ]
        recalled = await Retriever(
            uow.passages,
            embedder=embedder_for(services, bool(novel and novel.content.explicit)),
        ).recall(
            RecallRequest(
                novel_id=novel_id,
                branch_id=branch.id,
                query=scene.brief,
                before_ordinal=scene.ordinal,
                entity_names=mentioned,
                limit=6,
            )
        )
        if novel is None:
            raise RuntimeError("novel vanished")
        return SceneInputs(
            novel=novel,
            chapter=chapter,
            scene=scene,
            branch_id=branch.id,
            entities={e.id: e.name for e in entities},
            kinds={e.id: e.kind for e in entities},
            aliases={e.id: e.aliases for e in by_name.values()},
            canon=tuple(canon),
            recalled=tuple(
                ContextPassage(source_id=r.passage.revision_id, text=r.passage.text)
                for r in recalled
            ),
            summaries=tuple(
                f"Chapter {c.ordinal}: {kept[c.id]}"
                for c in chapters
                if c.ordinal < chapter.ordinal and kept.get(c.id)
            ),
            previous_tail=tail,
            head_id=head.id if head else None,
            head_text=head.text if head else "",
            chapter_scenes=sum(1 for s in scenes if s.chapter_id == chapter.id),
        )


async def _branch(uow: UnitOfWork, novel_id: str, branch_id: str) -> Branch:
    branch = await uow.branches.get(branch_id)
    if branch is None or branch.novel_id != novel_id:
        raise NotFoundError(f"branch {branch_id} not found")
    return branch


def _canon_lines(inputs: SceneInputs, ids: Sequence[str]) -> list[str]:
    ordinal = entering(inputs.scene.ordinal)
    return [
        f"{a.id}: {_render(a, inputs.entities)}"
        for a in inputs.canon
        if a.holds_at(ordinal) and (a.subject in ids or a.kind.value == "rule")
    ]


def _named_ids(inputs: SceneInputs, text: str) -> list[str]:
    """Entities of any kind (a place, a ledger, a lamp) that the text names, by name or alias."""
    haystack = text.casefold()
    return [
        entity_id
        for entity_id, name in inputs.entities.items()
        if any(label.casefold() in haystack for label in (name, *inputs.aliases.get(entity_id, ())))
    ]


def _watched_injuries(inputs: SceneInputs, ids: Sequence[str]) -> list[tuple[str, str, str]]:
    """(character, part, condition) for each disabling injury of a character on stage."""
    ordinal = entering(inputs.scene.ordinal)
    watched = []
    for a in inputs.canon:
        if a.predicate != "injury" or a.subject not in ids or not a.holds_at(ordinal):
            continue
        part, _, condition = a.object.partition(":")
        if condition in DISABLING_CONDITIONS:
            watched.append((a.subject, part, condition))
    return watched


def _problem_lines(
    violations: Sequence[Violation], review: Review | None, inputs: SceneInputs
) -> list[str]:
    by_id = {a.id: a for a in inputs.canon}
    lines = []
    for v in violations:
        facts = "; ".join(_render(by_id[i], inputs.entities) for i in v.assertion_ids if i in by_id)
        who = inputs.entities.get(v.character or "", "")
        lines.append(f"{v.code.value} {who}: {v.message}. Canon: {facts}".strip())
    if review is not None:
        lines.extend(
            f"{f.reason} Evidence: {f.evidence} Repair: {f.repair}"
            for f in review.findings
            if f.contradicts
        )
    return lines


# Predicates whose violation breaks a story, so the validator is told to check every sentence
# that touches one. The cap keeps the validator's prompt bounded in a long novel.
HARD_PREDICATES = frozenset({"injury", "secret"})
# A character's last known place comes from an earlier scene, and a scene may begin after a cut in
# time and place, so a different location is usually a move, not a mistake. In a live Bangla run it
# sent five of six scenes through two paid repairs each, over text that was fine. It is counted and
# reported but not repaired. (A knowledge leak is also only a suspicion until a narrow validator
# question confirms it; see ``_check``.)
ADVISORY = frozenset({ViolationCode.LOCATION_MISMATCH})
# Deterministic violations that rest on how the extractor read the scene, so a question to the
# validator confirms them before they cost a repair.
SUSPICIONS = frozenset(
    {
        ViolationCode.KNOWLEDGE_LEAK,
        ViolationCode.INJURY_CONTRADICTED,
        ViolationCode.CHARACTER_DEAD,
    }
)
MAX_FACTS = 80


def suspicion_lines(inputs: SceneInputs, suspected: Sequence[Violation]) -> list[str]:
    """One line per suspicion, for the narrow question that confirms or dismisses it."""
    by_id = {a.id: a for a in inputs.canon}
    lines = []
    for v in suspected:
        canon_fact = next((by_id[i] for i in v.assertion_ids if i in by_id), None)
        if canon_fact is None:
            continue
        who = inputs.entities.get(v.character or "", "")
        if v.code is ViolationCode.KNOWLEDGE_LEAK:
            knowers = ", ".join(inputs.entities.get(k, k) for k in canon_fact.known_to or ())
            lines.append(
                f"{who} does not know that {_render(canon_fact, inputs.entities)} (only "
                f"{knowers or 'nobody'} know it); suspected of stating or acting on it"
            )
        elif v.code is ViolationCode.CHARACTER_DEAD:
            lines.append(
                f"{who} is dead ({_render(canon_fact, inputs.entities)}); suspected of "
                "appearing in the scene"
            )
        else:
            lines.append(f"{_render(canon_fact, inputs.entities)}; suspected of {who} using it")
    return lines


def validation_prompts(inputs: SceneInputs, text: str, ids: Sequence[str]) -> list[str]:
    """What the validator is asked about a scene's text: an open question about the canon of the
    characters on stage and of anything else the scene names, and, when the text names a body part
    that is out of action, a narrow question per sentence. The scene loop sends them to its
    validator; an outside agent (ADR 0013) answers them itself."""
    language = inputs.novel.language
    watched = _watched_injuries(inputs, ids)
    focus = {*ids, *_named_ids(inputs, f"{inputs.scene.brief}\n{text}")}
    holding = [
        a
        for a in inputs.canon
        if a.holds_at(entering(inputs.scene.ordinal))
        and (a.subject in focus or a.kind.value == "rule")
    ]
    hard = [a for a in holding if a.predicate in HARD_PREDICATES or a.kind.value == "rule"]
    facts = [_render(a, inputs.entities) for a in holding if a not in hard]
    asked = [
        prompts.validate(
            text,
            facts[:MAX_FACTS],
            language,
            constraints=[_render(a, inputs.entities) for a in hard],
        )
    ]
    mentions = injury_mentions(text, watched)
    if mentions:
        # A narrow question per sentence: the open-ended check above does not catch these.
        asked.append(
            prompts.injury_check(
                [
                    (inputs.entities.get(m.character, ""), m.part, m.condition, m.sentence)
                    for m in mentions
                ],
                language,
            )
        )
    return asked


async def _check(
    services: Services,
    inputs: SceneInputs,
    text: str,
    ids: Sequence[str],
    revision_id: str,
    job_id: str,
) -> tuple[tuple[Assertion, ...], list[Violation], Review | None, int, int]:
    """Extract from the text, then validate it deterministically and, if enabled, with a model."""
    novel_id, language = inputs.novel.id, inputs.novel.language
    canon_ids = {a.id for a in inputs.canon}
    watched = _watched_injuries(inputs, ids)
    extraction = await services.runner.run_as(
        Extraction,
        Role.EXTRACTOR,
        language,
        prompts.extract(
            text,
            revision_id=revision_id,
            ordinal=inputs.scene.ordinal,
            entities=inputs.entities,
            canon_lines=_canon_lines(inputs, list(inputs.entities)),
            watch=[f"{who}: {part}, {condition}" for who, part, condition in watched],
            genre_predicates=inputs.novel.content.explicit,
        ),
        novel_id=novel_id,
        job_id=job_id,
    )
    converted = convert_claims(
        extraction.claims,
        text=text,
        revision_id=revision_id,
        ordinal=inputs.scene.ordinal,
        entities=inputs.entities,
    )
    delta = clean_delta(
        extraction.delta,
        ordinal=inputs.scene.ordinal,
        entities=inputs.entities,
        canon_ids=canon_ids,
    )
    violations = list(validate_scene(inputs.canon, delta))
    review: Review | None = None
    if services.config.llm_validation:
        findings: list[Finding] = []
        for question in validation_prompts(inputs, text, ids):
            asked = await services.runner.run_as(
                Review,
                Role.VALIDATOR,
                language,
                question,
                novel_id=novel_id,
                job_id=job_id,
            )
            findings.extend(asked.findings)
        review = Review(findings=findings)
    advisory = [v for v in violations if v.code in ADVISORY]
    blocking = [v for v in violations if v.code not in ADVISORY]
    suspected = [v for v in blocking if v.code in SUSPICIONS]
    if review is not None and suspected:
        # The extractor reports a character who studies a clue as acting on the secret, a
        # mention of a lost hand as using it, and a dead character who is only remembered (an empty
        # chair, a remembered instruction) as on stage. Treat each as a suspicion, and let a narrow
        # question decide whether the scene really shows it. A confirmed one comes back as a
        # finding with its repair.
        lines = suspicion_lines(inputs, suspected)
        if lines:
            asked = await services.runner.run_as(
                Review,
                Role.VALIDATOR,
                language,
                prompts.suspicion_check(lines, text, language),
                novel_id=novel_id,
                job_id=job_id,
            )
            blocking = [v for v in blocking if v not in suspected]
            review = Review(findings=[*review.findings, *asked.findings])
            if not any(f.contradicts for f in asked.findings):
                advisory += suspected  # dismissed: noted, not repaired
    return converted.assertions, blocking, review, converted.dropped, len(advisory)


HEAT_NEEDING_REGISTER = 3
"""A scene planned at this heat or more must use the operator's register words, if there are any."""


def draft_problems(
    text: str, inputs: SceneInputs, base: DraftLimits, services: Services
) -> tuple[DraftProblem, ...]:
    """The draft guard for this scene: the novel's word range and dialogue format, and, for a scene
    planned at heat 3 or more in an explicit novel, the register words of the operator's pack (a
    scene that fades out instead of being written does not use them)."""
    content = inputs.novel.content
    heat = inputs.scene.heat
    register = (
        services.packs.lexicon(content, inputs.novel.language)
        if heat is not None and heat >= HEAT_NEEDING_REGISTER
        else ()
    )
    problems = check_draft(
        text,
        inputs.novel.language,
        limits_for(content, base, inputs.chapter_scenes),
        script_dialogue=content.dialogue_format is DialogueFormat.SCRIPT,
        register=register,
    )
    if DraftProblem.FADED in problems:
        # Numbers only: which words, and the text, stay out of the log. They tell a model that
        # faded to black (few hits) from a lexicon that missed its wording (a few short of enough).
        distinct = {r for r in register if r.strip()}
        _log.info(
            "draft.faded: language=%s heat=%s register_hits=%d needed=%d lexicon_size=%d words=%d",
            inputs.novel.language,
            heat,
            register_hits(text, register),
            min(REGISTER_HITS, len(distinct)),
            len(distinct),
            len(text.split()),
        )
    return problems


async def refine(
    services: Services,
    inputs: SceneInputs,
    text: str,
    ids: Sequence[str],
    revision_id: str,
    job_id: str,
) -> Refined:
    """Validate a draft and repair it up to ``max_repairs`` times. The result may still carry
    unresolved problems; it is then committed with their count and flagged for the editor pass."""
    cfg, language = services.config, inputs.novel.language
    repairs = 0
    while True:
        assertions, blocking, review, dropped, advisory = await _check(
            services, inputs, text, ids, revision_id, job_id
        )
        problems = _problem_lines(blocking, review, inputs)
        if not problems or repairs >= cfg.max_repairs:
            return Refined(
                text=text,
                assertions=assertions,
                repairs=repairs,
                unresolved=len(problems),
                dropped=dropped,
                advisory=advisory,
            )
        revised = await services.runner.run_as(
            Draft,
            Role.EDITOR,
            language,
            prompts.repair(text, problems, language),
            novel_id=inputs.novel.id,
            job_id=job_id,
            addendum=genre.addendum(services, inputs.novel, Role.EDITOR),
        )
        repairs += 1
        if not draft_problems(
            revised.prose, inputs, cfg.draft_limits, services
        ) and not await floor.inspect(services, inputs.novel, revised.prose, job_id):
            text = revised.prose  # a repair that is not a scene, or breaks the floor, is dropped


def plan_and_context(
    inputs: SceneInputs, plan: ScenePlan, context_tokens: int
) -> tuple[str, list[str], BuiltContext]:
    """The scene plan as text, the characters on stage, and the context built within the budget.

    The scene loop and an outside agent (ADR 0013) both ask for exactly this."""
    plan_text = prompts.render_plan(plan)
    ids = on_stage(inputs, f"{inputs.scene.brief}\n{plan_text}")
    context = build_scene_context(
        SceneContextInputs(
            premise=inputs.novel.premise,
            style_guide=inputs.novel.style_guide,
            world_rules=inputs.novel.world_rules,
            ordinal=inputs.scene.ordinal,
            plan=plan_text,
            on_stage=tuple(ids),
            pov=next(iter(on_stage(inputs, plan.pov)), None),
            canon=inputs.canon,
            names=inputs.entities,
            recalled=inputs.recalled,
            summaries=tuple(
                Summary(level="chapter", label="Earlier", text=s) for s in inputs.summaries
            ),
            previous_scene_tail=inputs.previous_tail,
        ),
        Budget(total_tokens=context_tokens),
    )
    return plan_text, ids, context


async def draft_scene(
    services: Services, inputs: SceneInputs, job_id: str
) -> tuple[str, list[str]]:
    """Plan and write one scene. Returns the text and the characters on stage."""
    cfg, language, novel_id = services.config, inputs.novel.language, inputs.novel.id
    plan = await services.runner.run_as(
        ScenePlan,
        Role.PLANNER,
        language,
        prompts.plan(
            inputs.novel,
            inputs.chapter,
            inputs.scene,
            language=language,
            previous_summaries=inputs.summaries,
            previous_tail=inputs.previous_tail,
            heat=inputs.scene.heat if inputs.novel.content.explicit else None,
        ),
        novel_id=novel_id,
        job_id=job_id,
        addendum=genre.addendum(services, inputs.novel, Role.PLANNER),
    )
    plan_text, ids, context = plan_and_context(inputs, plan, cfg.context_tokens)
    problems: list[str] = []
    refused: tuple[str, ...] = ()  # the floor codes of the last draft, never its text
    for _ in range(cfg.draft_attempts):
        result = await services.runner.run_as(
            Draft,
            Role.NOVELIST,
            language,
            prompts.draft(
                context.body,
                plan_text,
                language,
                inputs.novel.content.scene_words(inputs.chapter_scenes, cfg.scene_words),
                refused=refused,
                min_age=inputs.novel.content.min_age,
                heat=inputs.scene.heat if inputs.novel.content.explicit else None,
            ),
            novel_id=novel_id,
            job_id=job_id,
            stable_prefix=context.prefix,
            addendum=genre.addendum(services, inputs.novel, Role.NOVELIST),
        )
        problems = [
            p.value for p in draft_problems(result.prose, inputs, cfg.draft_limits, services)
        ]
        if problems:
            continue
        refused = await floor.inspect(services, inputs.novel, result.prose, job_id)
        if not refused:
            return result.prose, ids
    if refused:
        raise floor.FloorViolationError(refused)
    raise DraftRejectedError(problems)


async def commit_scene(
    services: Services,
    *,
    job_id: str,
    lease: Lease,
    inputs: SceneInputs,
    revision_id: str,
    refined: Refined,
    step_no: int = 0,
) -> bool:
    """Publish the scene in one transaction. False means it was already published (a replay)."""
    cfg, scene = services.config, inputs.scene
    async with services.uow() as uow:
        await uow.jobs.assert_lease(lease, ttl_seconds=cfg.lease_ttl_seconds)
        head = await uow.manuscript.head_revision(inputs.branch_id, scene.id)
        if head is not None and head.job_id == job_id and head.step >= step_no:
            return False
        revision = SceneRevision(
            id=revision_id,
            scene_id=scene.id,
            branch_id=inputs.branch_id,
            parent_id=head.id if head else None,
            text=refined.text,
            language=inputs.novel.language,
            job_id=job_id,
            step=step_no,
        )
        await uow.manuscript.add_revision(revision)
        # An edit replaces what the old text established with what the new text does.
        await apply_canon(
            uow,
            novel_id=inputs.novel.id,
            branch_id=inputs.branch_id,
            ordinal=scene.ordinal,
            assertions=refined.assertions,
            retire={head.id} if head else set(),
        )
        await uow.passages.index(
            passages_for_revision(revision, novel_id=inputs.novel.id, scene_ordinal=scene.ordinal)
        )
        await uow.jobs.append_event(
            job_id,
            "scene.committed" if step_no == 0 else "scene.edited",
            {
                "ordinal": scene.ordinal,
                "words": len(refined.text.split()),
                "repairs": refined.repairs,
                "unresolved": refined.unresolved,
                "claims": len(refined.assertions),
                "dropped_claims": refined.dropped,
                "advisory": refined.advisory,
            },
        )
        await uow.commit()
        return True


async def embed_new_passages(services: Services, novel_id: str) -> None:
    """Best effort: a failed embedding never fails a committed scene; recall still has text."""
    if services.embedder is None:
        return
    try:
        async with services.uow() as uow:
            novel = await uow.manuscript.get_novel(novel_id)
            embedder = embedder_for(services, bool(novel and novel.content.explicit))
            if embedder is None:
                return
            await embed_pending(uow.passages, embedder, novel_id)
            await uow.commit()
    except Exception:  # the passages stay unembedded and the next scene retries
        return


async def write_scene(
    services: Services,
    steps: Steps,
    *,
    job_id: str,
    lease: Lease,
    novel_id: str,
    scene_id: str,
    branch_id: str | None = None,
) -> SceneOutcome:
    with span("scene.write", job_id=job_id, novel_id=novel_id, scene_id=scene_id) as active:
        outcome = await _write_scene(
            services,
            steps,
            job_id=job_id,
            lease=lease,
            novel_id=novel_id,
            scene_id=scene_id,
            branch_id=branch_id,
        )
        active.set_attributes(
            {
                "scene.ordinal": outcome.ordinal,
                "scene.words": outcome.words,
                "scene.repairs": outcome.repairs,
                "scene.unresolved": outcome.unresolved,
                "scene.committed": outcome.committed,
            }
        )
        return outcome


async def _write_scene(
    services: Services,
    steps: Steps,
    *,
    job_id: str,
    lease: Lease,
    novel_id: str,
    scene_id: str,
    branch_id: str | None = None,
) -> SceneOutcome:
    inputs = await steps.step(
        f"gather:{scene_id}", lambda: gather(services, novel_id, scene_id, branch_id)
    )
    if inputs.head_id is not None:  # written by an earlier job: resuming, not rewriting
        return SceneOutcome(
            scene_id=scene_id,
            ordinal=inputs.scene.ordinal,
            revision_id=inputs.head_id,
            words=len(inputs.head_text.split()),
            repairs=0,
            unresolved=0,
            committed=False,
        )
    text, ids = await draft_scene(services, inputs, job_id)
    revision_id = await steps.new_id()
    refined = await refine(services, inputs, text, ids, revision_id, job_id)
    committed = await steps.step(
        f"commit:{scene_id}",
        lambda: commit_scene(
            services,
            job_id=job_id,
            lease=lease,
            inputs=inputs,
            revision_id=revision_id,
            refined=refined,
        ),
    )
    await steps.step(f"embed:{scene_id}", lambda: embed_new_passages(services, novel_id))
    return SceneOutcome(
        scene_id=scene_id,
        ordinal=inputs.scene.ordinal,
        revision_id=revision_id,
        words=len(refined.text.split()),
        repairs=refined.repairs,
        unresolved=refined.unresolved,
        committed=committed,
    )
