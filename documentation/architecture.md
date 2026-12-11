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

Most of these packages are empty placeholders today. The design decisions behind them are recorded as
architecture decision records as they are written.
