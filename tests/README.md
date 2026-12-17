# Tests

`uv run pytest` runs everything; `uv run pytest tests/test_context.py -q` runs one file.

| Where | What | Needs |
|---|---|---|
| `tests/test_*.py` | Unit tests: canon and validators, retrieval and the context builder, model registry, pricing and metering, the draft guard, the safety floor, exporters, the CLI client, rate limits, CORS, the web app's headers, the docs build, the OpenAPI compatibility checker | nothing |
| `tests/integration/` | The API and the workers against a real PostgreSQL: authorisation matrices, jobs and gates, revise, repair, branches, pairing, the admin API, adult-fiction routing, the generated-request contract test (Schemathesis), killing worker processes mid-run | PostgreSQL 18 with pgvector |
| `tests/support/` | The scripted stand-ins for the role models (`pipeline_worker.py`) and a durable test worker | |

## The database

Tests marked `integration` need PostgreSQL 18 with pgvector. If `podman` or `docker` is installed, `pytest`
starts a throwaway `pgvector/pgvector:pg18` container (about 520 MB to pull the first time) and removes it after.
To use your own empty, disposable database set
`NOVELIST_TEST_DATABASE_URL=postgresql+asyncpg://user:password@host:5432/dbname`; **the tests empty its tables**.
With neither available these tests are skipped.

## Conventions

- **Synthetic fixtures only.** No real manuscripts, keys or explicit text.
- **No model is called by default.** Roles are answered by scripts (`FunctionModel`). Three files that talk to a real
  model or embedder skip themselves unless their environment is set (`tests/test_local_embedder.py`,
  `tests/test_gateway_embedder_live.py`, `tests/integration/test_live_models.py`; see the
  [development guide](https://novelist.slog.cloud/development/#tests-that-call-real-models)); each sends only short
  synthetic text.
- **A test you add should have been seen to fail**: change the code, watch it fail, restore it.
- **Privacy tests plant canary text** in a run and search every log, span, event and response for it.

The app has its own tests in `app/test` and `app/integration_test`: see [`app/README.md`](../app/README.md).
