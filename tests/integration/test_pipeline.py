"""The setup and scene workflows against a real PostgreSQL with scripted models."""

import re

import pytest
from pydantic_ai.messages import ModelResponse, ToolCallPart

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.agents.runner import RoleRunner
from novelist.agents.telemetry import ModelOutputInvalidError
from novelist.application.ports import LeaseLostError
from novelist.application.routing import Role
from novelist.application.spend import BudgetExceededError
from novelist.domain.ids import new_id
from novelist.domain.jobs import Job, JobKind, JobStatus
from novelist.domain.manuscript import Novel
from novelist.workflows.generate import GenerateParams
from novelist.workflows.lifecycle import begin, run_generate_job, run_setup_job
from novelist.workflows.scene import DraftRejectedError, Refined, commit_scene, gather
from novelist.workflows.services import AutoApprove, InlineSteps, PipelineConfig, Services
from novelist.workflows.setup import SetupParams, SetupRejectedError
from tests.support.scripted import SCENE, Script

pytestmark = pytest.mark.integration


class Gate:
    def __init__(self, answer: bool = True, on_ask=None) -> None:
        self.answer, self.on_ask, self.asked = answer, on_ask, []

    async def approve(self, name: str) -> bool:
        self.asked.append(name)
        if self.on_ask:
            await self.on_ask(name)
        return self.answer


def services_for(sessions, script: Script, **config) -> Services:
    return Services(
        uow=lambda: SqlUnitOfWork(sessions),
        runner=RoleRunner(script.model_for),
        config=PipelineConfig(**config),
    )


async def new_job(sessions, kind: JobKind, language="en", novel_id: str | None = None):
    novel_id = novel_id or new_id()
    job_id = new_id()
    async with SqlUnitOfWork(sessions) as uow:
        if novel_id and await uow.manuscript.get_novel(novel_id) is None:
            await uow.manuscript.create_novel(Novel(id=novel_id, title="Tide", language=language))
        await uow.jobs.create(Job(id=job_id, novel_id=novel_id, kind=kind, status=JobStatus.QUEUED))
        await uow.commit()
    return novel_id, job_id


async def run_setup(sessions, script, **kw):
    services = services_for(sessions, script)
    novel_id, job_id = await new_job(sessions, JobKind.SETUP)
    await run_setup_job(
        services,
        InlineSteps(),
        kw.get("gates", AutoApprove()),
        job_id=job_id,
        novel_id=novel_id,
        owner="wf-setup",
        params=kw.get(
            "params", SetupParams(brief="A clerk and a keeper.", chapters=2, scenes_per_chapter=2)
        ),
    )
    return services, novel_id


async def run_generate(sessions, services, novel_id, *, gates=None, params=None):
    _, job_id = await new_job(sessions, JobKind.GENERATE, novel_id=novel_id)
    await run_generate_job(
        services,
        InlineSteps(),
        gates or AutoApprove(),
        job_id=job_id,
        novel_id=novel_id,
        owner="wf-gen",
        params=params or GenerateParams(),
    )
    return job_id


async def job(sessions, job_id):
    async with SqlUnitOfWork(sessions) as uow:
        return await uow.jobs.get(job_id), await uow.jobs.events(job_id, limit=500)


async def test_setup_creates_the_bible_entities_facts_and_outline(sessions) -> None:
    script = Script()
    services, novel_id = await run_setup(sessions, script)
    async with SqlUnitOfWork(sessions) as uow:
        novel = await uow.manuscript.get_novel(novel_id)
        entities = await uow.manuscript.entities(novel_id)
        branch = await uow.manuscript.main_branch(novel_id)
        facts = await uow.canon.assertions(novel_id, branch.id)
        chapters = await uow.manuscript.chapters(novel_id)
        scenes = await uow.manuscript.scenes(novel_id)
    assert novel is not None and novel.style_guide == "Plain and quiet."
    assert {e.name for e in entities} == {"Mara", "Keeper", "Harbor"}
    keeper = next(e.id for e in entities if e.name == "Keeper")
    by_predicate = {a.predicate: a for a in facts}
    assert (
        by_predicate["injury"].object == "right_hand:lost"
        and by_predicate["injury"].subject == keeper
    )
    assert by_predicate["secret"].known_to == (keeper,)  # a secret only its holder knows
    assert [c.title for c in chapters] == ["Chapter 1", "Chapter 2"]
    assert [s.ordinal for s in scenes] == [1, 2, 3, 4]  # canon at N is read as of N-1
    assert services is not None


async def test_setup_gate_pauses_the_job_for_approval_and_a_rejection_cancels_it(sessions) -> None:
    seen: list[JobStatus] = []
    job_ids: list[str] = []

    async def peek(_name: str) -> None:
        async with SqlUnitOfWork(sessions) as uow:
            seen.append((await uow.jobs.get(job_ids[0])).status)

    script = Script()
    services = services_for(sessions, script)
    novel_id, job_id = await new_job(sessions, JobKind.SETUP)
    job_ids.append(job_id)
    with pytest.raises(SetupRejectedError):
        await run_setup_job(
            services,
            InlineSteps(),
            Gate(False, peek),
            job_id=job_id,
            novel_id=novel_id,
            owner="wf",
            params=SetupParams(brief="x", gate_bible=True),
        )
    assert seen == [JobStatus.WAITING_FOR_APPROVAL]
    finished, _ = await job(sessions, job_id)
    assert finished.status is JobStatus.CANCELLED
    assert script.count(Role.OUTLINER) == 0


async def test_generate_writes_every_scene_with_evidence_summaries_and_a_clean_log(
    sessions,
) -> None:
    script = Script()
    services, novel_id = await run_setup(sessions, script)
    job_id = await run_generate(sessions, services, novel_id)
    finished, events = await job(sessions, job_id)
    assert finished.status is JobStatus.SUCCEEDED
    assert [e.type for e in events].count("scene.committed") == 4
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        scenes = await uow.manuscript.scenes(novel_id)
        heads = [await uow.manuscript.head_revision(branch.id, s.id) for s in scenes]
        assertions = await uow.canon.assertions(novel_id, branch.id, predicate="located_at")
        chapters = await uow.manuscript.chapters(novel_id)
    assert all(h is not None and h.job_id == job_id and h.text == SCENE for h in heads)
    # Each extracted fact cites the exact span of its revision.
    revisions = {h.id: h for h in heads if h}
    for a in assertions:
        span = a.evidence[0]
        assert revisions[span.revision_id].text[span.start : span.end].startswith("Mara walked")
    assert [c.summary for c in chapters] == ["Mara met the Keeper."] * 2
    assert all(len(str(e.data)) < 300 for e in events)  # metadata only


async def test_a_scene_is_repaired_once_then_committed_clean(sessions) -> None:
    script = Script(
        findings=lambda n: (
            [{"evidence": "x", "reason": "A flaw.", "repair": "Fix it."}] if n == 1 else []
        )
    )
    services, novel_id = await run_setup(sessions, script)
    job_id = await run_generate(sessions, services, novel_id, params=GenerateParams(chapters=(1,)))
    _, events = await job(sessions, job_id)
    committed = [e for e in events if e.type == "scene.committed"]
    assert committed[0].data["repairs"] == 1 and committed[0].data["unresolved"] == 0
    assert script.count(Role.EDITOR) == 1
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        first = (await uow.manuscript.scenes(novel_id))[0]
        head = await uow.manuscript.head_revision(branch.id, first.id)
    assert head is not None and head.text == script.editor_prose


async def test_unresolved_findings_are_committed_then_the_editor_pass_revises_them(
    sessions,
) -> None:
    always = lambda _n: [{"evidence": "x", "reason": "Still wrong.", "repair": "Fix."}]  # noqa: E731
    script = Script(findings=always)
    services = services_for(sessions, script, max_repairs=1)
    novel_id, setup_job = await new_job(sessions, JobKind.SETUP)
    await run_setup_job(
        services,
        InlineSteps(),
        AutoApprove(),
        job_id=setup_job,
        novel_id=novel_id,
        owner="s",
        params=SetupParams(brief="x", chapters=1, scenes_per_chapter=1),
    )
    job_id = await run_generate(sessions, services, novel_id)
    _, events = await job(sessions, job_id)
    types = [e.type for e in events]
    # The scripted outline always has two chapters of two scenes; every scene stays unresolved.
    assert types.count("scene.committed") == 4 and types.count("scene.edited") == 4
    assert next(e for e in events if e.type == "scene.committed").data["unresolved"] == 1
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        scene = (await uow.manuscript.scenes(novel_id))[0]
        head = await uow.manuscript.head_revision(branch.id, scene.id)
        located = await uow.canon.assertions(novel_id, branch.id, predicate="located_at")
    assert head is not None and head.step == 1 and head.parent_id is not None
    # The edit replaced what the first text established: one live fact, from the new revision.
    live = [a for a in located if a.status.value == "active" and a.valid_to is None]
    assert [a.evidence[0].revision_id for a in live] == [head.id]


async def test_a_notice_instead_of_a_scene_fails_the_job_and_saves_nothing(sessions) -> None:
    notice = "Gemini 3.5 Flash is no longer available. Please switch to Gemini 3.7 Flash. " * 30
    script = Script(prose=notice)
    services, novel_id = await run_setup(sessions, script)
    _, job_id = await new_job(sessions, JobKind.GENERATE, novel_id=novel_id)
    with pytest.raises(DraftRejectedError):
        await run_generate_job(
            services,
            InlineSteps(),
            AutoApprove(),
            job_id=job_id,
            novel_id=novel_id,
            owner="g",
            params=GenerateParams(),
        )
    finished, _ = await job(sessions, job_id)
    assert finished.status is JobStatus.FAILED and finished.error_code == "draft.rejected"
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        scenes = await uow.manuscript.scenes(novel_id)
        assert await uow.manuscript.head_revision(branch.id, scenes[0].id) is None


async def test_a_stale_lease_cannot_publish_a_scene(sessions) -> None:
    script = Script()
    services, novel_id = await run_setup(sessions, script)
    _, job_id = await new_job(sessions, JobKind.GENERATE, novel_id=novel_id)
    old = await begin(services, job_id, "wf-1")
    await begin(services, job_id, "wf-1")  # the workflow restarted: a newer fence now exists
    async with SqlUnitOfWork(sessions) as uow:
        scene = (await uow.manuscript.scenes(novel_id))[0]
    inputs = await gather(services, novel_id, scene.id)
    with pytest.raises(LeaseLostError):
        await commit_scene(
            services,
            job_id=job_id,
            lease=old,
            inputs=inputs,
            revision_id=new_id(),
            refined=Refined(text=SCENE, assertions=(), repairs=0, unresolved=0, dropped=0),
        )
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        assert await uow.manuscript.head_revision(branch.id, scene.id) is None


async def test_cancelling_stops_the_next_scene_and_is_not_a_failure(sessions) -> None:
    script = Script()
    services, novel_id = await run_setup(sessions, script)
    _, job_id = await new_job(sessions, JobKind.GENERATE, novel_id=novel_id)

    async def cancel_during_second_draft(n: int) -> None:
        if n == 2:
            async with SqlUnitOfWork(sessions) as uow:
                await uow.jobs.transition(job_id, JobStatus.CANCELLED)
                await uow.commit()

    script.on_draft = cancel_during_second_draft
    await run_generate_job(
        services,
        InlineSteps(),
        AutoApprove(),
        job_id=job_id,
        novel_id=novel_id,
        owner="g",
        params=GenerateParams(),
    )
    finished, events = await job(sessions, job_id)
    assert finished.status is JobStatus.CANCELLED
    assert [e.type for e in events].count("scene.committed") <= 2
    assert finished.error_code is None


async def test_a_budget_pause_waits_for_a_person_then_resumes_the_same_scene(sessions) -> None:
    from decimal import Decimal

    from sqlalchemy import text

    from novelist.adapters.db.usage import UsageLedger
    from novelist.adapters.metered_model import MeteredModel
    from novelist.adapters.model_registry import ModelRates, ModelSpec, Provider
    from novelist.adapters.pricing import PriceBook

    script = Script()
    spec = ModelSpec(
        Provider.OPENAI_COMPATIBLE,
        "m",
        base_url="https://gw.test/v1",
        rates=ModelRates(Decimal(1), Decimal(1)),
    )
    ledger = UsageLedger(sessions)

    def metered(role: Role, language: str):
        return MeteredModel(
            script.model_for(role, language), spec, ledger, None, None, role.value, PriceBook()
        )

    services = Services(
        uow=lambda: SqlUnitOfWork(sessions), runner=RoleRunner(metered), config=PipelineConfig()
    )
    setup = Services(uow=services.uow, runner=RoleRunner(script.model_for), config=PipelineConfig())
    novel_id, setup_job = await new_job(sessions, JobKind.SETUP)
    await run_setup_job(
        setup,
        InlineSteps(),
        AutoApprove(),
        job_id=setup_job,
        novel_id=novel_id,
        owner="s",
        params=SetupParams(brief="x"),
    )
    _, job_id = await new_job(sessions, JobKind.GENERATE, novel_id=novel_id)

    async def set_budget(value: str) -> None:
        async with sessions.begin() as session:
            await session.execute(
                text("update jobs set usd_budget = :v where id = :i"), {"v": value, "i": job_id}
            )

    await set_budget("0.000001")

    async def raise_the_budget(name: str) -> None:
        assert name == "budget"
        async with SqlUnitOfWork(sessions) as uow:
            assert (await uow.jobs.get(job_id)).status is JobStatus.PAUSED_FOR_BUDGET
        await set_budget("5")

    gate = Gate(True, raise_the_budget)
    await run_generate_job(
        services,
        InlineSteps(),
        gate,
        job_id=job_id,
        novel_id=novel_id,
        owner="g",
        params=GenerateParams(chapters=(1,)),
    )
    finished, events = await job(sessions, job_id)
    assert gate.asked == ["budget"] and finished.status is JobStatus.SUCCEEDED
    assert [e.type for e in events].count("scene.committed") == 2
    async with sessions() as session:
        rows = (
            await session.execute(
                text("select count(*) from usage_entries where job_id = :i"), {"i": job_id}
            )
        ).scalar()
    assert rows and rows > 0


def metered_services(sessions, script):
    from decimal import Decimal

    from novelist.adapters.db.usage import UsageLedger
    from novelist.adapters.metered_model import MeteredModel
    from novelist.adapters.model_registry import ModelRates, ModelSpec, Provider
    from novelist.adapters.pricing import PriceBook

    spec = ModelSpec(
        Provider.OPENAI_COMPATIBLE,
        "m",
        base_url="https://gw.test/v1",
        rates=ModelRates(Decimal(1), Decimal(1)),
    )
    ledger = UsageLedger(sessions)

    def metered(role: Role, language: str):
        return MeteredModel(
            script.model_for(role, language), spec, ledger, None, None, role.value, PriceBook()
        )

    return Services(
        uow=lambda: SqlUnitOfWork(sessions), runner=RoleRunner(metered), config=PipelineConfig()
    )


async def cap_job(sessions, job_id: str, value: str) -> None:
    from sqlalchemy import text

    async with sessions.begin() as session:
        await session.execute(
            text("update jobs set usd_budget = :v where id = :i"), {"v": value, "i": job_id}
        )


async def test_setup_waits_out_a_budget_pause_and_then_finishes(sessions) -> None:
    script = Script()
    services = metered_services(sessions, script)
    novel_id, job_id = await new_job(sessions, JobKind.SETUP)
    await cap_job(sessions, job_id, "0.000001")

    async def raise_the_cap(_name: str) -> None:
        await cap_job(sessions, job_id, "5")

    gate = Gate(True, raise_the_cap)
    await run_setup_job(
        services,
        InlineSteps(),
        gate,
        job_id=job_id,
        novel_id=novel_id,
        owner="s",
        params=SetupParams(brief="x"),
    )
    finished, _ = await job(sessions, job_id)
    assert gate.asked == ["budget"] and finished.status is JobStatus.SUCCEEDED
    assert script.count(Role.ARCHITECT) == 1  # the refused call never reached the model


async def test_declining_the_budget_pause_leaves_the_job_paused_not_failed(sessions) -> None:
    services = metered_services(sessions, Script())
    novel_id, job_id = await new_job(sessions, JobKind.SETUP)
    await cap_job(sessions, job_id, "0.000001")
    await run_setup_job(
        services,
        InlineSteps(),
        Gate(False),
        job_id=job_id,
        novel_id=novel_id,
        owner="s",
        params=SetupParams(brief="x"),
    )
    finished, _ = await job(sessions, job_id)
    assert finished.status is JobStatus.PAUSED_FOR_BUDGET and finished.error_code is None


async def test_a_second_setup_job_does_not_pay_for_work_the_first_finished(sessions) -> None:
    script = Script()
    services, novel_id = await run_setup(sessions, script)
    _, again = await new_job(sessions, JobKind.SETUP, novel_id=novel_id)
    await run_setup_job(
        services,
        InlineSteps(),
        AutoApprove(),
        job_id=again,
        novel_id=novel_id,
        owner="s2",
        params=SetupParams(brief="x"),
    )
    finished, _ = await job(sessions, again)
    assert finished.status is JobStatus.SUCCEEDED
    assert (script.count(Role.ARCHITECT), script.count(Role.OUTLINER)) == (1, 1)


async def test_no_prose_reaches_any_span_across_a_whole_run(sessions, capfire) -> None:
    """Setup and every scene run through scripted models with the telemetry exporter on. The scene
    text, the plan, the bible and the brief are all planted as canaries and must appear nowhere."""
    import json

    from novelist.adapters.telemetry import instrument_libraries
    from tests.support.scripted import SENTENCE

    instrument_libraries()  # the same switches the worker sets: Pydantic AI, asyncpg, HTTP
    script = Script()
    services, novel_id = await run_setup(
        sessions, script, params=SetupParams(brief="BRIEF_CANARY_7741 a ferry clerk.")
    )
    await run_generate(sessions, services, novel_id, params=GenerateParams(chapters=(1,)))
    spans = capfire.exporter.exported_spans_as_dict()
    dump = json.dumps(spans, default=str)
    names = {s["name"] for s in spans}
    assert {"scene.write", "job.generate", "job.setup"} <= names  # the exporter really saw the run
    assert not names & {"SELECT", "INSERT", "UPDATE", "BEGIN;", "COMMIT;", "ROLLBACK;"}  # quiet
    for canary in (SENTENCE, "BRIEF_CANARY_7741", "Plain and quiet.", "Learn something"):
        assert canary not in dump, canary


HAND_SCENE = SCENE.replace(
    "The keeper watched the water and said nothing.",
    "The Keeper's right hand rested in her lap.",
    1,
)


async def test_the_validator_is_told_to_check_every_sentence_about_an_injured_part(
    sessions,
) -> None:
    script = Script(
        prose=HAND_SCENE,
        bible_extra_facts=[{"subject": "Harbor", "predicate": "lamp", "value": "extinguished"}],
    )
    services, novel_id = await run_setup(sessions, script)
    await run_generate(sessions, services, novel_id, params=GenerateParams(chapters=(1,)))
    # Scene 1 has the Keeper on stage; scene 2 does not.
    extractor = script.all_prompts["extractor"][0]
    validator, focused = script.all_prompts["validator"][0], script.all_prompts["validator"][1]
    # The extractor is told which parts are out of action, so it can report them as used.
    assert "right_hand, lost" in extractor
    # The injury is a hard constraint of the open-ended check, and the sentence that names the part
    # gets its own narrow question.
    assert "Hard constraints" in validator and "Keeper injury right_hand:lost" in validator
    assert "Keeper (right_hand, lost): The Keeper's right hand rested in her lap." in focused
    # A place named in the text brings its facts to the validator, though it is not a character.
    assert "Harbor lamp extinguished" in validator


async def test_a_scene_that_never_names_the_part_adds_no_mention_block(sessions) -> None:
    script = Script()
    services, novel_id = await run_setup(sessions, script)
    await run_generate(sessions, services, novel_id, params=GenerateParams(chapters=(1,)))
    prompts_seen = script.all_prompts["validator"]
    assert len(prompts_seen) == 2  # one open-ended check per scene, and no narrow question
    assert all("body part out of action" not in p for p in prompts_seen)
    assert "Hard constraints" in prompts_seen[0]  # the constraints are always stated


async def test_a_finding_about_the_hand_is_repaired_by_the_editor(sessions) -> None:
    def findings(n: int) -> list[dict[str, str]]:
        if n != 2:  # call 1 is the open-ended check; call 2 is the narrow injury question
            return []
        return [
            {
                "evidence": "The Keeper's right hand rested in her lap.",
                "reason": "The Keeper lost her right hand.",
                "repair": "Put the left hand in her lap.",
            }
        ]

    script = Script(
        prose=HAND_SCENE,
        findings=findings,
        editor_prose=HAND_SCENE.replace("right hand", "left hand"),
    )
    services, novel_id = await run_setup(sessions, script)
    job_id = await run_generate(sessions, services, novel_id, params=GenerateParams(chapters=(1,)))
    _, events = await job(sessions, job_id)
    committed = [e for e in events if e.type == "scene.committed"]
    assert committed[0].data["repairs"] == 1 and committed[0].data["unresolved"] == 0


class BrokenExtractor(Script):
    """An extractor whose answers never match the schema, as a weak economy model's did."""

    async def respond(self, role, messages, info):
        if role is Role.EXTRACTOR:
            self.calls[role.value] = self.calls.get(role.value, 0) + 1
            return ModelResponse(parts=[ToolCallPart(info.output_tools[0].name, {"delta": "no"})])
        return await super().respond(role, messages, info)


async def test_a_model_that_cannot_fill_the_schema_fails_the_job_with_a_stable_code(
    sessions,
) -> None:
    script = BrokenExtractor()
    services, novel_id = await run_setup(sessions, script)
    _, job_id = await new_job(sessions, JobKind.GENERATE, novel_id=novel_id)
    with pytest.raises(ModelOutputInvalidError):
        await run_generate_job(
            services,
            InlineSteps(),
            AutoApprove(),
            job_id=job_id,
            novel_id=novel_id,
            owner="g",
            params=GenerateParams(chapters=(1,)),
        )
    finished, _ = await job(sessions, job_id)
    assert finished.status is JobStatus.FAILED
    assert finished.error_code == "llm.output_invalid"  # not internal.error
    assert script.count(Role.EXTRACTOR) == 4  # one attempt and three retries, then stop


async def test_a_generate_job_that_cannot_afford_a_scene_pauses_and_resumes_when_funded(
    sessions,
) -> None:
    _, novel_id = await run_setup(sessions, Script())
    script = Script()
    services = metered_services(sessions, script)
    _, job_id = await new_job(sessions, JobKind.GENERATE, novel_id=novel_id)
    await cap_job(sessions, job_id, "0.000001")

    async def raise_the_cap(_name: str) -> None:
        await cap_job(sessions, job_id, "5")

    gate = Gate(True, raise_the_cap)
    await run_generate_job(
        services,
        InlineSteps(),
        gate,
        job_id=job_id,
        novel_id=novel_id,
        owner="g",
        params=GenerateParams(chapters=(1,)),
    )
    finished, events = await job(sessions, job_id)
    assert gate.asked == ["budget"] and finished.status is JobStatus.SUCCEEDED
    assert [e.type for e in events].count("scene.committed") == 2  # both scenes were written


async def test_a_declined_budget_pause_leaves_a_generate_job_paused_not_succeeded(
    sessions,
) -> None:
    _, novel_id = await run_setup(sessions, Script())
    services = metered_services(sessions, Script())
    _, job_id = await new_job(sessions, JobKind.GENERATE, novel_id=novel_id)
    await cap_job(sessions, job_id, "0.000001")
    await run_generate_job(
        services,
        InlineSteps(),
        Gate(False),
        job_id=job_id,
        novel_id=novel_id,
        owner="g",
        params=GenerateParams(chapters=(1,)),
    )
    finished, events = await job(sessions, job_id)
    assert finished.status is JobStatus.PAUSED_FOR_BUDGET and finished.error_code is None
    assert "scene.committed" not in [e.type for e in events]  # and nothing was claimed as done


class RefusesOnce(Script):
    """A summarizer whose first request is refused, as when a restart replays a refusal that the
    ledger already recorded: the ledger is not asked again and does not pause the job."""

    async def respond(self, role, messages, info):
        if role is Role.SUMMARIZER and not self.calls.get("refused"):
            self.calls["refused"] = 1
            raise BudgetExceededError()
        return await super().respond(role, messages, info)


async def test_a_refusal_the_ledger_did_not_pause_still_pauses_the_job_and_waits(
    sessions,
) -> None:
    script = RefusesOnce()
    services, novel_id = await run_setup(sessions, script)
    gate = Gate(True)
    job_id = await run_generate(
        sessions, services, novel_id, gates=gate, params=GenerateParams(chapters=(1,))
    )
    finished, events = await job(sessions, job_id)
    assert gate.asked == ["budget"]  # the summary stage waited for a person
    assert finished.status is JobStatus.SUCCEEDED
    statuses = [e.data["to"] for e in events if e.type == "status"]
    assert statuses == ["running", "paused_for_budget", "running", "succeeded"]
    async with SqlUnitOfWork(sessions) as uow:
        assert all(c.summary for c in await uow.manuscript.chapters(novel_id) if c.ordinal == 1)


async def test_a_job_recovered_while_paused_keeps_its_status_until_someone_answers(
    sessions,
) -> None:
    _, novel_id = await run_setup(sessions, Script())
    services = services_for(sessions, Script())
    _, job_id = await new_job(sessions, JobKind.GENERATE, novel_id=novel_id)
    await begin(services, job_id, "wf-1")
    async with SqlUnitOfWork(sessions) as uow:
        await uow.jobs.transition(job_id, JobStatus.PAUSED_FOR_BUDGET)
        await uow.commit()
    await begin(services, job_id, "wf-1")  # the replacement worker replays the workflow's start
    finished, _ = await job(sessions, job_id)
    assert finished.status is JobStatus.PAUSED_FOR_BUDGET


class MovesToAnotherPlace(Script):
    """An extractor that always puts the scene somewhere other than where canon last put Mara."""

    async def respond(self, role, messages, info):
        response = await super().respond(role, messages, info)
        if role is Role.EXTRACTOR:
            text = "\n".join(str(getattr(p, "content", "")) for m in messages for p in m.parts)
            ids = dict(re.findall(r"^([0-9a-f-]{36}): (\w+)$", text, flags=re.M))
            elsewhere = next(i for i, name in ids.items() if name == "Keeper")
            part = response.parts[0]
            assert isinstance(part, ToolCallPart) and isinstance(part.args, dict)
            part.args["delta"]["location"] = elsewhere
        return response


async def test_a_change_of_place_between_scenes_is_noted_but_never_sent_to_repair(
    sessions,
) -> None:
    script = MovesToAnotherPlace()
    services, novel_id = await run_setup(sessions, script)
    job_id = await run_generate(sessions, services, novel_id, params=GenerateParams(chapters=(1,)))
    finished, events = await job(sessions, job_id)
    second = [e for e in events if e.type == "scene.committed"][1].data
    assert finished.status is JobStatus.SUCCEEDED
    assert second["advisory"] == 1  # canon put Mara at the harbor; the scene is elsewhere
    assert second["repairs"] == 0 and second["unresolved"] == 0  # and the editor was not paid
    assert script.count(Role.EDITOR) == 0


class ReportsALeak(Script):
    """An extractor that reads Mara as acting on the Keeper's secret in every scene."""

    async def respond(self, role, messages, info):
        response = await super().respond(role, messages, info)
        if role is Role.EXTRACTOR:
            text = "\n".join(str(getattr(p, "content", "")) for m in messages for p in m.parts)
            ids = {n: i for i, n in re.findall(r"^([0-9a-f-]{36}): (\w+)$", text, flags=re.M)}
            secret = re.search(r"^([0-9a-f-]{36}): Keeper secret", text, flags=re.M)
            part = response.parts[0]
            assert isinstance(part, ToolCallPart) and isinstance(part.args, dict)
            if secret and "Mara" in ids:
                part.args["delta"]["disclosures"] = [
                    {
                        "character": ids["Mara"],
                        "assertion_id": secret.group(1),
                        "learned_here": False,
                    }
                ]
        return response


async def test_a_suspected_leak_the_validator_does_not_confirm_is_noted_not_repaired(
    sessions,
) -> None:
    script = ReportsALeak()
    services, novel_id = await run_setup(sessions, script)
    job_id = await run_generate(sessions, services, novel_id, params=GenerateParams(chapters=(1,)))
    _, events = await job(sessions, job_id)
    first = next(e for e in events if e.type == "scene.committed").data
    assert first["advisory"] == 1 and first["repairs"] == 0 and first["unresolved"] == 0
    assert script.count(Role.EDITOR) == 0
    assert any("does not know that" in p for p in script.all_prompts["validator"])  # it was asked


async def test_a_suspected_leak_the_validator_confirms_is_repaired(sessions) -> None:
    def findings(n: int) -> list[dict[str, str]]:
        if n != 2:  # call 1 is the open-ended check, call 2 is the narrow leak question
            return []
        return [
            {
                "evidence": "Mara said who wrote it.",
                "reason": "Mara cannot know the secret.",
                "repair": "Have her ask instead.",
            }
        ]

    script = ReportsALeak(findings=findings)
    services, novel_id = await run_setup(sessions, script)
    job_id = await run_generate(sessions, services, novel_id, params=GenerateParams(chapters=(1,)))
    _, events = await job(sessions, job_id)
    first = next(e for e in events if e.type == "scene.committed").data
    assert first["repairs"] == 1  # the confirmed leak went to the editor
    assert script.count(Role.EDITOR) >= 1


class ReportsTheLostHandAsUsed(Script):
    """An extractor that reads a mention of the loss ('the sleeve where her hand was') as use."""

    async def respond(self, role, messages, info):
        response = await super().respond(role, messages, info)
        if role is Role.EXTRACTOR:
            text = "\n".join(str(getattr(p, "content", "")) for m in messages for p in m.parts)
            ids = {n: i for i, n in re.findall(r"^([0-9a-f-]{36}): (\w+)$", text, flags=re.M)}
            part = response.parts[0]
            assert isinstance(part, ToolCallPart) and isinstance(part.args, dict)
            if "Keeper" in ids:
                part.args["delta"]["uses"] = [{"character": ids["Keeper"], "uses": "right_hand"}]
        return response


async def test_an_injury_use_the_validator_does_not_confirm_is_noted_not_repaired(
    sessions,
) -> None:
    script = ReportsTheLostHandAsUsed()
    services, novel_id = await run_setup(sessions, script)
    job_id = await run_generate(sessions, services, novel_id, params=GenerateParams(chapters=(1,)))
    _, events = await job(sessions, job_id)
    first = next(e for e in events if e.type == "scene.committed").data
    assert first["advisory"] == 1 and first["repairs"] == 0 and first["unresolved"] == 0
    assert script.count(Role.EDITOR) == 0
    assert any("suspected of Keeper using it" in p for p in script.all_prompts["validator"])


async def test_an_injury_use_the_validator_confirms_is_repaired(sessions) -> None:
    def findings(n: int) -> list[dict[str, object]]:
        if n != 2:  # call 1 is the open-ended check, call 2 the question about the suspicion
            return []
        return [{"evidence": "x", "reason": "The Keeper has no right hand.", "repair": "Use left."}]

    script = ReportsTheLostHandAsUsed(findings=findings)
    services, novel_id = await run_setup(sessions, script)
    job_id = await run_generate(sessions, services, novel_id, params=GenerateParams(chapters=(1,)))
    _, events = await job(sessions, job_id)
    assert next(e for e in events if e.type == "scene.committed").data["repairs"] == 1


async def test_a_finding_that_says_it_agrees_with_canon_costs_no_repair(sessions) -> None:
    def findings(n: int) -> list[dict[str, object]]:
        return [
            {
                "evidence": "The sleeve was pinned.",
                "reason": "This confirms the injury, consistent with canon.",
                "repair": "None needed.",
                "contradicts": False,
            }
        ]

    script = Script(findings=findings)
    services, novel_id = await run_setup(sessions, script)
    job_id = await run_generate(sessions, services, novel_id, params=GenerateParams(chapters=(1,)))
    _, events = await job(sessions, job_id)
    first = next(e for e in events if e.type == "scene.committed").data
    assert first["repairs"] == 0 and first["unresolved"] == 0 and script.count(Role.EDITOR) == 0


DEAD_KEEPER = [{"subject": "Keeper", "predicate": "status", "value": "dead"}]


class ReportsTheDeadKeeperOnStage(Script):
    """An extractor that reads a remembered, dead Keeper (an empty chair) as present."""

    async def respond(self, role, messages, info):
        response = await super().respond(role, messages, info)
        if role is Role.EXTRACTOR:
            text = "\n".join(str(getattr(p, "content", "")) for m in messages for p in m.parts)
            ids = {n: i for i, n in re.findall(r"^([0-9a-f-]{36}): (\w+)$", text, flags=re.M)}
            part = response.parts[0]
            assert isinstance(part, ToolCallPart) and isinstance(part.args, dict)
            if "Keeper" in ids:
                part.args["delta"]["appearances"].append(
                    {"character": ids["Keeper"], "present": True}
                )
        return response


async def test_a_dead_character_the_validator_finds_only_remembered_is_noted_not_repaired(
    sessions,
) -> None:
    script = ReportsTheDeadKeeperOnStage(bible_extra_facts=DEAD_KEEPER)
    services, novel_id = await run_setup(sessions, script)
    job_id = await run_generate(sessions, services, novel_id, params=GenerateParams(chapters=(1,)))
    _, events = await job(sessions, job_id)
    first = next(e for e in events if e.type == "scene.committed").data
    assert first["advisory"] == 1 and first["repairs"] == 0 and first["unresolved"] == 0
    assert script.count(Role.EDITOR) == 0
    assert any("Keeper is dead" in p for p in script.all_prompts["validator"])  # it was asked


async def test_a_dead_character_the_validator_confirms_on_stage_is_repaired(sessions) -> None:
    def findings(n: int) -> list[dict[str, str]]:
        if n != 2:  # call 1 is the open-ended check, call 2 the question about the suspicion
            return []
        return [{"evidence": "x", "reason": "The Keeper is dead.", "repair": "Remember him."}]

    script = ReportsTheDeadKeeperOnStage(bible_extra_facts=DEAD_KEEPER, findings=findings)
    services, novel_id = await run_setup(sessions, script)
    job_id = await run_generate(sessions, services, novel_id, params=GenerateParams(chapters=(1,)))
    _, events = await job(sessions, job_id)
    assert next(e for e in events if e.type == "scene.committed").data["repairs"] == 1
