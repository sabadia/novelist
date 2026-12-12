"""Start exporting traces from a process. Called by entry points, never at import."""

from __future__ import annotations

import logfire

from novelist import __version__


def configure_telemetry(service_name: str) -> None:
    """Send spans to Logfire when a token is present (``LOGFIRE_TOKEN`` or the project's
    ``.logfire`` credentials), and only then.

    Prompts, scenes and canon never reach a span: the role agents record without content, our own
    spans are metadata-only (``novelist.application.telemetry``), and database and HTTP calls are
    deliberately not instrumented, because their parameters would carry the author's text.
    """
    logfire.configure(
        service_name=service_name,
        service_version=__version__,
        send_to_logfire="if-token-present",
        console=False,
        inspect_arguments=False,
    )
