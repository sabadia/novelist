"""The MCP server: tools, prompts and resources for an LLM agent that writes a novel with Novelist.

The agent plays Novelist's role agents itself. Novelist keeps the story: the bible, canon with
evidence, the context for each scene, recall, and the checks that run on everything the agent sends
(ADR 0013). No tool here runs one of Novelist's own agents; the API would refuse it anyway.
"""

from __future__ import annotations

import json
from collections.abc import Callable
from pathlib import Path
from typing import Annotated, Any

from mcp.server import MCPServer
from mcp.types import ToolAnnotations
from pydantic import Field

from novelist.agents.roles import Claim, Finding, Outline, ScenePlan, StoryBible
from novelist.application.routing import Role
from novelist.domain.validation import SceneDelta
from novelist.mcp.bench import Workbench

WORKFLOW = (Path(__file__).with_name("workflow.md")).read_text(encoding="utf-8").strip()

READ = ToolAnnotations(read_only_hint=True, open_world_hint=False)
WRITE = ToolAnnotations(read_only_hint=False, destructive_hint=False, open_world_hint=False)
ANY = ToolAnnotations(read_only_hint=False, destructive_hint=True, open_world_hint=False)

NovelId = Annotated[str, Field(description="The novel's id.")]
SceneId = Annotated[str, Field(description="The scene's id.")]
Branch = Annotated[str | None, Field(description="The branch to work on, by name. Default: main.")]


def _wrap(result: Any) -> dict[str, Any]:
    return result if isinstance(result, dict) else {"items": result}


def _submission(
    prose: str | None,
    claims: list[Claim] | None,
    delta: SceneDelta | None,
    findings: list[Finding] | None,
    suspicion_findings: list[Finding] | None,
) -> dict[str, Any]:
    body: dict[str, Any] = {
        "claims": [c.model_dump(mode="json") for c in claims or []],
        "findings": None if findings is None else [f.model_dump(mode="json") for f in findings],
        "suspicion_findings": None
        if suspicion_findings is None
        else [f.model_dump(mode="json") for f in suspicion_findings],
    }
    if prose is not None:
        body["prose"] = prose
    if delta is not None:
        body["delta"] = delta.model_dump(mode="json")
    return body


def build_server(bench: Callable[[], Workbench], *, name: str = "novelist") -> MCPServer:
    """The server. ``bench`` gives the workbench of the caller of the moment."""
    mcp = MCPServer(name, instructions=WORKFLOW)

    async def run(operation: str, **kw: Any) -> dict[str, Any]:
        return _wrap(await bench().call(operation, **kw))

    # --- finding your way ---------------------------------------------------------------------

    @mcp.tool(annotations=READ)
    async def novelist_whoami() -> dict[str, Any]:
        """Who this connection is: its role, the novels it reaches, and whether it is an agent."""
        return await run("tokens.me")

    @mcp.tool(annotations=READ)
    async def novelist_list_novels(
        cursor: str | None = None, limit: Annotated[int, Field(ge=1, le=200)] = 50
    ) -> dict[str, Any]:
        """The novels this connection can reach, newest first."""
        return await run("novels.list_novels", query={"cursor": cursor, "limit": limit})

    @mcp.tool(annotations=READ)
    async def novelist_show_novel(novel_id: NovelId) -> dict[str, Any]:
        """A novel: title, language, premise, style, world rules, arcs and content settings."""
        return await run("novels.get_novel", path={"novel_id": novel_id})

    @mcp.tool(annotations=WRITE)
    async def novelist_create_novel(
        title: str,
        language: Annotated[str, Field(description="en or bn.")],
        premise: str = "",
        style_guide: str = "",
        content: Annotated[
            dict[str, Any] | None,
            Field(description="Genre, rating, form and lanes. Leave out for a plain novel."),
        ] = None,
    ) -> dict[str, Any]:
        """Start a novel. Then write its bible and outline."""
        body: dict[str, Any] = {
            "title": title,
            "language": language,
            "premise": premise,
            "style_guide": style_guide,
        }
        if content is not None:
            body["content"] = content
        return await run("novels.create_novel", body=body)

    # --- the roles ----------------------------------------------------------------------------

    @mcp.tool(annotations=READ)
    async def novelist_get_playbook(
        novel_id: NovelId,
        role: Annotated[Role, Field(description="The role to play.")],
        chapters: Annotated[int, Field(ge=1, le=200, description="For the outliner.")] = 10,
        scenes_per_chapter: Annotated[int, Field(ge=1, le=50, description="For the outliner.")] = 3,
    ) -> dict[str, Any]:
        """A role's instructions in the novel's language, genre guidance, the JSON Schema of its
        answer and, for the architect and outliner, its task."""
        query = {"role": role.value, "chapters": chapters, "scenes_per_chapter": scenes_per_chapter}
        return await run("agent.get_playbook", path={"novel_id": novel_id}, query=query)

    @mcp.tool(annotations=WRITE)
    async def novelist_submit_bible(novel_id: NovelId, bible: StoryBible) -> dict[str, Any]:
        """The architect's answer: premise, voice, characters, places, rules, arcs and hard facts
        (an injury is predicate injury, value like right_hand:lost). Stored once per novel."""
        return await run(
            "agent.submit_bible", path={"novel_id": novel_id}, body=bible.model_dump(mode="json")
        )

    @mcp.tool(annotations=WRITE)
    async def novelist_submit_outline(novel_id: NovelId, outline: Outline) -> dict[str, Any]:
        """The outliner's answer: chapters, each with a title, a summary and one brief per scene.
        Stored once; add more later with novelist_add_chapter and novelist_add_scene."""
        return await run(
            "agent.submit_outline",
            path={"novel_id": novel_id},
            body=outline.model_dump(mode="json"),
        )

    @mcp.tool(annotations=READ)
    async def novelist_get_outline(novel_id: NovelId, branch: Branch = None) -> dict[str, Any]:
        """The chapters and scenes with their ids, briefs, head revisions and stale marks."""
        return await run(
            "manuscript.get_outline", path={"novel_id": novel_id}, query={"branch": branch}
        )

    @mcp.tool(annotations=READ)
    async def novelist_scene_brief(
        novel_id: NovelId, scene_id: SceneId, branch: Branch = None
    ) -> dict[str, Any]:
        """What the planner is told about a scene, its task, the entity ids, and head_revision_id
        (pass it as base_revision when you commit)."""
        return await run(
            "agent.get_scene_brief",
            path={"novel_id": novel_id, "scene_id": scene_id},
            query={"branch": branch},
        )

    @mcp.tool(annotations=READ)
    async def novelist_scene_context(
        novel_id: NovelId, scene_id: SceneId, plan: ScenePlan, branch: Branch = None
    ) -> dict[str, Any]:
        """Send your scene plan. Returns the context to write from (canon for the characters on
        stage, due rules, recalled passages, summaries, the end of the previous scene) and the
        drafting task with the word range."""
        return await run(
            "agent.build_context",
            path={"novel_id": novel_id, "scene_id": scene_id},
            query={"branch": branch},
            body=plan.model_dump(mode="json"),
        )

    @mcp.tool(annotations=READ)
    async def novelist_check_scene(
        novel_id: NovelId,
        scene_id: SceneId,
        prose: Annotated[
            str | None, Field(description="The scene. Leave out to check its current text.")
        ] = None,
        claims: list[Claim] | None = None,
        delta: SceneDelta | None = None,
        findings: list[Finding] | None = None,
        suspicion_findings: list[Finding] | None = None,
        branch: Branch = None,
    ) -> dict[str, Any]:
        """A dry run; nothing is saved. With the prose alone it returns the extractor's and
        validator's tasks. With claims, delta and findings it returns the violations, the repair
        task and ready=true when a commit would be accepted. A claim's quote must be copied exactly
        from the prose; use entity ids, never names."""
        return await run(
            "agent.check_scene",
            path={"novel_id": novel_id, "scene_id": scene_id},
            query={"branch": branch},
            body=_submission(prose, claims, delta, findings, suspicion_findings),
        )

    @mcp.tool(annotations=WRITE)
    async def novelist_commit_scene(
        novel_id: NovelId,
        scene_id: SceneId,
        prose: Annotated[
            str | None,
            Field(description="The scene. Leave out to read the scene's current text into canon."),
        ] = None,
        claims: list[Claim] | None = None,
        delta: SceneDelta | None = None,
        findings: list[Finding] | None = None,
        suspicion_findings: list[Finding] | None = None,
        base_revision: Annotated[
            str | None,
            Field(
                description="head_revision_id from novelist_scene_brief, or 'none' for a scene "
                "without prose. Default: the current head."
            ),
        ] = None,
        accept_unresolved: Annotated[int, Field(ge=0, le=100)] = 0,
        branch: Branch = None,
    ) -> dict[str, Any]:
        """Publish the scene and the facts it establishes. The same checks run again; a text that
        breaks the draft guard or the safety floor, or has more unresolved problems than
        accept_unresolved, is refused. What the old text established is retracted and later scenes
        it leaves out of step are marked."""
        tag = None if base_revision is None else f'"{base_revision.strip(chr(34))}"'
        return await run(
            "agent.commit_scene",
            path={"novel_id": novel_id, "scene_id": scene_id},
            query={"branch": branch, "accept_unresolved": accept_unresolved},
            body=_submission(prose, claims, delta, findings, suspicion_findings),
            if_match=tag,
        )

    @mcp.tool(annotations=WRITE)
    async def novelist_save_chapter_summary(
        novel_id: NovelId,
        chapter_id: Annotated[str, Field(description="The chapter's id.")],
        summary: Annotated[str, Field(description="The chapter in a short paragraph.")],
        branch: Branch = None,
    ) -> dict[str, Any]:
        """The summarizer's answer: what later scenes are told about this chapter."""
        return await run(
            "agent.put_chapter_summary",
            path={"novel_id": novel_id, "chapter_id": chapter_id},
            query={"branch": branch},
            body={"summary": summary},
        )

    # --- memory -------------------------------------------------------------------------------

    @mcp.tool(annotations=READ)
    async def novelist_recall(
        novel_id: NovelId,
        query: Annotated[str, Field(description="What to look for.")],
        before: Annotated[
            int | None, Field(ge=0, description="Only scenes with an ordinal before this one.")
        ] = None,
        limit: Annotated[int, Field(ge=1, le=50)] = 8,
        branch: Branch = None,
    ) -> dict[str, Any]:
        """Earlier passages that bear on a question, by entity, words, similar words and meaning."""
        return await run(
            "agent.recall_passages",
            path={"novel_id": novel_id},
            query={"q": query, "before": before, "limit": limit, "branch": branch},
        )

    @mcp.tool(annotations=READ)
    async def novelist_search_canon(
        novel_id: NovelId,
        text: Annotated[str | None, Field(description="Words to look for in the facts.")] = None,
        subject: Annotated[str | None, Field(description="An entity id.")] = None,
        predicate: str | None = None,
        status: Annotated[str | None, Field(description="active, stale or retracted.")] = None,
        as_of: Annotated[int | None, Field(description="What held at this scene ordinal.")] = None,
        limit: Annotated[int, Field(ge=1, le=200)] = 50,
        branch: Branch = None,
    ) -> dict[str, Any]:
        """Facts the story has established, each with its evidence."""
        query = {
            "text": text,
            "subject": subject,
            "predicate": predicate,
            "status": status,
            "as_of": as_of,
            "limit": limit,
            "branch": branch,
        }
        return await run("canon.search_canon", path={"novel_id": novel_id}, query=query)

    @mcp.tool(annotations=READ)
    async def novelist_list_entities(
        novel_id: NovelId,
        kind: Annotated[
            str | None, Field(description="character, location, item or group.")
        ] = None,
    ) -> dict[str, Any]:
        """The story bible's entities with their ids."""
        return await run(
            "bible.list_entities", path={"novel_id": novel_id}, query={"kind": kind, "limit": 200}
        )

    @mcp.tool(annotations=READ)
    async def novelist_get_scene_text(
        novel_id: NovelId, scene_id: SceneId, branch: Branch = None
    ) -> dict[str, Any]:
        """A scene's current prose and its head revision."""
        return await run(
            "manuscript.get_text",
            path={"novel_id": novel_id, "scene_id": scene_id},
            query={"branch": branch},
        )

    # --- after an edit ------------------------------------------------------------------------

    @mcp.tool(annotations=READ)
    async def novelist_get_impact(novel_id: NovelId, branch: Branch = None) -> dict[str, Any]:
        """The scenes an edit may have left out of step with canon, with the reason."""
        return await run("impact.get_impact", path={"novel_id": novel_id}, query={"branch": branch})

    @mcp.tool(annotations=READ)
    async def novelist_repair_brief(
        novel_id: NovelId, scene_id: SceneId, branch: Branch = None
    ) -> dict[str, Any]:
        """What changed under a stale scene and the task to repair it. Rewrite the scene and
        commit it: a new revision clears the stale mark."""
        return await run(
            "agent.get_repair_brief",
            path={"novel_id": novel_id, "scene_id": scene_id},
            query={"branch": branch},
        )

    @mcp.tool(annotations=WRITE)
    async def novelist_dismiss_impact(
        novel_id: NovelId, scene_id: SceneId, branch: Branch = None
    ) -> dict[str, Any]:
        """Mark a stale scene as fine as it is. Committing a rewrite clears the mark too."""
        return await run(
            "impact.dismiss",
            path={"novel_id": novel_id, "scene_id": scene_id},
            query={"branch": branch},
        )

    # --- the manuscript -----------------------------------------------------------------------

    @mcp.tool(annotations=WRITE)
    async def novelist_add_chapter(
        novel_id: NovelId, title: str = "", outline: str = ""
    ) -> dict[str, Any]:
        """Add a chapter at the end."""
        return await run(
            "manuscript.create_chapter",
            path={"novel_id": novel_id},
            body={"title": title, "outline": outline},
        )

    @mcp.tool(annotations=WRITE)
    async def novelist_add_scene(
        novel_id: NovelId,
        chapter_id: Annotated[str, Field(description="The chapter's id; it must be the last.")],
        brief: str = "",
        heat: Annotated[int | None, Field(ge=0, le=4)] = None,
    ) -> dict[str, Any]:
        """Add a scene at the end of the last chapter."""
        return await run(
            "manuscript.create_scene",
            path={"novel_id": novel_id, "chapter_id": chapter_id},
            body={"brief": brief, "heat": heat},
        )

    # --- everything else ----------------------------------------------------------------------

    @mcp.tool(annotations=READ)
    async def novelist_find_operations(
        query: Annotated[
            str | None,
            Field(description="Words to look for in an operation's name, path and summary."),
        ] = None,
        operation: Annotated[
            str | None, Field(description="An operation id, for its parameters and body schema.")
        ] = None,
    ) -> dict[str, Any]:
        """The other operations of Novelist an agent may call with novelist_call: the bible,
        threads, foreshadowing, branches, exports, tokens, spend and more. Give `operation` for the
        full description of one."""
        catalog = bench().catalog
        if operation is not None:
            return bench().operation(operation).detail()
        found = catalog.find(query) if query else catalog.all()
        return {"operations": [op.brief() for op in found]}

    @mcp.tool(annotations=ANY)
    async def novelist_call(
        operation: Annotated[
            str, Field(description="An operation id from novelist_find_operations.")
        ],
        path_params: Annotated[dict[str, Any] | None, Field(description="e.g. novel_id.")] = None,
        query: dict[str, Any] | None = None,
        body: Any = None,
        if_match: Annotated[
            str | None,
            Field(description="The ETag you read. Default: the object's current one."),
        ] = None,
    ) -> dict[str, Any]:
        """Call any operation an outside agent may use, such as editing the bible, forking a branch,
        exporting or deleting. Changes are real: ask the person before deleting anything."""
        return await run(operation, path=path_params, query=query, body=body, if_match=if_match)

    # --- prompts ------------------------------------------------------------------------------

    @mcp.prompt()
    def write_a_novel(title: str, language: str = "en", premise: str = "") -> str:
        """Start a new novel and write it from the bible to the last scene."""
        return (
            f"Write a novel with Novelist: {title!r} in language {language!r}. Premise: "
            f"{premise or '(ask me)'}\n\n{WORKFLOW}"
        )

    @mcp.prompt()
    def continue_the_novel(novel_id: str) -> str:
        """Pick up a novel where it stands and write the scenes that have no prose."""
        return (
            f"Continue the Novelist novel {novel_id}. Read it with novelist_show_novel and "
            "novelist_get_outline, find the first scene without prose and write them in order.\n\n"
            + WORKFLOW
        )

    @mcp.prompt()
    def repair_stale_scenes(novel_id: str) -> str:
        """Bring the scenes an edit left out of step back in line with canon."""
        return (
            f"In the Novelist novel {novel_id}, call novelist_get_impact. For each stale scene, "
            "call novelist_repair_brief, rewrite only what conflicts, check and commit it with "
            "novelist_commit_scene (that clears its mark); if a scene is fine as it is, call "
            "novelist_dismiss_impact instead."
        )

    # --- resources ----------------------------------------------------------------------------

    def _text(data: Any) -> str:
        return json.dumps(data, ensure_ascii=False, indent=2)

    @mcp.resource("novelist://novels/{novel_id}/outline", mime_type="application/json")
    async def outline_resource(novel_id: str) -> str:
        """The chapters and scenes of a novel."""
        return _text(await bench().call("manuscript.get_outline", path={"novel_id": novel_id}))

    @mcp.resource("novelist://novels/{novel_id}/bible", mime_type="application/json")
    async def bible_resource(novel_id: str) -> str:
        """The novel's premise, style, rules, arcs and entities."""
        b = bench()
        path = {"novel_id": novel_id}
        return _text(
            {
                "novel": await b.call("novels.get_novel", path=path),
                "entities": await b.call("bible.list_entities", path=path, query={"limit": 200}),
            }
        )

    @mcp.resource("novelist://novels/{novel_id}/scenes/{scene_id}", mime_type="text/plain")
    async def scene_resource(novel_id: str, scene_id: str) -> str:
        """A scene's current prose."""
        result = await bench().call(
            "manuscript.get_text", path={"novel_id": novel_id, "scene_id": scene_id}
        )
        return str(result["text"])

    return mcp
