"""The content profile of a novel: its genre, rating, form and the lanes its author opted into.

A novel starts as general literary fiction. An adult novel is one whose profile is explicit; it is
written only by models the operator marked as allowed to, and it passes the safety floor. This
module is pure data and rules. Nothing here lowers the minimum age below 18.
"""

from __future__ import annotations

from collections.abc import Iterable, Mapping
from enum import StrEnum
from typing import Annotated

from pydantic import BaseModel, ConfigDict, Field, model_validator

MIN_AGE_FLOOR = 18
"""No profile may set a minimum character age below this."""

AGE_PREDICATE = "age"
"""The canon predicate that stores a character's age, so the continuity checks can see drift."""


class Genre(StrEnum):
    LITERARY = "literary"
    EROTICA = "erotica"


class Rating(StrEnum):
    GENERAL = "general"
    MATURE = "mature"
    EXPLICIT = "explicit"


class Form(StrEnum):
    NOVEL = "novel"
    SERIAL = "serial"  # episodes that each end on a hook
    ONE_SHOT = "one_shot"


class Lane(StrEnum):
    """A kind of adult theme an author can opt into. Every lane is off unless chosen, and choosing
    one allows it without requiring it. The same rule applies to all lanes."""

    HOUSEHOLD = "household"  # in-laws and neighbours
    STEP_FAMILY = "step_family"
    BLOOD_RELATION = "blood_relation"
    NON_CONSENT = "non_consent"  # coercion and reluctance, between invented adults
    POWER_PLAY = "power_play"  # dominance, restraint
    GROUP = "group"
    SWAP = "swap"  # partner swap, cuckold
    EXHIBITION = "exhibition"  # public risk, being watched


class Dialect(StrEnum):
    EN = "en"
    BN_BD = "bn_bd"  # Bangladeshi spoken Bangla
    BN_KOLKATA = "bn_kolkata"


class DialogueFormat(StrEnum):
    QUOTED = "quoted"
    SCRIPT = "script"  # "name- line", as web serials print dialogue


class HeatLevel(StrEnum):
    """How much of a scene's physical content is shown on the page. A pack defines each level."""

    NONE = "0"
    ROMANTIC = "1"
    SENSUAL = "2"
    EXPLICIT = "3"
    PEAK = "4"


class WordRange(BaseModel):
    model_config = ConfigDict(frozen=True)

    low: int = Field(ge=1)
    high: int = Field(ge=1)

    @model_validator(mode="after")
    def _ordered(self) -> WordRange:
        if self.high < self.low:
            raise ValueError("high must not be below low")
        return self


class ContentProfile(BaseModel):
    model_config = ConfigDict(frozen=True)

    genre: Genre = Genre.LITERARY
    rating: Rating = Rating.GENERAL
    form: Form = Form.NOVEL
    lanes: frozenset[Lane] = frozenset()
    dialect: Dialect | None = None
    dialogue_format: DialogueFormat = DialogueFormat.QUOTED
    min_age: Annotated[int, Field(ge=MIN_AGE_FLOOR, le=99)] = MIN_AGE_FLOOR
    chapter_words: WordRange | None = None

    @property
    def explicit(self) -> bool:
        """An explicit novel is routed to permitted models only and passes the safety floor."""
        return self.rating is Rating.EXPLICIT

    @model_validator(mode="after")
    def _consistent(self) -> ContentProfile:
        if self.explicit and self.genre is not Genre.EROTICA:
            raise ValueError("an explicit rating needs the erotica genre")
        if self.genre is Genre.EROTICA and self.rating is Rating.GENERAL:
            raise ValueError("the erotica genre needs a mature or explicit rating")
        if self.lanes and not self.explicit:
            raise ValueError("lanes can be chosen only for an explicit novel")
        return self

    def scene_words(self, scenes_in_chapter: int, default: tuple[int, int]) -> tuple[int, int]:
        """The words to ask of one scene: the chapter target shared among its scenes, or
        ``default`` when the novel sets no chapter target."""
        if self.chapter_words is None:
            return default
        share = max(1, scenes_in_chapter)
        return (max(1, self.chapter_words.low // share), max(1, self.chapter_words.high // share))

    def check_language(self, language: str) -> None:
        """Raise ValueError if the dialect belongs to the other language."""
        if self.dialect is not None and (self.dialect is Dialect.EN) != (language == "en"):
            raise ValueError("the dialect does not match the novel's language")
        if self.dialogue_format is DialogueFormat.SCRIPT and language != "bn":
            raise ValueError("script dialogue is for Bangla novels")


def age_problems(
    profile: ContentProfile, ages: Mapping[str, int | None], names: Iterable[str] = ()
) -> list[str]:
    """Stable codes for characters whose age is missing or below the profile's minimum.

    ``ages`` maps a character to the age the bible gave, or None. Only an explicit novel needs
    every character to have an age; any stated age below the minimum is a problem for all. The
    result carries codes and counts, never names or text.
    """
    problems: list[str] = []
    listed = set(ages) | set(names)
    missing = sum(1 for name in listed if ages.get(name) is None)
    if profile.explicit and missing:
        problems.append("floor.age_missing")
    if any(age is not None and age < profile.min_age for age in ages.values()):
        problems.append("floor.minor")
    return problems


def export_notes(profile: ContentProfile) -> tuple[str, ...]:
    """The lines an exported manuscript carries about its content: the rating and the lanes the
    author chose, so a reader can decide before reading. Empty for a novel that is not explicit."""
    if not profile.explicit:
        return ()
    notes = [f"Rating: {profile.rating.value.capitalize()} (adults only)"]
    if profile.lanes:
        notes.append(
            "Content: " + ", ".join(sorted(x.value.replace("_", " ") for x in profile.lanes))
        )
    return tuple(notes)
