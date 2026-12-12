"""Exports: the manuscript as Markdown, EPUB or DOCX, rendered by the server and kept for a day."""

from __future__ import annotations

import time
import uuid
from pathlib import Path
from typing import Annotated

import typer

from novelist.cli.client import FAILED, Json, api, emit, fail, operation, parse_id

app = typer.Typer(
    help="Render the manuscript as Markdown, EPUB or DOCX and download it.", no_args_is_help=True
)
FORMATS = ("markdown", "epub", "docx")
TERMINAL = {"succeeded", "failed", "cancelled"}


def _row(e: dict) -> str:
    state = "expired" if e["expired"] else f"until {e['expires_at']}"
    return f"{e['id']}  {e['format']}  {e['filename']}  {e['size_bytes']} bytes  {state}"


@app.command("start")
@operation("jobs.start_export")
def start(
    novel_id: str,
    format: Annotated[str, typer.Option("--format", help="markdown, epub or docx.")] = "markdown",
    idempotency_key: Annotated[
        str | None, typer.Option(help="Makes a retry safe. Default: a fresh key for this run.")
    ] = None,
    json: Json = False,
) -> None:
    """Queue an export job. When it finishes, `export list` shows the file."""
    if format not in FORMATS:
        fail(f"--format is one of {', '.join(FORMATS)}.", 2)
    headers = {"Idempotency-Key": idempotency_key or f"cli-{uuid.uuid4()}"}
    path = f"/v1/novels/{parse_id(novel_id)}/jobs/export"
    job = api().request("POST", path, body={"format": format}, headers=headers).json()
    emit(
        job,
        as_json=json,
        text=lambda d: f"{d['id']}\nqueued; follow it with: novelist job watch {d['id']}",
    )


@app.command("list")
@operation("exports.list_exports")
def list_exports(
    novel_id: str,
    limit: Annotated[int, typer.Option(min=1, max=200, help="Items per page.")] = 50,
    json: Json = False,
) -> None:
    """The novel's exports that can still be downloaded, newest first."""
    emit(
        api().get(f"/v1/novels/{parse_id(novel_id)}/exports", params={"limit": limit}),
        as_json=json,
        text=lambda d: "\n".join(_row(e) for e in d["items"]) or "no exports",
    )


@app.command("show")
@operation("exports.get_export")
def show(export_id: str, json: Json = False) -> None:
    """One export's details."""
    emit(api().get(f"/v1/exports/{parse_id(export_id)}"), as_json=json, text=_row)


@app.command("download")
@operation("exports.download_export")
def download(
    export_id: str,
    out: Annotated[Path, typer.Option("--out", help="Where to write the file.")],
    json: Json = False,
) -> None:
    """Download an export to a file. It is refused once the export has expired."""
    response = api().request("GET", f"/v1/exports/{parse_id(export_id)}/download")
    out.write_bytes(response.content)
    emit({"path": str(out), "bytes": len(response.content)}, as_json=json, text=f"wrote {out}")


def run_and_fetch(novel_id: str, fmt: str, *, timeout: int = 600) -> tuple[str, bytes]:
    """Start an export, wait for it, and return its file name and bytes."""
    client = api()
    job = client.request(
        "POST",
        f"/v1/novels/{novel_id}/jobs/export",
        body={"format": fmt},
        headers={"Idempotency-Key": f"cli-{uuid.uuid4()}"},
    ).json()
    started, after = time.monotonic(), 0
    export_id = None
    while export_id is None:
        page = client.get(f"/v1/jobs/{job['id']}/events", params={"after": after})
        for event in page["items"]:
            if event["type"] == "export.ready":
                export_id = event["data"]["export_id"]
        after = page["cursor"]
        if export_id is None and page["status"] in TERMINAL and not page["items"]:
            fail(f"The export job {page['status']}.", FAILED)
        if export_id is None:
            if time.monotonic() - started >= timeout:
                fail("Timed out waiting for the export.", FAILED)
            time.sleep(1)
    details = client.get(f"/v1/exports/{export_id}")
    body = client.request("GET", f"/v1/exports/{export_id}/download").content
    return details["filename"], body
