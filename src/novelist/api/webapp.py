"""Serve the built web app from the API, so one address, one origin and one container do both.

The app is a single-page application: any path that is not a file gets ``index.html`` and the app
routes it. The API's own paths (``/v1``, ``/docs``, ``/openapi.json``, health) are never answered
with the page, so a mistyped API path is still a JSON problem.
"""

from __future__ import annotations

from pathlib import Path

from fastapi import FastAPI, Request
from starlette.exceptions import HTTPException
from starlette.responses import FileResponse, Response
from starlette.routing import Route

RESERVED = ("v1", "docs", "openapi.json", "healthz", "readyz")

CSP = "; ".join(
    [
        "default-src 'self'",
        "script-src 'self' 'wasm-unsafe-eval'",
        "style-src 'self' 'unsafe-inline'",
        "img-src 'self' data: blob:",
        "font-src 'self' data: blob:",
        "connect-src 'self' data: blob:",
        "worker-src 'self' blob:",
        "object-src 'none'",
        "base-uri 'self'",
        "form-action 'self'",
        "frame-ancestors 'none'",
    ]
)
"""Everything from this origin, nothing from anywhere else. Flutter's renderer needs WebAssembly
(``wasm-unsafe-eval``), inline styles it writes itself, and blob/data URLs for fonts and images."""

SECURITY_HEADERS = {
    "Content-Security-Policy": CSP,
    "X-Content-Type-Options": "nosniff",
    "Referrer-Policy": "no-referrer",
    "X-Frame-Options": "DENY",
    "Permissions-Policy": "camera=(), microphone=(), geolocation=(), payment=()",
}

NEVER_CACHED = {"index.html", "flutter_bootstrap.js", "flutter_service_worker.js", "version.json"}
"""Files that name the other files, or that decide which version runs: always revalidated."""


def app_root(directory: str | None) -> Path | None:
    """The directory to serve, or ``None`` when none is set or it holds no ``index.html``."""
    if not directory or not directory.strip():
        return None
    root = Path(directory).resolve()
    return root if (root / "index.html").is_file() else None


def _cache(relative: str) -> str:
    name = relative.rsplit("/", 1)[-1]
    if name in NEVER_CACHED or name == "main.dart.js" or name.startswith("main.dart."):
        return "no-cache"
    return "public, max-age=3600"


def install(app: FastAPI, root: Path | None) -> None:
    """Answer every other GET and HEAD with the app. Call after the API's routes are added."""
    app.state.serves_app = root is not None
    if root is None:
        return
    index = root / "index.html"

    async def serve(request: Request) -> Response:
        relative: str = request.path_params["path"]
        first = relative.split("/", 1)[0]
        if first in RESERVED:
            raise HTTPException(404)
        target = (root / relative).resolve() if relative else index
        if target.is_file() and (target == root or root in target.parents):
            headers = {**SECURITY_HEADERS, "Cache-Control": _cache(relative or "index.html")}
            return FileResponse(target, headers=headers)
        if "." in relative.rsplit("/", 1)[-1]:
            raise HTTPException(404)  # a missing asset is a 404, not a page the browser mis-parses
        headers = {**SECURITY_HEADERS, "Cache-Control": "no-cache"}
        return FileResponse(index, headers=headers)

    app.router.routes.append(Route("/{path:path}", serve, methods=["GET", "HEAD"]))
