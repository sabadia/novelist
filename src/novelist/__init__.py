"""Novelist: an open-source AI novelist backend."""

from importlib.metadata import PackageNotFoundError, version

try:
    __version__ = version("novelist")
except PackageNotFoundError:  # pragma: no cover - running from an unbuilt checkout
    __version__ = "0.0.0"

__all__ = ["__version__"]
