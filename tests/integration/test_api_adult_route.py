"""Job submission for an explicit novel: only when the configured models could serve it."""

import datetime as dt
from pathlib import Path

import httpx2
import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.api.app import create_app
from novelist.config import Settings
from novelist.domain.auth import Role, TokenRecord, new_token
from novelist.domain.content import ContentProfile, Genre, Rating
from novelist.domain.ids import new_id
from novelist.domain.manuscript import Novel

pytestmark = pytest.mark.integration

EXPLICIT = ContentProfile(genre=Genre.EROTICA, rating=Rating.EXPLICIT)
ENTRY = (
    '[[tiers.{tier}]]\nprovider = "openai-compatible"\nmodel = "m-{tier}"\n'
    'base_url = "https://gateway.example/v1"\napi_key_env = "K"\n'
    'input_usd_per_mtok = "1"\noutput_usd_per_mtok = "2"\n{flag}\n'
)
CLASSIFIER = (
    '[classifier]\nmodel = "g"\nbase_url = "https://gateway.example/v1"\n'
    'api_key_env = "K"\nuncensored = true\n'
)
SETUP = {"brief": "A clerk and a keeper.", "chapters": 1, "scenes_per_chapter": 1}


def models(*, premium: bool, economy: bool, classifier: bool) -> str:
    flag = lambda on: "uncensored = true" if on else ""  # noqa: E731
    return (
        ENTRY.format(tier="premium", flag=flag(premium))
        + ENTRY.format(tier="economy", flag=flag(economy))
        + (CLASSIFIER if classifier else "")
    )


class Recorder:
    def __init__(self) -> None:
        self.enqueued: list[str] = []

    async def enqueue(self, job) -> None:
        self.enqueued.append(job.id)

    async def set_budget(self, job_id, usd_budget) -> None: ...
    async def approve(self, job_id, gate, *, approved=True) -> None: ...
    async def resume(self, job_id) -> str:
        return ""

    async def cancel(self, job_id) -> None: ...


async def api(engine, sessions, tmp_path: Path, text: str | None, content: ContentProfile):
    path = None
    if text is not None:
        path = tmp_path / "models.toml"
        path.write_text(text, encoding="utf-8")
    recorder = Recorder()
    app = create_app(Settings(models_file=path), engine=engine, jobs=recorder)
    transport = httpx2.ASGITransport(app=app, raise_app_exceptions=False)
    novel = Novel(id=new_id(), title="T", language="en", content=content)
    secret, digest = new_token()
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.create_novel(novel)
        await uow.tokens.create(
            TokenRecord(
                id=new_id(),
                name="t",
                role=Role.OWNER,
                grants={},
                adult_content_at=dt.datetime.now(dt.UTC),  # allowed explicit novels
            ),
            digest,
        )
        await uow.commit()
    client = httpx2.AsyncClient(transport=transport, base_url="http://test")
    return client, novel.id, {"Authorization": f"Bearer {secret}"}, recorder


async def job_params(sessions, job_id: str) -> dict:
    async with SqlUnitOfWork(sessions) as uow:
        return (await uow.jobs.get(job_id)).params


async def test_a_tier_with_no_allowed_model_refuses_the_job_with_the_tier_names(
    engine, sessions, tmp_path
) -> None:
    text = models(premium=True, economy=False, classifier=True)
    client, novel, headers, recorder = await api(engine, sessions, tmp_path, text, EXPLICIT)
    async with client:
        r = await client.post(f"/v1/novels/{novel}/jobs/setup", json=SETUP, headers=headers)
    assert r.status_code == 409 and r.json()["code"] == "model.no_uncensored_route"
    assert r.json()["tiers"] == ["economy"] and recorder.enqueued == []


async def test_a_missing_classifier_does_not_refuse_the_job(engine, sessions, tmp_path) -> None:
    text = models(premium=True, economy=True, classifier=False)
    client, novel, headers, recorder = await api(engine, sessions, tmp_path, text, EXPLICIT)
    async with client:
        r = await client.post(f"/v1/novels/{novel}/jobs/setup", json=SETUP, headers=headers)
    assert r.status_code == 202 and recorder.enqueued == [
        r.json()["id"]
    ]  # the classifier is optional


async def test_a_servable_job_is_queued_and_marked_adult_for_good(
    engine, sessions, tmp_path
) -> None:
    text = models(premium=True, economy=True, classifier=True)
    client, novel, headers, recorder = await api(engine, sessions, tmp_path, text, EXPLICIT)
    async with client:
        r = await client.post(f"/v1/novels/{novel}/jobs/setup", json=SETUP, headers=headers)
    assert r.status_code == 202 and recorder.enqueued == [r.json()["id"]]
    assert (await job_params(sessions, r.json()["id"]))["adult"] is True


async def test_an_ordinary_novel_is_not_marked_and_needs_no_allowed_model(
    engine, sessions, tmp_path
) -> None:
    text = models(premium=False, economy=False, classifier=False)
    client, novel, headers, _ = await api(engine, sessions, tmp_path, text, ContentProfile())
    async with client:
        r = await client.post(f"/v1/novels/{novel}/jobs/setup", json=SETUP, headers=headers)
    assert r.status_code == 202 and "adult" not in await job_params(sessions, r.json()["id"])


async def test_an_export_calls_no_model_so_it_needs_no_route(engine, sessions, tmp_path) -> None:
    text = models(premium=False, economy=False, classifier=False)
    client, novel, headers, _ = await api(engine, sessions, tmp_path, text, EXPLICIT)
    async with client:
        r = await client.post(
            f"/v1/novels/{novel}/jobs/export", json={"format": "epub"}, headers=headers
        )
    assert r.status_code == 202


async def test_without_a_models_file_the_worker_is_left_to_refuse(
    engine, sessions, tmp_path
) -> None:
    client, novel, headers, recorder = await api(engine, sessions, tmp_path, None, EXPLICIT)
    async with client:
        r = await client.post(f"/v1/novels/{novel}/jobs/setup", json=SETUP, headers=headers)
    assert r.status_code == 202 and recorder.enqueued


async def test_the_runner_reads_the_adult_mark_back_from_the_job(sessions) -> None:
    from novelist.adapters.runtime import job_is_adult
    from novelist.domain.jobs import Job, JobKind, JobStatus

    novel = Novel(id=new_id(), title="T", language="en")
    marked, plain = new_id(), new_id()
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.create_novel(novel)
        for job_id, params in ((marked, {"adult": True}), (plain, {})):
            await uow.jobs.create(
                Job(
                    id=job_id,
                    novel_id=novel.id,
                    kind=JobKind.SETUP,
                    status=JobStatus.QUEUED,
                    params=params,
                )
            )
        await uow.commit()
    adult = job_is_adult(sessions)
    assert [await adult(marked), await adult(plain), await adult(new_id())] == [True, False, False]
