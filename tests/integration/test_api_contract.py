"""Schemathesis against the real server: generated requests, valid and not, must never produce a
server error, an undocumented status, or a response that breaks the OpenAPI document.

Path ids are swapped for real, seeded ones two times in three, so the generated requests reach
the code behind the 404 as well as the 404 itself.
"""

import asyncio
import json
import os
import re
import subprocess
import sys
import uuid
from collections.abc import Iterator
from pathlib import Path

import httpx2
import pytest
import schemathesis
from hypothesis import HealthCheck, settings
from schemathesis.generation import GenerationMode
from schemathesis.specs.openapi.checks import missing_required_header, positive_data_acceptance

from tests.integration.test_api_slice import free_port
from tests.integration.test_cli_slice import novelist
from tests.integration.test_durable_pipeline import start_worker

pytestmark = pytest.mark.integration
ROOT = Path(__file__).resolve().parents[2]
SEEDED: dict[str, str] = {}


@pytest.fixture(scope="module")
def served(database_url: str) -> Iterator[dict[str, str]]:
    plain = database_url.replace("postgresql+asyncpg://", "postgresql://")
    dbos_db = f"{plain.rsplit('/', 1)[0]}/dbos_{uuid.uuid4().hex[:8]}"
    env = {
        "NOVELIST_DATABASE_URL": database_url,
        "NOVELIST_DBOS_DATABASE_URL": dbos_db,
        "WORKER_LEDGER_URL": database_url,
        "WORKER_DBOS_URL": dbos_db,
    }
    loop = asyncio.new_event_loop()
    worker = start_worker(env)
    code, out = loop.run_until_complete(
        novelist(env, "admin", "token", "create", "ops", "--role", "owner")
    )
    assert code == 0, out
    token = out.strip()
    port = free_port()
    server = subprocess.Popen(  # noqa: S603 - our own interpreter and arguments
        [sys.executable, "-c", "from novelist.cli import app; app()", "serve", "--port", str(port)],
        cwd=ROOT,
        env={**os.environ, "PYDANTIC_AI_NO_BANNER": "1", **env},
        stdout=subprocess.DEVNULL,
        stderr=subprocess.DEVNULL,
    )
    base = f"http://127.0.0.1:{port}"
    try:
        with httpx2.Client(
            base_url=base, timeout=30, headers={"Authorization": f"Bearer {token}"}
        ) as http:
            for _ in range(60):
                try:
                    if http.get("/healthz").status_code == 200:
                        break
                except httpx2.TransportError:
                    loop.run_until_complete(asyncio.sleep(0.5))
            else:
                raise AssertionError("the server never came up")
            seed(http)
        yield {"base": base, "token": token}
    finally:
        server.terminate()
        server.wait(15)
        worker.terminate()
        worker.wait(10)
        loop.close()


def seed(http: httpx2.Client) -> None:
    """One of everything, so generated requests with real ids get past the lookup."""
    novel = http.post("/v1/novels", json={"title": "Tide", "language": "en"}).json()
    n = novel["id"]
    chapter = http.post(f"/v1/novels/{n}/chapters", json={"title": "One"}).json()
    scene = http.post(f"/v1/novels/{n}/chapters/{chapter['id']}/scenes", json={}).json()
    entity = http.post(
        f"/v1/novels/{n}/entities", json={"kind": "character", "name": "Mara"}
    ).json()
    thread = http.post(f"/v1/novels/{n}/threads", json={"text": "Who?"}).json()
    plant = http.post(f"/v1/novels/{n}/foreshadowing", json={"text": "A key"}).json()
    first = http.put(
        f"/v1/novels/{n}/scenes/{scene['id']}/text",
        json={"text": "One.\n\nTwo."},
        headers={"If-Match": '"none"'},
    ).json()
    second = http.put(
        f"/v1/novels/{n}/scenes/{scene['id']}/text",
        json={"text": "One.\n\nThree."},
        headers={"If-Match": f'"{first["id"]}"'},
    ).json()
    job = http.post(f"/v1/novels/{n}/jobs/setup", json={"brief": "x"}).json()
    token = http.post("/v1/tokens", json={"name": "t", "role": "viewer"}).json()
    SEEDED.update(
        novel_id=n,
        chapter_id=chapter["id"],
        scene_id=scene["id"],
        entity_id=entity["id"],
        item_id=thread["id"],
        revision_id=second["id"],
        job_id=job["id"],
        token_id=token["id"],
    )
    SEEDED["plant_id"] = plant["id"]
    SEEDED["first_revision"] = first["id"]


_ID = re.compile(r"^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$")


@pytest.fixture
def api_schema(served):
    # The token is given through the schema's own security scheme, so a generated request that
    # deliberately leaves the credential out really does arrive without it.
    config = schemathesis.config.SchemathesisConfig.from_dict(
        {
            "auth": {"openapi": {"HTTPBearer": {"bearer": served["token"]}}},
            # The NUL character is refused with a 422 (tested in test_api_hardening.py); the schema
            # does not declare that, so the generator is told not to send it.
            "generation": {"allow-x00": False},
        }
    )
    schema = schemathesis.openapi.from_url(f"{served['base']}/openapi.json", config=config)

    @schemathesis.hook
    def map_path_parameters(ctx, path_parameters):
        path_parameters = path_parameters or {}
        for name, value in list(path_parameters.items()):
            # Only a valid id is swapped for a real one: an invalid one is the point of the case.
            if name in SEEDED and _ID.match(str(value)) and sum(map(ord, str(value))) % 3:
                path_parameters[name] = SEEDED[name]
        return path_parameters

    return schema


lazy = schemathesis.pytest.from_fixture("api_schema")


@schemathesis.check
def valid_data_is_not_called_malformed(ctx, response, case) -> None:
    """Data the schema allows must not be answered 400 or 422 (the document would be lying).

    The built-in check also objects to 412, the right answer to a stale ``If-Match``: the document
    cannot know what version an object is at, so a valid request can still be out of date.
    """
    meta = case.meta
    if meta is not None and meta.generation.mode == GenerationMode.POSITIVE:
        assert response.status_code not in {400, 422}, (
            f"the schema allowed this request but the server answered {response.status_code}"
        )


@lazy.parametrize()
@settings(
    max_examples=12,
    deadline=None,
    derandomize=True,
    suppress_health_check=list(HealthCheck),
)
def test_no_request_the_schema_allows_breaks_the_api(case, served) -> None:
    if "events/stream" in case.path:
        pytest.skip("a server-sent event stream has no single response to validate")
    if case.method == "PUT" and case.path == "/v1/admin/system":
        # A valid request changes the server's own rate limits, and a generated one is often low
        # enough to lock every later request of this run out (429). Its contract, versioning and
        # refusals are tested in test_api_admin_models.py.
        pytest.skip("a valid call changes the limits the rest of this run is held to")
    # A conditional write sent without If-Match is answered 428 Precondition Required, as RFC 6585
    # says. The generic "missing header" check expects 400 or 422, so it is left out here; the 428
    # is asserted in test_api_bible.py and test_api_manuscript.py.
    case.call_and_validate(
        excluded_checks=[missing_required_header, positive_data_acceptance],
        additional_checks=[valid_data_is_not_called_malformed],
    )


def test_the_seeded_ids_are_real(served) -> None:
    assert len(SEEDED) >= 8 and json.dumps(SEEDED)
