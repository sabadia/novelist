# Architecture

The code under `src/novelist` is split into layers. A layer may import only from layers below it; an
[import-linter](https://import-linter.readthedocs.io/) contract in `pyproject.toml` fails CI on a violation.

| Layer | Purpose |
|---|---|
| `api`, `cli` | The outermost layer: HTTP routes and the command line. |
| `adapters` | Database, model providers, embeddings and storage. |
| `workflows` | Durable generation workflows. |
| `agents`, `memory` | Role agents and prompts; the narrative memory engine. |
| `application` | Use cases and the ports that outer layers implement. |
| `domain` | Pure narrative rules with no input or output. |

Every layer holds code; the `api` layer so far holds the app, tokens and problems, health and the
token endpoints (M4 adds the rest). What each layer holds:

- `domain`: canon assertions, projections as of a scene, continuity validators, the manuscript, jobs
  and their status machine, and the draft guard.
- `application`: ports, the role-to-tier router and spend types.
- `memory`: text and token handling, hybrid retrieval and the context builder.
- `agents`: the nine role agents with English and Bangla instructions, the role runner, privacy hooks
  and the opt-in batch runner.
- `api`: the FastAPI app (`create_app`), problem responses with stable codes and request ids, bearer
  tokens with roles, health, token management, novels, the story bible, plot threads, and the outline and prose with
  its revisions and diffs, jobs with idempotent submission, polling and event streams, canon search, spend reports and
  per-novel settings. The OpenAPI document names every operation
  `tag.function`.
- `workflows`: setup, the scene loop, the chapter loop and the job lifecycle, written against ports and
  two seams (`Steps`, `Gates`) so they run with or without durability.
- `adapters`: the PostgreSQL schema, repositories, job store and usage ledger; the embedders; the
  model registry, its configuration file, metering and pricing; the DBOS worker and job client.
- `cli`: `db migrate`, `worker`, `novel` and `job` commands against a local database and worker.

The design decisions behind them are recorded as [architecture decision records](adr/index.md).
