# 0003. DBOS for durable workflows

**Status:** accepted.

## Context
A novel takes hours of model calls. Work must resume after a crash, a deploy or a budget pause
without repeating completed steps or double-spending.

## Decision
Run generation as DBOS Transact workflows backed by the same PostgreSQL database as the application,
with agents attached through Pydantic AI's `DBOSDurability` capability. Each agent run is wrapped in a
workflow. The [Pydantic AI DBOS documentation](https://pydantic.dev/docs/ai/capabilities/durable_execution/dbos/)
recommends a workflow of its own for each concurrent run, because recovery can replay steps in a
different order; we follow that, which also gives per-job control.
DBOS queues limit concurrency. Cancel, resume and fork-from-step are used for job control and for
regeneration.

## What DBOS does not own
DBOS records progress. The application owns **narrative state**: canon, prose revisions, the cost
ledger and job events live in application tables. A result must become canonical only inside
one transaction that checks a fenced lease and the base revisions it was generated from; a stale
result may be kept as a proposal but must not publish.

## Alternatives considered
- **Temporal:** capable, but needs its own server cluster, which is heavy for self-hosting. Pydantic AI
  supports it, so it remains an option.
- **A hand-written job table:** more code to get leases, retries and recovery right.

## Revisit when
Queue locking or throughput becomes a measured bottleneck, or workflows need to run across many
machines.
