"""Setup: premise to story bible to chapter outlines, with optional approval gates.

Every persistence function is idempotent, so replaying a step after a restart changes nothing.
"""

from __future__ import annotations

from collections.abc import Sequence
from dataclasses import dataclass, field

from novelist.agents.roles import Outline, StoryBible
from novelist.application.ports import NotFoundError
from novelist.application.routing import Role
from novelist.domain.canon import Asserted, Assertion, AssertionKind, Origin
from novelist.domain.content import AGE_PREDICATE, age_problems
from novelist.domain.ids import new_id
from novelist.domain.jobs import JobStatus
from novelist.domain.manuscript import Chapter, Entity, EntityKind, Novel, Scene
from novelist.workflows import floor, genre, prompts
from novelist.workflows.budget import retrying_when_funded
from novelist.workflows.services import Gates, Services, Steps

FIRST_SCENE_ORDINAL = 1  # canon at ordinal N is read as of N-1, so author facts at 0 show from 1


@dataclass(frozen=True)
class SetupParams:
    brief: str
    chapters: int = 3
    scenes_per_chapter: int = 3
    gate_bible: bool = False
    gate_outline: bool = False
    # The tiers the job was started with. The role runner reads them from the job's stored
    # parameters; they ride here so the parameters unpack without an unknown key.
    role_tiers: dict[str, str] = field(default_factory=dict)
    adult: bool = False  # the job is for an explicit novel; the runner reads it from the job


class SetupRejectedError(Exception):
    code = "setup.rejected"


class BibleRejectedError(Exception):
    """The bible breaks a rule that no setting turns off, such as a missing or low age. The job
    fails with the first code; nothing is saved."""

    def __init__(self, codes: Sequence[str]) -> None:
        super().__init__("The story bible was rejected: " + ", ".join(codes))
        self.codes = tuple(codes)
        self.code = self.codes[0]

    def __reduce__(self) -> tuple[object, ...]:
        return (type(self), (self.codes,))


async def _floor_codes(services: Services, novel: Novel, text: str, job_id: str) -> list[str]:
    return list(await floor.inspect(services, novel, text, job_id))


async def _require_clean(
    services: Services,
    steps: Steps,
    gates: Gates,
    job_id: str,
    name: str,
    novel: Novel,
    text: str,
) -> None:
    """The floor check is a step, so a replay does not pay for the classifier twice. A classifier
    is metered, so a budget that refuses it pauses the job like any other model call."""
    codes = await retrying_when_funded(
        services,
        steps,
        gates,
        job_id,
        lambda: steps.step(name, lambda: _floor_codes(services, novel, text, job_id)),
    )
    if codes:
        raise floor.FloorViolationError(codes)


async def persist_bible(services: Services, novel_id: str, bible: StoryBible) -> int:
    """Store the bible, its entities and its author facts. Returns how many facts were kept."""
    async with services.uow() as uow:
        if await uow.manuscript.entities(novel_id):
            return 0  # already done: a replay
        novel = await uow.manuscript.get_novel(novel_id)
        if novel is None:
            raise NotFoundError(f"novel {novel_id} not found")
        codes = age_problems(novel.content, {c.name: c.age for c in bible.characters})
        if codes:
            raise BibleRejectedError(codes)
        branch = await uow.manuscript.main_branch(novel_id)
        await uow.manuscript.set_bible(
            novel_id,
            premise=bible.premise,
            style_guide=bible.style_guide,
            world_rules=bible.world_rules,
            arcs=bible.arcs,
        )
        ids: dict[str, str] = {}
        ages: list[tuple[str, int]] = []
        for character in bible.characters:
            entity = Entity(
                id=new_id(),
                novel_id=novel_id,
                kind=EntityKind.CHARACTER,
                name=character.name,
                aliases=tuple(character.aliases),
                description=character.description,
            )
            await uow.manuscript.add_entity(entity)
            ids[character.name.casefold()] = entity.id
            if character.age is not None:
                ages.append((entity.id, character.age))
        for place in bible.locations:
            entity = Entity(
                id=new_id(),
                novel_id=novel_id,
                kind=EntityKind.LOCATION,
                name=place.name,
                description=place.description,
            )
            await uow.manuscript.add_entity(entity)
            ids[place.name.casefold()] = entity.id
        events = [
            Asserted(
                assertion=Assertion(
                    id=new_id(),
                    subject=entity_id,
                    predicate=AGE_PREDICATE,
                    object_value=str(age),
                    kind=AssertionKind.FACT,
                    valid_from=0,
                    known_to=None,
                    origin=Origin.AUTHOR,
                )
            )
            for entity_id, age in ages
        ]
        for fact in bible.facts:
            subject = ids.get(fact.subject.casefold())
            if subject is None:
                continue
            known = None
            if fact.known_to is not None:
                known = tuple(ids[n.casefold()] for n in fact.known_to if n.casefold() in ids)
            try:
                events.append(
                    Asserted(
                        assertion=Assertion(
                            id=new_id(),
                            subject=subject,
                            predicate=fact.predicate,
                            object_value=fact.value,
                            kind=(
                                AssertionKind.RULE
                                if fact.predicate == "injury"
                                else AssertionKind.FACT
                            ),
                            valid_from=0,
                            known_to=known,
                            origin=Origin.AUTHOR,
                        )
                    )
                )
            except ValueError:
                continue
        if events:
            await uow.canon.append(novel_id, branch.id, events)
        await uow.commit()
        return len(events)


async def persist_outline(services: Services, novel_id: str, outline: Outline) -> int:
    """Create chapters and scenes. Returns the scene count. A replay creates nothing."""
    async with services.uow() as uow:
        if await uow.manuscript.chapters(novel_id):
            return 0
        ordinal = FIRST_SCENE_ORDINAL
        total = 0
        for index, item in enumerate(outline.chapters, start=1):
            chapter = Chapter(
                id=new_id(),
                novel_id=novel_id,
                ordinal=index,
                title=item.title,
                outline=item.summary,
            )
            await uow.manuscript.add_chapter(chapter)
            for position, brief in enumerate(item.scenes):
                await uow.manuscript.add_scene(
                    Scene(
                        id=new_id(),
                        novel_id=novel_id,
                        chapter_id=chapter.id,
                        ordinal=ordinal,
                        brief=brief,
                        heat=item.scene_heat[position] if item.scene_heat else None,
                    )
                )
                ordinal += 1
                total += 1
        await uow.commit()
        return total


async def run_setup(
    services: Services,
    steps: Steps,
    gates: Gates,
    *,
    job_id: str,
    novel_id: str,
    params: SetupParams,
) -> None:
    """Architect, then outliner. A gate pauses the job as ``waiting_for_approval`` until a person
    answers; a rejection ends the setup."""
    async with services.uow() as uow:
        novel = await uow.manuscript.get_novel(novel_id)
    if novel is None:
        raise NotFoundError(f"novel {novel_id} not found")

    async def say(event: str, **data: object) -> None:
        async def write() -> None:
            async with services.uow() as uow:
                await uow.jobs.append_event(job_id, event, data)
                await uow.commit()

        await steps.step(f"event:{event}", write)

    async def gate(name: str, enabled: bool) -> None:
        if not enabled:
            return

        async def to(status: JobStatus) -> None:
            async with services.uow() as uow:
                await uow.jobs.transition(
                    job_id,
                    status,
                    gate=name if status is JobStatus.WAITING_FOR_APPROVAL else None,
                )
                await uow.commit()

        await steps.step(f"gate-open:{name}", lambda: to(JobStatus.WAITING_FOR_APPROVAL))
        approved = await gates.approve(name)
        await steps.step(f"gate-close:{name}", lambda: to(JobStatus.RUNNING))
        if not approved:
            raise SetupRejectedError(name)

    async def has_bible() -> bool:
        async with services.uow() as uow:
            return bool(await uow.manuscript.entities(novel_id))

    async def has_outline() -> bool:
        async with services.uow() as uow:
            return bool(await uow.manuscript.chapters(novel_id))

    # A resumed job must not pay for work an earlier attempt finished. The checks are steps so a
    # replay takes the same branch it took the first time.
    if not await steps.step("has-bible", has_bible):
        await _require_clean(services, steps, gates, job_id, "floor-brief", novel, params.brief)
        bible = await retrying_when_funded(
            services,
            steps,
            gates,
            job_id,
            lambda: services.runner.run_as(
                StoryBible,
                Role.ARCHITECT,
                novel.language,
                prompts.bible(novel.title, novel.language, params.brief),
                novel_id=novel_id,
                job_id=job_id,
                addendum=genre.addendum(services, novel, Role.ARCHITECT),
            ),
        )
        await _require_clean(
            services, steps, gates, job_id, "floor-bible", novel, floor.bible_text(bible)
        )
        kept = await steps.step("persist-bible", lambda: persist_bible(services, novel_id, bible))
        await say("setup.bible", characters=len(bible.characters), facts=kept)
    await gate("bible", params.gate_bible)

    if not await steps.step("has-outline", has_outline):
        async with services.uow() as uow:
            novel = await uow.manuscript.get_novel(novel_id) or novel
        result = await retrying_when_funded(
            services,
            steps,
            gates,
            job_id,
            lambda: services.runner.run_as(
                Outline,
                Role.OUTLINER,
                novel.language,
                prompts.outline(
                    novel,
                    novel.language,
                    params.chapters,
                    params.scenes_per_chapter,
                    explicit=novel.content.explicit,
                ),
                novel_id=novel_id,
                job_id=job_id,
                addendum=genre.addendum(services, novel, Role.OUTLINER),
            ),
        )
        await _require_clean(
            services, steps, gates, job_id, "floor-outline", novel, floor.outline_text(result)
        )
        scenes = await steps.step(
            "persist-outline", lambda: persist_outline(services, novel_id, result)
        )
        await say("setup.outline", chapters=len(result.chapters), scenes=scenes)
    await gate("outline", params.gate_outline)
