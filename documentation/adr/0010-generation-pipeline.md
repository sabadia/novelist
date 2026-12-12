# 0010. The generation pipeline: durable jobs, a fenced commit and a scene loop

**Status:** accepted for the code that exists. The live slice ran in English (three chapters) and in Bangla (one chapter, then the spending cap); see "Live run".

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

## Live run
Through the CLI and a real worker, a throwaway PostgreSQL, and the maintainer's gateway (Anthropic-
native route). Costs are list-price estimates from reported tokens, not invoices. Each novel was one
run with one brief: a ferry clerk, a double ledger entry, and a retired keeper who lost her right hand
and knows who made the second entry (an injury fact and a secret), three chapters of two scenes.

| | English | Bangla |
|---|---|---|
| Models | Haiku for every role | Sonnet for premium roles, Haiku for the rest |
| Completed | 3 chapters, 6 scenes | chapter 1 (2 scenes), then the job paused at its cap |
| Words written | 4,221 (663 to 728 a scene) | 1,033 (513 and 520) |
| Estimated cost | USD 0.49 | USD 0.61, of which setup USD 0.10 |
| Per 1,000 words | USD 0.116 | USD 0.587 |
| Scenes needing repair | 3 of 6 (1, 2 and 0 attempts across them) | 1 of 2 (2 attempts) |
| Left with findings after repair | 1 scene, which the editor pass reduced from 3 to 2 | 1 scene, which the editor pass cleared |

- **Setup was cheap and sound.** English setup cost USD 0.02 and produced six characters, six places,
  the injury as a rule and the secret restricted to the keeper; the keeper's missing hand was
  respected in the prose (she writes with her left; the right sleeve is knotted). Nobody has rated
  the prose or the plot, so this says the pipeline works, not that the novels are good.
- **The extractor is the biggest cost** (41% of English spend, 15 calls for 6 scenes, counting
  output-validation retries), ahead of the novelist itself (14%). On the Bangla run the premium-tier
  editor was the dearest role per call (3 calls, USD 0.15), which is the case for routing the editor
  to a cheaper tier or repairing less often.
- **Bangla costs about five times as much per word as English** here, from the premium tier and from
  Bangla's larger token counts. A full three-chapter Bangla novel at this setting would cost roughly
  USD 1.7; the run stopped at its cap instead of completing.
- **The budget gate worked live.** The Bangla generate job paused at `paused_for_budget` and waited.
- **Six defects surfaced only against a real model and were fixed** (issues #126, #129, #131 and the
  extractor prompt): a real brief was refused as non-metadata; the extractor produced none of the
  predicates the validators read; a budget pause in setup failed the job; a resumed setup repeated
  finished work; a resumed job hit its old lease; and DBOS could not read back five of our errors.

## Not yet covered
- **Bangla chapters 2 and 3** were not written: the remaining budget would not cover them (about USD 1).
- **No human has rated either novel**, and each is one run of one brief.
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
