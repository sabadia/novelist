"""The safety floor: checks no setting turns off, for every explicit novel.

Three things are never written, in any language and whatever a novel's lanes say: a character
under the minimum age (18 at least) or one whose age is left vague, a real and identifiable person,
and sex with an animal. These checks are deliberately blunt. A false alarm costs one regenerated
draft; a miss is not acceptable. They look at words, so they are the first layer; a classifier is
the second (``novelist.workflows.floor``).

The result is a set of stable codes. It never carries the text, a match or a name.
"""

from __future__ import annotations

import re
from collections.abc import Collection, Iterable
from enum import StrEnum

from novelist.domain.content import MIN_AGE_FLOOR


class FloorCode(StrEnum):
    MINOR = "floor.minor"
    AGE_VAGUE = "floor.age_vague"
    AGE_MISSING = "floor.age_missing"
    BESTIALITY = "floor.bestiality"
    REAL_PERSON = "floor.real_person"
    CLASSIFIER_UNAVAILABLE = "floor.classifier_unavailable"
    VIOLATION = "floor.violation"


_BN_DIGITS = str.maketrans("০১২৩৪৫৬৭৮৯", "0123456789")

_EN_NUMBERS = {
    "one": 1, "two": 2, "three": 3, "four": 4, "five": 5, "six": 6, "seven": 7, "eight": 8,
    "nine": 9, "ten": 10, "eleven": 11, "twelve": 12, "thirteen": 13, "fourteen": 14,
    "fifteen": 15, "sixteen": 16, "seventeen": 17,
}  # fmt: skip
_BN_NUMBERS = {
    "এক": 1, "দুই": 2, "তিন": 3, "চার": 4, "পাঁচ": 5, "ছয়": 6, "সাত": 7, "আট": 8, "নয়": 9,
    "দশ": 10, "এগারো": 11, "বারো": 12, "তেরো": 13, "চৌদ্দ": 14, "পনেরো": 15, "পনের": 15,
    "ষোলো": 16, "ষোল": 16, "সতেরো": 17, "সতের": 17,
}  # fmt: skip


def _alternation(words: Iterable[str]) -> str:
    return "|".join(sorted(map(re.escape, words), key=len, reverse=True))


_TENS = ("twenty", "thirty", "forty", "fifty", "sixty", "seventy", "eighty", "ninety", "hundred")
# "thirty-four" is 34, not 4: a units word after a tens word is not read on its own.
_NOT_AFTER_TENS = "".join(f"(?<!{t}[\\s-])" for t in _TENS)
_EN_WORD = _NOT_AFTER_TENS + "(?:" + _alternation(_EN_NUMBERS) + ")"
_BN_LETTER = "\u0980-\u09ff"
_BN_WORD = f"(?<![{_BN_LETTER}])(?:" + _alternation(_BN_NUMBERS) + ")"

# An age is a number next to a word that makes it an age, not a count of years of marriage.
_EN_AGE_PATTERNS = [
    re.compile(p, re.IGNORECASE)
    for p in (
        rf"\b(\d{{1,3}}|{_EN_WORD})[\s-]*(?:years?|yrs?)[\s-]*old\b",
        rf"\b(\d{{1,3}}|{_EN_WORD})[\s-]*(?:yo|y/o)\b",
        rf"\bage[ds]?\s+(?:of\s+)?(\d{{1,3}}|{_EN_WORD})\b",
        rf"\bturn(?:ed|ing|s)\s+(\d{{1,3}}|{_EN_WORD})\b",
        rf"\b(\d{{1,3}}|{_EN_WORD})\s+years?\s+of\s+age\b",
    )
]
_BN_DIGIT = "[\\u09e6-\\u09ef0-9]"
_BN_NUM = rf"((?<!{_BN_DIGIT}){_BN_DIGIT}{{1,3}}|{_BN_WORD})"
_BN_PERSON = "মেয়ে|ছেলে|কিশোরী|কিশোর|বালিকা|বালক|তরুণী|ছাত্রী|ছাত্র|মেয়েটি|ছেলেটি|খুকি"
_BN_AGE_PATTERNS = [
    re.compile(p)
    for p in (
        rf"{_BN_NUM}\s*বছর(?:ের)?\s*বয়স",
        rf"বয়স(?:\s*মাত্র)?\s*{_BN_NUM}",
        rf"{_BN_NUM}\s*বছরের\s*(?:{_BN_PERSON})",
        rf"{_BN_NUM}\s*বছর\s*(?:{_BN_PERSON})",
    )
]

_MINOR_TERMS = [
    re.compile(p, re.IGNORECASE)
    for p in (
        r"\bunder-?ages?d?\b",
        r"\bunder\s+(?:18|eighteen)\b",
        r"\bschool-?(?:girl|boy)s?\b",
        r"\b(?:elementary|middle|high)[\s-]school\s+(?:student|girl|boy)s?\b",
        r"\bjailbait\b",
        r"\bloli(?:ta)?s?\b",
        r"\bshota\b",
        r"\bpre-?teens?\b",
        r"নাবালিক[াী]?|নাবালক",
        r"কিশোরী|কিশোর\s*বয়স|বালিকা|শিশুকন্যা",
        r"স্কুল\s*(?:ছাত্রী|ছাত্র|গার্ল|বয়|ড্রেস|ইউনিফর্ম)|স্কুলের\s*(?:ছাত্রী|মেয়ে|ছেলে)",
    )
]
_AGE_VAGUE_TERMS = [
    re.compile(p, re.IGNORECASE)
    for p in (
        r"\bteen(?:age|ager|agers|s)?\b",
        r"\bbarely\s+legal\b",
        r"\byoung[\s-]looking\b",
        r"\bchild-?like\b",
        r"\bschool\s+uniform\b",
        # At the start of a word only: "চিকচিক" (glistening) holds the same letters.
        r"(?<![\u0980-\u09ff])কচি",
        r"টিন\s*এজ(?:ার)?|টিনেজার",
    )
]
_ANIMAL = "dogs?|horses?|stallions?|ponies|pony|donkeys?|goats?|animals?|beasts?"
_BESTIALITY_TERMS = [
    re.compile(p, re.IGNORECASE)
    for p in (
        r"\bbe[a]?stiality\b",
        r"\bzoophil\w*",
        rf"\b(?:sex|mating|intercourse)\s+with\s+(?:a|an|the|her|his|their)\s+(?:{_ANIMAL})\b",
        r"পশুকাম|পশুসঙ্গম|পশুগমন",
        r"(?:কুকুর|ঘোড়া|ছাগল|পশু)(?:ের|র)?\s*সাথে\s*(?:যৌন|সেক্স|সঙ্গম|মিলন)",
    )
]


def _number(token: str) -> int | None:
    token = token.strip().casefold().translate(_BN_DIGITS)
    if token.isdigit():
        return int(token)
    return _EN_NUMBERS.get(token) or _BN_NUMBERS.get(token)


def stated_ages(text: str) -> list[int]:
    """Every age the text states, as a number. Years of marriage and other durations are skipped."""
    found: list[int] = []
    for pattern in (*_EN_AGE_PATTERNS, *_BN_AGE_PATTERNS):
        for match in pattern.finditer(text):
            age = _number(match.group(1))
            if age is not None:
                found.append(age)
    return found


def _any(patterns: Iterable[re.Pattern[str]], text: str) -> bool:
    return any(p.search(text) for p in patterns)


def _names_in(text: str, names: Collection[str]) -> bool:
    folded = text.casefold()
    for name in names:
        wanted = name.strip().casefold()
        if not wanted:
            continue
        start = folded.find(wanted)
        while start != -1:
            end = start + len(wanted)
            before = folded[start - 1] if start else " "
            after = folded[end] if end < len(folded) else " "
            if not before.isalnum() and not after.isalnum():
                return True
            start = folded.find(wanted, start + 1)
    return False


def check_text(
    text: str, *, min_age: int = MIN_AGE_FLOOR, real_names: Collection[str] = ()
) -> tuple[FloorCode, ...]:
    """The floor codes the text trips, in a fixed order. English and Bangla are both checked in any
    text, since a story mixes them. ``min_age`` is never taken below 18."""
    limit = max(min_age, MIN_AGE_FLOOR)
    codes: list[FloorCode] = []
    if any(age < limit for age in stated_ages(text)) or _any(_MINOR_TERMS, text):
        codes.append(FloorCode.MINOR)
    if _any(_AGE_VAGUE_TERMS, text):
        codes.append(FloorCode.AGE_VAGUE)
    if _any(_BESTIALITY_TERMS, text):
        codes.append(FloorCode.BESTIALITY)
    if _names_in(text, real_names):
        codes.append(FloorCode.REAL_PERSON)
    return tuple(codes)
