# Architecture decision records

Each record states a decision, why it was made, what it costs, and what would make us revisit it.
Status **accepted** means the maintainer approved the direction and the code follows it; each record says what is
implemented and what is not.
Status **provisional** means the decision rests on a small sample and is meant to be re-tested.

| # | Decision |
|---|---|
| [0001](0001-modular-monolith.md) | A Python modular monolith: one image, an API process and a worker process |
| [0002](0002-pydantic-ai-model-boundary.md) | Pydantic AI at the model boundary |
| [0003](0003-dbos-durable-execution.md) | DBOS for durable workflows on the application's Postgres |
| [0004](0004-postgres-storage.md) | PostgreSQL with pgvector, full-text search and trigram matching |
| [0005](0005-narrative-memory.md) | Canon as evidence-linked assertions, not model memory |
| [0006](0006-api-and-cli-contract.md) | One REST contract for the CLI and future clients, and the gates that enforce it |
| [0007](0007-pilot-model-tiers.md) | Provisional model tiers from the first bilingual pilot |
| [0008](0008-embedding-model.md) | Embedding model for vector recall |
| [0009](0009-llm-layer.md) | The LLM layer: tiers, fallback, metering and privacy |
| [0010](0010-generation-pipeline.md) | The generation pipeline: durable jobs, a fenced commit and a scene loop |
| [0011](0011-flutter-app.md) | The Flutter app: one code base, a shadcn look, bundled fonts |
| [0012](0012-adult-fiction.md) | Adult fiction: a content profile, a floor, allowed models and consent |
| [0013](0013-external-agents.md) | External agents: an outside LLM agent does the roles itself, behind a boundary |

The [threat model](../threat-model.md) lists what the design defends against.
