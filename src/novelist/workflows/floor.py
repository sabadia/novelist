"""The safety floor as a gate on the pipeline: deterministic checks, then a classifier.

It applies to explicit novels only and cannot be configured away. It fails closed: when the
classifier is missing or cannot answer, nothing is committed. Errors carry stable codes and never
the text, a match or a name.
"""

from __future__ import annotations

from collections.abc import Sequence

from novelist.agents.roles import Outline, StoryBible
from novelist.application.ports import SafetyClassifierError
from novelist.domain.floor import FloorCode, check_text
from novelist.domain.manuscript import Novel
from novelist.workflows.services import Services

_ORDER = [c.value for c in FloorCode]


class FloorViolationError(Exception):
    """A text broke a rule no setting turns off. The job fails; nothing is saved."""

    code = FloorCode.VIOLATION.value

    def __init__(self, codes: Sequence[str]) -> None:
        super().__init__("The text broke the safety floor: " + ", ".join(codes))
        self.codes = tuple(codes)

    def __reduce__(self) -> tuple[object, ...]:
        return (type(self), (self.codes,))


class ClassifierUnavailableError(Exception):
    """An explicit novel needs the classifier and it is not configured or did not answer."""

    code = FloorCode.CLASSIFIER_UNAVAILABLE.value

    def __init__(self) -> None:
        super().__init__("The safety classifier is not available.")

    def __reduce__(self) -> tuple[object, ...]:
        return (type(self), ())


async def inspect(services: Services, novel: Novel, text: str) -> tuple[str, ...]:
    """The floor codes ``text`` trips, or an empty tuple. Always empty for a novel that is not
    explicit. Raises :class:`ClassifierUnavailableError` rather than pass a text unchecked."""
    if not novel.content.explicit:
        return ()
    if services.classifier is None:
        raise ClassifierUnavailableError
    codes = {
        c.value
        for c in check_text(text, min_age=novel.content.min_age, real_names=services.real_names)
    }
    if not codes:  # a text the words already refuse is not worth a model call
        try:
            codes |= set(await services.classifier.classify(text))
        except SafetyClassifierError:
            raise ClassifierUnavailableError from None
    return tuple(c for c in _ORDER if c in codes)


def bible_text(bible: StoryBible) -> str:
    parts = [bible.premise, bible.style_guide, *bible.world_rules, *bible.arcs]
    for character in bible.characters:
        parts += [character.name, character.description, *character.aliases]
    for place in bible.locations:
        parts += [place.name, place.description]
    parts += [f"{fact.subject} {fact.value}" for fact in bible.facts]
    return "\n".join(parts)


def outline_text(outline: Outline) -> str:
    return "\n".join(
        part
        for chapter in outline.chapters
        for part in (chapter.title, chapter.summary, *chapter.scenes)
    )


async def require_clean(services: Services, novel: Novel, text: str) -> None:
    """Raise :class:`FloorViolationError` if ``text`` trips the floor."""
    codes = await inspect(services, novel, text)
    if codes:
        raise FloorViolationError(codes)
