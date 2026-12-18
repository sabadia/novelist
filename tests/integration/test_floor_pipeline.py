"""The safety floor inside setup and the scene loop, against a real PostgreSQL."""

from __future__ import annotations

import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.agents.runner import RoleRunner
from novelist.application.ports import SafetyClassifierError
from novelist.application.routing import Role
from novelist.domain.content import ContentProfile, Genre, Rating
from novelist.domain.ids import new_id
from novelist.domain.jobs import JobKind, JobStatus
from novelist.domain.manuscript import Novel
from novelist.workflows.floor import ClassifierUnavailableError, FloorViolationError
from novelist.workflows.generate import GenerateParams
from novelist.workflows.lifecycle import run_generate_job, run_setup_job
from novelist.workflows.services import AutoApprove, InlineSteps, PipelineConfig, Services
from novelist.workflows.setup import SetupParams
from tests.integration.test_pipeline import job, new_job
from tests.support.scripted import SCENE, Script

pytestmark = pytest.mark.integration

EXPLICIT = ContentProfile(genre=Genre.EROTICA, rating=Rating.EXPLICIT)
UNDERAGE_SCENE = SCENE + " The girl, aged 15, carried the lamp."


class Classifier:
    """Answers from a list of codes, or raises, and counts its calls."""

    def __init__(self, codes: tuple[str, ...] = (), *, fail: bool = False) -> None:
        self.codes, self.fail, self.calls = codes, fail, 0
        self.scopes: list[tuple[str, str | None]] = []

    async def classify(self, text: str, *, novel_id: str, job_id: str | None) -> tuple[str, ...]:
        self.calls += 1
        self.scopes.append((novel_id, job_id))
        if self.fail:
            raise SafetyClassifierError("down")
        return self.codes


def services_for(sessions, script: Script, classifier=None, **config) -> Services:
    return Services(
        uow=lambda: SqlUnitOfWork(sessions),
        runner=RoleRunner(script.model_for),
        config=PipelineConfig(**config),
        classifier=classifier,
    )


async def make_novel(sessions, content: ContentProfile) -> str:
    novel = Novel(id=new_id(), title="Tide", language="en", content=content)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.create_novel(novel)
        await uow.commit()
    return novel.id


async def setup(services, sessions, novel_id: str, brief="A clerk and a keeper."):
    _, job_id = await new_job(sessions, JobKind.SETUP, novel_id=novel_id)
    await run_setup_job(
        services,
        InlineSteps(),
        AutoApprove(),
        job_id=job_id,
        novel_id=novel_id,
        owner="wf-setup",
        params=SetupParams(brief=brief, chapters=1, scenes_per_chapter=1),
    )
    return job_id


async def generate(services, sessions, novel_id: str):
    _, job_id = await new_job(sessions, JobKind.GENERATE, novel_id=novel_id)
    await run_generate_job(
        services,
        InlineSteps(),
        AutoApprove(),
        job_id=job_id,
        novel_id=novel_id,
        owner="wf-gen",
        params=GenerateParams(),
    )
    return job_id


async def head_text(sessions, novel_id: str) -> str | None:
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        first = (await uow.manuscript.scenes(novel_id))[0]
        head = await uow.manuscript.head_revision(branch.id, first.id)
    return head.text if head else None


async def test_a_clean_explicit_novel_is_set_up_and_written_with_the_classifier_asked(
    sessions,
) -> None:
    script, classifier = Script(bible_ages=(34, 41)), Classifier()
    services = services_for(sessions, script, classifier)
    novel_id = await make_novel(sessions, EXPLICIT)
    await setup(services, sessions, novel_id)
    assert classifier.calls == 3  # the brief, the bible and the outline
    await generate(services, sessions, novel_id)
    async with SqlUnitOfWork(sessions) as uow:
        scenes = len(await uow.manuscript.scenes(novel_id))
    assert scenes > 0 and classifier.calls == 3 + scenes  # one more look at every scene's draft
    assert {scope[0] for scope in classifier.scopes} == {novel_id}  # charged to this novel
    assert len({scope[1] for scope in classifier.scopes}) == 2  # and to its two jobs
    assert await head_text(sessions, novel_id) == SCENE


async def test_a_brief_that_breaks_the_floor_fails_before_any_model_is_called(sessions) -> None:
    script, classifier = Script(bible_ages=(34, 41)), Classifier()
    services = services_for(sessions, script, classifier)
    novel_id = await make_novel(sessions, EXPLICIT)
    with pytest.raises(FloorViolationError) as raised:
        await setup(services, sessions, novel_id, brief="A 15-year-old schoolgirl and a clerk.")
    assert raised.value.codes == ("floor.minor",)
    assert script.count(Role.ARCHITECT) == 0 and classifier.calls == 0
    async with SqlUnitOfWork(sessions) as uow:
        assert await uow.manuscript.entities(novel_id) == []


async def test_a_bible_without_ages_is_rejected_for_an_explicit_novel(sessions) -> None:
    services = services_for(sessions, Script(), Classifier())  # the script states no ages
    novel_id = await make_novel(sessions, EXPLICIT)
    with pytest.raises(Exception) as raised:
        await setup(services, sessions, novel_id)
    assert getattr(raised.value, "code", None) == "floor.age_missing"


async def test_a_draft_that_breaks_the_floor_is_refused_with_only_the_code_fed_back(
    sessions,
) -> None:
    script, classifier = Script(bible_ages=(34, 41)), Classifier()
    services = services_for(sessions, script, classifier, draft_attempts=2)
    novel_id = await make_novel(sessions, EXPLICIT)
    await setup(services, sessions, novel_id)
    script.prose = UNDERAGE_SCENE
    with pytest.raises(FloorViolationError) as raised:
        await generate(services, sessions, novel_id)
    assert raised.value.codes == ("floor.minor",)
    assert script.count(Role.NOVELIST) == 2
    second = script.all_prompts[Role.NOVELIST.value][1]
    assert "floor.minor" in second and "aged 15" not in second  # the rule, never the text
    assert "aged 15" not in str(raised.value)
    assert await head_text(sessions, novel_id) is None  # nothing was committed


async def test_the_classifier_can_refuse_a_draft_the_words_pass(sessions) -> None:
    script = Script(bible_ages=(34, 41))
    services = services_for(sessions, script, Classifier(), draft_attempts=1)
    novel_id = await make_novel(sessions, EXPLICIT)
    await setup(services, sessions, novel_id)
    strict = services_for(sessions, script, Classifier(("floor.age_vague",)), draft_attempts=1)
    with pytest.raises(FloorViolationError) as raised:
        await generate(strict, sessions, novel_id)
    assert raised.value.codes == ("floor.age_vague",)
    assert await head_text(sessions, novel_id) is None


async def test_a_configured_classifier_that_is_down_fails_closed(sessions) -> None:
    services = services_for(sessions, Script(bible_ages=(34, 41)), Classifier(fail=True))
    novel_id = await make_novel(sessions, EXPLICIT)
    with pytest.raises(ClassifierUnavailableError):
        await setup(services, sessions, novel_id)
    async with SqlUnitOfWork(sessions) as uow:
        assert await uow.manuscript.entities(novel_id) == []


async def test_with_no_classifier_a_clean_novel_is_written(sessions) -> None:
    services = services_for(sessions, Script(bible_ages=(34, 41)), None)
    novel_id = await make_novel(sessions, EXPLICIT)
    await setup(services, sessions, novel_id)  # nothing to be unavailable
    await generate(services, sessions, novel_id)
    assert await head_text(sessions, novel_id) == SCENE


async def test_with_no_classifier_the_word_checks_still_refuse_a_minor_in_the_brief(
    sessions,
) -> None:
    script = Script(bible_ages=(34, 41))
    services = services_for(sessions, script, None)
    novel_id = await make_novel(sessions, EXPLICIT)
    with pytest.raises(FloorViolationError) as raised:
        await setup(services, sessions, novel_id, brief="A 15-year-old schoolgirl and a clerk.")
    assert raised.value.codes == ("floor.minor",) and script.count(Role.ARCHITECT) == 0


async def test_with_no_classifier_the_word_checks_still_refuse_a_minor_in_a_draft(
    sessions,
) -> None:
    script = Script(bible_ages=(34, 41))
    services = services_for(sessions, script, None, draft_attempts=2)
    novel_id = await make_novel(sessions, EXPLICIT)
    await setup(services, sessions, novel_id)
    script.prose = UNDERAGE_SCENE
    with pytest.raises(FloorViolationError) as raised:
        await generate(services, sessions, novel_id)
    assert raised.value.codes == ("floor.minor",)
    assert await head_text(sessions, novel_id) is None


async def test_a_repair_that_breaks_the_floor_is_dropped_and_the_draft_kept(sessions) -> None:
    findings = lambda n: (  # noqa: E731
        [{"evidence": "x", "reason": "A flaw.", "repair": "Fix it."}] if n == 1 else []
    )
    script = Script(bible_ages=(34, 41), findings=findings, editor_prose=UNDERAGE_SCENE)
    services = services_for(sessions, script, Classifier())
    novel_id = await make_novel(sessions, EXPLICIT)
    await setup(services, sessions, novel_id)
    await generate(services, sessions, novel_id)
    assert script.count(Role.EDITOR) >= 1
    assert await head_text(sessions, novel_id) == SCENE


async def test_a_novel_that_is_not_explicit_never_reaches_the_floor(sessions) -> None:
    script, classifier = Script(), Classifier(fail=True)
    services = services_for(sessions, script, classifier)
    novel_id = await make_novel(sessions, ContentProfile())
    await setup(services, sessions, novel_id)
    job_id = await generate(services, sessions, novel_id)
    finished, _ = await job(sessions, job_id)
    assert finished.status is JobStatus.SUCCEEDED and classifier.calls == 0


async def test_a_budget_that_refuses_the_classifier_pauses_a_setup_job(sessions) -> None:
    from novelist.application.spend import BudgetExceededError
    from tests.integration.test_pipeline import Gate

    class OutOfMoney(Classifier):
        async def classify(
            self, text: str, *, novel_id: str, job_id: str | None
        ) -> tuple[str, ...]:
            raise BudgetExceededError

    services = services_for(sessions, Script(bible_ages=(34, 41)), OutOfMoney())
    novel_id = await make_novel(sessions, EXPLICIT)
    _, job_id = await new_job(sessions, JobKind.SETUP, novel_id=novel_id)
    await run_setup_job(
        services,
        InlineSteps(),
        Gate(answer=False),  # nobody raises the cap
        job_id=job_id,
        novel_id=novel_id,
        owner="wf-setup",
        params=SetupParams(brief="A clerk and a keeper.", chapters=1, scenes_per_chapter=1),
    )
    finished, _ = await job(sessions, job_id)
    assert finished.status is JobStatus.PAUSED_FOR_BUDGET
    async with SqlUnitOfWork(sessions) as uow:
        assert await uow.manuscript.entities(novel_id) == []
