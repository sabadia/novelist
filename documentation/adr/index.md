# Architecture decision records

Each record states a decision, why it was made, what it costs, and what would make us revisit it.
Status **accepted** means the maintainer approved the direction; it does not mean the code exists yet.

| # | Decision |
|---|---|
| [0001](0001-modular-monolith.md) | A Python modular monolith: one image, an API process and a worker process |
| [0002](0002-pydantic-ai-model-boundary.md) | Pydantic AI at the model boundary |
| [0003](0003-dbos-durable-execution.md) | DBOS for durable workflows on the application's Postgres |
| [0004](0004-postgres-storage.md) | PostgreSQL with pgvector, full-text search and trigram matching |
| [0005](0005-narrative-memory.md) | Canon as evidence-linked assertions, not model memory |
| [0006](0006-api-and-cli-contract.md) | One REST contract for the CLI and future Flutter clients |

The [threat model](../threat-model.md) lists what the design defends against.
