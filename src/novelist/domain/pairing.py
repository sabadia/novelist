"""One-time pairing codes: a short code an owner reads out or shows as a QR, which an app swaps
for a token once. The code is typed by a person, so it is short; it is made safe by living ten
minutes, working once, and being counted against the caller's failed-sign-in limit."""

from __future__ import annotations

import datetime as dt
import hashlib
import secrets
from dataclasses import dataclass, field

from novelist.domain.auth import Role

ALPHABET = "23456789ABCDEFGHJKMNPQRSTUVWXYZ"
"""Letters and digits without the ones people confuse: no 0, 1, I, L, O."""
LENGTH = 10
LIFETIME = dt.timedelta(minutes=10)


@dataclass(frozen=True, slots=True)
class PairingSpec:
    """What the token made from a code will be."""

    name: str
    role: Role
    expires_in_days: int | None = None
    grants: dict[str, Role] = field(default_factory=dict)
    adult_content: bool = False  # the token may see and write explicit novels
    agent: bool = False  # the token is for an outside LLM agent


def normalize(code: str) -> str:
    """Upper-case letters and digits only, so spaces and dashes in a typed code do not matter."""
    return "".join(ch for ch in code.upper() if ch.isalnum())


def digest(code: str) -> bytes:
    return hashlib.sha256(("pair:" + normalize(code)).encode()).digest()


def new_code() -> tuple[str, bytes]:
    """A fresh code written ``XXXXX-XXXXX`` and its digest. Only the digest is stored."""
    raw = "".join(secrets.choice(ALPHABET) for _ in range(LENGTH))
    return f"{raw[:5]}-{raw[5:]}", digest(raw)


def looks_like_a_code(value: str) -> bool:
    cleaned = normalize(value)
    return len(cleaned) == LENGTH and all(ch in ALPHABET for ch in cleaned)
