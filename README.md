# Novelist

An open-source (Apache-2.0) backend for an AI novelist: it plans, writes, edits and revises long
novels in English and Bangla, keeps canon consistent across hundreds of chapters, and can resume
interrupted work.

**Status: early development.** A durable pipeline writes a novel from the command line against a
local PostgreSQL and a worker; the REST API does not exist yet. Built so far:

- a PostgreSQL schema with migrations, an evidence-linked canon, continuity validators and a
  budgeted context builder with hybrid (entity, full-text, similar-word, vector) recall;
- an LLM layer: role and tier routing with fallback across Anthropic, OpenAI-compatible, Gemini
  and Ollama models, English and Bangla role prompts, a spend ledger that reserves before each
  call, prompt caching, batch runs, and metadata-only telemetry;
- a generation pipeline: setup (story bible and outlines, with approval gates), a scene loop (plan,
  draft, extract, validate, repair, commit) whose commit is one fenced transaction, chapter summaries
  and an editor pass, run by a DBOS worker that survives being killed.

It has not yet been run against real models end to end (issue #35). See
[Getting started](documentation/getting-started.md) for the commands.

Progress is tracked in the [Novelist Backend project](https://github.com/users/sabadia/projects/7)
and its milestones.

## Development

Requires Python 3.12+ and [uv](https://docs.astral.sh/uv/).

```sh
uv sync
uv run ruff format --check . && uv run ruff check .
uv run ty check
uv run lint-imports   # hexagonal layering contract
uv run pytest
uv run novelist version
```

## Layout

`src/novelist` is split into layers that may only import downward (enforced by import-linter):
`api | cli` → `adapters` → `workflows` → `agents | memory` → `application` → `domain`.

## License

Apache-2.0. See [LICENSE](LICENSE).
