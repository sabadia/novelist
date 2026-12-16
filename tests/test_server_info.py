"""GET /v1/info: public, accurate about limits and models, and honest about optional features."""

from pathlib import Path
from typing import cast

import httpx2
from sqlalchemy.ext.asyncio import AsyncEngine

from novelist import __version__
from novelist.api.app import create_app
from novelist.api.limits import LIMITS
from novelist.config import Settings


def make(settings: Settings | None = None):
    return create_app(settings, engine=cast("AsyncEngine", object()))


def client(settings: Settings | None = None) -> httpx2.AsyncClient:
    return httpx2.AsyncClient(
        transport=httpx2.ASGITransport(app=make(settings)), base_url="http://test"
    )


async def test_info_needs_no_token_and_names_the_server() -> None:
    async with client() as http:
        response = await http.get("/v1/info")
    body = response.json()
    assert response.status_code == 200
    assert body["name"] == "Novelist" and body["version"] == __version__
    assert body["api_version"] == "v1" and body["languages"] == ["en", "bn"]
    assert body["app"]["min_version"] and body["app"]["max_version"] is None


async def test_models_configured_is_null_without_a_file_and_follows_the_file(
    tmp_path: Path,
) -> None:
    async with client() as http:
        assert (await http.get("/v1/info")).json()["models_configured"] is None
    good = tmp_path / "models.toml"
    good.write_text(
        '[[tiers.premium]]\nprovider = "anthropic"\nmodel = "m"\napi_key_env = "K"\n',
        encoding="utf-8",
    )
    async with client(Settings(models_file=good)) as http:
        assert (await http.get("/v1/info")).json()["models_configured"] is True
    bad = tmp_path / "bad.toml"
    bad.write_text("not toml [", encoding="utf-8")
    async with client(Settings(models_file=bad)) as http:
        assert (await http.get("/v1/info")).json()["models_configured"] is False


async def test_nothing_secret_is_in_the_answer(tmp_path: Path) -> None:
    path = tmp_path / "models.toml"
    path.write_text(
        '[[tiers.premium]]\nprovider = "anthropic"\nmodel = "m"\napi_key_env = "SECRET_ENV"\n',
        encoding="utf-8",
    )
    async with client(Settings(models_file=path)) as http:
        text = (await http.get("/v1/info")).text
    assert "SECRET_ENV" not in text and str(tmp_path) not in text


def schema_limit(spec: dict, name: str, field: str, key: str = "maxLength") -> int:
    prop = spec["components"]["schemas"][name]["properties"][field]
    for candidate in [prop, *prop.get("anyOf", [])]:
        if key in candidate:
            return candidate[key]
    raise AssertionError(f"{name}.{field} has no {key}")


def test_the_published_limits_match_what_the_request_models_enforce() -> None:
    spec = make().openapi()
    expected = {
        "title": schema_limit(spec, "NovelCreate", "title"),
        "premise": schema_limit(spec, "NovelCreate", "premise"),
        "style_guide": schema_limit(spec, "NovelCreate", "style_guide"),
        "chapter_outline": schema_limit(spec, "ChapterCreate", "outline"),
        "scene_brief": schema_limit(spec, "SceneCreate", "brief"),
        "job_brief": schema_limit(spec, "SetupRequest", "brief"),
        "entity_name": schema_limit(spec, "EntityCreate", "name"),
        "entity_description": schema_limit(spec, "EntityCreate", "description"),
        "aliases_per_entity": 50,
        "thread_text": 2000,
        "token_name": schema_limit(spec, "TokenCreate", "name"),
        "grants_per_token": schema_limit(spec, "TokenCreate", "grants", "maxItems"),
        "chapters_per_job": schema_limit(spec, "GenerateRequest", "chapters", "maxItems"),
        "scenes_per_repair": schema_limit(spec, "RepairRequest", "scene_ids", "maxItems"),
    }
    for name, value in expected.items():
        assert LIMITS[name] == value, name


async def test_the_features_this_build_has_are_on_and_the_rest_are_off() -> None:
    async with client() as http:
        features = (await http.get("/v1/info")).json()["features"]
    assert features["pairing"] is True
    assert features["admin_config"] is False and features["worker_status"] is False
