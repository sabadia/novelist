# The data model

What Novelist stores, in the words the API and the app use. Everything is in one PostgreSQL database. The
exact fields of each object are in the [REST reference](../reference/api.md) and the served
`/openapi.json`; this page explains how the pieces relate and why.

```mermaid
erDiagram
  NOVEL ||--o{ CHAPTER : has
  CHAPTER ||--o{ SCENE : has
  SCENE ||--o{ REVISION : "prose history"
  NOVEL ||--o{ ENTITY : "story bible"
  NOVEL ||--o{ ASSERTION : "canon log"
  NOVEL ||--o{ BRANCH : forks
  NOVEL ||--o{ JOB : runs
  JOB ||--o{ JOB_EVENT : logs
  JOB ||--o{ EXPORT : renders
  REVISION ||--o{ ASSERTION : "evidence for"
  TOKEN }o--o{ NOVEL : "grant"
```

## The novel

| Field | Meaning |
|---|---|
| `id`, `title` | A UUID and a title (up to 200 characters) |
| `language` | `en` or `bn`, **fixed when the novel is created**. It selects the prompts, the script check on drafts, the export language tag and the dialect options |
| `premise`, `style_guide` | What the novel is about and how it should sound (up to 20,000 characters each) |
| `world_rules` | Hard rules of the world, one sentence each (up to 200) |
| `arcs` | The story's arcs, one sentence each (up to 200) |
| `content` | The content profile: `rating` (`general`, `mature`, `explicit`), `genre`, `form`, and for explicit fiction the dialect, dialogue format and minimum character age. See [Adult fiction](../guides/adult-fiction.md) |
| `version` | An integer that goes up with every change; it is the `ETag` for `If-Match` |
| spend cap, tier overrides | Per-novel settings, owner only: [Models and spend](../guides/models.md) |

## The manuscript

A novel has **chapters**; a chapter has **scenes**. A scene's number, its `ordinal`, counts from 1 **across the
whole novel**, and canon is anchored to it ("holds from scene 12"). For that reason chapters and scenes are
only ever **appended**: a scene can be added to the last chapter; nothing can be inserted or removed in
the middle.

| Object | Notable fields |
|---|---|
| Chapter | `ordinal`, `title`, `outline` (what happens), `summary` (written when the chapter is generated), `summary_stale` |
| Scene | `ordinal`, `brief` (what happens in it), `heat` (explicit novels only), `stale`, `revision_id` (the head revision), `words` |
| Revision | The scene's prose at one moment: `text`, `author` (`model` or `human`), `parent_id`, `is_head`, `job_id` and `step` (0 for the first commit by a job, 1 for an editor pass) |

**Prose is never overwritten.** Every write, by a model or a person, adds a **revision** that points at the
revision it was based on. The head is the scene's current text. Writing is checked against the revision you
read, so it cannot silently replace prose written in the meantime (`412`).

## The story bible

| Part | What it holds |
|---|---|
| **Entities** | Characters, locations, items and groups (`kind`), each with a name, aliases (up to 50) and a description |
| **Rules** and **arcs** | Part of the novel itself (above) |
| **Threads** | Plot threads you want opened and later resolved: text, the scene they open at, `open` or `resolved` |
| **Foreshadowing** | Things planted that must pay off: same shape as threads |

## Canon: the assertion log

Everything the story has *established* is an **assertion**: a subject, a predicate and an object or value.
`Mara` `injury` `right_hand:lost` is one.

| Field | Meaning |
|---|---|
| `kind` | `fact`, `belief` (a character holds it; may be false), `plan`, `rule` (a hard constraint) or `foreshadow` |
| `subject`, `predicate`, `object_entity` / `object_value` | What it says |
| `valid_from`, `valid_to` | The scene it holds from, and the scene it stops holding at (empty: still holds) |
| `known_to` | Empty means everyone knows; otherwise the characters who do. A secret lists its holders |
| `status` | `active`, `stale` (its supporting prose was revised: re-check it) or `retracted` |
| `origin` | `extracted` (read out of prose, so it must cite evidence) or `author` (stated by a person, for example in the bible) |
| `evidence` | The passages of a revision that support it, as character spans; the quote itself is returned when you read one assertion |
| `story_time` | Optional in-world time, for the timeline check |

Assertions are **appended as events and never rewritten**, so the state of the story "as of scene N" can be
computed for any N. An assertion that replaces another (where a character is, whether they are alive) closes the
old one at that scene. Search and filter canon with `novelist canon search` or
`GET /v1/novels/{id}/canon`; correct it directly with `canon add`, `canon close` and `canon retract`.
How facts are read and checked: [How it works](how-it-works.md).

## Branches

A **branch** is a fork of the manuscript at a scene. It shares the scenes up to the fork point with its parent
(the same immutable revisions, not copies), starts with the canon and recall index as they were there, and has
its own chapter summaries. **Prose, revisions, canon, stale marks, repairs, summaries and exports belong to a
branch; briefs, outlines, the bible, threads, foreshadowing and settings are shared by every branch.** The
default branch is `main`. A branch cannot yet be merged or deleted ([roadmap](../roadmap.md)).

## Jobs and events

Anything slow is a **job**: a row with a `kind` (`setup`, `generate`, `repair`, `export`, `revise`), a
`status`, and an **event log** the clients follow.

```mermaid
stateDiagram-v2
  [*] --> queued
  queued --> running
  queued --> cancelled
  running --> waiting_for_approval: a gate
  running --> paused_for_budget: a cap was reached
  running --> succeeded
  running --> failed
  running --> cancelled
  waiting_for_approval --> running: approved
  waiting_for_approval --> cancelled: rejected or timed out
  paused_for_budget --> running: cap raised, resumed
  paused_for_budget --> failed
  paused_for_budget --> cancelled
  failed --> running: resumed
  failed --> cancelled
  succeeded --> [*]
  cancelled --> [*]
```

(A job that was waiting, paused or failed may go back to `queued` before it runs again.) `succeeded` and `cancelled` are final; a `failed` job can be resumed and continues from what it already
committed. A novel runs **one job at a time**. The event types are listed in [Events](../reference/events.md).

## Exports

An **export** is a rendered copy of a branch's current prose in `markdown`, `epub` or `docx`, kept in the
database for **24 hours** (`expires_at`; a download after that is `410 export.expired`).

## Spend

Every model call writes a **reservation** to a ledger before it is sent and **settles** it after. The ledger
is what job and novel caps are checked against, and what `usage` reports: settled, in flight, unresolved.
See [Models and spend](../guides/models.md#budgets).

## Tokens

A **token** has a `name`, a `role`, optional `expires_at`, **grants** (novel → role), `revoked`, and
`adult_content` consent. Only a digest of the secret is stored. See
[People, tokens and pairing](../guides/access.md).

## Server configuration

Providers (connections with sealed keys), the model configuration, the system limits and the audit trail are
stored in the database too and managed by the owner: [Running Novelist](../guides/operating.md#provider-keys-in-the-database).
A configuration has a **version** that goes up with every change; workers read it as each job starts.

## What is not in the database

Your `models.toml`, your `.env` and the command line's saved credentials. Everything else is. See
[Files and paths](../reference/files.md) and [Backups and restores](../guides/operating.md#backups-and-restores).
