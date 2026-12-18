"""The MCP server, with an agent connected: the tools it has, what it cannot reach, and a scene.

The tools call the API in the same process, so these tests also show that the boundary of ADR 0013
holds through MCP: an operation that starts Novelist's own agents is not in the catalog at all.
"""

import contextlib

import httpx2
import pytest
from mcp.client import Client

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.api.app import create_app
from novelist.mcp.bench import Workbench
from novelist.mcp.catalog import Catalog
from novelist.mcp.rest import Rest
from novelist.mcp.server import build_server
from tests.integration.test_agent_boundary import make_token
from tests.integration.test_api_agent import BIBLE, OUTLINE, PROSE, SENTENCE

pytestmark = pytest.mark.integration

DENIED_TOOLS = ["jobs.start_setup", "jobs.start_generate", "jobs.start_repair", "jobs.start_revise"]


@pytest.fixture
async def app(engine):
    return create_app(engine=engine)


@pytest.fixture
async def connect(app, sessions):
    """A function that connects a new agent. The client lives in the test's own task."""

    @contextlib.asynccontextmanager
    async def connected():
        headers, _ = await make_token(sessions, agent=True)
        token = headers["Authorization"].removeprefix("Bearer ")
        bench = Workbench(Rest.in_process(app, lambda: token), Catalog(app.openapi()))
        async with Client(build_server(lambda: bench)) as client:
            yield client

    return connected


async def call(client, name, **arguments):
    result = await client.call_tool(name, arguments)
    return result


def data(result):
    assert not result.is_error, result.content
    return result.structured_content


async def test_the_tools_cover_the_roles_and_the_catalog_hides_what_an_agent_may_not_use(
    connect,
) -> None:
    async with connect() as agent:
        tools = {t.name for t in (await agent.list_tools()).tools}
        assert {
            "novelist_get_playbook",
            "novelist_submit_bible",
            "novelist_submit_outline",
            "novelist_scene_brief",
            "novelist_scene_context",
            "novelist_check_scene",
            "novelist_commit_scene",
            "novelist_save_chapter_summary",
            "novelist_recall",
            "novelist_search_canon",
            "novelist_call",
            "novelist_find_operations",
        } <= tools
        assert not any("generate" in t or "setup" in t for t in tools)

        listed = data(await call(agent, "novelist_find_operations"))["operations"]
        found = {op["operation"] for op in listed}
        assert "agent.commit_scene" in found and "jobs.start_export" in found
        assert not found & set(DENIED_TOOLS)
        assert not {
            o for o in found if (o.startswith("admin.") and "models" in o) or "provider" in o
        }

        for operation in [*DENIED_TOOLS, "admin.put_models_config", "usage.put_settings"]:
            refused = await call(agent, "novelist_call", operation=operation)
            assert refused.is_error and "no operation" in refused.content[0].text


async def test_an_agent_writes_a_scene_through_the_tools(connect) -> None:
    async with connect() as agent:
        novel = data(
            await call(
                agent, "novelist_create_novel", title="Tide", language="en", premise="A clerk."
            )
        )["id"]
        playbook = data(
            await call(agent, "novelist_get_playbook", novel_id=novel, role="architect")
        )
        assert "story bible" in playbook["task"]
        assert data(await call(agent, "novelist_submit_bible", novel_id=novel, bible=BIBLE))[
            "facts"
        ]
        assert data(await call(agent, "novelist_submit_outline", novel_id=novel, outline=OUTLINE))
        outline = data(await call(agent, "novelist_get_outline", novel_id=novel))
        chapter = outline["chapters"][0]
        scene = chapter["scenes"][0]["id"]
        ids = {
            e["name"]: e["id"]
            for e in data(await call(agent, "novelist_list_entities", novel_id=novel))["items"]
        }

        brief = data(await call(agent, "novelist_scene_brief", novel_id=novel, scene_id=scene))
        assert brief["has_prose"] is False and brief["head_revision_id"] is None
        plan = {"goal": "Count the ropes", "pov": "Mara", "beats": ["She counts"]}
        context = data(
            await call(agent, "novelist_scene_context", novel_id=novel, scene_id=scene, plan=plan)
        )
        assert ids["Mara"] in context["on_stage"]

        submission = {
            "prose": PROSE,
            "claims": [
                {
                    "subject": ids["Mara"],
                    "predicate": "located_at",
                    "object_entity": ids["Harbor"],
                    "quote": SENTENCE,
                }
            ],
            "delta": {
                "ordinal": 0,
                "location": ids["Harbor"],
                "appearances": [{"character": ids["Mara"]}],
            },
        }
        checked = data(
            await call(agent, "novelist_check_scene", novel_id=novel, scene_id=scene, **submission)
        )
        assert checked["ready"] is True

        stale = await call(
            agent,
            "novelist_commit_scene",
            novel_id=novel,
            scene_id=scene,
            base_revision="11111111-1111-4111-8111-111111111111",
            **submission,
        )
        assert stale.is_error and "manuscript.stale_revision" in stale.content[0].text

        done = data(
            await call(
                agent,
                "novelist_commit_scene",
                novel_id=novel,
                scene_id=scene,
                base_revision="none",
                **submission,
            )
        )
        assert len(done["published"]["added"]) == 1
        text = data(await call(agent, "novelist_get_scene_text", novel_id=novel, scene_id=scene))
        assert text["text"] == PROSE

        recalled = data(
            await call(
                agent, "novelist_recall", novel_id=novel, query="ropes by the lamp", before=50
            )
        )
        assert (
            recalled["items"]
            and recalled["items"][0]["revision_id"] == done["published"]["revision_id"]
        )
        saved = await call(
            agent,
            "novelist_save_chapter_summary",
            novel_id=novel,
            chapter_id=chapter["id"],
            summary="Mara counted the ropes.",
        )
        assert not saved.is_error


async def test_the_generic_call_finds_if_match_and_a_failure_names_its_code(connect) -> None:
    async with connect() as agent:
        novel = data(await call(agent, "novelist_create_novel", title="One", language="en"))["id"]
        renamed = data(
            await call(
                agent,
                "novelist_call",
                operation="novels.patch_novel",
                path_params={"novel_id": novel},
                body={"title": "Two"},
            )
        )
        assert renamed["title"] == "Two"
        described = data(
            await call(agent, "novelist_find_operations", operation="novels.patch_novel")
        )
        assert described["needs_if_match"] is True and "title" in str(described["body"])

        missing = await call(
            agent, "novelist_show_novel", novel_id="11111111-1111-4111-8111-111111111111"
        )
        assert missing.is_error and "storage.not_found" in missing.content[0].text

        gone = data(
            await call(
                agent,
                "novelist_call",
                operation="novels.delete_novel",
                path_params={"novel_id": novel},
            )
        )
        assert gone == {"ok": True}


async def test_a_prompt_and_a_resource_are_offered(connect) -> None:
    async with connect() as agent:
        prompts = {p.name for p in (await agent.list_prompts()).prompts}
        assert {"write_a_novel", "continue_the_novel", "repair_stale_scenes"} <= prompts
        novel = data(await call(agent, "novelist_create_novel", title="One", language="en"))["id"]
        outline = await agent.read_resource(f"novelist://novels/{novel}/outline")
        assert "chapters" in outline.contents[0].text


# --- the remote endpoint -------------------------------------------------------------------------

HEADERS = {"Content-Type": "application/json", "Accept": "application/json, text/event-stream"}


async def rpc(client, token, method, params=None, request_id=1):
    headers = dict(HEADERS)
    if token is not None:
        headers["Authorization"] = f"Bearer {token}"
    return await client.post(
        "/mcp",
        json={"jsonrpc": "2.0", "id": request_id, "method": method, "params": params or {}},
        headers=headers,
    )


async def test_the_remote_endpoint_needs_a_token_and_serves_each_caller_as_themselves(
    app, sessions
) -> None:
    first, first_id = await make_token(sessions, agent=True)
    second, second_id = await make_token(sessions, agent=True)
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as client:
        none = await rpc(client, None, "tools/list")
        assert none.status_code == 401 and none.json()["code"] == "auth.missing_token"
        bad = await rpc(client, "nvl_" + "x" * 40, "tools/list")
        assert bad.status_code == 401 and bad.json()["code"] == "auth.invalid_token"

        token_a = first["Authorization"].removeprefix("Bearer ")
        token_b = second["Authorization"].removeprefix("Bearer ")
        listed = await rpc(client, token_a, "tools/list")
        assert listed.status_code == 200, listed.text
        names = {t["name"] for t in listed.json()["result"]["tools"]}
        assert "novelist_commit_scene" in names

        for token, expected in ((token_a, first_id), (token_b, second_id), (token_a, first_id)):
            who = await rpc(
                client, token, "tools/call", {"name": "novelist_whoami", "arguments": {}}
            )
            result = who.json()["result"]
            assert not result.get("isError"), result
            assert result["structuredContent"]["token_id"] == expected
            assert result["structuredContent"]["agent"] is True
    await app.state.mcp.aclose()


async def test_a_revoked_token_is_refused_at_once(app, sessions) -> None:
    headers, token_id = await make_token(sessions, agent=True)
    token = headers["Authorization"].removeprefix("Bearer ")
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as client:
        assert (await rpc(client, token, "tools/list")).status_code == 200
        async with SqlUnitOfWork(sessions) as uow:
            await uow.tokens.revoke(token_id)
            await uow.commit()
        assert (await rpc(client, token, "tools/list")).status_code == 401
    await app.state.mcp.aclose()
