"""Operator configuration kept in the database: provider connections and who changed them.

Nothing here holds a secret in the clear. A connection carries its key only as an opaque sealed blob
that the adapters produce and open; it never appears in a repr, a log line or an audit entry.
"""

from __future__ import annotations

import datetime as dt
from dataclasses import dataclass, field
from typing import Literal

Severity = Literal["error", "warning", "info"]

# A short key would be shown whole by its last four characters, so such keys show none.
_SHORTEST_KEY_WITH_HINT = 12


def last_four(key: str) -> str | None:
    """The last four characters of a key, to tell two keys apart; ``None`` for a key too short to
    show any of."""
    return key[-4:] if len(key) >= _SHORTEST_KEY_WITH_HINT else None


@dataclass(frozen=True, slots=True)
class ProviderRecord:
    """A named connection to a model provider: where it is and, sealed, how to sign in."""

    id: str
    name: str
    provider: str
    base_url: str | None
    key_blob: bytes | None = field(repr=False)
    key_last4: str | None
    version: int
    created_at: dt.datetime | None
    updated_at: dt.datetime | None

    @property
    def has_key(self) -> bool:
        return self.key_blob is not None


@dataclass(frozen=True, slots=True)
class AuditEntry:
    """One change to the configuration. It names the fields that changed, never their values."""

    id: str
    at: dt.datetime | None
    token_id: str | None
    token_name: str
    action: str
    target_kind: str
    target_id: str | None
    fields: tuple[str, ...]


@dataclass(frozen=True, slots=True)
class ConfigIssue:
    """One finding of the configuration check. An ``error`` means the configuration cannot work;
    a ``warning`` is worth a look; ``info`` only says what will happen."""

    code: str
    severity: Severity
    path: str  # where in the configuration, e.g. "tiers.premium[0].provider_id"
    message: str
