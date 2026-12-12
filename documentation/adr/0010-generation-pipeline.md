# 0010. The generation pipeline: durable jobs, a fenced commit and a scene loop

**Status:** accepted for the code that exists. The 3-chapter live slice (issue #35) is not yet run.

## Context
M3 turns the memory layer (ADR 0005) and the LLM layer (ADR 0009) into a process that writes a
novel, survives a killed worker, never publishes twice, and never publishes text that is not a scene.

## Decision
**Two layers, two seams.** The workflow functions (`novelist.workflows`) depend only on storage
ports and the role runner. Two small protocols carry everything durable: `Steps` runs a piece of
work once and remembers its answer, and `Gates` waits for a person. The DBOS binding
(`novelist.adapters.durable`) implements them with `DBOS.run_step_async` and `DBOS.recv_async`, and
registers the workflows and a queue. Tests run the same functions with no durability at all.

**A job is a row.** `jobs` has a status machine (queued, running, waiting for approval, paused for
budget, succeeded, failed, cancelled), a metadata-only event log with an id cursor (event data is
refused unless it is short scalars), and a lease. The job's workflow has the job's id, so
submitting twice never starts two workflows.

**Fenced commit.** A scene becomes canonical in one transaction: it checks that the caller's lease
is current and the job is running (row locked), then writes the revision, the canon events, the
indexed passages and the job event. The lease's fence rises on every acquisition, and `begin` is
deliberately not a step, so a restarted workflow takes a newer fence and a stale holder's late
commit is refused. Cancelling sets the job's status first, so the same check stops a worker whose
workflow has not yet been interrupted. A replayed commit finds its own revision and writes nothing,
and a unique index allows one revision per job, scene, branch and step.

**The scene loop.** Gather (storage reads, one step), plan, build the context, draft, extract,
validate, repair, commit:
- *Draft guard.* Every draft and repair passes `check_draft`: length, the language's script, and
  retirement or quota notices, code fences and chatty preambles (ADR 0007: a gateway served a
  retirement notice as a normal completion). A failing draft is retried, then the job fails with
  `draft.rejected` and nothing is saved.
- *Extraction.* The extractor returns claims with a quote copied from the draft; the program finds
  the offsets, so the model never counts code points. A claim whose quote is not in the text, or
  that names an unknown entity, is dropped and counted. A one-valued predicate (`status`,
  `located_at`) closes its old value when a scene replaces it.
- *Validation.* The deterministic validators run first; a model-based check (configurable) reads
  only the canon about the characters on stage and the hard rules.
- *Repair.* At most `max_repairs` editor attempts. If problems remain, the scene is committed with
  its unresolved count rather than looping, and the chapter's editor pass revises it.
- *Editor pass.* At a chapter's end, scenes committed with unresolved problems get a second
  revision (step 1) that retracts what the first text established.

**Spend and budget.** Every model call is metered (ADR 0009). When the budget refuses, the ledger
has already set the job to `paused_for_budget`; the workflow waits at a `budget` gate, then resumes
the same scene when a person raises the cap and approves.

**Setup.** The architect returns characters, places and hard facts (an injury has the predicate
`injury` and a value like `right_hand:lost`; a secret lists who knows it). The outliner returns
chapters with a one-line brief per scene. Both persist idempotently. Optional gates move the job to
`waiting_for_approval`; a rejection cancels it. Scene ordinals start at 1 because canon at ordinal N
is read as of N-1, so author facts (valid from 0) are visible to the first scene.

**CLI.** In this milestone the commands run against a local database and worker: `db migrate`,
`worker`, `novel create | setup | generate | export | cost`, and `job show | watch | cancel | resume |
approve | budget`. Exit codes follow ADR 0006. The REST client mode replaces the direct calls in M4.

## Verified
- Unit and integration tests on real PostgreSQL with scripted models cover setup and gates, a full
  run with evidence offsets, repair, the editor pass, a notice refused, a stale lease refused, cancel,
  and a budget pause that resumes the same scene.
- A real worker process killed during a scene's draft was replaced: one revision per scene, no repeated
  event, 18 calls settled once each, and the call in flight left reserved. Removing durable model calls
  makes that test fail.
- The whole slice (create, setup, generate, export, cost) runs through the CLI against a real worker.

## Not yet covered
- **No live run.** The 3-chapter English and Bangla slice against real models, with measured cost, is
  issue #35.
- **A kill between a commit and its step record** is covered by the idempotent commit but not by a
  dedicated test.
- **Approval waits hold a worker slot** for up to a day (a DBOS `recv` timeout); long waits should use
  suspend mode when it is available.
- **Extraction quality is unmeasured.** How many claims a real model returns with a locatable quote,
  and how often repair loops converge, are findings for the live run.
- The editor pass revalidates and repairs; it does not yet do a literary rewrite.
- Lease expiry is covered at the storage level; no worker test lets a live lease lapse.

## Consequences
Anything that can publish must go through `commit_scene`, and anything that waits must go through
`Steps` or `Gates`. A new workflow that skips them loses replay safety silently, so they are the
review checklist.
