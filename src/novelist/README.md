# `novelist`: the Python package

The server (API and worker), the command line and everything under them. Read
[Architecture](https://novelist.slog.cloud/architecture/) first; this page is the map.

## The layers

Dependencies point inward. A layer may import only from layers **below** it, and `import-linter` fails CI
otherwise (`uv run lint-imports`).

```text
api | cli          the REST API (FastAPI) and the command line (Typer)
mcp                the MCP server for outside LLM agents (tools over the REST API)
adapters           everything that touches the outside world
workflows          setup, the scene loop, revise, repair, export, the job lifecycle
agents | memory    the role agents and the model runner; narrative memory and the context builder
application        ports (interfaces), the role-to-tier router, spend types
domain             pure rules: no I/O
```

| Package | What is in it | Start with |
|---|---|---|
| `domain/` | Canon assertions and their projection (`canon.py`, `projection.py`), the continuity validators (`validation.py`, `injuries.py`), the manuscript and branches, jobs and their status machine (`jobs.py`), tokens and roles (`auth.py`), pairing, the draft guard (`drafts.py`), paragraph diffs, impact analysis, exports (`documents.py`), content profiles and the safety floor (`content.py`, `floor.py`), the model configuration (`modelconfig.py`) | `canon.py`, `jobs.py`, `auth.py` |
| `application/` | `ports.py` (the storage and model interfaces the outer layers implement), `routing.py` (role to tier), `spend.py` | `ports.py` |
| `memory/` | The context builder (`context.py`), hybrid retrieval with reciprocal rank fusion (`retrieval.py`), indexing, text and token handling | `context.py` |
| `agents/` | The role agents with English and Bangla instructions (`roles.py`), the runner (`runner.py`), batching (`batch.py`), the privacy hooks that keep prose out of errors and traces (`telemetry.py`), genre packs (`genres/`) | `roles.py`, `runner.py` |
| `workflows/` | `setup.py` (architect, outliner), `generate.py` and `scene.py` (the per-scene loop), `revise.py`, `repair.py`, `export.py`, `lifecycle.py` (take the lease, move the job to its end status or fail it with a code), `budget.py`, `floor.py`, `prompts.py` | `scene.py` |
| `adapters/` | `db/` (the PostgreSQL schema, repositories, migrations, the job store and spend ledger), `durable/` (the DBOS worker and job client), `embeddings/`, `model_registry.py` and `model_config.py` (tiers, providers), `pricing.py`, `metered_model.py` (reserve and settle spend), `secret_box.py` (AES-256-GCM for provider keys), `config_*` (the saved configuration), `telemetry.py` | `db/models.py`, `durable/runtime.py` |
| `mcp/` | `server.py` (the tools, prompts and resources), `catalog.py` (the operations an outside agent may call, from the OpenAPI document), `bench.py` (calling one), `rest.py` (HTTP or in process), `remote.py` (the `/mcp` endpoint) | `server.py` |
| `api/` | `app.py` (the application factory), `deps.py` (authentication and per-novel roles), `problems.py` (RFC 9457 errors with stable codes), `etags.py`, `ratelimit.py`, `webapp.py` (serving the web app), `limits.py`, `routers/` (one module per area) | `app.py`, `routers/` |
| `cli/` | One module per area; `client.py` is the HTTP client every command uses; `operator.py` has the commands that work on the database directly | `client.py` |
| `config.py` | `Settings`: every `NOVELIST_*` variable, with its default and meaning (the configuration reference is generated from it) | `config.py` |

## Rules that are tested

- **Privacy.** No prose, prompt or model output in logs, traces, job events or errors.
- **Parity.** Every API operation has a CLI command (`@operation("tag.function")`, `tests/test_cli_parity.py`)
  and an entry in the app's feature map (two are still marked planned).
- **Contract.** `openapi/openapi.json` is committed; CI compares it with the base branch's and blocks breaking
  changes.
- **Stable error codes.** A new failure gets a code listed in
  [Errors](https://novelist.slog.cloud/reference/errors/); a test fails if the list and the code disagree.
- **Authorisation per novel.** Use the `novel_role(...)` dependency and add the route to the role matrix tests.

Run the checks from the repository root: `uv run ruff check . && uv run ty check && uv run lint-imports && uv run pytest`.
