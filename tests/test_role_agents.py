import pytest
from pydantic import ValidationError
from pydantic_ai.messages import ModelRequest
from pydantic_ai.models.test import TestModel

from novelist.agents.roles import (
    Draft,
    Extraction,
    Impact,
    Outline,
    Review,
    ScenePlan,
    StoryBible,
    Summary,
    role_agent,
)
from novelist.application.routing import Role
from novelist.domain.manuscript import Language


@pytest.mark.parametrize("language", ["en", "bn"])
@pytest.mark.parametrize(
    ("role", "schema", "payload"),
    [
        (
            Role.ARCHITECT,
            StoryBible,
            {
                "premise": "storm",
                "style_guide": "plain",
                "characters": [{"name": "Mara", "description": "A ferry clerk."}],
                "locations": [],
                "world_rules": [],
                "arcs": [],
            },
        ),
        (
            Role.OUTLINER,
            Outline,
            {"chapters": [{"title": "Landing", "summary": "Arrival.", "scenes": ["Mara lands."]}]},
        ),
        (Role.PLANNER, ScenePlan, {"goal": "arrive", "pov": "mara", "beats": ["land"]}),
        (Role.NOVELIST, Draft, {"prose": "The boat landed."}),
        (Role.EXTRACTOR, Extraction, {"delta": {"ordinal": 3}, "claims": []}),
        (Role.VALIDATOR, Review, {"findings": []}),
        (Role.IMPACT_CHECKER, Impact, {"affected_scene_ids": ["scene-1"], "reason": "timing"}),
        (Role.SUMMARIZER, Summary, {"summary": "Storm ended.", "unresolved_threads": []}),
        (Role.EDITOR, Draft, {"prose": "The ship landed."}),
    ],
)
async def test_roles_use_localized_instructions_and_typed_outputs(
    role, language: Language, schema, payload
) -> None:
    agent = role_agent(role, language)
    with agent.override(model=TestModel(custom_output_args=payload)):
        result = await agent.run("synthetic input")
    request = result.all_messages()[0]
    assert isinstance(request, ModelRequest) and request.instructions
    assert any("ঀ" <= c <= "৿" for c in request.instructions) == (language == "bn")
    assert isinstance(result.output, schema)


def test_draft_rejects_an_extra_commentary_field() -> None:
    with pytest.raises(ValidationError, match="extra_forbidden"):
        Draft.model_validate({"prose": "A draft.", "commentary": "not a draft"})
