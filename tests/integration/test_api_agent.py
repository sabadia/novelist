"""An outside agent writes a novel through the API, playing the roles itself (ADR 0013).

The test is the agent: it asks for each role's task, answers it, and sends the answer back. No model
runs anywhere, and the server checks everything the agent sends.
"""

import httpx2
import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.api.app import create_app
from novelist.domain.jobs import JobKind
from tests.integration.test_agent_boundary import make_token
from tests.integration.test_pipeline import new_job

pytestmark = pytest.mark.integration

SENTENCE = "Mara walked to the harbor and counted the ropes by the lamp."
PROSE = " ".join([SENTENCE, "The keeper watched the water and said nothing."] * 14)
HAND = "Mara raised her right hand to the lamp and the keeper watched her do it."
HAND_PROSE = " ".join([HAND, "The tide came in and the ropes creaked at the quay."] * 14)

BIBLE = {
    "premise": "A clerk counts ropes for a keeper.",
    "style_guide": "Plain and close.",
    "characters": [
        {"name": "Mara", "description": "A clerk who lost her right hand.", "aliases": []},
        {"name": "Corin", "description": "The harbor keeper.", "aliases": []},
    ],
    "locations": [{"name": "Harbor", "description": "A grey harbor with a lamp."}],
    "world_rules": ["Ropes are counted at dusk."],
    "arcs": ["Mara learns what the keeper hides."],
    "facts": [{"subject": "Mara", "predicate": "injury", "value": "right_hand:lost"}],
}
OUTLINE = {
    "chapters": [
        {
            "title": "Dusk",
            "summary": "Mara counts the ropes.",
            "scenes": ["Mara counts the ropes at the harbor.", "Mara meets Corin at the lamp."],
        }
    ]
}


@pytest.fixture
async def client(engine):
    app = create_app(engine=engine)
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as c:
        yield c


async def start(client, sessions):
    agent, _ = await make_token(sessions, agent=True)
    made = await client.post(
        "/v1/novels",
        json={"title": "Tide", "language": "en", "premise": "A clerk and a keeper."},
        headers=agent,
    )
    assert made.status_code == 201, made.text
    return agent, made.json()["id"]


async def ids(client, agent, novel):
    entities = (await client.get(f"/v1/novels/{novel}/entities", headers=agent)).json()["items"]
    by_name = {e["name"]: e["id"] for e in entities}
    outline = (await client.get(f"/v1/novels/{novel}/outline", headers=agent)).json()
    chapter = outline["chapters"][0]
    return by_name, chapter["id"], [s["id"] for s in chapter["scenes"]]


async def written(client, agent, novel):
    """The bible and outline stored through the agent endpoints."""
    assert (
        await client.post(f"/v1/novels/{novel}/agent/bible", json=BIBLE, headers=agent)
    ).status_code == 201
    assert (
        await client.post(f"/v1/novels/{novel}/agent/outline", json=OUTLINE, headers=agent)
    ).status_code == 201
    return await ids(client, agent, novel)


def submission(names, prose=PROSE, **extra):
    mara, harbor = names["Mara"], names["Harbor"]
    return {
        "prose": prose,
        "claims": [
            {
                "subject": mara,
                "predicate": "located_at",
                "object_entity": harbor,
                "quote": SENTENCE,
            }
        ],
        "delta": {
            "ordinal": 0,
            "location": harbor,
            "appearances": [{"character": mara}],
        },
        **extra,
    }


async def test_an_agent_writes_a_scene_from_the_bible_to_a_published_revision(
    client, sessions
) -> None:
    agent, novel = await start(client, sessions)
    architect = await client.get(
        f"/v1/novels/{novel}/agent/playbook", params={"role": "architect"}, headers=agent
    )
    assert architect.status_code == 200 and "story bible" in architect.json()["task"]
    assert "characters" in architect.json()["output_schema"]["properties"]
    names, chapter, scenes = await written(client, agent, novel)

    brief = await client.get(f"/v1/novels/{novel}/scenes/{scenes[0]}/agent/brief", headers=agent)
    assert brief.status_code == 200 and brief.headers["ETag"] == '"none"'
    assert brief.json()["has_prose"] is False and "Scene brief" in brief.json()["plan"]["task"]

    plan = {"goal": "Count the ropes", "pov": "Mara", "beats": ["She counts", "The keeper looks"]}
    context = await client.post(
        f"/v1/novels/{novel}/scenes/{scenes[0]}/agent/context", json=plan, headers=agent
    )
    assert context.status_code == 200
    packet = context.json()
    assert names["Mara"] in packet["on_stage"] and packet["words"] == [500, 800]
    assert "Write in English" in packet["draft"]["task"]

    first = await client.post(
        f"/v1/novels/{novel}/scenes/{scenes[0]}/agent/check",
        json={"prose": PROSE},
        headers=agent,
    )
    assert first.status_code == 200
    report = first.json()
    assert report["draft_problems"] == [] and report["extract"]["task"]
    assert [t["name"] for t in report["reviews"]] == ["validate"]

    checked = await client.post(
        f"/v1/novels/{novel}/scenes/{scenes[0]}/agent/check",
        json=submission(names),
        headers=agent,
    )
    assert checked.json()["ready"] is True and checked.json()["claims_found"] == 1

    done = await client.post(
        f"/v1/novels/{novel}/scenes/{scenes[0]}/agent/commit",
        json=submission(names),
        headers={**agent, "If-Match": '"none"'},
    )
    assert done.status_code == 200, done.text
    published = done.json()["published"]
    assert len(published["added"]) == 1 and published["claims"] == 1
    assert done.headers["ETag"] == f'"{published["revision_id"]}"'

    text = await client.get(f"/v1/novels/{novel}/scenes/{scenes[0]}/text", headers=agent)
    assert text.json()["text"] == PROSE and text.json()["author"] == "model"
    canon = await client.get(
        f"/v1/novels/{novel}/canon", params={"subject": names["Mara"]}, headers=agent
    )
    assert any(a["predicate"] == "located_at" for a in canon.json()["items"])

    # The same base again is stale: the scene has moved on.
    again = await client.post(
        f"/v1/novels/{novel}/scenes/{scenes[0]}/agent/commit",
        json=submission(names),
        headers={**agent, "If-Match": '"none"'},
    )
    assert again.status_code == 412 and again.json()["code"] == "manuscript.stale_revision"
    assert again.json()["current_revision"] == published["revision_id"]

    recalled = await client.get(
        f"/v1/novels/{novel}/agent/recall",
        params={"q": "ropes by the lamp at the harbor", "before": 100},
        headers=agent,
    )
    assert recalled.status_code == 200 and recalled.json()
    assert recalled.json()[0]["revision_id"] == published["revision_id"]

    summary = await client.put(
        f"/v1/novels/{novel}/chapters/{chapter}/agent/summary",
        json={"summary": "Mara counted the ropes."},
        headers=agent,
    )
    assert summary.status_code == 200
    shown = await client.get(f"/v1/novels/{novel}/chapters/{chapter}", headers=agent)
    assert shown.json()["summary"] == "Mara counted the ropes."


async def test_the_server_refuses_what_breaks_the_guard_or_canon(client, sessions) -> None:
    agent, novel = await start(client, sessions)
    names, _, scenes = await written(client, agent, novel)
    url = f"/v1/novels/{novel}/scenes/{scenes[0]}/agent"

    short = await client.post(
        f"{url}/commit", json={"prose": "Too short."}, headers={**agent, "If-Match": '"none"'}
    )
    assert short.status_code == 422 and short.json()["code"] == "agent.submission_refused"
    assert short.json()["draft_problems"] and "Too short" not in short.text

    mara = names["Mara"]
    hand = submission(names, HAND_PROSE)
    hand["claims"] = []
    hand["delta"]["uses"] = [{"character": mara, "uses": "right_hand"}]
    report = (await client.post(f"{url}/check", json=hand, headers=agent)).json()
    assert report["ready"] is False and report["unresolved"] == 1
    assert report["blocking"][0]["code"] == "continuity.injury_contradicted"
    assert report["suspicion_review"] and report["repair"]
    refused = await client.post(f"{url}/commit", json=hand, headers={**agent, "If-Match": '"none"'})
    assert refused.status_code == 422 and refused.json()["unresolved"] == 1

    dismissed = await client.post(
        f"{url}/check", json={**hand, "suspicion_findings": []}, headers=agent
    )
    assert dismissed.json()["ready"] is True and dismissed.json()["advisory"]

    confirmed = {
        **hand,
        "suspicion_findings": [
            {"evidence": HAND, "reason": "She has no right hand.", "repair": "x"}
        ],
    }
    still = (await client.post(f"{url}/check", json=confirmed, headers=agent)).json()
    assert still["ready"] is False and still["advisory"] == []

    accepted = await client.post(
        f"{url}/commit",
        params={"accept_unresolved": 1},
        json=hand,
        headers={**agent, "If-Match": '"none"'},
    )
    assert accepted.status_code == 200 and accepted.json()["report"]["unresolved"] == 1


async def test_a_job_that_writes_blocks_the_agent_until_it_ends(client, sessions) -> None:
    agent, novel = await start(client, sessions)
    names, _, scenes = await written(client, agent, novel)
    await new_job(sessions, JobKind.GENERATE, novel_id=novel)
    r = await client.post(
        f"/v1/novels/{novel}/scenes/{scenes[0]}/agent/commit",
        json=submission(names),
        headers={**agent, "If-Match": '"none"'},
    )
    assert r.status_code == 409 and r.json()["code"] == "novel.has_active_jobs"


async def test_the_bible_and_the_outline_can_be_stored_once(client, sessions) -> None:
    agent, novel = await start(client, sessions)
    await written(client, agent, novel)
    for what, body in (("bible", BIBLE), ("outline", OUTLINE)):
        r = await client.post(f"/v1/novels/{novel}/agent/{what}", json=body, headers=agent)
        assert r.status_code == 409 and r.json()["code"] == "agent.already_there"


async def test_an_agent_edit_marks_the_later_scenes_and_a_person_edit_can_be_read(
    client, sessions
) -> None:
    agent, novel = await start(client, sessions)
    names, _, scenes = await written(client, agent, novel)
    url = f"/v1/novels/{novel}/scenes"
    first = await client.post(
        f"{url}/{scenes[0]}/agent/commit",
        json=submission(names),
        headers={**agent, "If-Match": '"none"'},
    )
    revision = first.json()["published"]["revision_id"]

    human = await client.put(
        f"{url}/{scenes[0]}/text",
        json={"text": PROSE.replace("harbor", "quay")},
        headers={**agent, "If-Match": f'"{revision}"'},
    )
    assert human.status_code == 200
    read = await client.post(
        f"{url}/{scenes[0]}/agent/commit",
        json={"claims": [], "delta": {"ordinal": 0}},
        headers={**agent, "If-Match": human.headers["ETag"]},
    )
    assert read.status_code == 200
    assert read.json()["published"]["revision_id"] == human.json()["id"]
    assert read.json()["published"]["retracted"]  # the harbor fact is gone with the old words
    brief = await client.get(f"{url}/{scenes[0]}/agent/repair-brief", headers=agent)
    assert brief.status_code == 200 and brief.json()["stale"] is False


async def test_the_api_has_no_role_agent_to_run(engine) -> None:
    """The agent endpoints work with the worker's storage, floor and embedder, never its models."""
    from types import SimpleNamespace
    from typing import cast

    from fastapi import Request

    from novelist.agents.runner import UnconfiguredRunner
    from novelist.api.deps import get_agent_services

    app = create_app(engine=engine)
    services = await get_agent_services(cast("Request", SimpleNamespace(app=app)))
    assert isinstance(services.runner, UnconfiguredRunner)


async def test_the_floor_applies_to_an_agent_writing_an_explicit_novel(engine, sessions) -> None:
    from novelist.config import Settings

    app = create_app(Settings(adult_content=True), engine=engine)
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    async with httpx2.AsyncClient(transport=transport, base_url="http://test") as client:
        agent, _ = await make_token(sessions, agent=True, adult=True)
        novel = (
            await client.post(
                "/v1/novels",
                json={
                    "title": "T",
                    "language": "en",
                    "content": {"genre": "erotica", "rating": "explicit", "lanes": ["swap"]},
                },
                headers=agent,
            )
        ).json()["id"]
        chapter = (
            await client.post(f"/v1/novels/{novel}/chapters", json={"title": "One"}, headers=agent)
        ).json()["id"]
        scene = (
            await client.post(
                f"/v1/novels/{novel}/chapters/{chapter}/scenes", json={"brief": "x"}, headers=agent
            )
        ).json()["id"]
        prose = " ".join(["Mara was a sixteen-year-old with a ladder by the lamp."] * 70)
        url = f"/v1/novels/{novel}/scenes/{scene}/agent"
        checked = await client.post(f"{url}/check", json={"prose": prose}, headers=agent)
        assert checked.status_code == 200
        assert checked.json()["floor_codes"] == ["floor.minor"] and not checked.json()["ready"]
        refused = await client.post(
            f"{url}/commit", json={"prose": prose}, headers={**agent, "If-Match": '"none"'}
        )
        assert refused.status_code == 422 and refused.json()["floor_codes"] == ["floor.minor"]
        assert "sixteen" not in refused.text
        plain = await client.get(f"/v1/novels/{novel}/scenes/{scene}/text", headers=agent)
        assert plain.status_code == 404  # nothing was written


class FakeClassifier:
    """What the server's safety classifier does: it answers with floor codes, and it is asked with
    no job, because an outside agent's call is charged to the novel."""

    def __init__(self, codes: tuple[str, ...] = (), fail: bool = False) -> None:
        self.codes, self.fail = codes, fail
        self.calls: list[tuple[str, str | None]] = []

    async def classify(self, text: str, *, novel_id: str, job_id: str | None) -> tuple[str, ...]:
        from novelist.application.ports import SafetyClassifierError

        self.calls.append((novel_id, job_id))
        if self.fail:
            raise SafetyClassifierError("no verdict")
        return self.codes


class Live:
    """Stands in for the saved model configuration: the server's services with a classifier."""

    def __init__(self, classifier: FakeClassifier, sessions) -> None:
        from dataclasses import replace

        from novelist.agents.runner import UnconfiguredRunner
        from novelist.workflows.services import Services

        self._services = Services(
            uow=lambda: SqlUnitOfWork(sessions), runner=UnconfiguredRunner(), classifier=classifier
        )
        self._replace = replace

    async def current(self):
        return self._services


async def explicit_scene(client, agent):
    novel = (
        await client.post(
            "/v1/novels",
            json={
                "title": "T",
                "language": "en",
                "content": {"genre": "erotica", "rating": "explicit", "lanes": ["swap"]},
            },
            headers=agent,
        )
    ).json()["id"]
    chapter = (
        await client.post(f"/v1/novels/{novel}/chapters", json={"title": "One"}, headers=agent)
    ).json()["id"]
    scene = (
        await client.post(
            f"/v1/novels/{novel}/chapters/{chapter}/scenes", json={"brief": "x"}, headers=agent
        )
    ).json()["id"]
    return novel, scene


async def with_classifier(engine, sessions, classifier):
    from novelist.config import Settings

    app = create_app(Settings(adult_content=True), engine=engine)
    app.state.agent_live = Live(classifier, sessions)
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    client = httpx2.AsyncClient(transport=transport, base_url="http://test")
    agent, _ = await make_token(sessions, agent=True, adult=True)
    return client, agent


PLAIN = " ".join(["Mara carried the lamp up the stair and counted the ropes by the quay."] * 40)


async def test_the_safety_classifier_checks_an_agents_commit_and_is_charged_to_the_novel(
    engine, sessions
) -> None:
    classifier = FakeClassifier()
    client, agent = await with_classifier(engine, sessions, classifier)
    async with client:
        novel, scene = await explicit_scene(client, agent)
        url = f"/v1/novels/{novel}/scenes/{scene}/agent"
        checked = await client.post(f"{url}/check", json={"prose": PLAIN}, headers=agent)
        assert checked.json()["classifier_on_commit"] is True
        assert classifier.calls == []  # a dry run costs no model call
        done = await client.post(
            f"{url}/commit", json={"prose": PLAIN}, headers={**agent, "If-Match": '"none"'}
        )
        assert done.status_code == 200, done.text
        assert classifier.calls == [(novel, None)]  # asked once, for the novel, with no job


async def test_a_text_the_classifier_refuses_is_not_saved(engine, sessions) -> None:
    client, agent = await with_classifier(engine, sessions, FakeClassifier(("floor.minor",)))
    async with client:
        novel, scene = await explicit_scene(client, agent)
        refused = await client.post(
            f"/v1/novels/{novel}/scenes/{scene}/agent/commit",
            json={"prose": PLAIN},
            headers={**agent, "If-Match": '"none"'},
        )
        assert refused.status_code == 422
        assert refused.json()["floor_codes"] == ["floor.minor"]
        text = await client.get(f"/v1/novels/{novel}/scenes/{scene}/text", headers=agent)
        assert text.status_code == 404


async def test_a_classifier_that_cannot_answer_fails_closed(engine, sessions) -> None:
    client, agent = await with_classifier(engine, sessions, FakeClassifier(fail=True))
    async with client:
        novel, scene = await explicit_scene(client, agent)
        refused = await client.post(
            f"/v1/novels/{novel}/scenes/{scene}/agent/commit",
            json={"prose": PLAIN},
            headers={**agent, "If-Match": '"none"'},
        )
        assert refused.status_code == 409
        assert refused.json()["code"] == "floor.classifier_unavailable"
        text = await client.get(f"/v1/novels/{novel}/scenes/{scene}/text", headers=agent)
        assert text.status_code == 404
