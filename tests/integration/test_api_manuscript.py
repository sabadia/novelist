"""The outline and the prose through the API: versions, revisions, races, diffs and roles."""

import asyncio

import httpx2
import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.api.app import create_app
from novelist.domain.auth import Role, TokenRecord, new_token
from novelist.domain.ids import new_id
from novelist.domain.jobs import Job, JobKind, JobStatus
from novelist.domain.manuscript import Author, SceneRevision

pytestmark = pytest.mark.integration
RANK = {"viewer": 0, "editor": 1, "owner": 2}


@pytest.fixture
async def client(engine):
    transport = httpx2.ASGITransport(app=create_app(engine=engine), raise_app_exceptions=False)
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as c:
        yield c


async def token(sessions, role, grants=None) -> dict[str, str]:
    secret, digest = new_token()
    async with SqlUnitOfWork(sessions) as uow:
        await uow.tokens.create(
            TokenRecord(id=new_id(), name="t", role=role, grants=grants or {}), digest
        )
        await uow.commit()
    return {"Authorization": f"Bearer {secret}"}


@pytest.fixture
async def world(client, sessions):
    owner = await token(sessions, Role.OWNER)
    novel = (
        await client.post("/v1/novels", json={"title": "T", "language": "en"}, headers=owner)
    ).json()
    other = (
        await client.post("/v1/novels", json={"title": "O", "language": "bn"}, headers=owner)
    ).json()
    n = novel["id"]
    chapter = (
        await client.post(
            f"/v1/novels/{n}/chapters", json={"title": "One", "outline": "Start"}, headers=owner
        )
    ).json()
    scene = (
        await client.post(
            f"/v1/novels/{n}/chapters/{chapter['id']}/scenes",
            json={"brief": "Arrive"},
            headers=owner,
        )
    ).json()
    return {
        "owner": owner,
        "editor": await token(sessions, Role.EDITOR, {n: Role.EDITOR}),
        "viewer": await token(sessions, Role.VIEWER, {n: Role.VIEWER}),
        "stranger": await token(sessions, Role.EDITOR, {other["id"]: Role.EDITOR}),
        "novel": novel,
        "other": other,
        "chapter": chapter,
        "scene": scene,
    }


def prose_url(w) -> str:
    return f"/v1/novels/{w['novel']['id']}/scenes/{w['scene']['id']}/text"


async def write(client, w, text, base='"none"', who="owner"):
    return await client.put(prose_url(w), json={"text": text}, headers=w[who] | {"If-Match": base})


def routes(w):
    n, c, s = w["novel"]["id"], w["chapter"]["id"], w["scene"]["id"]
    return [
        ("GET", f"/v1/novels/{n}/outline", None, "viewer"),
        ("GET", f"/v1/novels/{n}/chapters/{c}", None, "viewer"),
        ("GET", f"/v1/novels/{n}/scenes/{s}", None, "viewer"),
        ("GET", f"/v1/novels/{n}/scenes/{s}/text", None, "viewer"),
        ("GET", f"/v1/novels/{n}/scenes/{s}/revisions", None, "viewer"),
        ("POST", f"/v1/novels/{n}/chapters", {"title": "x"}, "editor"),
        ("PATCH", f"/v1/novels/{n}/chapters/{c}", {"title": "x"}, "editor"),
        ("POST", f"/v1/novels/{n}/chapters/{c}/scenes", {"brief": "x"}, "editor"),
        ("PATCH", f"/v1/novels/{n}/scenes/{s}", {"brief": "x"}, "editor"),
        ("PUT", f"/v1/novels/{n}/scenes/{s}/text", {"text": "x"}, "editor"),
    ]


@pytest.mark.parametrize("index", range(10))
async def test_every_manuscript_route_obeys_roles_and_hides_novels_from_strangers(
    client, world, index
) -> None:
    method, path, body, needs = routes(world)[index]
    kw = {"json": body} if body is not None else {}

    async def call(who):
        headers = {} if who is None else dict(world[who])
        if method in {"PATCH", "PUT"}:
            headers["If-Match"] = '"999"' if method == "PATCH" else '"none"'
        return await client.request(method, path, headers=headers, **kw)

    assert (await call(None)).status_code == 401
    assert (await call("stranger")).status_code == 404
    for who in ("viewer", "editor", "owner"):
        response = await call(who)
        if RANK[who] < RANK[needs]:
            assert response.status_code == 403, (who, response.text)
        else:
            assert response.status_code not in {401, 403}, (who, response.text)


async def test_the_outline_lists_chapters_with_their_scenes_and_which_have_prose(
    client, world
) -> None:
    n, owner = world["novel"]["id"], world["owner"]
    second = (
        await client.post(f"/v1/novels/{n}/chapters", json={"title": "Two"}, headers=owner)
    ).json()
    extra = (
        await client.post(
            f"/v1/novels/{n}/chapters/{second['id']}/scenes", json={"brief": "Leave"}, headers=owner
        )
    ).json()
    await write(client, world, "She arrived at dusk.")
    outline = (await client.get(f"/v1/novels/{n}/outline", headers=owner)).json()["chapters"]
    assert [(c["ordinal"], c["title"]) for c in outline] == [(1, "One"), (2, "Two")]
    first, last = outline[0]["scenes"][0], outline[1]["scenes"][0]
    assert (first["ordinal"], last["ordinal"]) == (1, 2) and last["id"] == extra["id"]
    assert first["revision_id"] is not None and last["revision_id"] is None


async def test_scenes_are_only_appended_to_the_last_chapter(client, world) -> None:
    n, owner = world["novel"]["id"], world["owner"]
    await client.post(f"/v1/novels/{n}/chapters", json={"title": "Two"}, headers=owner)
    refused = await client.post(
        f"/v1/novels/{n}/chapters/{world['chapter']['id']}/scenes",
        json={"brief": "Early"},
        headers=owner,
    )
    assert refused.status_code == 409 and refused.json()["code"] == "outline.insert_unsupported"
    scenes = [
        s
        for c in (await client.get(f"/v1/novels/{n}/outline", headers=owner)).json()["chapters"]
        for s in c["scenes"]
    ]
    assert [s["ordinal"] for s in scenes] == [1]


async def test_the_outline_cannot_change_while_a_job_works_on_the_novel(
    client, world, sessions
) -> None:
    n, owner = world["novel"]["id"], world["owner"]
    async with SqlUnitOfWork(sessions) as uow:
        await uow.jobs.create(
            Job(id=new_id(), novel_id=n, kind=JobKind.GENERATE, status=JobStatus.RUNNING)
        )
        await uow.commit()
    for call in (
        client.post(f"/v1/novels/{n}/chapters", json={"title": "Two"}, headers=owner),
        client.post(
            f"/v1/novels/{n}/chapters/{world['chapter']['id']}/scenes", json={}, headers=owner
        ),
    ):
        response = await call
        assert response.status_code == 409 and response.json()["code"] == "novel.has_active_jobs"
    # Editing a brief is still fine: it is read when the scene is written, not before.
    ok = await client.patch(
        f"/v1/novels/{n}/scenes/{world['scene']['id']}",
        json={"brief": "New"},
        headers=owner | {"If-Match": '"1"'},
    )
    assert ok.status_code == 200


async def test_chapter_and_scene_edits_use_versions(client, world) -> None:
    n, owner = world["novel"]["id"], world["owner"]
    url = f"/v1/novels/{n}/chapters/{world['chapter']['id']}"
    shown = await client.get(url, headers=owner)
    assert shown.headers["etag"] == '"1"' and [s["id"] for s in shown.json()["scenes"]] == [
        world["scene"]["id"]
    ]
    edited = await client.patch(
        url, json={"outline": "নতুন রূপরেখা"}, headers=owner | {"If-Match": '"1"'}
    )
    assert (
        edited.headers["etag"] == '"2"'
        and edited.json()["outline"] == "নতুন রূপরেখা"
        and edited.json()["title"] == "One"
    )
    stale = await client.patch(url, json={"title": "X"}, headers=owner | {"If-Match": '"1"'})
    assert stale.status_code == 412 and stale.json()["current_version"] == 2
    scene_url = f"/v1/novels/{n}/scenes/{world['scene']['id']}"
    assert (
        await client.patch(scene_url, json={"brief": "B"}, headers=owner | {"If-Match": '"1"'})
    ).json()["brief"] == "B"
    assert (
        await client.patch(scene_url, json={"brief": "C"}, headers=owner | {"If-Match": '"1"'})
    ).status_code == 412


async def test_a_chapter_or_scene_is_not_reachable_through_another_novel(client, world) -> None:
    other, owner = world["other"]["id"], world["owner"]
    for path in (
        f"chapters/{world['chapter']['id']}",
        f"scenes/{world['scene']['id']}",
        f"scenes/{world['scene']['id']}/text",
    ):
        assert (await client.get(f"/v1/novels/{other}/{path}", headers=owner)).status_code == 404


async def test_prose_has_no_text_until_written_then_each_write_is_a_revision(client, world) -> None:
    owner = world["owner"]
    none = await client.get(prose_url(world), headers=owner)
    assert none.status_code == 404 and none.json()["code"] == "manuscript.no_prose"
    first = await write(client, world, "She arrived at dusk.")
    body = first.json()
    assert first.status_code == 200 and body["author"] == "human" and body["parent_id"] is None
    assert body["is_head"] and body["words"] == 4 and body["language"] == "en"
    assert first.headers["etag"] == f'"{body["id"]}"'
    second = await write(client, world, "She arrived at dawn, alone.", base=first.headers["etag"])
    assert second.json()["parent_id"] == body["id"]
    current = await client.get(prose_url(world), headers=owner)
    assert (
        current.json()["text"] == "She arrived at dawn, alone."
        and current.headers["etag"] == second.headers["etag"]
    )
    revisions = (
        await client.get(prose_url(world).replace("/text", "/revisions"), headers=owner)
    ).json()["items"]
    assert [r["id"] for r in revisions] == [body["id"], second.json()["id"]]
    assert [r["is_head"] for r in revisions] == [False, True]


async def test_a_stale_prose_write_is_a_412_with_the_current_revision_and_changes_nothing(
    client, world
) -> None:
    first = await write(client, world, "One.")
    second = await write(client, world, "Two.", base=first.headers["etag"])
    stale = await write(client, world, "Three.", base=first.headers["etag"])
    body = stale.json()
    assert stale.status_code == 412 and body["code"] == "manuscript.stale_revision"
    assert (
        body["current_revision"] == second.json()["id"]
        and stale.headers["etag"] == second.headers["etag"]
    )
    assert (await client.get(prose_url(world), headers=world["owner"])).json()["text"] == "Two."
    first_again = await write(client, world, "Four.")  # "none" is stale once prose exists
    assert (
        first_again.status_code == 412
        and first_again.json()["current_revision"] == second.json()["id"]
    )


async def test_two_writers_with_the_same_base_cannot_both_win(client, world) -> None:
    first = await write(client, world, "Base.")
    base = first.headers["etag"]
    results = await asyncio.gather(
        *[write(client, world, f"Writer {n}.", base=base) for n in range(6)]
    )
    codes = sorted(r.status_code for r in results)
    assert codes == [200] + [412] * 5
    revisions = (
        await client.get(prose_url(world).replace("/text", "/revisions"), headers=world["owner"])
    ).json()["items"]
    assert len(revisions) == 2  # the base and exactly one winner: no lost or duplicate revision


async def test_if_match_must_be_present_and_well_formed_for_prose(client, world) -> None:
    missing = await client.put(prose_url(world), json={"text": "x"}, headers=world["owner"])
    assert missing.status_code == 428
    for bad in ("abc", "123", '"not-a-revision"'):
        r = await client.put(
            prose_url(world), json={"text": "x"}, headers=world["owner"] | {"If-Match": bad}
        )
        assert r.status_code == 400 and r.json()["code"] == "precondition.invalid"


async def test_prose_in_bangla_round_trips_exactly(client, world) -> None:
    text = "কাশেম ঘাটে দাঁড়িয়ে ছিল।\n\nসে কিছু বলল না।"
    written = await write(client, world, text)
    assert (await client.get(prose_url(world), headers=world["owner"])).json()["text"] == text
    assert written.json()["words"] == 8


async def test_a_revision_reads_with_its_diff_against_its_parent_or_another_revision(
    client, world
) -> None:
    n, s, owner = world["novel"]["id"], world["scene"]["id"], world["owner"]
    one = await write(client, world, "She crossed the river at dusk.\n\nHe waited.")
    two = await write(
        client, world, "She crossed the river at dawn.\n\nHe waited.", base=one.headers["etag"]
    )
    three = await write(
        client,
        world,
        "She crossed the river at dawn.\n\nHe waited.\n\nNobody came.",
        base=two.headers["etag"],
    )
    base = f"/v1/novels/{n}/scenes/{s}/revisions"
    first_diff = (await client.get(f"{base}/{one.json()['id']}/diff", headers=owner)).json()
    assert first_diff["before"] is None and [c["op"] for c in first_diff["changes"]] == ["insert"]
    d = (await client.get(f"{base}/{two.json()['id']}/diff", headers=owner)).json()
    assert d["before"] == one.json()["id"] and [c["op"] for c in d["changes"]] == [
        "replace",
        "equal",
    ]
    assert d["words_added"] == 1 and d["words_removed"] == 1 and not d["unchanged"]
    wide = (
        await client.get(
            f"{base}/{three.json()['id']}/diff?against={one.json()['id']}", headers=owner
        )
    ).json()
    assert wide["words_added"] == 3 and wide["words_removed"] == 1
    same = (
        await client.get(
            f"{base}/{two.json()['id']}/diff?against={two.json()['id']}", headers=owner
        )
    ).json()
    assert same["unchanged"]
    shown = (await client.get(f"{base}/{two.json()['id']}", headers=owner)).json()
    assert shown["text"].startswith("She crossed the river at dawn") and shown["is_head"] is False


async def test_a_revision_of_another_scene_or_novel_is_not_reachable(
    client, world, sessions
) -> None:
    n, owner = world["novel"]["id"], world["owner"]
    chapter = world["chapter"]["id"]
    other_scene = (
        await client.post(f"/v1/novels/{n}/chapters/{chapter}/scenes", json={}, headers=owner)
    ).json()
    one = await write(client, world, "Mine.")
    url = f"/v1/novels/{n}/scenes/{other_scene['id']}/revisions/{one.json()['id']}"
    assert (await client.get(url, headers=owner)).status_code == 404
    assert (await client.get(url + "/diff", headers=owner)).status_code == 404
    mine = f"/v1/novels/{n}/scenes/{world['scene']['id']}/revisions/{one.json()['id']}/diff"
    assert (await client.get(f"{mine}?against={new_id()}", headers=owner)).status_code == 404
    assert (await client.get(f"{mine}?against=nope", headers=owner)).status_code == 422


async def test_revisions_written_by_the_pipeline_show_as_model_and_page(
    client, world, sessions
) -> None:
    n, s = world["novel"]["id"], world["scene"]["id"]
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(n)
        parent = None
        for step in range(5):
            revision = SceneRevision(
                id=new_id(),
                scene_id=s,
                branch_id=branch.id,
                parent_id=parent,
                text=f"v{step}",
                language="en",
                author=Author.MODEL,
            )
            await uow.manuscript.add_revision(revision)
            parent = revision.id
        await uow.commit()
    base = f"/v1/novels/{n}/scenes/{s}/revisions"
    first = (await client.get(f"{base}?limit=2", headers=world["owner"])).json()
    second = (
        await client.get(f"{base}?limit=2&cursor={first['next_cursor']}", headers=world["owner"])
    ).json()
    third = (
        await client.get(f"{base}?limit=2&cursor={second['next_cursor']}", headers=world["owner"])
    ).json()
    items = first["items"] + second["items"] + third["items"]
    assert (
        len(items) == 5
        and third["next_cursor"] is None
        and {i["author"] for i in items} == {"model"}
    )
    assert [i["is_head"] for i in items] == [False] * 4 + [True]


async def test_a_prose_write_that_is_too_long_or_empty_is_refused_without_echo(
    client, world
) -> None:
    for text in ("", "PROSE_CANARY " * 20000):
        r = await write(client, world, text)
        assert r.status_code == 422 and "PROSE_CANARY" not in r.text
