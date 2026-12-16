"""CORS: off unless the operator names origins; then only those, with the headers an app needs."""

from typing import cast

import httpx2
from sqlalchemy.ext.asyncio import AsyncEngine

from novelist.api.app import create_app
from novelist.config import Settings, cors_origin_list


def client(origins: str = "") -> httpx2.AsyncClient:
    app = create_app(Settings(cors_origins=origins), engine=cast("AsyncEngine", object()))
    return httpx2.AsyncClient(transport=httpx2.ASGITransport(app=app), base_url="http://test")


PREFLIGHT = {
    "Origin": "https://app.example",
    "Access-Control-Request-Method": "PUT",
    "Access-Control-Request-Headers": "authorization,if-match,idempotency-key",
}


async def test_no_origins_means_no_cors_headers_at_all() -> None:
    async with client() as http:
        response = await http.get("/healthz", headers={"Origin": "https://app.example"})
        preflight = await http.options("/v1/novels", headers=PREFLIGHT)
    assert "access-control-allow-origin" not in response.headers
    assert "access-control-allow-origin" not in preflight.headers


async def test_a_listed_origin_gets_a_preflight_answer_with_the_headers_the_app_sends() -> None:
    async with client("https://app.example") as http:
        response = await http.options("/v1/novels", headers=PREFLIGHT)
    assert response.status_code == 200
    assert response.headers["access-control-allow-origin"] == "https://app.example"
    allowed = response.headers["access-control-allow-headers"].lower()
    assert all(h in allowed for h in ("authorization", "if-match", "idempotency-key"))
    assert "last-event-id" in allowed
    assert "PUT" in response.headers["access-control-allow-methods"]


async def test_a_listed_origin_can_read_the_headers_it_needs_from_a_response() -> None:
    async with client("https://app.example") as http:
        response = await http.get("/healthz", headers={"Origin": "https://app.example"})
    exposed = response.headers["access-control-expose-headers"].lower()
    assert all(h in exposed for h in ("etag", "retry-after", "location", "x-request-id"))


async def test_an_origin_that_is_not_listed_is_refused() -> None:
    async with client("https://app.example") as http:
        preflight = await http.options(
            "/v1/novels", headers={**PREFLIGHT, "Origin": "https://evil.example"}
        )
        response = await http.get("/healthz", headers={"Origin": "https://evil.example"})
    assert preflight.status_code == 400
    assert "access-control-allow-origin" not in response.headers


async def test_an_error_from_the_api_is_still_readable_by_a_listed_origin() -> None:
    async with client("https://app.example") as http:
        response = await http.get("/v1/me", headers={"Origin": "https://app.example"})
    assert response.status_code == 401
    assert response.headers["access-control-allow-origin"] == "https://app.example"


def test_the_origin_list_is_trimmed_and_has_no_trailing_slash() -> None:
    settings = Settings(cors_origins=" https://a.example/ ,, http://localhost:5000 ")
    assert cors_origin_list(settings) == ["https://a.example", "http://localhost:5000"]
