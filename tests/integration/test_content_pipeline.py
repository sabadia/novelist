"""The content profile through setup, the scene loop and export, against a real PostgreSQL."""

from __future__ import annotations

import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.application.routing import Role
from novelist.domain.content import (
    ContentProfile,
    Dialect,
    DialogueFormat,
    Form,
    Genre,
    Rating,
    WordRange,
)
from novelist.domain.documents import ExportFormat
from novelist.domain.ids import new_id
from novelist.domain.jobs import JobKind
from novelist.domain.manuscript import Language, Novel
from novelist.workflows.lifecycle import run_export_job
from novelist.workflows.scene import DraftRejectedError
from novelist.workflows.services import InlineSteps
from tests.integration.test_floor_pipeline import Classifier, generate, services_for, setup
from tests.integration.test_pipeline import new_job
from tests.support.scripted import SCENE, SCENE_BN, Script

pytestmark = pytest.mark.integration

SERIAL = ContentProfile(
    genre=Genre.EROTICA,
    rating=Rating.EXPLICIT,
    form=Form.SERIAL,
    chapter_words=WordRange(low=1200, high=1600),
)
TALK = "\nমারা- বাতিটা কে জ্বালিয়ে রেখেছে?\nরক্ষী- আমি রেখেছি।\n"


async def make_novel(sessions, content: ContentProfile, language: Language = "en") -> str:
    novel = Novel(id=new_id(), title="Tide", language=language, content=content)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.create_novel(novel)
        await uow.commit()
    return novel.id


async def heats(sessions, novel_id: str) -> list[int | None]:
    async with SqlUnitOfWork(sessions) as uow:
        return [s.heat for s in await uow.manuscript.scenes(novel_id)]


async def test_planned_heat_is_stored_and_reaches_the_planner_and_the_writer(sessions) -> None:
    script = Script(bible_ages=(34, 41), scene_heat=[1, 3], prose=SCENE + " " + SCENE)
    services = services_for(sessions, script, Classifier())
    novel_id = await make_novel(sessions, SERIAL)
    await setup(services, sessions, novel_id)
    assert await heats(sessions, novel_id) == [1, 3, 1, 3]
    await generate(services, sessions, novel_id)
    planned = "\n".join(script.all_prompts[Role.PLANNER.value])
    assert "Planned heat level for this scene: 1" in planned
    assert "Planned heat level for this scene: 3" in planned
    written = "\n".join(script.all_prompts[Role.NOVELIST.value])
    assert "heat level 3, in full" in written
    assert "600 to 800 words" in written  # the chapter target shared by its two scenes


async def test_a_literary_novel_stores_heat_but_never_asks_for_it(sessions) -> None:
    script = Script(scene_heat=[1, 3])
    novel_id = await make_novel(sessions, ContentProfile())
    services = services_for(sessions, script)
    await setup(services, sessions, novel_id)
    await generate(services, sessions, novel_id)
    assert "heat level" not in "\n".join(script.all_prompts[Role.PLANNER.value])
    assert "heat level" not in "\n".join(script.all_prompts[Role.NOVELIST.value])


BN_SCRIPT = ContentProfile(
    genre=Genre.EROTICA,
    rating=Rating.EXPLICIT,
    dialect=Dialect.BN_BD,
    dialogue_format=DialogueFormat.SCRIPT,
)


async def test_a_draft_without_script_dialogue_is_refused_when_the_novel_asks_for_it(
    sessions,
) -> None:
    script = Script(bible_ages=(34, 41), prose=SCENE_BN)
    services = services_for(sessions, script, Classifier(), draft_attempts=1)
    novel_id = await make_novel(sessions, BN_SCRIPT, "bn")
    await setup(services, sessions, novel_id)
    with pytest.raises(DraftRejectedError) as raised:
        await generate(services, sessions, novel_id)
    assert raised.value.problems == ("draft.no_script_dialogue",)


async def test_a_draft_with_script_dialogue_is_committed(sessions) -> None:
    script = Script(bible_ages=(34, 41), prose=SCENE_BN + TALK)
    services = services_for(sessions, script, Classifier(), draft_attempts=1)
    novel_id = await make_novel(sessions, BN_SCRIPT, "bn")
    await setup(services, sessions, novel_id)
    await generate(services, sessions, novel_id)
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        heads = await uow.manuscript.heads(branch.id)
    assert len(heads) == 4


async def test_an_exported_serial_carries_the_rating_and_part_headings(sessions) -> None:
    script = Script(bible_ages=(34, 41), prose=SCENE + " " + SCENE)
    services = services_for(sessions, script, Classifier())
    novel_id = await make_novel(sessions, SERIAL)
    await setup(services, sessions, novel_id)
    await generate(services, sessions, novel_id)
    _, job_id = await new_job(sessions, JobKind.EXPORT, novel_id=novel_id)
    await run_export_job(
        services,
        InlineSteps(),
        job_id=job_id,
        novel_id=novel_id,
        owner="wf-export",
        fmt=ExportFormat.MARKDOWN,
    )
    async with SqlUnitOfWork(sessions) as uow:
        events = await uow.jobs.events(job_id, limit=50)
        export_id = next(e.data["export_id"] for e in events if e.type == "export.ready")
        text = (await uow.exports.content(export_id) or b"").decode()
    assert "*Rating: Explicit (adults only)*" in text
    assert f"## Chapter 1 {chr(0x2013)} Part 1" in text


FADED = "draft.faded"
THIN = " ".join(["Dana laughed and Marcus answered quietly."] * 40)  # none of the register


def with_register(services, tmp_path, words: str):
    from dataclasses import replace

    from novelist.agents.genres import PackLibrary

    (tmp_path / "erotica_en.toml").write_text(f"lexicon = {words}\n", encoding="utf-8")
    return replace(services, packs=PackLibrary(tmp_path))


async def test_a_heat_three_scene_that_does_not_use_the_register_is_refused(
    sessions, tmp_path
) -> None:
    script = Script(bible_ages=(34, 41), scene_heat=[3, 3], prose=THIN * 2)
    services = with_register(
        services_for(sessions, script, Classifier(), draft_attempts=1),
        tmp_path,
        '["harbor", "lamp", "rope"]',
    )
    novel_id = await make_novel(sessions, SERIAL)
    await setup(services, sessions, novel_id)
    with pytest.raises(DraftRejectedError) as raised:
        await generate(services, sessions, novel_id)
    assert raised.value.problems == (FADED,)


async def test_a_heat_three_scene_that_uses_it_is_committed(sessions, tmp_path) -> None:
    script = Script(bible_ages=(34, 41), scene_heat=[3, 3], prose=SCENE + " " + SCENE)
    services = with_register(
        services_for(sessions, script, Classifier()), tmp_path, '["harbor", "lamp", "rope"]'
    )
    novel_id = await make_novel(sessions, SERIAL)
    await setup(services, sessions, novel_id)
    await generate(services, sessions, novel_id)
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        assert len(await uow.manuscript.heads(branch.id)) == 4


async def test_a_scene_below_heat_three_is_not_held_to_the_register(sessions, tmp_path) -> None:
    script = Script(bible_ages=(34, 41), scene_heat=[1, 2], prose=THIN * 2)
    services = with_register(
        services_for(sessions, script, Classifier(), draft_attempts=1),
        tmp_path,
        '["harbor", "lamp", "rope"]',
    )
    novel_id = await make_novel(sessions, SERIAL)
    await setup(services, sessions, novel_id)
    await generate(services, sessions, novel_id)  # no draft.faded: the scenes are heat 1 and 2


async def test_with_no_lexicon_the_check_is_off_at_any_heat(sessions) -> None:
    script = Script(bible_ages=(34, 41), scene_heat=[4, 4], prose=THIN * 2)
    services = services_for(sessions, script, Classifier(), draft_attempts=1)
    novel_id = await make_novel(sessions, SERIAL)
    await setup(services, sessions, novel_id)
    await generate(services, sessions, novel_id)
