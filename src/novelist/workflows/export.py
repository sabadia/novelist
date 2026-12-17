"""Render the manuscript to a file a person can read elsewhere, and keep it for a while.

The text is read in one transaction (a consistent snapshot of the branch's current prose), rendered
by :mod:`novelist.domain.documents`, and stored with an expiry. Expired exports are deleted each
time an export runs, and are refused for download once past their expiry whether or not they have
been deleted yet.
"""

from __future__ import annotations

from novelist.application.telemetry import span
from novelist.domain.content import Form, export_notes
from novelist.domain.documents import (
    ExportFile,
    ExportFormat,
    Manuscript,
    chapters_from,
    filename,
    render,
)
from novelist.domain.jobs import Lease
from novelist.domain.manuscript import Novel
from novelist.workflows.scene import _branch
from novelist.workflows.services import Services, Steps


async def run_export(
    services: Services,
    steps: Steps,
    *,
    job_id: str,
    lease: Lease,
    novel_id: str,
    fmt: ExportFormat,
    branch_id: str | None = None,
) -> ExportFile:
    export_id = await steps.new_id()
    with span("export.render", job_id=job_id, novel_id=novel_id, format=fmt.value):
        return await steps.step(
            "render",
            lambda: _render_and_store(
                services,
                job_id=job_id,
                lease=lease,
                novel_id=novel_id,
                fmt=fmt,
                branch_id=branch_id,
                export_id=export_id,
            ),
        )


def _part_label(novel: Novel) -> str:
    return "\u09aa\u09b0\u09cd\u09ac" if novel.language == "bn" else "Part"  # পর্ব


async def _render_and_store(
    services: Services,
    *,
    job_id: str,
    lease: Lease,
    novel_id: str,
    fmt: ExportFormat,
    branch_id: str | None,
    export_id: str,
) -> ExportFile:
    async with services.uow() as uow:
        await uow.jobs.assert_lease(lease, ttl_seconds=services.config.lease_ttl_seconds)
        if (done := await uow.exports.get(export_id)) is not None:
            return done  # a replay after the export was stored
        await uow.exports.purge_expired()
        novel = await uow.manuscript.get_novel(novel_id)
        if novel is None:
            raise LookupError(f"novel {novel_id} not found")
        branch = (
            await uow.manuscript.main_branch(novel_id)
            if branch_id is None
            else await _branch(uow, novel_id, branch_id)
        )
        heads = await uow.manuscript.heads(branch.id)
        scenes = await uow.manuscript.scenes(novel_id)
        rows = []
        for chapter in await uow.manuscript.chapters(novel_id):
            texts = []
            for scene in (s for s in scenes if s.chapter_id == chapter.id):
                revision_id = heads.get(scene.id)
                revision = await uow.manuscript.revision(revision_id) if revision_id else None
                if revision is not None:
                    texts.append(revision.text)
            rows.append((chapter.ordinal, chapter.title, texts))
        manuscript = Manuscript(
            novel_id=novel_id,
            title=novel.title,
            language=novel.language,
            chapters=chapters_from(rows),
            notes=export_notes(novel.content),
            part_label=_part_label(novel) if novel.content.form is Form.SERIAL else None,
        )
        content = render(manuscript, fmt)
        export = ExportFile(
            id=export_id,
            novel_id=novel_id,
            branch_id=branch.id,
            format=fmt,
            filename=filename(manuscript, fmt),
            words=manuscript.words,
            size_bytes=len(content),
            job_id=job_id,
        )
        await uow.exports.add(export, content, ttl_seconds=services.config.export_ttl_seconds)
        await uow.jobs.append_event(
            job_id,
            "export.ready",
            {
                "export_id": export_id,
                "format": fmt.value,
                "words": export.words,
                "bytes": export.size_bytes,
            },
        )
        await uow.commit()
        return export
