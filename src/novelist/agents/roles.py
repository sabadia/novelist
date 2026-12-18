"""Bilingual role instructions and typed proposals; outputs do not mutate canon."""

from collections.abc import Sequence
from typing import Annotated

from pydantic import BaseModel, ConfigDict, Field, model_validator
from pydantic_ai import Agent, RunContext
from pydantic_ai.capabilities import AbstractCapability, BatchModelRequests, Caching
from pydantic_ai.models import Model
from pydantic_ai.settings import ModelSettings

from novelist.agents.telemetry import private_errors, private_instrumentation
from novelist.application.routing import Role
from novelist.domain.manuscript import Language
from novelist.domain.validation import SceneDelta

Text = Annotated[str, Field(min_length=1)]


class RoleOutput(BaseModel):
    model_config = ConfigDict(extra="forbid", hide_input_in_errors=True)


class CharacterSpec(RoleOutput):
    name: Text
    description: Text
    aliases: list[Text] = []
    age: Annotated[int, Field(ge=0, le=130)] | None = None  # required for an explicit novel


class PlaceSpec(RoleOutput):
    name: Text
    description: Text


class FactSpec(RoleOutput):
    """A hard fact the story must keep, such as an injury or a secret, in the validators' terms.

    ``subject`` and ``known_to`` are character or place names from the same bible. A fact with no
    ``known_to`` is known to everyone; a secret lists who knows it. An injury has the predicate
    ``injury`` and a value like ``right_hand:lost``.
    """

    subject: Text
    predicate: Annotated[str, Field(pattern=r"^[a-z][a-z0-9_]*$")]
    value: Text
    known_to: list[Text] | None = None


class StoryBible(RoleOutput):
    premise: Text
    style_guide: Text
    characters: Annotated[list[CharacterSpec], Field(min_length=1)]
    locations: list[PlaceSpec]
    world_rules: list[Text]
    arcs: list[Text]
    facts: list[FactSpec] = []


class ChapterOutline(RoleOutput):
    title: Text
    summary: Text
    scenes: Annotated[list[Text], Field(min_length=1)]  # one-line brief per scene
    # How much each scene shows (0 to 4), in order; asked for in an explicit novel.
    scene_heat: list[Annotated[int, Field(ge=0, le=4)]] | None = None

    @model_validator(mode="after")
    def _one_heat_per_scene(self) -> "ChapterOutline":
        if self.scene_heat is not None and len(self.scene_heat) != len(self.scenes):
            raise ValueError("scene_heat needs one level per scene")
        return self


class Outline(RoleOutput):
    chapters: Annotated[list[ChapterOutline], Field(min_length=1)]


class ScenePlan(RoleOutput):
    goal: Text
    pov: Text
    beats: Annotated[list[Text], Field(min_length=1)]


class Draft(RoleOutput):
    prose: Text


class Claim(RoleOutput):
    """One fact the draft establishes, with the exact words that show it.

    ``quote`` is copied from the draft; the program finds its position, so the model never has to
    count characters. ``subject`` and ``object_entity`` are entity ids from the supplied table.
    """

    subject: Text
    predicate: Annotated[str, Field(pattern=r"^[a-z][a-z0-9_]*$")]
    object_entity: str | None = None
    object_value: str | None = None
    quote: Text
    known_to: list[Text] | None = None


class Extraction(RoleOutput):
    delta: SceneDelta
    claims: list[Claim]


class Finding(RoleOutput):
    evidence: Text
    reason: Text
    repair: Text
    # A weaker validator lists sentences that agree with canon ("this confirms the injury"). It can
    # say so here, and such a finding is ignored.
    contradicts: bool = Field(
        default=True, description="false if the evidence is consistent with canon"
    )


class Review(RoleOutput):
    findings: list[Finding]


class Impact(RoleOutput):
    affected_scene_ids: list[Text]
    reason: Text


class Summary(RoleOutput):
    summary: Text
    unresolved_threads: list[Text]


_ROLES: dict[Role, tuple[type[RoleOutput], str, str]] = {
    Role.OUTLINER: (
        Outline,
        "Turn the story bible into chapter outlines. Each chapter has a title, a summary and one "
        "line per scene. Respect every fact and rule in the bible.",
        "গল্পের ভিত্তি থেকে অধ্যায়ের রূপরেখা তৈরি করো। প্রতিটি অধ্যায়ে শিরোনাম, সারাংশ ও প্রতি "
        "দৃশ্যের এক লাইন থাকবে। ভিত্তির সব তথ্য ও নিয়ম মানবে।",
    ),
    Role.ARCHITECT: (
        StoryBible,
        "Turn the brief into a story bible: premise, voice, characters, places, rules and arcs.",
        "লেখার নির্দেশনা থেকে গল্পের ভিত্তি তৈরি করো: মূল ভাবনা, ভাষার ধরন, চরিত্র, স্থান, নিয়ম ও কাহিনির ধারা।",
    ),
    Role.PLANNER: (
        ScenePlan,
        "Plan the next scene: goal, viewpoint and ordered beats. Do not write prose.",
        "পরের দৃশ্যের লক্ষ্য, দৃষ্টিকোণ ও ঘটনাক্রম ঠিক করো। দৃশ্যের গদ্য লিখবে না।",
    ),
    Role.NOVELIST: (
        Draft,
        "Write only scene prose in the specified viewpoint and voice. Do not reveal facts the "
        "viewpoint character does not know.",
        "নির্ধারিত দৃষ্টিকোণ ও ভাষার ধরন মেনে শুধু দৃশ্যের গদ্য লেখো। দৃষ্টিকোণের চরিত্র যা জানে না তা প্রকাশ করবে না।",
    ),
    Role.EXTRACTOR: (
        Extraction,
        "Extract the scene delta and only assertions supported by draft spans. Use the "
        "supplied revision ID and Unicode code-point offsets.",
        "দৃশ্যে কী বদলেছে তা লেখো। খসড়ায় প্রমাণ আছে এমন দাবিই নাও। দেওয়া সংশোধন আইডি ও "
        "ইউনিকোড কোড পয়েন্টের অবস্থান ব্যবহার করো।",
    ),
    Role.VALIDATOR: (
        Review,
        "Flag contradictions with supplied canon, chronology and viewpoint. Cite evidence and "
        "suggest a targeted repair. Return no findings if none are supported.",
        "প্রদত্ত প্রতিষ্ঠিত তথ্য, ঘটনাক্রম ও দৃষ্টিকোণের সঙ্গে অসংগতি ধরো। প্রমাণ দেখাও ও "
        "নির্দিষ্ট সংশোধন প্রস্তাব করো। অসংগতি না থাকলে তালিকা খালি রাখো।",
    ),
    Role.IMPACT_CHECKER: (
        Impact,
        "Identify only supplied scene IDs affected by the proposed change. Explain "
        "dependencies without rewriting scenes.",
        "প্রস্তাবিত পরিবর্তনে প্রভাবিত দৃশ্যগুলোর মধ্যে শুধু দেওয়া আইডিগুলো চিহ্নিত করো। "
        "দৃশ্য না লিখে নির্ভরতার কারণ বোঝাও।",
    ),
    Role.SUMMARIZER: (
        Summary,
        "Summarize the supplied events and list unresolved threads. Do not invent consequences.",
        "দেওয়া ঘটনাগুলোর সারাংশ লেখো ও অমীমাংসিত কাহিনিসূত্রের তালিকা দাও। পরিণতি বানাবে না।",
    ),
    Role.EDITOR: (
        Draft,
        "Revise only flagged passages. Keep the rest unchanged. Return the full scene prose "
        "without editor's notes.",
        "শুধু চিহ্নিত অংশ সংশোধন করো। বাকি অংশ অপরিবর্তিত রাখো। সম্পাদকের মন্তব্য ছাড়া পূর্ণ দৃশ্যের গদ্য ফেরত দাও।",
    ),
}


OUTPUT_RETRIES = 3

# Output ceilings keep a worst-case reservation finite. Prose roles get room for a long scene.
OUTPUT_TOKEN_LIMITS: dict[Role, int] = {
    Role.ARCHITECT: 8_000,
    Role.OUTLINER: 16_000,  # a 40-chapter outline of two scenes each did not fit in 6,000
    Role.PLANNER: 3_000,
    Role.NOVELIST: 12_000,
    Role.EXTRACTOR: 6_000,
    Role.VALIDATOR: 3_000,
    Role.IMPACT_CHECKER: 3_000,
    Role.SUMMARIZER: 2_000,
    Role.EDITOR: 12_000,
}


class RoleDeps(BaseModel):
    """What changes between runs of one agent. The prefix is the novel's stable foundation.

    It is a run input, not a constructor argument, because a durable agent is built once at startup
    and serves every novel.
    """

    model_config = ConfigDict(frozen=True)

    stable_prefix: str = ""
    # Craft guidance for this novel's genre. It depends on the novel, so it rides with the request.
    addendum: str = ""


def _addendum(context: RunContext[RoleDeps | None]) -> str:
    return context.deps.addendum if context.deps else ""


def _prefix(context: RunContext[RoleDeps | None]) -> str:
    return context.deps.stable_prefix if context.deps else ""


def role_brief(role: Role, language: Language) -> tuple[str, type[RoleOutput]]:
    """What a role is told in this language, and the typed output it returns.

    An outside agent that plays the role (ADR 0013) is given exactly this."""
    schema, english, bangla = _ROLES[role]
    instructions = (
        "Write human-readable fields in English. Preserve supplied IDs. " + english
        if language == "en"
        else "পাঠযোগ্য অংশ বাংলায় লেখো। দেওয়া আইডি অপরিবর্তিত রাখো। " + bangla
    )
    return instructions, schema


def role_agent(
    role: Role,
    language: Language,
    *,
    model: Model | None = None,
    batch: BatchModelRequests | None = None,
    capabilities: Sequence[AbstractCapability[RoleDeps | None]] = (),
    name_suffix: str = "",
) -> Agent[RoleDeps | None, RoleOutput]:
    """One agent per role and language (and tier, when a novel overrides it). Its name is unique,
    as a durable runtime requires."""
    instructions, schema = role_brief(role, language)
    return Agent(
        model,
        name=f"{role.value}-{language}{name_suffix}",
        instructions=[instructions, _addendum, _prefix],
        output_type=schema,
        deps_type=RoleDeps | None,
        model_settings=ModelSettings(max_tokens=OUTPUT_TOKEN_LIMITS[role]),
        # Output validation may retry this many times; the runner's request limit allows the same.
        retries=OUTPUT_RETRIES,
        capabilities=[
            private_errors(),
            private_instrumentation(),
            Caching(messages=False),
            *([batch] if batch is not None else []),
            *capabilities,
        ],
    )
