"""Cheap checks on a draft before anything is committed: is it prose, in the right language?

A model or its gateway can return something that is not a scene yet looks like a successful reply:
a retirement notice, a refusal, an editor's note, code fences, or text in the wrong script. These
checks run on every draft and every revision. They report stable codes and never quote the text.
"""

from __future__ import annotations

import re
from enum import StrEnum

from pydantic import BaseModel, ConfigDict

from novelist.domain.manuscript import Language


class DraftProblem(StrEnum):
    TOO_SHORT = "draft.too_short"
    TOO_LONG = "draft.too_long"
    WRONG_SCRIPT = "draft.wrong_script"
    NOTICE = "draft.notice_or_refusal"
    FORMATTING = "draft.not_plain_prose"


class DraftLimits(BaseModel):
    model_config = ConfigDict(frozen=True)

    min_words: int = 150
    max_words: int = 2_500


# Phrases a gateway or model uses when it is not writing the scene. A refusal is short, so the
# length check catches it; dialogue may well say "I'm sorry, but", so that is not listed.
_NOTICE = re.compile(
    r"no longer available|please switch to|\bas an ai\b|rate limit exceeded|quota exceeded|"
    r"model is (?:deprecated|retired)",
    re.IGNORECASE,
)
# A model that declines opens its reply by saying so. These match only at the start, and only with
# a verb of writing or helping, so first-person narration ("I can't remember...") is not a refusal.
_REFUSAL = re.compile(
    r"^\s*(?:(?:i'?m sorry|sorry|i apologi[sz]e)\b[^.\n]{0,40}\b(?:i|but)\b|"
    r"i (?:can(?:no|')t|won'?t|am unable to|'?m unable to|am not able to)\s+"
    r"(?:write|help|assist|continue|create|generate|fulfil+|provide|comply)|"
    r"দুঃখিত|আমি (?:এটা|এই|এমন)[^।\n]{0,40}(?:লিখতে|সাহায্য করতে|করতে) পারব না)",
    re.IGNORECASE,
)
_FORMATTING = re.compile(
    r"```|^\s*(?:here is|here's|sure[,!]|certainly[,!]|editor'?s? note)", re.I | re.M
)


def _bangla_share(text: str) -> float:
    letters = [c for c in text if c.isalpha()]
    if not letters:
        return 0.0
    return sum("ঀ" <= c <= "৿" for c in letters) / len(letters)


def check_draft(
    text: str, language: Language, limits: DraftLimits | None = None
) -> tuple[DraftProblem, ...]:
    limits = limits or DraftLimits()
    found: list[DraftProblem] = []
    words = len(text.split())
    if words < limits.min_words:
        found.append(DraftProblem.TOO_SHORT)
    if words > limits.max_words:
        found.append(DraftProblem.TOO_LONG)
    share = _bangla_share(text)
    if (language == "bn" and share < 0.6) or (language == "en" and share > 0.05):
        found.append(DraftProblem.WRONG_SCRIPT)
    if _NOTICE.search(text) or _REFUSAL.search(text):
        found.append(DraftProblem.NOTICE)
    if _FORMATTING.search(text):
        found.append(DraftProblem.FORMATTING)
    return tuple(found)
