"""Validate a provider or gateway endpoint before any key is sent to it."""

from urllib.parse import urlsplit

_LOOPBACK = {"localhost", "127.0.0.1", "::1"}


def check_endpoint(base_url: str) -> None:
    """HTTPS, or HTTP to loopback only, with no embedded credentials, query or fragment."""
    url = urlsplit(base_url)
    transport_ok = url.scheme == "https" or (url.scheme == "http" and url.hostname in _LOOPBACK)
    if (
        not transport_ok
        or not url.hostname
        or url.username is not None
        or url.query
        or url.fragment
    ):
        raise ValueError(
            "Model base URL requires HTTPS or loopback HTTP, without credentials or query."
        )
