"""Start exporting traces from a process. Called by entry points, never at import."""

from __future__ import annotations

import httpx2
import logfire

from novelist import __version__


def configure_telemetry(service_name: str) -> None:
    """Send spans to Logfire when a token is present (``LOGFIRE_TOKEN`` or the project's
    ``.logfire`` credentials), and only then.

    Prompts, scenes and canon never reach a span. Every switch that would record content is set off
    explicitly (see ``instrument_libraries``), our own spans are metadata-only
    (``novelist.application.telemetry``), and a test searches every exported span of a whole run for
    planted prose.
    """
    logfire.configure(
        service_name=service_name,
        service_version=__version__,
        send_to_logfire="if-token-present",
        console=False,
        inspect_arguments=False,
    )
    instrument_libraries()


def instrument_libraries() -> None:
    """Trace Pydantic AI and HTTP calls, with every content switch off.

    - Pydantic AI: no message content, no binary content, no request parameters, no history. Our own
      role agents already carry the same settings; this makes any other agent safe by default.
    - Database: not the generic asyncpg instrumentor, which makes a span per statement (``BEGIN``,
      ``COMMIT``, every read) and buries the useful ones. ``adapters.db.telemetry`` times every
      statement as a metric and logs only a slow or failed one, with no SQL text or values.
    - HTTP (httpx and httpx2, which the embedder uses): method, URL and status, with headers and
      request and response bodies off, so neither a key nor an embedding input is recorded.
    """
    logfire.instrument_pydantic_ai(
        include_content=False,
        include_binary_content=False,
        include_model_request_parameters=False,
        include_message_history=False,
    )
    logfire.instrument_httpx(
        capture_headers=False, capture_request_body=False, capture_response_body=False
    )


def instrument_http_client(client: httpx2.AsyncClient) -> None:
    """Trace one ``httpx2`` client, with headers and bodies off (so neither a key nor text is
    recorded). The global switch above reaches ``httpx`` (the model SDKs) but not ``httpx2``, which
    the embedder uses, so that client is instrumented where it is made. With no exporter configured
    this records nothing."""
    logfire.instrument_httpx(
        client, capture_headers=False, capture_request_body=False, capture_response_body=False
    )
