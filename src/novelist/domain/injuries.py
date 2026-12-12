"""Find the sentences of a scene that touch a body part canon says is out of action.

The injury check in ``validation`` fires only when the extractor reports a character *using* the
part. A hand that merely rests in a lap, or points, or holds a cup is never reported as used, so a
lost hand went unnoticed in a real run. This module is the deterministic net under that check: it
finds every sentence that names a restricted part, in English and Bangla, and hands the sentences
to the validator, which decides. It never raises a violation on its own, because a sentence about
the stump, or the hand a character lost, is legitimate.
"""

from __future__ import annotations

import re
from collections.abc import Sequence
from dataclasses import dataclass

# Side and body-part words in the two supported languages. A canon part such as ``right_hand`` is
# matched by each language's phrase; a part spelled in another word, or already in Bangla, is
# matched as written with underscores read as spaces.
_SIDES = {"right": ("right", "ডান"), "left": ("left", "বাম")}
_BODY = {
    "hand": ("hand", "হাত"),
    "arm": ("arm", "হাত", "বাহু"),
    "leg": ("leg", "পা"),
    "foot": ("foot", "পা"),
    "eye": ("eye", "চোখ"),
    "ear": ("ear", "কান"),
    "finger": ("finger", "আঙুল"),
    "voice": ("voice", "কণ্ঠ", "গলা"),
}
_SENTENCES = re.compile(r"(?<=[.!?।])\s+|\n+")


@dataclass(frozen=True)
class InjuryMention:
    character: str
    part: str
    condition: str
    sentence: str


def part_phrases(part: str) -> tuple[str, ...]:
    """The phrases that name a canon body part in running text, lower-cased."""
    words = [w for w in re.split(r"[_\s]+", part.strip().casefold()) if w]
    if not words:
        return ()
    options: list[tuple[str, ...]] = []
    for word in words:
        options.append(_SIDES.get(word) or _BODY.get(word) or (word,))
    phrases = {" ".join(words)}
    for language in range(max(len(option) for option in options)):
        # One language at a time: "right hand", then "ডান হাত", never a mixture of the two.
        phrases.add(" ".join(o[language] if language < len(o) else o[0] for o in options))
    return tuple(sorted(p for p in phrases if p))


def injury_mentions(text: str, injuries: Sequence[tuple[str, str, str]]) -> list[InjuryMention]:
    """Sentences of ``text`` that name an injured part. ``injuries`` holds (character, part,
    condition); each sentence is reported once per injury it touches, in text order."""
    found: list[InjuryMention] = []
    sentences = [s.strip() for s in _SENTENCES.split(text) if s.strip()]
    for sentence in sentences:
        folded = sentence.casefold()
        for character, part, condition in injuries:
            if any(phrase in folded for phrase in part_phrases(part)):
                found.append(InjuryMention(character, part, condition, sentence))
    return found
