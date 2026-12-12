"""Idempotency-Key rules, free of storage.

A client that repeats a request with the same key must get the original result, not a second job.
The same key with a different request is a mistake the server names, not a replay.
"""

from __future__ import annotations

import hashlib
import json
import uuid
from dataclasses import dataclass
from typing import Any


@dataclass(frozen=True)
class Fresh:
    """First sight of this key: do the work, then record its result."""


@dataclass(frozen=True)
class Replay:
    """The key was used for this same request and finished: answer with what it answered."""

    status_code: int
    response: dict[str, Any]


@dataclass(frozen=True)
class InProgress:
    """The same request is still being handled, so do not start it twice."""


@dataclass(frozen=True)
class Conflict:
    """The key was used for a different request."""


Outcome = Fresh | Replay | InProgress | Conflict


def request_hash(method: str, path: str, body: Any) -> bytes:
    """A digest of what makes two requests the same: method, path and the body's content."""
    canonical = json.dumps([method.upper(), path, body], sort_keys=True, separators=(",", ":"))
    return hashlib.sha256(canonical.encode()).digest()


def derived_id(principal: str, key: str) -> str:
    """An id the same key always produces, so a retry after a crash finds the job it created
    instead of making another."""
    return str(uuid.uuid5(uuid.NAMESPACE_URL, f"novelist:idempotency:{principal}:{key}"))
