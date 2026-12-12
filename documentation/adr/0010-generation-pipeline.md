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

## Human review of the live novels
One reader (the maintainer) rated them against polished published mystery fiction: the Bangla first
chapter **7.5 of 10** and the English three chapters **5.5 of 10**. The Bangla chapters 2 and 3 are
headings only, so its ending and plot are unscored. One rater and one run of each: this is a signal,
not a measurement.
- **What worked:** the Bangla opening read as more human; a witness who answers the rule and not the
  question ("the ferry does not run after dark") made the reader want to continue; the English
  premise hooked.
- **Continuity defects the pipeline missed.** The English chapter 3 had Margaret's right hand resting
  in her lap after chapter 1 knotted her right sleeve (an `injury` rule), and the manifest listed one
  midnight crossing in chapter 1 and a blank midnight slot in chapter 2. The injury check needs the
  extractor to report the part as *used*, and an open-ended validator asked to find contradictions
  returned nothing on that sentence even when handed it (0 of 3 on Haiku, old and new wording).
- **Craft notes:** make the ledger clue concrete (the detail that proves two entries describe one
  crossing); trust a repeated gesture over paragraphs of speculation; give the central choice a
  specific cost; print the sentence the clerk finally signs.

What changed in response (PRs #147 and #149): a deterministic finder of sentences that name an
out-of-action body part, in English and Bangla (`domain/injuries.py`); a narrow per-sentence question
to the validator, which found the offender 4 of 4 times with three consistent sentences left alone;
the extractor is told which parts to watch; the validator is given injuries as hard constraints and
the facts of every place or object the scene names, not only characters on stage; the planner and
draft prompts ask for a concrete stake, the detail that convinces, the exact words of a decisive
line, and a gesture over speculation. The injury net was measured on a probe with one sentence,
not on a full novel, and the prompt changes about stakes, exact words and gestures **have not been
measured live**: that needs another paid run.

## Failure matrix
`tests/integration/test_durability_matrix.py` starts real workers and breaks them. Each case runs the
job twice, undisturbed and with the failure, and compares the book (one revision per scene, one
announcement per scene, no duplicated bible) and the spend (the same settled calls and settled USD,
the killed call still reserved). It covers a kill during the planner, novelist, extractor, validator,
summarizer, editor, architect and outliner requests; after a commit and before DBOS records the step;
two kills in a row; during an embedding call; while waiting at a gate (answered while no worker
exists, and while a replacement waits); during a budget pause followed by a raised cap; a cancel while
a request is in flight; and a stalled worker whose lease lapsed. It found two defects (issue #150): a
worker restarted during a budget pause ended the job as `succeeded` with nothing written, and a
declined pause on generate was reported as success. A killed call stays reserved and counts against
the budget until someone settles it, which is the safe direction and is not yet reconcilable by an
operator.

## Not yet covered
- **Bangla chapters 2 and 3** were not written: the remaining budget would not cover them (about USD 1),
  and the throwaway database that held the outline and chapter 1 is gone, so finishing it means a
  fresh Bangla run.
- **Quality is one rater and one run each**; the new prompts have not been re-measured on a novel.
- **Approval waits hold a worker slot** for up to a day (a DBOS `recv` timeout); long waits should use
  suspend mode when it is available.
- **Extraction quality is unmeasured.** How many claims a real model returns with a locatable quote,
  and how often repair loops converge, are findings for the live run.
- The editor pass revalidates and repairs; it does not yet do a literary rewrite.
- A killed call's reservation is never released; an operator command to settle stale reservations
  does not exist yet.
- A user-requested pause (as opposed to a budget pause) does not exist; cancel and resume do.

## Consequences
Anything that can publish must go through `commit_scene`, and anything that waits must go through
`Steps` or `Gates`. A new workflow that skips them loses replay safety silently, so they are the
review checklist.
