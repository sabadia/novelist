"""Author edits to canon and the revise job, over HTTP."""

# ruff: noqa: F811 (the imported fixtures are used by name)

import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.domain.canon import Asserted, Assertion, AssertionKind, EvidenceSpan, Origin
from novelist.domain.ids import new_id
from novelist.domain.manuscript import Entity, EntityKind, Scene, SceneRevision
from tests.integration.test_api_jobs import client, recorder, token, world  # noqa: F401

pytestmark = pytest.mark.integration


async def seed(sessions, novel_id: str, *, prose: bool = True) -> dict[str, str]:
    from novelist.domain.manuscript import Chapter

    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        mara = Entity(id=new_id(), novel_id=novel_id, kind=EntityKind.CHARACTER, name="Mara")
        harbor = Entity(id=new_id(), novel_id=novel_id, kind=EntityKind.LOCATION, name="Harbor")
        await uow.manuscript.add_entity(mara)
        await uow.manuscript.add_entity(harbor)
        chapter = Chapter(id=new_id(), novel_id=novel_id, ordinal=1, title="One")
        await uow.manuscript.add_chapter(chapter)
        scene = Scene(id=new_id(), novel_id=novel_id, chapter_id=chapter.id, ordinal=1, brief="b")
        await uow.manuscript.add_scene(scene)
        if prose:
            await uow.manuscript.add_revision(
                SceneRevision(
                    id=new_id(),
                    scene_id=scene.id,
                    branch_id=branch.id,
                    text="Mara walked. " * 40,
                    language="en",
                )
            )
        await uow.commit()
    return {"mara": mara.id, "harbor": harbor.id, "scene": scene.id}


def canon_url(w) -> str:
    return f"/v1/novels/{w['novel']['id']}/canon"


async def test_an_editor_states_closes_and_retracts_a_fact(client, world, sessions) -> None:
    ids = await seed(sessions, world["novel"]["id"])
    body = {
        "subject": ids["mara"],
        "predicate": "located_at",
        "object_entity": ids["harbor"],
        "valid_from": 1,
    }
    created = await client.post(canon_url(world), json=body, headers=world["editor"])
    assert created.status_code == 201
    fact = created.json()
    assert fact["origin"] == "author" and fact["status"] == "active" and fact["kind"] == "fact"
    assert created.headers["location"].endswith(f"/canon/{fact['id']}")
    assert (await client.get(created.headers["location"], headers=world["viewer"])).json()[
        "id"
    ] == fact["id"]

    closed = await client.post(
        f"{canon_url(world)}/{fact['id']}/close", json={"at": 3}, headers=world["editor"]
    )
    assert closed.status_code == 200 and closed.json()["valid_to"] == 3
    again = await client.post(
        f"{canon_url(world)}/{fact['id']}/close", json={"at": 9}, headers=world["editor"]
    )
    assert again.status_code == 422 and again.json()["code"] == "canon.invalid_close"

    gone = await client.delete(f"{canon_url(world)}/{fact['id']}", headers=world["editor"])
    assert gone.status_code == 204
    shown = await client.get(f"{canon_url(world)}/{fact['id']}", headers=world["viewer"])
    assert shown.json()["status"] == "retracted"
    twice = await client.delete(f"{canon_url(world)}/{fact['id']}", headers=world["editor"])
    assert twice.status_code == 422 and twice.json()["code"] == "canon.already_retracted"


async def test_canon_edits_are_validated_and_authorised(client, world, sessions) -> None:
    ids = await seed(sessions, world["novel"]["id"])
    good = {"subject": ids["mara"], "predicate": "located_at", "object_value": "the quay"}
    unknown = await client.post(
        canon_url(world), json=good | {"subject": new_id()}, headers=world["editor"]
    )
    assert unknown.status_code == 404 and unknown.json()["code"] == "canon.unknown_entity"
    for bad in (
        good | {"predicate": "Bad Predicate"},
        good | {"kind": "not-a-kind"},
    ):
        response = await client.post(canon_url(world), json=bad, headers=world["editor"])
        assert response.status_code == 422 and response.json()["code"] == "request.invalid"
    for incoherent in (
        good | {"object_entity": ids["harbor"]},  # two objects
        {"subject": ids["mara"], "predicate": "located_at"},  # no object
        good | {"valid_from": 5, "valid_to": 5},
    ):
        response = await client.post(canon_url(world), json=incoherent, headers=world["editor"])
        assert response.status_code == 409 and response.json()["code"] == "canon.invalid_assertion"
    assert AssertionKind.RULE.value == "rule"
    viewer = await client.post(canon_url(world), json=good, headers=world["viewer"])
    stranger = await client.post(canon_url(world), json=good, headers=world["stranger"])
    assert viewer.status_code == 403 and stranger.status_code == 404


async def test_revise_queues_a_job_for_a_scene_with_prose(
    client, world, sessions, recorder
) -> None:
    ids = await seed(sessions, world["novel"]["id"])
    url = f"/v1/novels/{world['novel']['id']}/scenes/{ids['scene']}/revise"
    response = await client.post(url, json={}, headers=world["editor"])
    assert response.status_code == 202 and response.json()["kind"] == "revise"
    assert recorder.enqueued() == [response.json()["id"]]
    async with SqlUnitOfWork(sessions) as uow:
        job = await uow.jobs.get(response.json()["id"])
    assert job.params == {"scene_id": ids["scene"]}
    busy = await client.post(url, json={}, headers=world["editor"])
    assert busy.status_code == 409 and busy.json()["code"] == "novel.has_active_jobs"


async def test_revise_refuses_a_scene_without_prose_or_from_another_novel(
    client,
    world,
    sessions,
) -> None:
    ids = await seed(sessions, world["novel"]["id"], prose=False)
    url = f"/v1/novels/{world['novel']['id']}/scenes/{ids['scene']}/revise"
    empty = await client.post(url, json={}, headers=world["editor"])
    assert empty.status_code == 404 and empty.json()["code"] == "manuscript.no_prose"
    elsewhere = f"/v1/novels/{world['other']['id']}/scenes/{ids['scene']}/revise"
    assert (await client.post(elsewhere, json={}, headers=world["owner"])).status_code == 404
    assert (await client.post(url, json={}, headers=world["viewer"])).status_code == 403


async def test_impact_lists_stale_scenes_flags_the_outline_and_can_be_dismissed(
    client, world, sessions
) -> None:
    from novelist.domain.impact import Reason, ReasonKind, StaleMark

    ids = await seed(sessions, world["novel"]["id"])
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(world["novel"]["id"])
        await uow.impact.mark(
            world["novel"]["id"],
            branch.id,
            [
                StaleMark(
                    id=new_id(),
                    scene_id=ids["scene"],
                    cause_scene_id=ids["scene"],
                    cause_revision_id=new_id(),
                    reasons=(
                        Reason(
                            kind=ReasonKind.CHANGED_FACT, entity_id=ids["mara"], predicate="injury"
                        ),
                    ),
                )
            ],
        )
        await uow.commit()
    base = f"/v1/novels/{world['novel']['id']}"
    impact = (await client.get(f"{base}/impact", headers=world["viewer"])).json()
    assert [s["scene_id"] for s in impact["scenes"]] == [ids["scene"]]
    assert impact["scenes"][0]["reasons"][0]["entity_name"] == "Mara"
    assert len(impact["chapters_with_stale_summaries"]) == 1
    outline = (await client.get(f"{base}/outline", headers=world["viewer"])).json()
    assert outline["chapters"][0]["summary_stale"] is True
    assert outline["chapters"][0]["scenes"][0]["stale"] is True
    shown = (await client.get(f"{base}/scenes/{ids['scene']}", headers=world["viewer"])).json()
    assert shown["stale"] is True

    forbidden = await client.delete(f"{base}/impact/{ids['scene']}", headers=world["viewer"])
    assert forbidden.status_code == 403
    assert (
        await client.delete(f"{base}/impact/{ids['scene']}", headers=world["editor"])
    ).status_code == 204
    again = await client.delete(f"{base}/impact/{ids['scene']}", headers=world["editor"])
    assert again.status_code == 404
    assert (await client.get(f"{base}/impact", headers=world["viewer"])).json()["scenes"] == []
    stranger = await client.get(f"{base}/impact", headers=world["stranger"])
    assert stranger.status_code == 404


async def test_one_fact_quotes_the_prose_it_was_read_from(client, world, sessions) -> None:
    ids = await seed(sessions, world["novel"]["id"], prose=False)
    n, editor = world["novel"]["id"], world["editor"]
    text = "মিরা বন্দরে পৌঁছাল।\n\nঘণ্টা বাজল।"
    written = await client.put(
        f"/v1/novels/{n}/scenes/{ids['scene']}/text",
        json={"text": text},
        headers=editor | {"If-Match": '"none"'},
    )
    assert written.status_code == 200
    quoted = "মিরা বন্দরে"
    fact = Assertion(
        id=new_id(),
        subject=ids["mara"],
        predicate="located_at",
        object_entity=ids["harbor"],
        valid_from=1,
        origin=Origin.EXTRACTED,
        evidence=(EvidenceSpan(revision_id=written.json()["id"], start=0, end=len(quoted)),),
    )
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(n)
        await uow.canon.append(n, branch.id, [Asserted(assertion=fact)])
        await uow.commit()

    one = (await client.get(f"{canon_url(world)}/{fact.id}", headers=world["viewer"])).json()
    cited = one["evidence"][0]
    assert cited["quote"] == quoted
    assert cited["scene_id"] == ids["scene"] and cited["scene_ordinal"] == 1

    listed = (await client.get(canon_url(world), headers=world["viewer"])).json()["items"]
    assert listed[0]["evidence"][0]["quote"] is None  # a search does not read the prose


async def test_evidence_that_points_nowhere_quotes_nothing(client, world, sessions) -> None:
    ids = await seed(sessions, world["novel"]["id"])
    fact = Assertion(
        id=new_id(),
        subject=ids["mara"],
        predicate="injury",
        object_value="right_hand:lost",
        valid_from=1,
        origin=Origin.EXTRACTED,
        evidence=(EvidenceSpan(revision_id=new_id(), start=0, end=4),),
    )
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(world["novel"]["id"])
        await uow.canon.append(world["novel"]["id"], branch.id, [Asserted(assertion=fact)])
        await uow.commit()
    one = (await client.get(f"{canon_url(world)}/{fact.id}", headers=world["viewer"])).json()
    cited = one["evidence"][0]
    assert cited["quote"] is None and cited["scene_id"] is None
