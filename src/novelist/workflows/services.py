"""What the workflow functions are given: storage, models, settings, and how to run a step.

The functions in this package never touch a database driver or a durable-execution library. They
are handed a unit-of-work factory (storage ports), a role runner (models) and two small seams:
``Steps``, which checkpoints a piece of work, and ``Gates``, which waits for a person.
"""

from __future__ import annotations

from collections.abc import Awaitable, Callable
from dataclasses import dataclass, field
from typing import Protocol, TypeVar

from novelist.agents.genres import PackLibrary
from novelist.agents.runner import RoleRunner
from novelist.application.ports import Embedder, SafetyClassifier, UnitOfWork
from novelist.domain.drafts import DraftLimits

T = TypeVar("T")


class Steps(Protocol):
    """Runs ``fn`` once and remembers the answer. A durable implementation replays the remembered
    answer after a restart instead of running ``fn`` again, so ``fn`` is a unit of exactly-once
    work, and its result must be serialisable."""

    async def step(self, name: str, fn: Callable[[], Awaitable[T]]) -> T: ...

    async def new_id(self) -> str:
        """An identifier that stays the same when the workflow is replayed."""
        ...


class Gates(Protocol):
    async def approve(self, name: str) -> bool:
        """Wait for a person to approve ``name``. ``False`` means rejected or timed out."""
        ...


class InlineSteps:
    """No durability: runs every step immediately. Used by tests and one-off scripts."""

    async def step(self, name: str, fn: Callable[[], Awaitable[T]]) -> T:
        return await fn()

    async def new_id(self) -> str:
        from novelist.domain.ids import new_id

        return new_id()


class AutoApprove:
    async def approve(self, name: str) -> bool:
        return True


@dataclass(frozen=True)
class PipelineConfig:
    max_repairs: int = 2  # editor attempts per scene before it is committed with its findings
    draft_attempts: int = 2  # tries to get a draft that passes the draft guard
    context_tokens: int = 12_000
    lease_ttl_seconds: int = 900
    llm_validation: bool = True  # run the model-based continuity check after the deterministic one
    draft_limits: DraftLimits = field(default_factory=DraftLimits)
    scene_words: tuple[int, int] = (500, 800)
    editor_unresolved_threshold: float = 0.0  # editor pass when this share of scenes is unresolved
    export_ttl_seconds: int = 86_400  # how long a rendered export can be downloaded


def embedder_for(services: Services, explicit: bool) -> Embedder | None:
    """The embedder a novel may use. An explicit novel's passages go only to an embedder the
    operator marked uncensored; otherwise it runs without vector recall (entity, text and similar
    word recall still work)."""
    embedder = services.embedder
    if embedder is None or not explicit:
        return embedder
    return embedder if getattr(embedder, "uncensored", False) else None


@dataclass(frozen=True)
class Services:
    uow: Callable[[], UnitOfWork]
    runner: RoleRunner
    embedder: Embedder | None = None
    config: PipelineConfig = field(default_factory=PipelineConfig)
    classifier: SafetyClassifier | None = None  # the safety floor's second layer
    real_names: frozenset[str] = frozenset()  # names of real people the floor refuses
    packs: PackLibrary = field(default_factory=PackLibrary)  # craft guidance by genre
