"""Reading, approving and rejecting repair proposals over HTTP."""

# ruff: noqa: F811 (the imported fixtures are used by name)
import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.domain.ids import new_id
from novelist.domain.repairs import RepairProposal
from tests.integration.test_api_jobs import client, recorder, token, world  # noqa: F401
from tests.integration.test_api_revise import seed

pytestmark = pytest.mark.integration

NEW_TEXT = "Mara walked. " * 20 + "She waved. " * 20


async def propose(sessions, world, ids) -> RepairProposal:
    novel_id = world["novel"]["id"]
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        head = await uow.manuscript.head_revision(branch.id, ids["scene"])
        assert head is not None
        proposal = RepairProposal(
            id=new_id(),
            novel_id=novel_id,
            scene_id=ids["scene"],
            base_revision_id=head.id,
            text=NEW_TEXT,
            unresolved=1,
        )
        assert await uow.repairs.propose(branch.id, proposal)
        await uow.commit()
    return proposal


def base(world) -> str:
    return f"/v1/novels/{world['novel']['id']}"


async def test_a_proposal_is_listed_shown_with_its_diff_and_approved_into_a_revision(
    client, world, sessions
) -> None:
    ids = await seed(sessions, world["novel"]["id"])
    proposal = await propose(sessions, world, ids)
    listed = (await client.get(f"{base(world)}/repairs", headers=world["viewer"])).json()
    assert [r["id"] for r in listed["items"]] == [proposal.id]
    assert listed["items"][0]["status"] == "proposed" and listed["items"][0]["unresolved"] == 1
    assert "text" not in listed["items"][0]
    only = await client.get(f"{base(world)}/repairs?status=approved", headers=world["viewer"])
    assert only.json()["items"] == []

    shown = (
        await client.get(f"{base(world)}/repairs/{proposal.id}", headers=world["viewer"])
    ).json()
    assert shown["text"] == NEW_TEXT and shown["changes"] and shown["words_added"] > 0

    approved = await client.post(
        f"{base(world)}/repairs/{proposal.id}/approve", headers=world["editor"]
    )
    assert approved.status_code == 200 and approved.json()["status"] == "approved"
    revision = approved.json()["published_revision_id"]
    scene = (
        await client.get(f"{base(world)}/scenes/{ids['scene']}", headers=world["viewer"])
    ).json()
    assert scene["revision_id"] == revision and scene["author"] == "model"
    again = await client.post(
        f"{base(world)}/repairs/{proposal.id}/approve", headers=world["editor"]
    )
    assert again.status_code == 409 and again.json()["code"] == "repair.not_proposed"


async def test_rejecting_leaves_the_scene_alone(client, world, sessions) -> None:
    ids = await seed(sessions, world["novel"]["id"])
    proposal = await propose(sessions, world, ids)
    before = (
        await client.get(f"{base(world)}/scenes/{ids['scene']}", headers=world["viewer"])
    ).json()
    rejected = await client.post(
        f"{base(world)}/repairs/{proposal.id}/reject", headers=world["editor"]
    )
    assert rejected.json()["status"] == "rejected"
    after = (
        await client.get(f"{base(world)}/scenes/{ids['scene']}", headers=world["viewer"])
    ).json()
    assert after["revision_id"] == before["revision_id"]
    twice = await client.post(
        f"{base(world)}/repairs/{proposal.id}/reject", headers=world["editor"]
    )
    assert twice.status_code == 409


async def test_a_repair_cannot_be_approved_once_the_scene_moved_on(client, world, sessions) -> None:
    ids = await seed(sessions, world["novel"]["id"])
    proposal = await propose(sessions, world, ids)
    written = await client.put(
        f"{base(world)}/scenes/{ids['scene']}/text",
        json={"text": "A person rewrote it. " * 30},
        headers=world["editor"] | {"If-Match": await _current_tag(client, world, ids)},
    )
    assert written.status_code == 200
    late = await client.post(
        f"{base(world)}/repairs/{proposal.id}/approve", headers=world["editor"]
    )
    assert late.status_code == 409 and late.json()["code"] == "repair.not_proposed"  # superseded


async def _current_tag(client, world, ids) -> str:
    response = await client.get(
        f"{base(world)}/scenes/{ids['scene']}/text", headers=world["viewer"]
    )
    return response.headers["etag"]


async def test_repairs_are_authorised_per_novel(client, world, sessions) -> None:
    ids = await seed(sessions, world["novel"]["id"])
    proposal = await propose(sessions, world, ids)
    url = f"{base(world)}/repairs/{proposal.id}"
    assert (await client.post(f"{url}/approve", headers=world["viewer"])).status_code == 403
    assert (await client.post(f"{url}/reject", headers=world["viewer"])).status_code == 403
    assert (await client.get(url, headers=world["stranger"])).status_code == 404
    assert (
        await client.get(f"{base(world)}/repairs", headers=world["stranger"])
    ).status_code == 404
    assert (
        await client.get(f"{url.replace(proposal.id, new_id())}", headers=world["viewer"])
    ).status_code == 404


async def test_the_repair_job_is_queued_for_an_editor(client, world, recorder) -> None:
    response = await client.post(f"{base(world)}/jobs/repair", json={}, headers=world["editor"])
    assert response.status_code == 202 and response.json()["kind"] == "repair"
    assert recorder.enqueued() == [response.json()["id"]]
    assert (
        await client.post(f"{base(world)}/jobs/repair", json={}, headers=world["viewer"])
    ).status_code == 403
