"""The genre guidance reaches the models that shape a novel, and only those."""

from __future__ import annotations

import pytest

from novelist.application.routing import Role
from novelist.domain.content import (
    ContentProfile,
    Dialect,
    DialogueFormat,
    Form,
    Genre,
    Lane,
    Rating,
)
from tests.integration.test_floor_pipeline import (
    Classifier,
    generate,
    make_novel,
    services_for,
    setup,
)
from tests.support.scripted import Script

pytestmark = pytest.mark.integration

PROFILE = ContentProfile(
    genre=Genre.EROTICA,
    rating=Rating.EXPLICIT,
    form=Form.SERIAL,
    lanes=frozenset({Lane.HOUSEHOLD}),
    dialogue_format=DialogueFormat.QUOTED,
    dialect=Dialect.EN,
)


def seen(script: Script, role: Role) -> str:
    return "\n".join(script.all_instructions.get(role.value, []))


async def test_each_shaping_role_hears_its_guidance_and_the_others_do_not(sessions) -> None:
    script = Script(bible_ages=(34, 41))
    services = services_for(sessions, script, Classifier())
    novel_id = await make_novel(sessions, PROFILE)
    await setup(services, sessions, novel_id)
    await generate(services, sessions, novel_id)
    assert "State every character's age" in seen(script, Role.ARCHITECT)
    assert "Escalate across the chapters" in seen(script, Role.OUTLINER)
    assert "Plan the scene as a run" in seen(script, Role.PLANNER)
    novelist = seen(script, Role.NOVELIST)
    assert "Write the planned heat level in full" in novelist and "in-laws" in novelist
    assert "Contemporary spoken English" in novelist and "ordinary quotation marks" in novelist
    for role in (Role.EXTRACTOR, Role.VALIDATOR, Role.SUMMARIZER):
        assert "Heat levels" not in seen(script, role) and "adult of 18" not in seen(script, role)


async def test_a_literary_novel_hears_no_genre_guidance(sessions) -> None:
    script = Script()
    services = services_for(sessions, script)
    novel_id = await make_novel(sessions, ContentProfile())
    await setup(services, sessions, novel_id)
    await generate(services, sessions, novel_id)
    for role in (Role.ARCHITECT, Role.OUTLINER, Role.PLANNER, Role.NOVELIST):
        text = seen(script, role)
        assert text and "Heat levels" not in text and "adult of 18" not in text
