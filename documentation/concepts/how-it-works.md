# How it works

This page explains the ideas behind Novelist. The decisions and their evidence are in the
[architecture decision records](../adr/index.md); this is the short version.

## The problem

A model has no memory between calls and a limited window. A novel of a few hundred pages does not fit,
and a model asked to "remember" will quietly contradict itself: a character who died speaks again, a
hand lost in chapter 3 is used in chapter 9. Novelist therefore keeps the story's state **outside**
the model, in a database, and shows each call only what it needs.

## Canon: facts with evidence

Everything the story has established is an **assertion**: a subject, a predicate and an object or value
(`Mara` `injury` `right_hand:lost`), with

- a **kind**: fact, belief, plan, rule or foreshadow;
- the scene it **holds from** and, if it stops, the scene it holds **until**;
- **who knows it**: everyone, or a named set of characters (a secret lists them);
- a **status** (active, stale or retracted) and an **origin** (read from prose, or stated by the author);
- **evidence**: the passages of a scene revision that support it, as spans.

Assertions are appended as events and never rewritten, so the state of the story "as of scene N" can be
computed for any N. An assertion that replaces another (where a character is, whether they are alive)
closes the old one at that scene. See [ADR 0005](../adr/0005-narrative-memory.md).

## Writing a scene

For each scene the worker:

1. **Plans** the beats (economy tier).
2. **Builds a context** within a token budget (12,000 by default), most important first: the novel's
   premise, style and rules (a stable prefix that provider prompt caching can reuse), the scene plan,
   canon for the characters on stage as of that scene, rules and foreshadowing that are due, recalled
   passages from earlier in the book, rolling summaries, and the end of the previous scene for voice.
   Recall merges four searches with reciprocal rank fusion: by entity, full-text, similar words
   (trigram) and, if an embedding model is configured, by vector. Bangla has no stemmer in PostgreSQL, so
   it uses the plain text-search configuration plus trigram matching ([ADR 0004](../adr/0004-postgres-storage.md)).
3. **Drafts** the scene (premium tier). A *draft guard* rejects text that is too short or too long, in
   the wrong script for the novel's language, or that is not prose at all (a refusal, a quota or
   retirement notice, code fences, a chatty preamble).
4. **Extracts** the facts it established. The model quotes the text; the program finds the quote's
   position, so the model never has to count characters, and a claim whose quote is not in the draft is
   dropped and counted.
5. **Validates.** Deterministic checks run first: a character who is dead or absent, a place that
   conflicts, an injury used as if healed, a secret acted on by someone who does not know it, a scene
   that cites an assertion that is not in canon, a conflict with existing canon, a timeline out of order.
   (A claim about an entity the story does not have is dropped earlier, when the extractor's output is
   turned into assertions.) A model-based check then reads the canon about the characters on stage and
   any other entity the scene names, plus the world rules. Suspicions that depend on
   interpretation (an injury, a leak) are confirmed by one narrow question before they cost a repair, and
   a change of place is reported as advisory and never repaired.
6. **Repairs** the contradictions it found, at most twice, by editing the scene. If problems remain it
   commits the scene with its unresolved count rather than loop, and the chapter's editor pass revises
   it at the end.
7. **Commits** in one transaction: the revision, the canon events, the indexed passages and the job
   event.

At a chapter's end a summary is written for later context. Setup works the same way at a larger scale:
the architect writes the bible, the outliner the chapters, and both can wait for your approval. See
[ADR 0010](../adr/0010-generation-pipeline.md).

## Surviving a crash

A job is a database row with a status and an event log, run by a workflow that records each step.
Kill the worker mid-scene and a new one resumes that job: finished steps replay from the record
instead of running again. The commit is **fenced**: every acquisition of a job raises a lease number, and
a commit from an older holder is refused, so a slow or dead worker cannot publish over a newer one.
Cancelling a job marks it first, so the same check stops a worker that has not yet noticed. See
[ADR 0003](../adr/0003-dbos-durable-execution.md).

## Spending within a limit

Every model call reserves its worst-case cost before it is sent and settles the real cost after. A
call that would pass a job or novel cap is refused and the job pauses until you raise the cap. See
[Models and spend](../guides/models.md).

## Privacy

Prompts, manuscript text and model output are never written to logs, traces or error responses. Logs
and traces carry identifiers, counts and durations; an automated test plants prose in a whole run and
searches every exported span for it. See [Security](../threat-model.md).
