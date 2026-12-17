"""Offline stand-ins for the role models: each role answers from a small script."""

from __future__ import annotations

import re
from collections.abc import Awaitable, Callable
from dataclasses import dataclass, field
from typing import Any

from pydantic_ai.messages import ModelMessage, ModelRequest, ModelResponse, ToolCallPart
from pydantic_ai.models.function import AgentInfo, FunctionModel

from novelist.application.routing import Role

SENTENCE = "Mara walked to the harbor and counted the ropes by the lamp."
SCENE = " ".join([SENTENCE, "The keeper watched the water and said nothing."] * 12)
SCENE_BN = " ".join(["মারা বন্দরের দিকে হেঁটে গেল এবং বাতির আলোয় দড়ি গুনল।"] * 25)


def _prompt(messages: list[ModelMessage]) -> str:
    parts = []
    for message in messages:
        if isinstance(message, ModelRequest):
            parts.extend(str(getattr(p, "content", "")) for p in message.parts)
    return "\n".join(parts)


@dataclass
class Script:
    """Per-role behaviour. Counters let a test see what was called."""

    calls: dict[str, int] = field(default_factory=dict)
    prose: str = SCENE
    findings: Callable[[int], list[dict[str, Any]]] = lambda _n: []
    on_draft: Callable[[int], Awaitable[None]] | None = None
    editor_prose: str = SCENE + " The tide turned."
    bible_extra_facts: list[dict[str, Any]] = field(default_factory=list)
    bible_ages: tuple[int, int] | None = None  # the architect states these ages when set
    scene_heat: list[int] | None = None  # the outliner gives each chapter these heat levels
    last_prompts: dict[str, str] = field(default_factory=dict)
    all_prompts: dict[str, list[str]] = field(default_factory=dict)
    all_instructions: dict[str, list[str]] = field(default_factory=dict)  # the agent's system text

    def count(self, role: Role) -> int:
        return self.calls.get(role.value, 0)

    async def respond(
        self, role: Role, messages: list[ModelMessage], info: AgentInfo
    ) -> ModelResponse:
        n = self.calls[role.value] = self.calls.get(role.value, 0) + 1
        text = _prompt(messages)
        self.last_prompts[role.value] = text
        self.all_prompts.setdefault(role.value, []).append(text)
        self.all_instructions.setdefault(role.value, []).append(
            "\n".join(m.instructions or "" for m in messages if isinstance(m, ModelRequest))
        )
        args: dict[str, Any]
        match role:
            case Role.ARCHITECT:
                args = {
                    "premise": "A clerk and a keeper.",
                    "style_guide": "Plain and quiet.",
                    "characters": [
                        {"name": "Mara", "description": "A ferry clerk."},
                        {"name": "Keeper", "description": "A retired keeper."},
                    ]
                    if self.bible_ages is None
                    else [
                        {
                            "name": "Mara",
                            "description": "A ferry clerk.",
                            "age": self.bible_ages[0],
                        },
                        {"name": "Keeper", "description": "A keeper.", "age": self.bible_ages[1]},
                    ],
                    "locations": [{"name": "Harbor", "description": "A small harbor."}],
                    "world_rules": ["The ferry stops at dusk."],
                    "arcs": ["Mara learns the truth."],
                    "facts": [
                        {"subject": "Keeper", "predicate": "injury", "value": "right_hand:lost"},
                        {
                            "subject": "Keeper",
                            "predicate": "secret",
                            "value": "wrote the second entry",
                            "known_to": ["Keeper"],
                        },
                        *self.bible_extra_facts,
                    ],
                }
            case Role.OUTLINER:
                args = {
                    "chapters": [
                        {
                            "title": f"Chapter {i}",
                            "summary": "Things happen.",
                            "scenes": [
                                "Mara meets the Keeper at the Harbor.",
                                "Mara studies the ledger.",
                            ],
                            **({"scene_heat": self.scene_heat} if self.scene_heat else {}),
                        }
                        for i in (1, 2)
                    ]
                }
            case Role.PLANNER:
                args = {"goal": "Learn something", "pov": "Mara", "beats": ["Arrive", "Ask"]}
            case Role.NOVELIST:
                if self.on_draft:
                    await self.on_draft(n)
                args = {"prose": self.prose}
            case Role.EDITOR:
                args = {"prose": self.editor_prose}
            case Role.EXTRACTOR:
                ids = dict(re.findall(r"^([0-9a-f-]{36}): (\w+)$", text, flags=re.M))
                by_name = {name: i for i, name in ids.items()}
                mara, harbor = by_name.get("Mara"), by_name.get("Harbor")
                args = {
                    "delta": {
                        "ordinal": 0,
                        "appearances": [{"character": mara, "present": True}] if mara else [],
                        "uses": [],
                        "disclosures": [],
                    },
                    "claims": (
                        [
                            {
                                "subject": mara,
                                "predicate": "located_at",
                                "object_entity": harbor,
                                "quote": SENTENCE if SENTENCE in text else "Mara walked",
                            }
                        ]
                        if mara and harbor
                        else []
                    ),
                }
            case Role.VALIDATOR:
                args = {"findings": self.findings(n)}
            case Role.SUMMARIZER:
                args = {"summary": "Mara met the Keeper.", "unresolved_threads": []}
            case _:
                raise AssertionError(role)
        return ModelResponse(parts=[ToolCallPart(info.output_tools[0].name, args)])

    def model_for(self, role: Role, _language: str) -> FunctionModel:
        return FunctionModel(lambda m, i, r=role: self.respond(r, m, i), model_name=role.value)
