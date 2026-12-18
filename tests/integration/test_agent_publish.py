"""An outside agent's write: canon handled as the jobs do, guarded by the head and by the jobs."""

import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.application.ports import StaleRevisionError
from novelist.domain.canon import Assertion, EvidenceSpan
from novelist.domain.ids import new_id
from novelist.domain.jobs import JobKind
from novelist.domain.manuscript import Author, Entity, EntityKind
from novelist.domain.validation import Appearance, SceneDelta, validate_scene
from novelist.workflows.publish import (
    WritingJobActiveError,
    publish_agent_revision,
)
from tests.integration.test_pipeline import new_job
from tests.integration.test_revise import HUMAN, located, written_novel

pytestmark = pytest.mark.integration


async def publish(sessions, novel_id, branch, scene, *, base, text, claims, token_id=None):
    async with SqlUnitOfWork(sessions) as uow:
        novel = await uow.manuscript.get_novel(novel_id)
        assert novel is not None
        revision_id = new_id()
        assertions = [claims(revision_id)] if claims else []
        published = await publish_agent_revision(
            uow,
            novel=novel,
            scene=scene,
            branch_id=branch.id,
            base_revision_id=base,
            revision_id=revision_id,
            text=text,
            assertions=assertions,
            token_id=token_id or new_id(),
        )
        await uow.commit()
        return published


async def character(sessions, novel_id) -> str:
    async with SqlUnitOfWork(sessions) as uow:
        entities = await uow.manuscript.entities(novel_id)
    return next(e.id for e in entities if e.kind is EntityKind.CHARACTER)


def injury(subject: str, ordinal: int):
    def make(revision_id: str) -> Assertion:
        return Assertion(
            id=new_id(),
            subject=subject,
            predicate="injury",
            object_value="left_hand:bruised",
            valid_from=ordinal,
            evidence=(EvidenceSpan(revision_id=revision_id, start=0, end=10),),
        )

    return make


async def test_an_agent_edit_retracts_the_old_facts_and_records_the_new_ones(sessions) -> None:
    _, novel_id, branch, scene = await written_novel(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        head = await uow.manuscript.head_revision(branch.id, scene.id)
    before = [a for a in await located(sessions, novel_id, branch) if a.status.value == "active"]
    assert head is not None and before
    who = await character(sessions, novel_id)
    token = new_id()

    published = await publish(
        sessions, novel_id, branch, scene,
        base=head.id, text=HUMAN, claims=injury(who, scene.ordinal), token_id=token,
    )  # fmt: skip

    assert set(published.retracted) >= {a.id for a in before}
    assert len(published.added) == 1 and published.claims == 1
    async with SqlUnitOfWork(sessions) as uow:
        now = await uow.manuscript.head_revision(branch.id, scene.id)
        canon = await uow.canon.assertions(novel_id, branch.id)
    assert now is not None and now.id == published.revision_id and now.text == HUMAN
    assert now.parent_id == head.id and now.token_id == token and now.author is Author.MODEL
    gone = {a.id for a in before}
    assert all(a.status.value == "retracted" for a in canon if a.id in gone)
    new = next(a for a in canon if a.id == published.added[0])
    assert new.status.value == "active"
    assert all(s.revision_id == now.id for s in new.evidence)


async def test_a_stale_base_writes_nothing(sessions) -> None:
    _, novel_id, branch, scene = await written_novel(sessions)
    who = await character(sessions, novel_id)
    with pytest.raises(StaleRevisionError):
        await publish(
            sessions, novel_id, branch, scene,
            base=new_id(), text=HUMAN, claims=injury(who, scene.ordinal),
        )  # fmt: skip
    async with SqlUnitOfWork(sessions) as uow:
        head = await uow.manuscript.head_revision(branch.id, scene.id)
    assert head is not None and head.text != HUMAN


async def test_a_job_that_writes_blocks_the_agent_but_an_export_does_not(sessions) -> None:
    _, novel_id, branch, scene = await written_novel(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        head = await uow.manuscript.head_revision(branch.id, scene.id)
    assert head is not None
    await new_job(sessions, JobKind.EXPORT, novel_id=novel_id)
    first = await publish(sessions, novel_id, branch, scene, base=head.id, text=HUMAN, claims=None)
    await new_job(sessions, JobKind.GENERATE, novel_id=novel_id)
    with pytest.raises(WritingJobActiveError):
        await publish(
            sessions, novel_id, branch, scene, base=first.revision_id, text=HUMAN + " More.",
            claims=None,
        )  # fmt: skip


async def test_an_edit_also_retracts_a_fact_a_later_scene_closed(sessions) -> None:
    """Scene 1 puts Mara at the quay; scene 2 moves her, which closes the first fact at scene 2.
    Editing scene 1 replaces the words that established it, so the fact goes, whether or not it
    was closed since; keeping it would leave it beside the one the new text states."""
    _, novel_id, branch, first = await written_novel(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        scenes = await uow.manuscript.scenes(novel_id)
    second = next(s for s in scenes if s.ordinal > first.ordinal)
    who = await character(sessions, novel_id)
    async with SqlUnitOfWork(sessions) as uow:
        quay = next(
            e for e in await uow.manuscript.entities(novel_id) if e.kind is EntityKind.LOCATION
        )
        lamp = Entity(id=new_id(), novel_id=novel_id, kind=EntityKind.LOCATION, name="Lamp House")
        await uow.manuscript.add_entity(lamp)
        await uow.commit()

    def at(place_id: str, ordinal: int):
        def make(revision_id: str) -> Assertion:
            return Assertion(
                id=new_id(),
                subject=who,
                predicate="located_at",
                object_entity=place_id,
                valid_from=ordinal,
                evidence=(EvidenceSpan(revision_id=revision_id, start=0, end=10),),
            )

        return make

    async def head(scene):
        async with SqlUnitOfWork(sessions) as uow:
            found = await uow.manuscript.head_revision(branch.id, scene.id)
        assert found is not None
        return found.id

    quay, elsewhere = quay.id, lamp.id
    await publish(
        sessions,
        novel_id,
        branch,
        first,
        base=await head(first),
        text=HUMAN,
        claims=at(quay, first.ordinal),
    )
    await publish(
        sessions,
        novel_id,
        branch,
        second,
        base=await head(second),
        text=HUMAN + " Then.",
        claims=at(elsewhere, second.ordinal),
    )
    edited = await publish(
        sessions, novel_id, branch, first,
        base=await head(first), text=HUMAN + " Changed.", claims=at(quay, first.ordinal),
    )  # fmt: skip

    async with SqlUnitOfWork(sessions) as uow:
        canon = await uow.canon.assertions(novel_id, branch.id, predicate="located_at")
    mine = [a for a in canon if a.subject == who and a.object_entity == quay]
    active = [a for a in mine if a.status.value == "active"]
    assert len(active) == 1 and active[0].id == edited.added[0]
    assert all(a.status.value == "retracted" for a in mine if a.id != active[0].id)
    # The new fact holds only until the scene that moved her, so no scene sees two places.
    assert active[0].valid_to == second.ordinal
    delta = SceneDelta(ordinal=second.ordinal + 1, appearances=(Appearance(character=who),))
    assert not [v for v in validate_scene(canon, delta) if v.code.value.endswith("canon_conflict")]
