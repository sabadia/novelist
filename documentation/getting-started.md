# Getting started

You need Python 3.12 or newer and [uv](https://docs.astral.sh/uv/).

```sh
git clone https://github.com/sabadia/novelist.git
cd novelist
uv sync
uv run novelist version
```

## Run the checks

These are the same commands CI runs.

```sh
uv run ruff format --check .
uv run ruff check .
uv run ty check
uv run lint-imports
uv run pytest
```

### Opt-in tests against real models

Four tests skip themselves unless their environment is set. Each sends only short synthetic text.
Keep the variables in your git-ignored `.env`, then load it for the run.

| Test | Needs |
|---|---|
| `tests/test_local_embedder.py` | `NOVELIST_TEST_EMBEDDING_MODEL=BAAI/bge-m3`, `HF_HOME` for the weights, and `uv run --with sentence-transformers` |
| `tests/test_gateway_embedder_live.py` | `OPENAI_BASE_URL`, `OPENAI_API_KEY`, `NOVELIST_TEST_GATEWAY_EMBEDDING_MODEL` |
| `tests/integration/test_live_models.py` | the same gateway variables and `NOVELIST_LIVE_MODELS_FILE=models.toml` |

```sh
set -a; . ./.env; set +a
uv run --with sentence-transformers pytest tests/test_local_embedder.py -rs
uv run pytest tests/test_gateway_embedder_live.py tests/integration/test_live_models.py -rs
```

## Write a novel

You need PostgreSQL 18 with pgvector, a models file (see below) and the keys it names. Then, in
three terminals or one after another:

```sh
export NOVELIST_DATABASE_URL=postgresql+asyncpg://user:password@localhost:5432/novelist
export NOVELIST_MODELS_FILE=models.toml
uv run novelist db migrate
uv run novelist worker                       # leave this running

NOVEL=$(uv run novelist novel create --title "Tide" --language en)
JOB=$(uv run novelist novel setup "$NOVEL" --brief "A ferry clerk investigates a double entry." | head -1)
uv run novelist job watch "$JOB"             # exits 0 when the setup has succeeded
JOB=$(uv run novelist novel generate "$NOVEL" | head -1)
uv run novelist job watch "$JOB"
uv run novelist novel export "$NOVEL" --out tide.md
uv run novelist novel cost "$NOVEL"
```

`--gate-bible` and `--gate-outline` on `novel setup` pause the job for your approval
(`job approve JOB bible`). `--budget USD` caps a job; one that reaches its cap pauses, and after
`job budget JOB USD` raises it, `job resume JOB` continues the same scene. `job cancel` stops a job.
Commands exit with 0 for success, 1 for a failure, 2 for invalid input and 4 when a job needs you.

## Observability (optional)

The worker exports traces to [Logfire](https://pydantic.dev/logfire) when it has a write token:
`LOGFIRE_TOKEN` in the environment, or the project's own `.logfire/logfire_credentials.json`
(git-ignored). With neither, nothing is sent. `LOGFIRE_SEND_TO_LOGFIRE=false` turns it off even with
a token, and the test suite never sends.

What a trace holds is metadata only: job, novel and scene ids, counts (words, repairs, unresolved
findings), status and error codes, model names and token counts, and the timing of each model,
database and HTTP call. Scene text, prompts, the story bible, briefs and canon never reach a span:

- Pydantic AI is traced with message content, binary content, request parameters and history all off.
- Database calls are not traced statement by statement, which buried the useful spans under
  `BEGIN`, `COMMIT` and every read. Each statement is timed into a metric
  (`novelist.db.statement.duration`, by kind), and only a statement slower than 250 ms, or one that
  failed, gets a log line, with its kind and table and (for a failure) the exception's class. No SQL
  text, bound value or error message is recorded, because a database error repeats its values.
- HTTP calls (model providers and the embedding endpoint) are traced as method, URL and status; headers
  (which carry the key) and request and response bodies are not captured.
- The pipeline's own spans drop anything that is not a number, a boolean or a short label.

A test runs a whole setup and generate job with prose planted in it and searches every exported span
for that prose, and each switch above has a test that fails when it is turned on. A span that ends
in an error records the exception's class and the error level, never its message. To keep only a
fraction of traces, set `LOGFIRE_TRACE_SAMPLE_RATE` (for example 0.2).

## Configuration

Settings come from `NOVELIST_*` environment variables or a `.env` file. See the
[configuration reference](reference/configuration.md).

Model chains are declared per tier in a TOML file named by `NOVELIST_MODELS_FILE`; start from
`models.example.toml` in the repository root and keep your copy as `models.toml`, which is
git-ignored. An entry never holds a key: it names the environment variable that does
(`api_key_env`), and loading fails, naming only the variable, if it is unset. See
[ADR 0009](adr/0009-llm-layer.md) for how tiers, fallback and spend limits behave.
