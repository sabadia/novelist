# Architecture

Novelist is a Python **modular monolith** ([ADR 0001](adr/0001-modular-monolith.md)): one codebase, run as
two processes (the API and the worker) that share a PostgreSQL database. The code under `src/novelist`
is split into layers. A layer may import only from layers **below** it; an
[import-linter](https://import-linter.readthedocs.io/) contract in `pyproject.toml` fails CI on a
violation.

| Layer | Holds |
|---|---|
| `api`, `cli` | The REST API (FastAPI) and the command line (Typer). The command line is a client of the API, plus a few operator commands. |
| `adapters` | Everything that touches the outside: the PostgreSQL schema, migrations, repositories, job store and spend ledger; the embedders; the model registry, configuration file, metering and pricing; the DBOS worker and its job client; telemetry. |
| `workflows` | Setup, the scene loop, the chapter loop and the job lifecycle, written against ports and two small seams (`Steps`, `Gates`) so they run with or without durability. |
| `agents`, `memory` | The nine role agents with English and Bangla instructions, the role runner and privacy hooks; the narrative memory engine (text and token handling, hybrid retrieval, the context builder). |
| `application` | The ports (storage and model interfaces) that outer layers implement, the role-to-tier router and spend types. |
| `domain` | Pure rules with no input or output: canon assertions and their projection, continuity validators, the manuscript, jobs and their status machine, tokens and roles, the draft guard, paragraph diffs. |

Dependencies point inward: `api | cli` → `adapters` → `workflows` → `agents | memory` → `application` → `domain`.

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

## Processes and data

```mermaid
flowchart LR
  client["novelist CLI / Flutter app / curl"] -->|HTTP /v1| api["API process (novelist serve)"]
  api -->|enqueue, read| db[("PostgreSQL + pgvector")]
  worker["Worker process (novelist worker)"] <-->|jobs, canon, prose, ledger, workflow state| db
  worker -->|model calls| models["Model providers"]
```

The API never calls a model; it reads and writes the database and queues jobs. The worker takes jobs
from the queue, calls the models, and commits scenes. Both read `NOVELIST_DATABASE_URL`.

See [How it works](concepts/how-it-works.md) for what the worker does, and
[Development](development.md) for how the layering and contracts are enforced.
