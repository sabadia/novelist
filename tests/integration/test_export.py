"""Exports through the workflow and over HTTP: rendered, stored, authorised, and expiring."""

# ruff: noqa: F811 (the imported fixtures are used by name)
import datetime as dt
import io
import zipfile

import pytest
from sqlalchemy import update

from novelist.adapters.db.models import ExportRow
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.domain.documents import ExportFormat
from novelist.domain.jobs import JobKind, JobStatus
from novelist.workflows.lifecycle import run_export_job
from novelist.workflows.services import InlineSteps
from tests.integration.test_api_jobs import client, recorder, token, world  # noqa: F401
from tests.integration.test_api_revise import seed
from tests.integration.test_branches import fork, two_chapters
from tests.integration.test_pipeline import job, new_job

pytestmark = pytest.mark.integration


async def expire(sessions, export_id: str) -> None:
    async with sessions() as session:
        await session.execute(
            update(ExportRow)
            .where(ExportRow.id == export_id)
            .values(expires_at=dt.datetime.now(dt.UTC) - dt.timedelta(seconds=1))
        )
        await session.commit()


async def export(sessions, services, novel_id, fmt, branch_id=None) -> str:
    _, job_id = await new_job(sessions, JobKind.EXPORT, novel_id=novel_id)
    await run_export_job(
        services,
        InlineSteps(),
        job_id=job_id,
        novel_id=novel_id,
        owner="wf-export",
        fmt=fmt,
        branch_id=branch_id,
    )
    return job_id


async def test_each_format_is_rendered_stored_and_announced(sessions) -> None:
    services, novel_id = await two_chapters(sessions)
    for fmt in ExportFormat:
        job_id = await export(sessions, services, novel_id, fmt)
        row, events = await job(sessions, job_id)
        ready = next(e for e in events if e.type == "export.ready")
        assert row.status is JobStatus.SUCCEEDED and ready.data["format"] == fmt.value
        async with SqlUnitOfWork(sessions) as uow:
            stored = await uow.exports.get(ready.data["export_id"])
            content = await uow.exports.content(ready.data["export_id"])
        assert stored is not None and content is not None and stored.size_bytes == len(content)
        assert stored.words > 0 and stored.expires_at is not None
        if fmt is ExportFormat.MARKDOWN:
            assert content.decode().startswith("# Tide") and "Mara walked" in content.decode()
        else:
            assert zipfile.ZipFile(io.BytesIO(content)).testzip() is None


async def test_a_branch_exports_its_own_text(sessions) -> None:
    services, novel_id = await two_chapters(sessions)
    branch = await fork(sessions, novel_id, at=1)
    main_id = await export(sessions, services, novel_id, ExportFormat.MARKDOWN)
    alt_id = await export(sessions, services, novel_id, ExportFormat.MARKDOWN, branch.id)
    texts = []
    for job_id in (main_id, alt_id):
        _, events = await job(sessions, job_id)
        export_id = next(e.data["export_id"] for e in events if e.type == "export.ready")
        async with SqlUnitOfWork(sessions) as uow:
            texts.append((await uow.exports.content(export_id) or b"").decode())
    assert len(texts[1]) < len(texts[0])  # the fork has only the first scene written


async def test_running_an_export_deletes_the_ones_past_expiry(sessions) -> None:
    services, novel_id = await two_chapters(sessions)
    first = await export(sessions, services, novel_id, ExportFormat.MARKDOWN)
    _, events = await job(sessions, first)
    old_id = next(e.data["export_id"] for e in events if e.type == "export.ready")
    await expire(sessions, old_id)
    await export(sessions, services, novel_id, ExportFormat.MARKDOWN)
    async with SqlUnitOfWork(sessions) as uow:
        assert await uow.exports.get(old_id) is None


def base(world) -> str:
    return f"/v1/novels/{world['novel']['id']}"


async def stored_export(sessions, world) -> str:
    from novelist.domain.documents import ExportFile
    from novelist.domain.ids import new_id

    novel_id = world["novel"]["id"]
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.main_branch(novel_id)
        item = ExportFile(
            id=new_id(),
            novel_id=novel_id,
            branch_id=branch.id,
            format=ExportFormat.MARKDOWN,
            filename="t.md",
            words=3,
            size_bytes=0,
        )
        await uow.exports.add(item, b"# T\n\nMara.\n", ttl_seconds=3600)
        await uow.commit()
    return item.id


async def test_start_list_show_and_download(client, world, sessions, recorder) -> None:
    await seed(sessions, world["novel"]["id"])
    started = await client.post(
        f"{base(world)}/jobs/export", json={"format": "epub"}, headers=world["editor"]
    )
    assert started.status_code == 202 and started.json()["kind"] == "export"
    bad = await client.post(
        f"{base(world)}/jobs/export", json={"format": "pdf"}, headers=world["editor"]
    )
    assert bad.status_code == 422
    assert (
        await client.post(
            f"{base(world)}/jobs/export", json={"format": "docx"}, headers=world["viewer"]
        )
    ).status_code == 403

    export_id = await stored_export(sessions, world)
    listed = (await client.get(f"{base(world)}/exports", headers=world["viewer"])).json()
    assert [e["id"] for e in listed["items"]] == [export_id] and listed["items"][0][
        "expired"
    ] is False
    shown = await client.get(f"/v1/exports/{export_id}", headers=world["viewer"])
    assert shown.json()["filename"] == "t.md"
    file = await client.get(f"/v1/exports/{export_id}/download", headers=world["viewer"])
    assert file.status_code == 200 and file.content == b"# T\n\nMara.\n"
    assert file.headers["content-type"].startswith("text/markdown")
    assert file.headers["content-disposition"] == 'attachment; filename="t.md"'
    assert file.headers["cache-control"] == "private, no-store"
    assert file.headers["x-content-type-options"] == "nosniff"


async def test_a_stranger_cannot_see_or_download_an_export(client, world, sessions) -> None:
    export_id = await stored_export(sessions, world)
    for url in (f"/v1/exports/{export_id}", f"/v1/exports/{export_id}/download"):
        assert (await client.get(url, headers=world["stranger"])).status_code == 404
    assert (
        await client.get(f"{base(world)}/exports", headers=world["stranger"])
    ).status_code == 404
    unauthenticated = await client.get(f"/v1/exports/{export_id}/download")
    assert unauthenticated.status_code == 401


async def test_an_expired_export_is_gone(client, world, sessions) -> None:
    export_id = await stored_export(sessions, world)
    await expire(sessions, export_id)
    for url in (f"/v1/exports/{export_id}", f"/v1/exports/{export_id}/download"):
        gone = await client.get(url, headers=world["viewer"])
        assert gone.status_code == 410 and gone.json()["code"] == "export.expired"
    assert (await client.get(f"{base(world)}/exports", headers=world["viewer"])).json()[
        "items"
    ] == []
