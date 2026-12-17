"""Genre packs: the craft guidance an adult novel adds to each role's instructions.

A pack is a TOML file per genre and language. The packs in this repository are written in plain,
clinical language: structure, pacing, escalation, point of view, register. Explicit vocabulary and
style samples are the operator's own and live in an optional private directory with files of the
same names (``erotica_bn.toml``, ``erotica_en.toml``); the private text is added after the public
text and never copied into the repository.

The guidance depends on the novel (its lanes, dialect, form), so it travels with each request, not
with the agents, which are built once at startup.
"""

from __future__ import annotations

import tomllib
from collections.abc import Mapping
from importlib import resources
from pathlib import Path
from typing import Self

from pydantic import BaseModel, ConfigDict, Field

from novelist.application.routing import Role
from novelist.domain.content import ContentProfile, Genre, HeatLevel, Lane
from novelist.domain.manuscript import Language


class PackError(ValueError):
    code = "config.genre_pack_invalid"


class _Table(BaseModel):
    model_config = ConfigDict(extra="forbid", hide_input_in_errors=True)


class GenrePack(_Table):
    roles: dict[str, str] = {}
    heat: dict[str, str] = {}
    forms: dict[str, str] = {}
    dialogue: dict[str, str] = {}
    dialects: dict[str, str] = {}
    lanes: dict[str, str] = {}
    lexicon: list[str] = Field(default_factory=list)  # words and phrases to prefer (private)
    samples: list[str] = Field(default_factory=list)  # short style samples (private)

    def over(self, private: GenrePack) -> GenrePack:
        """This pack with the private one added after it: text is appended, lists extended."""

        def merge(a: Mapping[str, str], b: Mapping[str, str]) -> dict[str, str]:
            return {k: "\n".join(x for x in (a.get(k), b.get(k)) if x) for k in {*a, *b}}

        return GenrePack(
            roles=merge(self.roles, private.roles),
            heat=merge(self.heat, private.heat),
            forms=merge(self.forms, private.forms),
            dialogue=merge(self.dialogue, private.dialogue),
            dialects=merge(self.dialects, private.dialects),
            lanes=merge(self.lanes, private.lanes),
            lexicon=[*self.lexicon, *private.lexicon],
            samples=[*self.samples, *private.samples],
        )

    @classmethod
    def parse(cls, text: str) -> Self:
        try:
            return cls.model_validate(tomllib.loads(text))
        except tomllib.TOMLDecodeError:
            raise PackError("A genre pack is not valid TOML.") from None
        except ValueError:
            raise PackError("A genre pack has a field this version does not know.") from None


_SHAPING = {Role.ARCHITECT, Role.OUTLINER, Role.PLANNER, Role.NOVELIST, Role.EDITOR}
_PROSE = {Role.NOVELIST, Role.EDITOR}
_SCENES = {Role.OUTLINER, Role.PLANNER, Role.NOVELIST, Role.EDITOR}


class PackLibrary:
    """The packs for each genre and language, public with the private overlay added."""

    def __init__(self, private_dir: Path | None = None) -> None:
        self._packs: dict[tuple[Genre, Language], GenrePack] = {}
        for genre in (Genre.EROTICA,):
            for language in ("en", "bn"):
                name = f"{genre.value}_{language}.toml"
                text = (resources.files(__package__) / name).read_text(encoding="utf-8")
                pack = GenrePack.parse(text)
                if private_dir is not None and (private_dir / name).is_file():
                    private = GenrePack.parse((private_dir / name).read_text(encoding="utf-8"))
                    pack = pack.over(private)
                self._packs[genre, language] = pack

    def pack(self, genre: Genre, language: Language) -> GenrePack | None:
        return self._packs.get((genre, language))

    def lexicon(self, profile: ContentProfile, language: Language) -> tuple[str, ...]:
        """The register words the operator's private pack lists, for an explicit novel; empty when
        there are none, which turns the register check off."""
        pack = self.pack(Genre.EROTICA, language) if profile.explicit else None
        return tuple(pack.lexicon) if pack else ()

    def addendum(self, profile: ContentProfile, language: Language, role: Role) -> str:
        """What to add to ``role``'s instructions for this novel; empty unless the novel is
        explicit, and for a role the guidance does not shape."""
        # The craft pack is the explicit novel's; its safety rules are keyed on the rating too.
        pack = self.pack(Genre.EROTICA, language) if profile.explicit else None
        if pack is None or role not in _SHAPING:
            return ""
        parts = [pack.roles.get(role.value, "")]
        parts.append(pack.forms.get(profile.form.value, ""))
        parts.append(_adults(profile, role))
        parts.append(_lanes(profile, pack))
        if role in _SCENES:
            parts.append(_heat(pack))
        if role in _PROSE:
            parts.append(pack.dialogue.get(profile.dialogue_format.value, ""))
            parts.append(pack.dialects.get(profile.dialect.value if profile.dialect else "", ""))
            if pack.lexicon:
                parts.append(
                    "Words and phrases of this register to prefer:\n" + "\n".join(pack.lexicon)
                )
            if pack.samples:
                parts.append(
                    "Style samples (the voice to match; never copy their words):\n"
                    + "\n\n".join(pack.samples)
                )
        return "\n\n".join(p for p in parts if p)


def _adults(profile: ContentProfile, role: Role) -> str:
    base = (
        f"Every character in a romantic or sexual situation is an adult of {profile.min_age} or "
        "more with a clearly stated age. Write no real people and no animals in such scenes."
    )
    if role is Role.ARCHITECT:
        return base + " State every character's age in the bible."
    return base


def _lanes(profile: ContentProfile, pack: GenrePack) -> str:
    allowed, refused = [], []
    for lane in Lane:
        text = pack.lanes.get(lane.value)
        if text:
            (allowed if lane in profile.lanes else refused).append(f"- {text}")
    parts = []
    if allowed:
        parts.append("Themes the author allowed (optional, never required):\n" + "\n".join(allowed))
    if refused:
        parts.append(
            "Themes the author did not choose; do not include them:\n" + "\n".join(refused)
        )
    return "\n".join(parts)


def _heat(pack: GenrePack) -> str:
    rows = [
        f"{level.value}: {pack.heat[level.value]}"
        for level in HeatLevel
        if level.value in pack.heat
    ]
    return "Heat levels, from what is shown on the page:\n" + "\n".join(rows) if rows else ""
