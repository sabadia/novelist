# 0005. Canon as evidence-linked assertions

**Status:** accepted.

## Context
A character who lost a hand in chapter 12 must not wield a sword with it in chapter 87. Summaries and
vector recall are lossy; the model must not be the system of record.

## Decision
Canon is stored as **assertions**: subject, predicate, object, a kind (fact, belief, plan, rule,
foreshadowing), a validity range in story order, story time, which characters know it (point-of-view
visibility), status, and links to the prose spans that support it. Character state, relationships,
timeline and locations are **projections** of assertions as of a scene.

For each scene a deterministic context builder fills a per-role token budget in priority order:
cached global prefix, scene plan, on-stage character state, due threads and foreshadowing, hard
constraints filtered by who knows what, recalled passages, rolling summaries, and the end of the
previous scene. Each call records a manifest of what it was given. Deterministic validators (absent
or dead characters, injuries, locations, timeline, knowledge leaks) run before any model-based check.

Editing prose creates a new immutable revision, re-extracts assertions, follows evidence links to
find dependent later scenes, and marks them stale for bounded repair.

## Consequences
More structure than "summarise and retrieve", in exchange for queryable, checkable continuity and
safe revision. Extraction quality becomes a measured quality dimension (milestone M6).
