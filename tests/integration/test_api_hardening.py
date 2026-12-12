"""Inputs that used to be able to reach the database and come back as a server error."""

import httpx2
import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.api.app import create_app
from novelist.domain.auth import Role, TokenRecord, new_token
from novelist.domain.ids import new_id

pytestmark = pytest.mark.integration
NUL = "before\x00after"


@pytest.fixture
async def world(engine, sessions):
    secret, digest = new_token()
    async with SqlUnitOfWork(sessions) as uow:
        await uow.tokens.create(TokenRecord(id=new_id(), name="t", role=Role.OWNER), digest)
        await uow.commit()
    headers = {"Authorization": f"Bearer {secret}"}
    transport = httpx2.ASGITransport(app=create_app(engine=engine), raise_app_exceptions=False)
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as client:
        novel = (
            await client.post("/v1/novels", json={"title": "T", "language": "en"}, headers=headers)
        ).json()
        chapter = (
            await client.post(f"/v1/novels/{novel['id']}/chapters", json={}, headers=headers)
        ).json()
        scene = (
            await client.post(
                f"/v1/novels/{novel['id']}/chapters/{chapter['id']}/scenes",
                json={},
                headers=headers,
            )
        ).json()
        entity = (
            await client.post(
                f"/v1/novels/{novel['id']}/entities",
                json={"kind": "item", "name": "k"},
                headers=headers,
            )
        ).json()
        yield client, headers, novel["id"], chapter["id"], scene["id"], entity["id"]


async def test_text_with_a_nul_character_is_a_422_everywhere_and_never_a_server_error(
    world,
) -> None:
    client, h, n, c, s, e = world
    stale = h | {"If-Match": '"1"'}
    attempts = [
        ("POST", "/v1/novels", {"title": NUL, "language": "en"}, h),
        ("PATCH", f"/v1/novels/{n}", {"premise": NUL}, stale),
        ("PUT", f"/v1/novels/{n}/rules", {"items": [NUL]}, stale),
        ("PUT", f"/v1/novels/{n}/arcs", {"items": [NUL]}, stale),
        ("POST", f"/v1/novels/{n}/entities", {"kind": "item", "name": NUL}, h),
        ("PATCH", f"/v1/novels/{n}/entities/{e}", {"aliases": [NUL]}, stale),
        ("POST", f"/v1/novels/{n}/chapters", {"title": NUL}, h),
        ("PATCH", f"/v1/novels/{n}/chapters/{c}", {"outline": NUL}, stale),
        ("POST", f"/v1/novels/{n}/chapters/{c}/scenes", {"brief": NUL}, h),
        ("PATCH", f"/v1/novels/{n}/scenes/{s}", {"brief": NUL}, stale),
        ("PUT", f"/v1/novels/{n}/scenes/{s}/text", {"text": NUL}, h | {"If-Match": '"none"'}),
        ("POST", f"/v1/novels/{n}/threads", {"text": NUL}, h),
        ("POST", f"/v1/novels/{n}/foreshadowing", {"text": NUL}, h),
        ("POST", f"/v1/novels/{n}/jobs/setup", {"brief": NUL}, h),
        ("POST", "/v1/tokens", {"name": NUL, "role": "viewer"}, h),
    ]
    for method, path, body, headers in attempts:
        response = await client.request(method, path, json=body, headers=headers)
        assert response.status_code == 422, (
            method,
            path,
            response.status_code,
            response.text[:200],
        )
        assert response.json()["code"] == "request.invalid" and "before" not in response.text
    for query in ("text", "subject", "predicate"):
        response = await client.get(f"/v1/novels/{n}/canon", params={query: NUL}, headers=h)
        assert response.status_code == 422, (query, response.status_code)


async def test_a_version_too_large_for_the_database_is_a_400_not_a_server_error(world) -> None:
    client, h, n, *_ = world
    for tag in ("3000000000", '"99999999999999999999"'):
        response = await client.patch(
            f"/v1/novels/{n}", json={"title": "x"}, headers=h | {"If-Match": tag}
        )
        assert response.status_code == 400 and response.json()["code"] == "precondition.invalid"
    ok = await client.patch(
        f"/v1/novels/{n}", json={"title": "x"}, headers=h | {"If-Match": "999999999"}
    )
    assert ok.status_code == 412  # the largest accepted version simply is not the current one


async def test_a_missing_if_match_is_428_and_the_document_requires_the_header(world) -> None:
    client, h, n, *_ = world
    response = await client.patch(f"/v1/novels/{n}", json={"title": "x"}, headers=h)
    assert response.status_code == 428 and response.json()["code"] == "precondition.required"
    spec = (await client.get("/openapi.json")).json()
    parameters = spec["paths"]["/v1/novels/{novel_id}"]["patch"]["parameters"]
    header = next(p for p in parameters if p["name"] == "If-Match")
    assert header["required"] is True
    assert {"400", "412", "428"} <= set(
        spec["paths"]["/v1/novels/{novel_id}"]["patch"]["responses"]
    )


async def test_every_error_the_document_lists_is_a_problem_document(world) -> None:
    client, *_ = world
    spec = (await client.get("/openapi.json")).json()
    for path, operations in spec["paths"].items():
        for method, operation in operations.items():
            for status, response in operation["responses"].items():
                if status.isdigit() and int(status) >= 400:
                    assert list(response["content"]) == ["application/problem+json"], (
                        method,
                        path,
                        status,
                    )
    assert "HTTPValidationError" not in spec["components"]["schemas"]
