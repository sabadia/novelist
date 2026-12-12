"""The interactive API reference at ``/docs``, drawn by Scalar from this API's OpenAPI document.

Scalar's script is the one thing the page loads from outside: a pinned version from a CDN, which a
server with no internet access (or an operator who wants it served locally) can replace with
``NOVELIST_DOCS_JS_URL``. Everything that would send a request elsewhere is off: no telemetry, no
AI agent, no request proxy, no remote favicon, no credentials kept in the browser. "Test request"
calls this server from the reader's browser, with whatever token they paste into the page.
"""

from __future__ import annotations

from fastapi import FastAPI
from fastapi.responses import HTMLResponse
from scalar_fastapi import AgentScalarConfig, Layout, get_scalar_api_reference

DOCS_ROUTE = "/docs"
# A small inline icon, so the page does not fetch one from another site.
FAVICON = (
    "data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 16 16'%3E"
    "%3Crect width='16' height='16' rx='3' fill='%23334'/%3E"
    "%3Cpath d='M4 12V4h2l4 5V4h2v8h-2L6 7v5z' fill='%23fff'/%3E%3C/svg%3E"
)


def install(app: FastAPI, *, script_url: str) -> None:
    """Serve the reference at ``/docs``. The app must be built with its own docs pages off."""

    @app.get(DOCS_ROUTE, include_in_schema=False)
    async def docs() -> HTMLResponse:
        return get_scalar_api_reference(
            openapi_url=app.openapi_url,
            title=f"{app.title} API reference",
            scalar_js_url=script_url,
            scalar_proxy_url="",
            scalar_favicon_url=FAVICON,
            layout=Layout.MODERN,
            telemetry=False,
            agent=AgentScalarConfig(disabled=True),
            persist_auth=False,
            show_developer_tools="never",
            authentication={"preferredSecurityScheme": "HTTPBearer"},
        )
