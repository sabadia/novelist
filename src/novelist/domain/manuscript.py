"""The manuscript: novels, branches, chapters, scenes, revisions and the entities in them."""

from __future__ import annotations

from decimal import Decimal
from enum import StrEnum
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, model_validator

from novelist.domain.content import ContentProfile

Language = Literal["en", "bn"]


class EntityKind(StrEnum):
    CHARACTER = "character"
    LOCATION = "location"
    ITEM = "item"
    GROUP = "group"


class Author(StrEnum):
    MODEL = "model"
    HUMAN = "human"


class _Frozen(BaseModel):
    model_config = ConfigDict(frozen=True)


class Novel(_Frozen):
    id: str
    title: str = Field(min_length=1)
    language: Language
    premise: str = ""
    style_guide: str = ""
    world_rules: tuple[str, ...] = ()
    arcs: tuple[str, ...] = ()
    version: int = 1  # the ETag: it goes up with every change
    usd_budget: Decimal | None = None  # a cap on everything this novel spends; None is no cap
    role_tiers: dict[str, str] = Field(default_factory=dict)  # role name to the tier it should use
    content: ContentProfile = Field(default_factory=ContentProfile)

    @model_validator(mode="after")
    def _content_fits_language(self) -> Novel:
        self.content.check_language(self.language)
        return self


class Branch(_Frozen):
    id: str
    novel_id: str
    name: str = Field(min_length=1)
    parent_id: str | None = None
    forked_at: int | None = None  # the last scene ordinal it shares with its parent


class Entity(_Frozen):
    id: str
    novel_id: str
    kind: EntityKind
    name: str = Field(min_length=1)
    aliases: tuple[str, ...] = ()
    description: str = ""
    version: int = 1


class Chapter(_Frozen):
    id: str
    novel_id: str
    ordinal: int = Field(ge=0)
    title: str = ""
    outline: str = ""
    summary: str = ""
    version: int = 1


class Scene(_Frozen):
    """A scene's ``ordinal`` is its position in the whole novel and is the ordinal canon uses."""

    id: str
    novel_id: str
    chapter_id: str
    ordinal: int = Field(ge=0)
    brief: str = ""
    heat: int | None = Field(default=None, ge=0, le=4)  # how much is shown; see content.HeatLevel
    version: int = 1


class SceneRevision(_Frozen):
    """One immutable version of a scene's prose. Editing creates a new revision."""

    id: str
    scene_id: str
    branch_id: str
    parent_id: str | None = None
    text: str
    language: Language
    author: Author = Author.MODEL
    job_id: str | None = None  # the job that wrote it
    step: int = (
        0  # 0 is the scene loop's commit; 1 is the chapter editor pass. One per job and step.
    )


EMBEDDING_DIMENSIONS = 1024
"""Width of stored passage vectors. Both models benchmarked in ADR 0008 produce 1024 numbers."""


class Passage(_Frozen):
    """A stretch of a scene revision's prose, indexed for recall and usable as evidence.

    ``start`` and ``end`` are Unicode code-point offsets into the revision text, matching
    :class:`novelist.domain.canon.EvidenceSpan`.
    """

    id: str
    novel_id: str
    branch_id: str
    scene_id: str
    revision_id: str
    scene_ordinal: int = Field(ge=0)
    start: int = Field(ge=0)
    end: int = Field(ge=1)
    text: str
    language: Language
