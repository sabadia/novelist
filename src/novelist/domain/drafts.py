"""Cheap checks on a draft before anything is committed: is it prose, in the right language?

A model or its gateway can return something that is not a scene yet looks like a successful reply:
a retirement notice, a refusal, an editor's note, code fences, or text in the wrong script. These
checks run on every draft and every revision. They report stable codes and never quote the text.
"""

from __future__ import annotations

import re
from collections.abc import Sequence
from enum import StrEnum

from pydantic import BaseModel, ConfigDict

from novelist.domain.content import ContentProfile
from novelist.domain.manuscript import Language


class DraftProblem(StrEnum):
    TOO_SHORT = "draft.too_short"
    TOO_LONG = "draft.too_long"
    WRONG_SCRIPT = "draft.wrong_script"
    NOTICE = "draft.notice_or_refusal"
    FORMATTING = "draft.not_plain_prose"
    NO_SCRIPT_DIALOGUE = "draft.no_script_dialogue"
    FADED = "draft.faded"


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


# A script dialogue line is "name- words": the hyphen touches the name and a space follows it, so
# a narration line with a spaced dash does not count. A stage direction in one is "name- (".
_SCRIPT_LINE = re.compile(r"^[^\s\-:][^\n\-]{0,40}[^\s\-]- \S", re.M)
_STAGE_DIRECTION = re.compile(r"^[^\s\-:][^\n\-]{0,40}[^\s\-]- [(\uff08]", re.M)
_SCRIPT_MIN_WORDS = 200  # a short text may have no talk


def limits_for(profile: ContentProfile, base: DraftLimits, scenes_in_chapter: int) -> DraftLimits:
    """The word limits for one scene. A novel with a chapter target raises the minimum to 60% of
    the scene's share of it, so a draft far short of the target is refused, and the maximum to 150%
    of that share; the base limits are never loosened."""
    if profile.chapter_words is None:
        return base
    low, high = profile.scene_words(scenes_in_chapter, (base.min_words, base.max_words))
    return DraftLimits(
        min_words=max(base.min_words, int(low * 0.6)),
        max_words=max(base.max_words, int(high * 1.5)),
    )


def _bangla_share(text: str) -> float:
    letters = [c for c in text if c.isalpha()]
    if not letters:
        return 0.0
    return sum("ঀ" <= c <= "৿" for c in letters) / len(letters)


def opens_with_refusal(text: str) -> bool:
    """Whether a reply opens by declining ("I'm sorry, but I can't write that"). First-person
    narration and dialogue are not matched; see ``_REFUSAL``."""
    return _REFUSAL.search(text) is not None


REGISTER_HITS = 3
"""How many of the operator's register words a scene at heat 3 or more must use (fewer if the list
is shorter)."""


def register_hits(text: str, register: Sequence[str]) -> int:
    """How many distinct entries of ``register`` the text contains, matched as lower-case stems."""
    folded = text.casefold()
    return sum(1 for entry in set(register) if entry.strip() and entry.strip().casefold() in folded)


def check_draft(
    text: str,
    language: Language,
    limits: DraftLimits | None = None,
    *,
    script_dialogue: bool = False,
    register: Sequence[str] = (),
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
    if _FORMATTING.search(text) or (script_dialogue and _STAGE_DIRECTION.search(text)):
        found.append(DraftProblem.FORMATTING)
    if script_dialogue and words >= _SCRIPT_MIN_WORDS and not _SCRIPT_LINE.search(text):
        found.append(DraftProblem.NO_SCRIPT_DIALOGUE)
    wanted = [r for r in set(register) if r.strip()]
    if wanted and register_hits(text, wanted) < min(REGISTER_HITS, len(wanted)):
        found.append(DraftProblem.FADED)
    return tuple(found)
