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

Today `domain`, `application`, `memory`, `agents` and `adapters` hold code; `api`, `cli` (apart from
`novelist version`) and `workflows` are still empty. What each built layer holds:

- `domain`: canon assertions, projections as of a scene, continuity validators, manuscript types.
- `application`: ports, the role-to-tier router and spend types.
- `memory`: text and token handling, hybrid retrieval and the context builder.
- `agents`: the eight role agents with English and Bangla instructions, privacy hooks and the
  opt-in batch runner.
- `adapters`: the PostgreSQL schema, repositories, usage ledger and vector search; the local
  embedder; the model registry and its configuration file; and the metering and pricing wrappers.

The design decisions behind them are recorded as [architecture decision records](adr/index.md).
