"""Branches over HTTP: fork, read on a branch, change a branch without touching main."""

# ruff: noqa: F811 (the imported fixtures are used by name)
import pytest

from tests.integration.test_api_jobs import client, recorder, token, world  # noqa: F401
from tests.integration.test_api_revise import seed

pytestmark = pytest.mark.integration


def base(world) -> str:
    return f"/v1/novels/{world['novel']['id']}"


async def test_fork_lists_and_shows_a_branch(client, world, sessions) -> None:
    await seed(sessions, world["novel"]["id"])
    made = await client.post(
        f"{base(world)}/branches", json={"name": "what-if", "at_scene": 1}, headers=world["editor"]
    )
    assert made.status_code == 201
    view = made.json()
    assert view["name"] == "what-if" and view["parent"] == "main" and view["forked_at_scene"] == 1
    assert view["scenes_with_prose"] == 1
    assert made.headers["location"].endswith("/branches/what-if")
    listed = (await client.get(f"{base(world)}/branches", headers=world["viewer"])).json()
    assert [b["name"] for b in listed["items"]] == ["main", "what-if"]
    shown = await client.get(f"{base(world)}/branches/what-if", headers=world["viewer"])
    assert shown.json()["id"] == view["id"]


async def test_fork_refuses_duplicates_unknown_parents_and_viewers(client, world, sessions) -> None:
    await seed(sessions, world["novel"]["id"])
    url = f"{base(world)}/branches"
    assert (await client.post(url, json={"name": "a"}, headers=world["editor"])).status_code == 201
    taken = await client.post(url, json={"name": "a"}, headers=world["editor"])
    assert taken.status_code == 409 and taken.json()["code"] == "branch.name_taken"
    missing = await client.post(
        url, json={"name": "b", "from_branch": "nope"}, headers=world["editor"]
    )
    assert missing.status_code == 404
    bad = await client.post(url, json={"name": "has space"}, headers=world["editor"])
    assert bad.status_code == 422
    assert (await client.post(url, json={"name": "c"}, headers=world["viewer"])).status_code == 403
    assert (
        await client.post(url, json={"name": "c"}, headers=world["stranger"])
    ).status_code == 404
    assert (await client.get(f"{url}/zzz", headers=world["viewer"])).status_code == 404


async def test_writing_on_a_branch_leaves_main_alone(client, world, sessions) -> None:
    ids = await seed(sessions, world["novel"]["id"])
    await client.post(f"{base(world)}/branches", json={"name": "alt"}, headers=world["editor"])
    text_url = f"{base(world)}/scenes/{ids['scene']}/text"
    on_alt = await client.get(text_url, params={"branch": "alt"}, headers=world["viewer"])
    tag = on_alt.headers["etag"]
    wrote = await client.put(
        text_url,
        params={"branch": "alt"},
        json={"text": "On the other branch, Mara stayed home. " * 12},
        headers=world["editor"] | {"If-Match": tag},
    )
    assert wrote.status_code == 200
    main_text = (await client.get(text_url, headers=world["viewer"])).json()["text"]
    alt_text = (
        await client.get(text_url, params={"branch": "alt"}, headers=world["viewer"])
    ).json()["text"]
    assert main_text.startswith("Mara walked.") and alt_text.startswith("On the other branch")
    outline_main = (await client.get(f"{base(world)}/outline", headers=world["viewer"])).json()
    outline_alt = (
        await client.get(
            f"{base(world)}/outline", params={"branch": "alt"}, headers=world["viewer"]
        )
    ).json()
    main_rev = outline_main["chapters"][0]["scenes"][0]["revision_id"]
    assert outline_alt["chapters"][0]["scenes"][0]["revision_id"] != main_rev
    unknown = await client.get(
        f"{base(world)}/outline", params={"branch": "nope"}, headers=world["viewer"]
    )
    assert unknown.status_code == 404


async def test_canon_and_jobs_take_a_branch(client, world, sessions, recorder) -> None:
    ids = await seed(sessions, world["novel"]["id"])
    await client.post(f"{base(world)}/branches", json={"name": "alt"}, headers=world["editor"])
    fact = {"subject": ids["mara"], "predicate": "located_at", "object_value": "the quay"}
    await client.post(
        f"{base(world)}/canon", params={"branch": "alt"}, json=fact, headers=world["editor"]
    )
    on_alt = (
        await client.get(f"{base(world)}/canon", params={"branch": "alt"}, headers=world["viewer"])
    ).json()["items"]
    on_main = (await client.get(f"{base(world)}/canon", headers=world["viewer"])).json()["items"]
    assert [a["object_value"] for a in on_alt] == ["the quay"] and on_main == []
    job = await client.post(
        f"{base(world)}/jobs/generate",
        params={"branch": "alt"},
        json={},
        headers=world["editor"],
    )
    assert job.status_code == 202
    from novelist.adapters.db.repositories import SqlUnitOfWork

    async with SqlUnitOfWork(sessions) as uow:
        stored = await uow.jobs.get(job.json()["id"])
        alt = await uow.branches.by_name(world["novel"]["id"], "alt")
    assert alt is not None and stored.params["branch_id"] == alt.id


async def test_forking_is_refused_while_a_job_is_running(client, world, sessions) -> None:
    from tests.integration.test_api_jobs import job_id_of

    await job_id_of(sessions, world)
    refused = await client.post(
        f"{base(world)}/branches", json={"name": "late"}, headers=world["editor"]
    )
    assert refused.status_code == 409 and refused.json()["code"] == "novel.has_active_jobs"
