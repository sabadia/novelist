"""Novels and the story bible through the API: ETags, paging, and who may touch what."""

import httpx2
import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.api.app import create_app
from novelist.domain.auth import Role, TokenRecord, new_token
from novelist.domain.ids import new_id
from novelist.domain.jobs import Job, JobKind, JobStatus

pytestmark = pytest.mark.integration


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


async def new_novel(client, headers, title="Tide", language="en", **extra) -> dict:
    response = await client.post(
        "/v1/novels", json={"title": title, "language": language, **extra}, headers=headers
    )
    assert response.status_code == 201, response.text
    return response.json()


@pytest.fixture
async def world(client, sessions):
    """An owner, a novel with an entity, a thread and a plant, and four other callers."""
    owner = await token(sessions, Role.OWNER)
    novel = await new_novel(client, owner)
    other = await new_novel(client, owner, title="Other")
    nid = novel["id"]
    entity = (
        await client.post(
            f"/v1/novels/{nid}/entities",
            json={"kind": "character", "name": "Mara"},
            headers=owner,
        )
    ).json()
    thread = (
        await client.post(
            f"/v1/novels/{nid}/threads", json={"text": "Who wrote it?"}, headers=owner
        )
    ).json()
    plant = (
        await client.post(f"/v1/novels/{nid}/foreshadowing", json={"text": "A key"}, headers=owner)
    ).json()
    return {
        "owner": owner,
        "editor": await token(sessions, Role.EDITOR, {nid: Role.EDITOR}),
        "viewer": await token(sessions, Role.VIEWER, {nid: Role.OWNER}),  # capped at viewer
        "stranger": await token(sessions, Role.EDITOR, {other["id"]: Role.EDITOR}),
        "nobody": await token(sessions, Role.EDITOR),
        "novel": novel,
        "other": other,
        "entity": entity,
        "thread": thread,
        "plant": plant,
    }


def routes(w) -> list[tuple[str, str, dict | None, str]]:
    """Every route that names a novel: method, path, body, and the role it needs."""
    n, e, t, p = w["novel"]["id"], w["entity"]["id"], w["thread"]["id"], w["plant"]["id"]
    return [
        ("GET", f"/v1/novels/{n}", None, "viewer"),
        ("GET", f"/v1/novels/{n}/entities", None, "viewer"),
        ("GET", f"/v1/novels/{n}/entities/{e}", None, "viewer"),
        ("GET", f"/v1/novels/{n}/rules", None, "viewer"),
        ("GET", f"/v1/novels/{n}/arcs", None, "viewer"),
        ("GET", f"/v1/novels/{n}/threads", None, "viewer"),
        ("GET", f"/v1/novels/{n}/foreshadowing", None, "viewer"),
        ("PATCH", f"/v1/novels/{n}", {"title": "x"}, "editor"),
        ("POST", f"/v1/novels/{n}/entities", {"kind": "item", "name": "Key"}, "editor"),
        ("PATCH", f"/v1/novels/{n}/entities/{e}", {"name": "M"}, "editor"),
        ("DELETE", f"/v1/novels/{n}/entities/{e}", None, "editor"),
        ("PUT", f"/v1/novels/{n}/rules", {"items": ["a"]}, "editor"),
        ("PUT", f"/v1/novels/{n}/arcs", {"items": ["a"]}, "editor"),
        ("POST", f"/v1/novels/{n}/threads", {"text": "x"}, "editor"),
        ("POST", f"/v1/novels/{n}/threads/{t}/resolve", {"at": 3}, "editor"),
        ("DELETE", f"/v1/novels/{n}/threads/{t}", None, "editor"),
        ("POST", f"/v1/novels/{n}/foreshadowing", {"text": "x"}, "editor"),
        ("POST", f"/v1/novels/{n}/foreshadowing/{p}/resolve", {"at": 3}, "editor"),
        ("DELETE", f"/v1/novels/{n}/foreshadowing/{p}", None, "editor"),
        ("DELETE", f"/v1/novels/{n}", None, "owner"),
    ]


RANK = {"viewer": 0, "editor": 1, "owner": 2}


@pytest.mark.parametrize("index", range(20))
async def test_every_novel_route_obeys_roles_and_hides_novels_from_strangers(
    client, world, index
) -> None:
    method, path, body, needs = routes(world)[index]
    kw = {"json": body} if body is not None else {}

    async def call(who: str | None):
        headers = {} if who is None else dict(world[who])
        if method in {"PATCH", "PUT"} or (method == "DELETE" and "entities" in path):
            headers["If-Match"] = '"999"'  # a write that gets past its role check stops at 412
        return await client.request(method, path, headers=headers, **kw)

    assert (await call(None)).status_code == 401
    # A novel the token has no grant on does not exist for it, whatever the route.
    for stranger in ("stranger", "nobody"):
        denied = await call(stranger)
        assert denied.status_code == 404, (stranger, denied.text)
        assert denied.json()["code"] == "storage.not_found"
    # Below the role the route needs: 403. At or above it: the role check lets it through. (A call
    # may then be refused for another reason, such as a stale ETag, or find a thing an earlier
    # caller already deleted; none of that is an authorization answer.)
    for who in ("viewer", "editor", "owner"):
        response = await call(who)
        if RANK[who] < RANK[needs]:
            assert response.status_code == 403, (who, response.text)
            assert response.json()["code"] == "auth.forbidden"
        else:
            assert response.status_code not in {401, 403}, (who, response.text)


async def test_a_viewer_cannot_create_a_novel_but_an_editor_can_and_then_reaches_it(
    client, world, sessions
) -> None:
    body = {"title": "Mine", "language": "en"}
    assert (await client.post("/v1/novels", json=body, headers=world["viewer"])).status_code == 403
    made = await client.post("/v1/novels", json=body, headers=world["editor"])
    assert made.status_code == 201 and made.headers["location"] == f"/v1/novels/{made.json()['id']}"
    assert (await client.get(made.headers["location"], headers=world["editor"])).status_code == 200
    assert (await client.get(made.headers["location"], headers=world["nobody"])).status_code == 404


async def test_novels_list_only_what_the_token_can_reach_and_page(client, world, sessions) -> None:
    owner_page = (await client.get("/v1/novels?limit=1", headers=world["owner"])).json()
    assert len(owner_page["items"]) == 1 and owner_page["next_cursor"]
    rest = (
        await client.get(f"/v1/novels?cursor={owner_page['next_cursor']}", headers=world["owner"])
    ).json()
    assert {n["id"] for n in owner_page["items"] + rest["items"]} == {
        world["novel"]["id"],
        world["other"]["id"],
    }
    mine = (await client.get("/v1/novels", headers=world["editor"])).json()["items"]
    assert [n["id"] for n in mine] == [world["novel"]["id"]]
    assert (await client.get("/v1/novels", headers=world["nobody"])).json()["items"] == []


async def test_a_novel_edit_needs_the_etag_and_a_stale_one_is_refused_with_the_current(
    client, world
) -> None:
    url = f"/v1/novels/{world['novel']['id']}"
    shown = await client.get(url, headers=world["owner"])
    tag = shown.headers["etag"]
    assert tag == '"1"' and shown.json()["version"] == 1
    missing = await client.patch(url, json={"title": "B"}, headers=world["owner"])
    assert missing.status_code == 428 and missing.json()["code"] == "precondition.required"
    bad = await client.patch(url, json={"title": "B"}, headers=world["owner"] | {"If-Match": "abc"})
    assert bad.status_code == 400 and bad.json()["code"] == "precondition.invalid"
    ok = await client.patch(
        url,
        json={"title": "দ্বিতীয় লিপি", "premise": "একটি নদীবন্দর।"},
        headers=world["owner"] | {"If-Match": tag},
    )
    assert ok.status_code == 200 and ok.headers["etag"] == '"2"'
    assert ok.json()["title"] == "দ্বিতীয় লিপি" and ok.json()["premise"] == "একটি নদীবন্দর।"
    stale = await client.patch(url, json={"title": "C"}, headers=world["owner"] | {"If-Match": tag})
    body = stale.json()
    assert stale.status_code == 412 and body["code"] == "manuscript.stale_version"
    assert body["current_version"] == 2 and stale.headers["etag"] == '"2"'
    assert (await client.get(url, headers=world["owner"])).json()["title"] == "দ্বিতীয় লিপি"


async def test_two_clients_with_the_same_etag_cannot_both_win(client, world) -> None:
    import asyncio

    url = f"/v1/novels/{world['novel']['id']}"
    headers = world["owner"] | {"If-Match": '"1"'}
    results = await asyncio.gather(
        client.patch(url, json={"title": "A"}, headers=headers),
        client.patch(url, json={"title": "B"}, headers=headers),
    )
    assert sorted(r.status_code for r in results) == [200, 412]


async def test_a_novel_with_active_jobs_cannot_be_deleted_and_an_editor_cannot_delete_at_all(
    client, world, sessions
) -> None:
    nid = world["novel"]["id"]
    job = Job(id=new_id(), novel_id=nid, kind=JobKind.GENERATE, status=JobStatus.QUEUED)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.jobs.create(job)
        await uow.commit()
    assert (await client.delete(f"/v1/novels/{nid}", headers=world["editor"])).status_code == 403
    busy = await client.delete(f"/v1/novels/{nid}", headers=world["owner"])
    assert busy.status_code == 409 and busy.json()["code"] == "novel.has_active_jobs"
    async with SqlUnitOfWork(sessions) as uow:
        await uow.jobs.transition(job.id, JobStatus.CANCELLED)
        await uow.commit()
    assert (await client.delete(f"/v1/novels/{nid}", headers=world["owner"])).status_code == 204
    assert (await client.get(f"/v1/novels/{nid}", headers=world["owner"])).status_code == 404


@pytest.mark.parametrize(
    "path", ["/v1/novels/not-an-id", "/v1/novels/123/entities", "/v1/tokens/abc"]
)
async def test_a_malformed_id_is_a_422_not_a_database_error(client, world, path) -> None:
    response = await client.get(path, headers=world["owner"])
    assert response.status_code == 422 and response.json()["code"] == "request.invalid"


async def test_entities_round_trip_with_filters_paging_etags_and_bangla(client, world) -> None:
    nid, owner = world["novel"]["id"], world["owner"]
    base = f"/v1/novels/{nid}/entities"
    made = (
        await client.post(
            base,
            json={
                "kind": "location",
                "name": "নীলগঞ্জ ফেরিঘাট",
                "aliases": ["ঘাট"],
                "description": "বন্দর",
            },
            headers=owner,
        )
    ).json()
    for n in range(3):
        await client.post(base, json={"kind": "character", "name": f"C{n}"}, headers=owner)
    assert [
        e["name"]
        for e in (await client.get(f"{base}?kind=location", headers=owner)).json()["items"]
    ] == ["নীলগঞ্জ ফেরিঘাট"]
    first = (await client.get(f"{base}?limit=2", headers=owner)).json()
    second = (
        await client.get(f"{base}?limit=2&cursor={first['next_cursor']}", headers=owner)
    ).json()
    third = (
        await client.get(f"{base}?limit=2&cursor={second['next_cursor']}", headers=owner)
    ).json()
    ids = [e["id"] for page in (first, second, third) for e in page["items"]]
    assert len(ids) == 5 == len(set(ids)) and third["next_cursor"] is None
    shown = await client.get(f"{base}/{made['id']}", headers=owner)
    assert shown.headers["etag"] == '"1"' and shown.json()["aliases"] == ["ঘাট"]
    edited = await client.patch(
        f"{base}/{made['id']}", json={"description": "নদীবন্দর"}, headers=owner | {"If-Match": '"1"'}
    )
    assert edited.json()["version"] == 2 and edited.json()["name"] == "নীলগঞ্জ ফেরিঘাট"
    stale = await client.delete(f"{base}/{made['id']}", headers=owner | {"If-Match": '"1"'})
    assert stale.status_code == 412
    assert (
        await client.delete(f"{base}/{made['id']}", headers=owner | {"If-Match": '"2"'})
    ).status_code == 204
    assert (await client.get(f"{base}/{made['id']}", headers=owner)).status_code == 404


async def test_an_entity_is_not_reachable_through_another_novel(client, world) -> None:
    other, entity = world["other"]["id"], world["entity"]["id"]
    for call in (client.get, client.delete):
        response = await call(
            f"/v1/novels/{other}/entities/{entity}", headers=world["owner"] | {"If-Match": '"1"'}
        )
        assert response.status_code == 404


async def test_an_entity_canon_still_uses_cannot_be_deleted(client, world, sessions) -> None:
    from novelist.domain.canon import Asserted, Assertion, Origin

    nid, entity = world["novel"]["id"], world["entity"]["id"]
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(nid)
        await uow.canon.append(
            nid,
            branch.id,
            [
                Asserted(
                    assertion=Assertion(
                        id=new_id(),
                        subject=entity,
                        predicate="injury",
                        object_value="right_hand:lost",
                        valid_from=0,
                        origin=Origin.AUTHOR,
                    )
                )
            ],
        )
        await uow.commit()
    response = await client.delete(
        f"/v1/novels/{nid}/entities/{entity}", headers=world["owner"] | {"If-Match": '"1"'}
    )
    assert response.status_code == 409 and response.json()["code"] == "manuscript.entity_in_use"


async def test_rules_and_arcs_are_lists_with_the_novels_etag(client, world) -> None:
    nid, owner = world["novel"]["id"], world["owner"]
    rules = await client.get(f"/v1/novels/{nid}/rules", headers=owner)
    assert rules.json() == {"items": [], "version": 1} and rules.headers["etag"] == '"1"'
    put = await client.put(
        f"/v1/novels/{nid}/rules",
        json={"items": ["ফেরি সন্ধ্যার পর চলে না।"]},
        headers=owner | {"If-Match": '"1"'},
    )
    assert put.json() == {"items": ["ফেরি সন্ধ্যার পর চলে না।"], "version": 2}
    assert (await client.get(f"/v1/novels/{nid}/arcs", headers=owner)).json()[
        "items"
    ] == []  # untouched
    stale = await client.put(
        f"/v1/novels/{nid}/arcs", json={"items": ["x"]}, headers=owner | {"If-Match": '"1"'}
    )
    assert stale.status_code == 412
    too_many = await client.put(
        f"/v1/novels/{nid}/arcs", json={"items": ["x"] * 201}, headers=owner | {"If-Match": '"2"'}
    )
    assert too_many.status_code == 422


@pytest.mark.parametrize(("path", "key"), [("threads", "thread"), ("foreshadowing", "plant")])
async def test_threads_and_plants_open_resolve_and_retract(client, world, path, key) -> None:
    nid, owner = world["novel"]["id"], world["owner"]
    base = f"/v1/novels/{nid}/{path}"
    item = world[key]
    assert item["state"] == "open" and item["opens_at"] == 0 and item["resolved_at"] is None
    second = (
        await client.post(base, json={"text": "Another", "opens_at": 2}, headers=owner)
    ).json()
    open_ones = (await client.get(f"{base}?state=open", headers=owner)).json()["items"]
    assert {i["id"] for i in open_ones} == {item["id"], second["id"]}
    resolved = await client.post(f"{base}/{item['id']}/resolve", json={"at": 5}, headers=owner)
    assert resolved.json()["state"] == "resolved" and resolved.json()["resolved_at"] == 5
    assert [
        i["id"] for i in (await client.get(f"{base}?state=resolved", headers=owner)).json()["items"]
    ] == [item["id"]]
    again = await client.post(f"{base}/{item['id']}/resolve", json={"at": 6}, headers=owner)
    assert again.status_code == 422  # canon refuses to close it twice
    early = await client.post(f"{base}/{second['id']}/resolve", json={"at": 1}, headers=owner)
    assert early.status_code == 422  # not after it opened
    assert (await client.delete(f"{base}/{second['id']}", headers=owner)).status_code == 204
    assert (await client.delete(f"{base}/{second['id']}", headers=owner)).status_code == 404
    left = (await client.get(base, headers=owner)).json()["items"]
    assert [i["id"] for i in left] == [item["id"]]


async def test_threads_and_plants_are_separate_and_belong_to_one_novel(client, world) -> None:
    nid, other, owner = world["novel"]["id"], world["other"]["id"], world["owner"]
    wrong_kind = await client.delete(
        f"/v1/novels/{nid}/threads/{world['plant']['id']}", headers=owner
    )
    assert wrong_kind.status_code == 404
    elsewhere = await client.delete(
        f"/v1/novels/{other}/threads/{world['thread']['id']}", headers=owner
    )
    assert elsewhere.status_code == 404
    assert (await client.get(f"/v1/novels/{other}/threads", headers=owner)).json()["items"] == []


async def test_a_too_long_premise_is_refused_without_echoing_it(client, world) -> None:
    response = await client.post(
        "/v1/novels",
        json={"title": "T", "language": "en", "premise": "PROSE_CANARY " * 4000},
        headers=world["owner"],
    )
    assert response.status_code == 422 and "PROSE_CANARY" not in response.text
