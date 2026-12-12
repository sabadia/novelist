"""The API reference at /docs is Scalar, from a pinned script, and sends nothing anywhere else."""

import re
from typing import cast

import httpx2
from sqlalchemy.ext.asyncio import AsyncEngine

from novelist.api.app import create_app
from novelist.config import Settings


def client(settings: Settings | None = None) -> httpx2.AsyncClient:
    app = create_app(settings, engine=cast("AsyncEngine", object()))
    return httpx2.AsyncClient(transport=httpx2.ASGITransport(app=app), base_url="http://test")


async def test_docs_is_scalar_at_the_same_route_and_needs_no_token() -> None:
    async with client() as http:
        response = await http.get("/docs")
    page = response.text
    assert response.status_code == 200 and response.headers["content-type"].startswith("text/html")
    assert "@scalar/api-reference" in page and "/openapi.json" in page
    assert "swagger" not in page.lower() and "redoc" not in page.lower()


async def test_the_script_is_a_pinned_version_unless_the_operator_sets_another() -> None:
    async with client() as http:
        page = (await http.get("/docs")).text
    assert re.search(r"@scalar/api-reference@\d+\.\d+\.\d+", page), "the script must be pinned"
    async with client(Settings(docs_js_url="https://assets.example/scalar.js")) as http:
        local = (await http.get("/docs")).text
    assert "https://assets.example/scalar.js" in local and "cdn.jsdelivr.net" not in local


async def test_nothing_on_the_page_calls_another_site_for_anything_but_the_script() -> None:
    async with client() as http:
        page = (await http.get("/docs")).text
    hosts = set(re.findall(r"https?://([A-Za-z0-9.-]+)", page))
    assert hosts <= {"cdn.jsdelivr.net", "test", "www.w3.org"}, hosts  # w3.org: the SVG namespace
    for forbidden in ("proxy.scalar.com", "fastapi.tiangolo.com", "scalar.com"):
        assert forbidden not in page
    config = page[page.index("createApiReference") :] if "createApiReference" in page else page
    assert re.search(r'"telemetry":\s*false', config)
    assert not re.search(r'"persistAuth":\s*true', config)  # a pasted token stays out of storage
    assert "agent" in config.lower() and re.search(r'"disabled":\s*true', config)


async def test_the_default_swagger_and_redoc_pages_are_gone_and_the_document_stays() -> None:
    async with client() as http:
        for path in ("/redoc", "/docs/oauth2-redirect"):
            response = await http.get(path)
            assert response.status_code == 404 and response.json()["code"] == "http.not_found"
        spec = (await http.get("/openapi.json")).json()
    assert "/docs" not in spec["paths"], "the page is not an API operation"
    assert spec["info"]["title"] == "Novelist"


async def test_the_page_is_the_same_for_every_reader() -> None:
    async with client() as http:
        first, second = (await http.get("/docs")).text, (await http.get("/docs")).text
    assert first == second  # nothing per-request, nothing that depends on who asks
