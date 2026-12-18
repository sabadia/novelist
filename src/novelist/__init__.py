"""Novelist: an open-source AI novelist: the server, the worker and the command line."""

from importlib.metadata import PackageNotFoundError, version

try:
    __version__ = version("novelist")
except PackageNotFoundError:  # pragma: no cover - running from an unbuilt checkout
    __version__ = "1.4.0"

__all__ = ["__version__"]
