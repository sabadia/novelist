"""The Context Builder: what one model call is shown, within a token budget.

The builder fills a budget from the most important material to the least, in a fixed order:

1. the global prefix (premise, style, world rules). It is stable across a novel, so it is kept
   separate and first, where provider prompt caching can reuse it;
2. the scene plan;
3. canon for the characters on stage, as of the start of the scene;
4. hard rules and foreshadowing that are due;
5. recalled passages from earlier in the book;
6. rolling summaries;
7. the end of the previous scene, for continuity of voice.

The prefix and the plan are required: if they do not fit, building fails rather than sending a
call that has lost its instructions. Everything else is trimmed or dropped, lowest priority first.

Point of view. The writer is shown secrets too, because hiding one invites an accidental
contradiction. A fact the POV character does not know is marked so the writer will not let that
character act on it or reveal it; the deterministic validators check the result.

The result is a pure function of its inputs: the same inputs give the same text and the same
manifest. The manifest records names, sizes, source ids and digests, and never prose, so it is safe
to log and to store with a usage record.
"""

from __future__ import annotations

import hashlib
from collections.abc import Iterable, Mapping
from dataclasses import dataclass
from enum import StrEnum
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field

from novelist.domain.canon import Assertion, AssertionKind
from novelist.domain.projection import entering, entity_state, open_foreshadowing, open_threads
from novelist.memory.tokens import TokenEstimator, estimate_tokens


class ContextErrorCode(StrEnum):
    REQUIRED_OVER_BUDGET = "context.required_over_budget"


class ContextBudgetError(ValueError):
    def __init__(self, code: ContextErrorCode, message: str) -> None:
        super().__init__(f"{code.value}: {message}")
        self.code = code


class Passage(BaseModel):
    """A recalled passage from earlier prose, with the revision it came from."""

    model_config = ConfigDict(frozen=True)

    source_id: str
    text: str


class Summary(BaseModel):
    model_config = ConfigDict(frozen=True)

    level: Literal["act", "chapter"]
    label: str
    text: str


class SceneContextInputs(BaseModel):
    """Everything the builder may draw on, already fetched. It performs no I/O itself."""

    model_config = ConfigDict(frozen=True)

    # Global prefix
    premise: str
    style_guide: str
    world_rules: tuple[str, ...] = ()
    # The scene
    ordinal: int = Field(ge=0)
    plan: str
    on_stage: tuple[str, ...] = ()
    pov: str | None = None
    # Canon and recall
    canon: tuple[Assertion, ...] = ()
    names: Mapping[str, str] = Field(default_factory=dict)
    recalled: tuple[Passage, ...] = ()
    summaries: tuple[Summary, ...] = ()
    previous_scene_tail: str = ""


class Budget(BaseModel):
    model_config = ConfigDict(frozen=True)

    total_tokens: int = Field(gt=0)


class ManifestEntry(BaseModel):
    """What happened to one packet. No prose."""

    model_config = ConfigDict(frozen=True)

    packet: str
    tokens: int
    items_included: int
    items_available: int
    source_ids: tuple[str, ...] = ()
    outcome: Literal["included", "trimmed", "omitted"]


class Manifest(BaseModel):
    model_config = ConfigDict(frozen=True)

    budget_tokens: int
    used_tokens: int
    prefix_tokens: int
    prefix_digest: str
    digest: str
    entries: tuple[ManifestEntry, ...]


class BuiltContext(BaseModel):
    model_config = ConfigDict(frozen=True)

    prefix: str  # stable across the novel: the cacheable part
    body: str
    manifest: Manifest

    @property
    def text(self) -> str:
        return f"{self.prefix}\n\n{self.body}" if self.body else self.prefix


@dataclass(frozen=True)
class _Packet:
    name: str
    heading: str
    items: tuple[tuple[str, str], ...]  # (source id, rendered line)
    required: bool = False
    keep: Literal["head", "tail"] = "head"  # which end survives when trimming one long item


def _render(heading: str, lines: Iterable[str]) -> str:
    return heading + "\n" + "\n".join(lines)


def _digest(*parts: str) -> str:
    h = hashlib.sha256()
    for part in parts:
        h.update(part.encode("utf-8"))
        h.update(b"\x00")
    return h.hexdigest()


def build_scene_context(
    inputs: SceneContextInputs,
    budget: Budget,
    *,
    estimate: TokenEstimator = estimate_tokens,
) -> BuiltContext:
    """Assemble the context for one scene call."""
    as_of = entering(inputs.ordinal)
    name = inputs.names.get

    def label(entity: str) -> str:
        return name(entity) or entity

    def line(a: Assertion) -> str:
        tag = ""
        if inputs.pov is not None and not a.visible_to(inputs.pov):
            tag = f" [secret: {label(inputs.pov)} does not know this]"
        kind = "" if a.kind is AssertionKind.FACT else f" ({a.kind.value})"
        value = label(a.object) if a.object_entity else a.object
        return f"- {label(a.subject)} {a.predicate.replace('_', ' ')} {value}{kind}{tag}"

    prefix_lines = [inputs.premise, inputs.style_guide, *inputs.world_rules]
    prefix = _render("# Story foundation", prefix_lines)

    state_items: list[tuple[str, str]] = []
    for character in inputs.on_stage:
        state = entity_state(inputs.canon, character, as_of)
        state_items.extend((a.id, line(a)) for a in (*state.facts, *state.beliefs, *state.plans))
    on_stage = set(inputs.on_stage)
    shown = {source for source, _ in state_items}
    rules = sorted(
        (
            a
            for a in inputs.canon
            if a.kind is AssertionKind.RULE
            and a.holds_at(as_of)
            and a.id not in shown
            and (a.subject in on_stage or not on_stage)
        ),
        key=lambda a: (a.valid_from, a.seq, a.id),
    )
    due = open_foreshadowing(inputs.canon, as_of)
    threads = open_threads(inputs.canon, as_of)

    packets = [
        _Packet("plan", "# This scene", (("plan", inputs.plan),), required=True),
        _Packet("on_stage_state", "# What is true about the characters now", tuple(state_items)),
        _Packet(
            "constraints_and_foreshadowing",
            "# Rules to keep and threads to honour",
            tuple((a.id, line(a)) for a in (*rules, *due))
            # The author's plot threads, which the scene may advance or leave alone.
            + tuple((a.id, f"- Open plot thread: {a.object}") for a in threads),
        ),
        _Packet(
            "recalled_passages",
            "# Earlier in the book",
            tuple((p.source_id, p.text) for p in inputs.recalled),
        ),
        _Packet(
            "summaries",
            "# Story so far",
            tuple(
                (f"{s.level}:{s.label}", f"{s.level.title()} {s.label}: {s.text}")
                for s in inputs.summaries
            ),
        ),
        _Packet(
            "previous_scene_tail",
            "# How the previous scene ended",
            (("previous", inputs.previous_scene_tail),) if inputs.previous_scene_tail else (),
            keep="tail",
        ),
    ]

    prefix_tokens = estimate(prefix)
    if prefix_tokens > budget.total_tokens:
        raise ContextBudgetError(
            ContextErrorCode.REQUIRED_OVER_BUDGET,
            f"the story foundation needs {prefix_tokens} tokens, over the whole budget",
        )
    # Sections are joined by a blank line, so charge each join to the budget as well.
    join = estimate("\n\n")
    remaining = budget.total_tokens - prefix_tokens
    sections: list[str] = []
    entries: list[ManifestEntry] = []
    for packet in packets:
        kept, text, tokens, cut = _fit(packet, remaining - join, estimate)
        if packet.required and (len(kept) < len(packet.items) or cut):
            raise ContextBudgetError(
                ContextErrorCode.REQUIRED_OVER_BUDGET,
                f"the {packet.name} does not fit in the remaining {remaining} tokens",
            )
        if packet.items:
            if not kept:
                outcome: Literal["included", "trimmed", "omitted"] = "omitted"
            elif cut or len(kept) < len(packet.items):
                outcome = "trimmed"
            else:
                outcome = "included"
            entries.append(
                ManifestEntry(
                    packet=packet.name,
                    tokens=tokens,
                    items_included=len(kept),
                    items_available=len(packet.items),
                    source_ids=tuple(source for source, _ in kept),
                    outcome=outcome,
                )
            )
        if kept:
            sections.append(text)
            remaining -= tokens + join
    body = "\n\n".join(sections)
    used = budget.total_tokens - remaining
    manifest = Manifest(
        budget_tokens=budget.total_tokens,
        used_tokens=used,
        prefix_tokens=prefix_tokens,
        prefix_digest=_digest(prefix),
        digest=_digest(prefix, body),
        entries=tuple(entries),
    )
    return BuiltContext(prefix=prefix, body=body, manifest=manifest)


def _fit(
    packet: _Packet, room: int, estimate: TokenEstimator
) -> tuple[list[tuple[str, str]], str, int, bool]:
    """The longest leading run of items that fits, rendered, with its token cost.

    The last value says whether a single long item had to be cut short to fit.
    """
    kept: list[tuple[str, str]] = []
    text, tokens = "", 0
    for item in packet.items:
        trial = [*kept, item]
        rendered = _render(packet.heading, (line for _, line in trial))
        cost = estimate(rendered)
        if cost <= room:
            kept, text, tokens = trial, rendered, cost
            continue
        if not kept and len(packet.items) == 1:
            trimmed = _trim_one(packet, item, room, estimate)
            if trimmed is not None:
                return [trimmed[0]], trimmed[1], trimmed[2], True
        break
    return kept, text, tokens, False


def _trim_one(
    packet: _Packet, item: tuple[str, str], room: int, estimate: TokenEstimator
) -> tuple[tuple[str, str], str, int] | None:
    """Shorten the single long item (for example the previous scene) to what fits."""
    source, body = item
    low, high = 0, len(body)
    best: tuple[tuple[str, str], str, int] | None = None
    while low <= high:  # the largest slice that fits; cost never falls as the slice grows
        mid = (low + high) // 2
        piece = (body[:mid] if packet.keep == "head" else body[len(body) - mid :]).strip()
        rendered = _render(packet.heading, [piece])
        cost = estimate(rendered)
        if piece and cost <= room:
            best = ((source, piece), rendered, cost)
            low = mid + 1
        else:
            high = mid - 1
    return best
