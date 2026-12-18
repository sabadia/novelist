"""Who may do what, free of storage and of the web.

A token has a role, the most it can ever do. An ``owner`` token reaches every novel as owner and
manages tokens. An ``editor`` or ``viewer`` token reaches only the novels it was granted, with the
lower of its own role and the grant's. A token that is revoked or past its expiry reaches nothing.
"""

from __future__ import annotations

import datetime as dt
import hashlib
import hmac
import secrets
from collections.abc import Mapping
from dataclasses import dataclass, field
from enum import StrEnum

TOKEN_PREFIX = "nvl_"  # noqa: S105 - a label on the token, not a secret


class Role(StrEnum):
    VIEWER = "viewer"
    EDITOR = "editor"
    OWNER = "owner"


_RANK = {Role.VIEWER: 0, Role.EDITOR: 1, Role.OWNER: 2}


def allows(have: Role, need: Role) -> bool:
    return _RANK[have] >= _RANK[need]


def lower(a: Role, b: Role) -> Role:
    return a if _RANK[a] <= _RANK[b] else b


def new_token() -> tuple[str, bytes]:
    """A fresh bearer token and its digest. Only the digest is ever stored."""
    token = TOKEN_PREFIX + secrets.token_urlsafe(32)
    return token, digest(token)


def digest(token: str) -> bytes:
    """SHA-256 of the token. The token is 256 random bits, so it needs no slow hash or salt."""
    return hashlib.sha256(token.encode()).digest()


def looks_like_a_token(value: str) -> bool:
    """A cheap shape check, so a malformed header is refused before it reaches the database."""
    return value.startswith(TOKEN_PREFIX) and 20 <= len(value) <= 128 and value.isascii()


def same_digest(a: bytes, b: bytes) -> bool:
    return hmac.compare_digest(a, b)


@dataclass(frozen=True)
class TokenRecord:
    id: str
    name: str
    role: Role
    revoked: bool = False
    created_at: dt.datetime | None = None
    expires_at: dt.datetime | None = None
    grants: Mapping[str, Role] = field(default_factory=dict)  # novel id to the grant's role
    adult_content_at: dt.datetime | None = None  # when the owner allowed explicit novels
    # An outside LLM agent holds this token. It does the work of Novelist's role agents itself and
    # is never allowed to start or steer the internal ones.
    agent: bool = False

    def usable(self, now: dt.datetime) -> bool:
        return not self.revoked and (self.expires_at is None or self.expires_at > now)


@dataclass(frozen=True)
class Principal:
    """The caller of a request, after the token was checked."""

    token_id: str
    name: str
    role: Role
    grants: Mapping[str, Role] = field(default_factory=dict)
    adult: bool = False  # the owner allowed this token to see and write explicit novels
    # The explicit novels this caller must not reach: all of them, unless it may see them. A
    # novel here answers as not found, so its existence stays private.
    hidden: frozenset[str] = frozenset()
    agent: bool = (
        False  # an outside LLM agent: the internal agents and their jobs are not its to use
    )

    @property
    def is_owner(self) -> bool:
        return self.role is Role.OWNER

    def role_on(self, novel_id: str) -> Role | None:
        """The role this caller holds on a novel, or ``None`` if it cannot see the novel."""
        if novel_id in self.hidden:
            return None
        if self.is_owner:
            return Role.OWNER
        granted = self.grants.get(novel_id)
        return None if granted is None else lower(self.role, granted)

    def can(self, need: Role, novel_id: str) -> bool:
        have = self.role_on(novel_id)
        return have is not None and allows(have, need)
