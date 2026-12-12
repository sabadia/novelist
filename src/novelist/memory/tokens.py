"""A cheap, deterministic token estimate for budgeting prompts.

It is deliberately conservative (it over-counts) because a prompt that is too big is worse than one
that is slightly under-filled. Real usage is reported by the provider and settled in the cost
ledger; this estimate only decides what to leave out. Bangla takes far more tokens per character
than English, so the two scripts are counted separately.
"""

from __future__ import annotations

import math
from collections.abc import Callable

LATIN_CHARS_PER_TOKEN = 3.5
BENGALI_CHARS_PER_TOKEN = 1.5
_BENGALI = range(0x0980, 0x0A00)


TokenEstimator = Callable[[str], int]


def estimate_tokens(text: str) -> int:
    bengali = sum(1 for ch in text if ord(ch) in _BENGALI)
    other = len(text) - bengali
    return math.ceil(bengali / BENGALI_CHARS_PER_TOKEN + other / LATIN_CHARS_PER_TOKEN)
