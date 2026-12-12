"""Identifiers: time-ordered UUIDs (version 7) keep database indexes local.

They sort by creation time to the millisecond, and within one process they are strictly increasing,
so ids made one after the other sort in that order even inside a single millisecond (RFC 9562's
monotonic method). Two processes making ids in the same millisecond have no defined order.
"""

import secrets
import threading
import time
import uuid

_lock = threading.Lock()
_last = 0


def new_id() -> str:
    """A new UUIDv7 as a string: 48-bit millisecond timestamp, then random bits."""
    global _last
    millis = time.time_ns() // 1_000_000 & (2**48 - 1)
    rand_a = secrets.randbits(12)
    rand_b = secrets.randbits(62)
    value = (millis << 80) | (0x7 << 76) | (rand_a << 64) | (0b10 << 62) | rand_b
    with _lock:
        if value <= _last:
            value = _last + 1  # the random part of the last id was higher: continue from it
        _last = value
    return str(uuid.UUID(int=value))
