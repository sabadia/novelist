# Architecture

Novelist is a Python **modular monolith** ([ADR 0001](adr/0001-modular-monolith.md)): one codebase, run as two
processes (the API and the worker) that share a PostgreSQL database, plus a Flutter app that is a client of the
API. The code under `src/novelist` is split into layers. A layer may import only from layers **below** it; an
[import-linter](https://import-linter.readthedocs.io/) contract in `pyproject.toml` fails CI on a violation.

## The whole picture

```mermaid
flowchart LR
  subgraph clients["Clients"]
    app["App: web, desktop, Android, iOS"]
    cli["novelist command line"]
    code["your scripts (curl, Python, Dart)"]
  end
  subgraph server["Your server"]
    api["API process<br/>novelist serve<br/>REST /v1, /docs, the web app at /"]
    worker["Worker process<br/>novelist worker<br/>runs jobs, calls models"]
    db[("PostgreSQL 18 + pgvector<br/>manuscript, canon, search,<br/>queue, workflow state, ledger,<br/>tokens, sealed provider keys")]
  end
  models["Model providers<br/>Anthropic, Gemini,<br/>OpenAI-compatible, Ollama"]
  app -->|HTTPS /v1| api
  cli -->|HTTP /v1| api
  code -->|HTTP /v1| api
  api -->|enqueue, read, write| db
  worker <-->|jobs, canon, prose, ledger| db
  worker -->|prompts and replies| models
```

- **The API never runs a role agent.** It authenticates, validates, reads and writes the database, and queues
  jobs. The one model it calls is the embedder, for an outside agent's recall query and the new passages of a
  scene the agent commits ([ADR 0013](adr/0013-external-agents.md)).
- **The worker takes jobs from the queue**, builds each scene's context, calls the models, validates and
  commits. It is the only process that uses a provider key to call a provider; the API sees a key only when an owner submits or imports one, and seals it at once.
- **The database is the only thing the two share.** They can restart independently; a job survives either.
- **The app is a plain client.** Everything it does goes through the REST API, which is also what the command line
  uses, so there is one contract ([ADR 0006](adr/0006-api-and-cli-contract.md)). The API serves the built web
  app at `/` from the same address, so a browser needs no CORS configuration.

## Layers

| Layer | Holds |
|---|---|
| `api`, `cli` | The REST API (FastAPI) and the command line (Typer). The command line is a client of the API, plus a few operator commands (`serve`, `worker`, `db migrate`, `admin token`). |
| `mcp` | The Model Context Protocol server: Novelist for any LLM agent that speaks MCP, as tools, prompts and resources over the REST API ([ADR 0013](adr/0013-external-agents.md)). |
| `adapters` | Everything that touches the outside: the PostgreSQL schema, migrations, repositories, job store and spend ledger; the embedders; the model registry, configuration file and saved configuration, metering and pricing; the secret box that seals provider keys; the DBOS worker and its job client; telemetry. |
| `workflows` | Setup, the scene loop, the chapter loop, revise, repair, export and the job lifecycle, written against ports and two small seams (`Steps`, `Gates`) so they run with or without durability. |
| `agents`, `memory` | The role agents with English and Bangla instructions, the role runner and the privacy hooks; the narrative memory engine (text and token handling, hybrid retrieval, the context builder). |
| `application` | The ports (storage and model interfaces) that outer layers implement, the role-to-tier router and spend types. |
| `domain` | Pure rules with no input or output: canon assertions and their projection, continuity validators, the manuscript, jobs and their status machine, tokens and roles, the draft guard, paragraph diffs, the safety floor's rules. |

Dependencies point inward: `api | cli` → `mcp` → `adapters` → `workflows` → `agents | memory` → `application` → `domain`.

## Main technologies

| Concern | Choice | Why (ADR) |
|---|---|---|
| Model calls | Pydantic AI at one boundary, with typed outputs | [0002](adr/0002-pydantic-ai-model-boundary.md) |
| Durable execution | DBOS workflows and a queue on the application's PostgreSQL | [0003](adr/0003-dbos-durable-execution.md) |
| Storage and search | PostgreSQL 18 with pgvector, full-text search and trigram matching | [0004](adr/0004-postgres-storage.md) |
| Canon | Evidence-linked assertions, not model memory | [0005](adr/0005-narrative-memory.md) |
| API and CLI | One REST contract for every client | [0006](adr/0006-api-and-cli-contract.md) |
| Models | Operator-configured tiers with fallback, metering and privacy | [0007](adr/0007-pilot-model-tiers.md), [0009](adr/0009-llm-layer.md) |
| Embeddings | A hosted model chosen by Bangla and English recall | [0008](adr/0008-embedding-model.md) |
| Generation | A per-scene loop: plan, draft, extract, validate, repair, commit | [0010](adr/0010-generation-pipeline.md) |
| The app | Flutter, Riverpod, `go_router`, a shadcn look, a generated Dart client | [0011](adr/0011-flutter-app.md) |
| Adult fiction | An opt-in with a safety floor | [0012](adr/0012-adult-fiction.md) |
| External agents | An outside LLM agent does the roles itself, behind a token boundary | [0013](adr/0013-external-agents.md) |

## Configuration and secrets

Where the models come from is decided at run time, in this order:

1. A **saved configuration** in the database (providers with sealed keys, the model chain of each tier, the
   embedding model, the optional classifier), managed by the owner through `/v1/admin/*`, the command line
   (`novelist provider`, `config`, `limits`) or the app's **Admin** area.
2. Otherwise the **models file** `NOVELIST_MODELS_FILE`.
3. Otherwise nothing: a job that needs a model fails with `models.tier_unconfigured`.

Provider keys kept in the database are sealed with AES-256-GCM under `NOVELIST_SECRET_KEY` and bound to their
row; the key lives outside the database, so a database dump alone holds no usable provider key. Every change
bumps a **configuration version**; a worker reads it as each job starts, rebuilds its services when it changed,
and keeps the last working ones if a rebuild fails, so a change applies to the next job and never to a running
one. See [Running Novelist](guides/operating.md#model-configuration-in-the-database).

## A scene's journey

The worker plans a scene, builds a context from canon and recalled passages within a token budget, drafts it,
extracts the facts it established, validates them, repairs contradictions at most twice, and commits in one
transaction: the revision, the canon events, the indexed passages and the job event. Each acquisition of a job
raises a **lease** number so a late commit from an older worker is refused, and each model call writes a
spend **reservation** first, so a cap can be enforced. [How it works](concepts/how-it-works.md) has the
detail.

## The app's layers

`app/lib` has `core` (routing, networking, storage, the server-sent-event follower), `design` (the theme, the
shared widgets such as the loading, empty and error states), `features/<area>` (one folder per area: auth,
shell, novels, manuscript, jobs, bible, canon, review, branches, exports, spend, admin, adult, settings), and `l10n`
(English and Bangla). The generated client is `app/packages/novelist_client`, committed and checked in CI.
Parity is enforced: a test fails if an API operation has no entry in the app's feature map (two, `manuscript.get_chapter` and `manuscript.get_scene`, are still marked planned). [The app](guides/app.md).

## Where to look next

[Development](development.md) explains how the layering and contracts are enforced and how CI is arranged.
[The data model](concepts/data-model.md) describes what is stored. [Security](threat-model.md) says what the
design defends against.
