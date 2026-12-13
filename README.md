# Novelist

[![CI](https://github.com/sabadia/novelist/actions/workflows/ci.yml/badge.svg)](https://github.com/sabadia/novelist/actions/workflows/ci.yml)
[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
[![Python 3.12+](https://img.shields.io/badge/python-3.12%2B-blue.svg)](pyproject.toml)
[![Docs](https://img.shields.io/badge/docs-novelist.slog.cloud-informational.svg)](https://novelist.slog.cloud/)

**An open-source backend that writes long, consistent novels with AI, in English and Bangla.**

Novelist plans a story, writes it scene by scene, checks every scene against what the story has already
established, and keeps each fact and its supporting passage in a database. A novel can therefore grow
past any model's context window without a dead character speaking or a lost hand reappearing. You host
it yourself and drive it through a REST API or an equivalent command line; it is built to sit behind a
future Flutter app.

## Features

- **Two languages, first class.** English and Bangla have their own prompts, script checks and search
  handling.
- **Canon, not model memory.** Facts are evidence-linked assertions: who knows them, when they hold,
  which passage says so. Deterministic validators catch dead or absent characters, contradicted
  injuries, leaked secrets and conflicts, and a scene is repaired (up to twice) before it is committed.
- **Setup and generation as durable jobs.** A story bible and chapter outline from a brief, then a scene
  loop (plan, draft, extract, validate, repair, commit), optional approval gates, chapter summaries and
  an editor pass. Kill the worker mid-scene and the job resumes without publishing twice.
- **Revision, branches and export.** Edit prose and canon and the story's memory follows; stale later
  scenes are found and repaired with your approval; fork a branch to explore another direction; gate or
  co-write generation; export Markdown, EPUB or DOCX.
- **Spend you control.** Every model call reserves its cost first; a job or a whole novel can have a USD
  cap, and a job that reaches it pauses instead of overspending. Pick a model tier per role and per novel
  across Anthropic, Gemini, OpenAI-compatible endpoints (gateways included) and Ollama.
- **One contract for every client.** A REST API under `/v1` with an interactive reference at `/docs`, and
  a command line with one command per operation. CI blocks breaking API changes and compiles the generated
  Dart client.
- **Private by construction.** Prose and prompts never reach logs, traces or error responses, and tests
  fail if they do.

## Status

Version 1.0 means the `/v1` REST contract and the command line are stable (CI blocks breaking changes)
and the pipeline, revision tools, exports, container stack and backups are built and tested. It does **not**
mean output quality or very long runs are proven: the pipeline has written complete three-chapter novels in
English and Bangla and one 26-chapter economy-tier run with real models. **Not available:** merging or
deleting branches, encrypted backups, a deploy to a remote server, and PyPI publishing (the image is on
GHCR). What has been measured about quality, and what has not, is on the
[Quality and cost](https://novelist.slog.cloud/quality/) page. See the
[roadmap](https://novelist.slog.cloud/roadmap/).

## Quick start

You need Python 3.12+, [uv](https://docs.astral.sh/uv/), PostgreSQL 18 with `pgvector`
(one `podman run` command is in the guide) and an API key for a model provider.

```sh
git clone https://github.com/sabadia/novelist.git && cd novelist
uv sync

export NOVELIST_DATABASE_URL='postgresql+asyncpg://postgres:change-me@127.0.0.1:5432/novelist'
export NOVELIST_MODELS_FILE=models.toml        # copy models.example.toml, keep the entries you use, set their keys
uv run novelist db migrate
uv run novelist admin token create me --role owner   # prints a token once

uv run novelist serve &                         # the API on 127.0.0.1:8000
uv run novelist worker &                        # runs the jobs
uv run novelist login                           # paste the token

NOVEL=$(uv run novelist novel create --title "Tide" --language en)
JOB=$(uv run novelist novel setup "$NOVEL" --brief "A ferry clerk finds the same crossing written twice." | head -1)
uv run novelist job watch "$JOB"
JOB=$(uv run novelist novel generate "$NOVEL" --budget 5 | head -1)
uv run novelist job watch "$JOB"
uv run novelist novel export "$NOVEL" --out tide.md
```

The [getting started guide](https://novelist.slog.cloud/getting-started/) explains each step, including
how to start PostgreSQL and choose models. To run everything in containers, use `compose.yaml`
([guide](https://novelist.slog.cloud/guides/operating/#with-compose)).

## Documentation

Full documentation is at **<https://novelist.slog.cloud/>**:
[Getting started](https://novelist.slog.cloud/getting-started/) ·
[Writing a novel](https://novelist.slog.cloud/guides/writing-a-novel/) ·
[Using the REST API](https://novelist.slog.cloud/guides/api/) ·
[Models and spend](https://novelist.slog.cloud/guides/models/) ·
[How it works](https://novelist.slog.cloud/concepts/how-it-works/) ·
[Architecture](https://novelist.slog.cloud/architecture/) ·
[Decisions](https://novelist.slog.cloud/adr/) ·
[Security](https://novelist.slog.cloud/threat-model/).
The sources are in [`documentation/`](documentation/); the command-line, REST and configuration references
are generated from the code.

## Development

```sh
uv sync
uv run ruff format --check . && uv run ruff check .
uv run ty check
uv run lint-imports      # the layers import only downward
uv run pytest            # integration tests start a throwaway PostgreSQL via podman or docker
```

Work is tracked in the [Novelist Backend project](https://github.com/users/sabadia/projects/7). Read
[CONTRIBUTING.md](CONTRIBUTING.md) before opening a pull request, and report vulnerabilities privately as
described in [SECURITY.md](SECURITY.md).

## License

[Apache-2.0](LICENSE).
