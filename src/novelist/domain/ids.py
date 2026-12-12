"""Identifiers: time-ordered UUIDs (version 7) keep database indexes local.

They sort by creation time to the millisecond; two made in the same millisecond may swap.
"""

import secrets
import time
import uuid


def new_id() -> str:
    """A new UUIDv7 as a string: 48-bit millisecond timestamp, then random bits."""
    millis = time.time_ns() // 1_000_000 & (2**48 - 1)
    rand_a = secrets.randbits(12)
    rand_b = secrets.randbits(62)
    value = (millis << 80) | (0x7 << 76) | (rand_a << 64) | (0b10 << 62) | rand_b
    return str(uuid.UUID(int=value))
