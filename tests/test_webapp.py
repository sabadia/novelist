"""The API can serve the built web app: single-page fallback, strict headers, and no shadowing."""

from pathlib import Path
from typing import cast

import httpx2
import pytest
from sqlalchemy.ext.asyncio import AsyncEngine

from novelist.api import webapp
from novelist.api.app import create_app
from novelist.config import Settings


@pytest.fixture
def site(tmp_path: Path) -> Path:
    root = tmp_path / "site"
    (root / "assets").mkdir(parents=True)
    (root / "index.html").write_text("<html>APP</html>", encoding="utf-8")
    (root / "main.dart.js").write_text("main()", encoding="utf-8")
    (root / "assets" / "font.otf").write_bytes(b"\x00font")
    (tmp_path / "secret.txt").write_text("TOP SECRET", encoding="utf-8")
    return root


def client(directory: Path | str | None) -> httpx2.AsyncClient:
    settings = Settings(app_dir=None if directory is None else str(directory))
    app = create_app(settings, engine=cast("AsyncEngine", object()))
    return httpx2.AsyncClient(transport=httpx2.ASGITransport(app=app), base_url="http://test")


async def test_the_root_and_any_app_route_are_the_page(site: Path) -> None:
    async with client(site) as http:
        root = await http.get("/")
        deep = await http.get("/novels/6f3b/outline")
    assert root.status_code == 200 and root.text == "<html>APP</html>"
    assert deep.status_code == 200 and deep.text == "<html>APP</html>"


async def test_files_are_served_as_themselves(site: Path) -> None:
    async with client(site) as http:
        js = await http.get("/main.dart.js")
        font = await http.get("/assets/font.otf")
    assert js.text == "main()" and font.content == b"\x00font"


async def test_a_missing_file_is_a_404_not_the_page(site: Path) -> None:
    async with client(site) as http:
        missing = await http.get("/assets/missing.png")
    assert missing.status_code == 404 and "APP" not in missing.text


async def test_the_api_is_never_shadowed_by_the_page(site: Path) -> None:
    async with client(site) as http:
        api_404 = await http.get("/v1/nothing-here")
        health = await http.get("/healthz")
        docs = await http.get("/docs")
        spec = await http.get("/openapi.json")
        info = await http.get("/v1/info")
    assert api_404.status_code == 404 and api_404.headers["content-type"].startswith(
        "application/problem+json"
    )
    assert health.json() == {"status": "ok"}
    assert "scalar" in docs.text.lower() and "APP" not in docs.text
    assert spec.json()["info"]["title"] == "Novelist"
    assert info.json()["features"]["web_app"] is True


async def test_a_path_cannot_climb_out_of_the_folder(site: Path) -> None:
    async with client(site) as http:
        for path in ["/%2e%2e/secret.txt", "/..%2fsecret.txt", "/assets/%2e%2e/%2e%2e/secret.txt"]:
            response = await http.get(path)
            assert "TOP SECRET" not in response.text, path


async def test_security_headers_are_on_every_page_and_file(site: Path) -> None:
    async with client(site) as http:
        for path in ["/", "/main.dart.js", "/some/route"]:
            headers = (await http.get(path)).headers
            assert headers["content-security-policy"] == webapp.CSP
            assert headers["x-content-type-options"] == "nosniff"
            assert headers["x-frame-options"] == "DENY"
            assert headers["referrer-policy"] == "no-referrer"
    assert "frame-ancestors 'none'" in webapp.CSP and "object-src 'none'" in webapp.CSP
    assert "unsafe-eval" not in webapp.CSP.replace("wasm-unsafe-eval", "")
    assert "http" not in webapp.CSP.replace("https://", "")  # nothing from another site


async def test_the_entry_files_are_revalidated_and_other_files_cached(site: Path) -> None:
    async with client(site) as http:
        assert (await http.get("/")).headers["cache-control"] == "no-cache"
        assert (await http.get("/main.dart.js")).headers["cache-control"] == "no-cache"
        assert "max-age" in (await http.get("/assets/font.otf")).headers["cache-control"]


async def test_head_works_and_other_methods_are_refused(site: Path) -> None:
    async with client(site) as http:
        assert (await http.head("/")).status_code == 200
        assert (await http.post("/anything", json={})).status_code == 405


@pytest.mark.parametrize("directory", [None, "", "   ", "does-not-exist"])
async def test_without_an_app_folder_the_api_answers_alone(directory: str | None) -> None:
    async with client(directory) as http:
        root = await http.get("/")
        info = await http.get("/v1/info")
    assert root.status_code == 404
    assert info.json()["features"]["web_app"] is False


async def test_a_folder_without_index_html_is_not_served(tmp_path: Path) -> None:
    async with client(tmp_path) as http:
        assert (await http.get("/")).status_code == 404
