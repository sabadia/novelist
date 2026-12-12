# Novelist

An open-source (Apache-2.0) backend for an AI novelist: it plans, writes, edits and revises long
novels in English and Bangla, keeps canon consistent across hundreds of chapters, and can resume
interrupted work.

**Status: early development.** The memory and model layers exist; the generation pipeline, REST API
and CLI do not yet (the only command is `novelist version`). Built so far:

- a PostgreSQL schema with migrations, an evidence-linked canon, continuity validators and a
  budgeted context builder with hybrid (entity, full-text, similar-word, vector) recall;
- an LLM layer: role and tier routing with fallback across Anthropic, OpenAI-compatible, Gemini
  and Ollama models, English and Bangla role prompts, a spend ledger that reserves before each
  call, prompt caching, opt-in batch runs, and metadata-only telemetry.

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
