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

You need PostgreSQL 18 with pgvector, a models file (see below) and the keys it names. The
command-line tool is a client of the REST API, so three things run: the API, the worker, and your
commands.

```sh
export NOVELIST_DATABASE_URL=postgresql+asyncpg://user:password@localhost:5432/novelist
export NOVELIST_MODELS_FILE=models.toml
uv run novelist db migrate
uv run novelist admin token create ops --role owner     # prints a token once: keep it
uv run novelist serve &                                 # the API, on 127.0.0.1:8000
uv run novelist worker &                                # runs the jobs

uv run novelist login                                   # paste the token; it is saved privately
NOVEL=$(uv run novelist novel create --title "Tide" --language en)
JOB=$(uv run novelist novel setup "$NOVEL" --brief "A ferry clerk investigates a double entry." | head -1)
uv run novelist job watch "$JOB"             # exits 0 when the setup has succeeded
JOB=$(uv run novelist novel generate "$NOVEL" | head -1)
uv run novelist job watch "$JOB"
uv run novelist novel export "$NOVEL" --out tide.md
uv run novelist novel usage "$NOVEL"
```

- **Credentials.** `login` reads the token from a hidden prompt (or from standard input) and keeps it
  in `~/.config/novelist/credentials.json`, readable only by you; a file others can read is refused.
  Or set `NOVELIST_API_TOKEN` (or `NOVELIST_API_TOKEN_FILE`) and `NOVELIST_API_URL`, which win over
  the file. No command takes a token as an argument, because a command line shows in the process
  list and in shell history. `novelist logout` forgets the saved token.
- **One command per operation.** Every API operation is a command (`novelist --help` lists them
  by area: `novel`, `job`, `entity`, `rules`, `arcs`, `thread`, `foreshadow`, `chapter`, `scene`,
  `text`, `revision`, `canon`, `token`), and a test fails if one is missing. Each prints plain text
  for reading and, with `--json`, one JSON document for scripts.
- **Edits are checked.** A command that changes something sends the version it read, so two editors
  cannot overwrite each other: it uses the current version unless you pass `--if-match` with the one
  you read, and a stale one exits with 4 and tells you the current version.
- **Jobs.** `--gate-bible` and `--gate-outline` on `novel setup` pause the job for your approval
  (`job approve JOB bible`). `--budget USD` caps a job; one that reaches its cap pauses, and after
  `job budget JOB USD` raises it, `job resume JOB` continues the same scene. `job cancel` stops a
  job. `job watch` polls, `job stream` follows the server-sent event stream and reconnects from the
  last event if it drops. `novel setup` and `novel generate` carry an idempotency key (yours with
  `--idempotency-key`, otherwise a fresh one), so a retry never starts a second job.
- **Exit codes.** 0 success or accepted, 1 failure (not found, server error, unreachable), 2 invalid
  input, 3 not allowed (no token, wrong token, wrong role), 4 conflict (a stale edit, a busy novel) or
  a job that needs you (`job watch` ends with 4 when a job is cancelled, waiting for approval or
  paused for budget).
- **Operator commands** work on the database directly and need no token: `serve`, `worker`,
  `db migrate`, and `admin token create|list|revoke` for the first token or when none works.

## Run the API
The API is a FastAPI app under `/v1`. The interactive reference is at `/docs` (drawn by
[Scalar](https://scalar.com/docs-for/fastapi), in place of FastAPI's Swagger page) and the OpenAPI
document at `/openapi.json`; neither needs a token. It listens on loopback unless you say otherwise.

```sh
uv run novelist db migrate
uv run novelist admin token create "ops" --role owner     # prints the token once: keep it
uv run novelist serve                               # NOVELIST_API_HOST and NOVELIST_API_PORT, or --host and --port
curl -H "Authorization: Bearer $TOKEN" http://127.0.0.1:8000/v1/me
```

- **Tokens.** Make the first with `novelist admin token create`; after that an owner token manages
  them (`novelist token ...`). A token is 256 random bits. Only its SHA-256 digest is stored, so it cannot be shown
  again; make another and revoke the old one. A token has a role (`owner`, `editor`, `viewer`), an
  optional expiry, and, for `editor` and `viewer`, the novels it may reach with a role for each
  (never above the token's own). An `owner` token reaches every novel and manages tokens (`/v1/tokens`).
  A novel a token has no grant on is answered as not found, so its existence stays private.
- **Errors** are [RFC 9457](https://www.rfc-editor.org/info/rfc9457/) problems with a stable `code`
  (for example `auth.invalid_token`, `manuscript.stale_version`) and the request's id. A problem names
  the field and the kind of mistake for a bad request, never the value, and says nothing about an
  unexpected failure. Send `X-Request-ID` (8 to 64 letters, digits, `.`, `_` or `-`) to use your own id;
  the response always carries one.
- **Novels and the story bible.** `/v1/novels` creates, lists (only what the token can reach), shows,
  edits and deletes novels; under `/v1/novels/{id}` are `entities` (characters, locations, items,
  groups), `rules`, `arcs`, `threads` and `foreshadowing`. An editor token that creates a novel can
  reach it afterwards; deleting needs an owner token and no queued or running job.
- **Editing is optimistic.** Every object has a version, sent as its `ETag`. A `PATCH`, `PUT` or
  `DELETE` must send it back in `If-Match`; without it the answer is `428`, and with an old one `412`
  with the current version, so two editors cannot overwrite each other. Lists page with `limit` and
  `cursor`: pass a page's `next_cursor` as the next `cursor`. An id that is not a UUID is a `422`.
- **Threads and foreshadowing** are things the author plants and later pays off. They are stored as
  canon, so the validators and the context builder see them: add one with the scene it starts at,
  resolve it at a later scene, or delete it if it was a mistake.
- **Outline and prose.** `GET /v1/novels/{id}/outline` returns chapters with their scenes and which
  scenes have prose. Chapters and scenes are only appended (a scene can only be added to the last
  chapter), and not while a job is queued, running, waiting or paused, because a scene's ordinal is
  its place in the whole novel and canon is anchored to it; inserting or removing one in the middle
  arrives with revision. A scene's prose is read at `/scenes/{id}/text` and written with `PUT`. Its
  `ETag` is the id of the head revision (`"none"` before any prose), and a `PUT` must send it in
  `If-Match`; a stale one is `412` with `current_revision`, so two editors, or an editor and a running
  job, cannot overwrite each other. Every write is a new revision by `human`; `/revisions` lists
  them, and `/revisions/{id}/diff` compares one with its parent (or `?against=` another) by paragraph,
  with words added and removed.
- **Not yet.** A prose edit made through the API is not yet checked against canon or re-indexed for
  recall: impact analysis and repair proposals arrive with revision (M5).
- **Jobs.** `POST /v1/novels/{id}/jobs/setup` and `/jobs/generate` answer `202` with the job and its
  `Location`; the worker does the work. A novel runs one job at a time (`409` otherwise). Send an
  `Idempotency-Key` (1 to 128 letters, digits, `.`, `:`, `-`, `_`) to make a submission safe to
  repeat: the same key and body return the first answer (marked `Idempotency-Replayed: true`), the
  same key with a different request is `409 idempotency.key_reused`, and a retry while the first
  is still being handled is `409 idempotency.in_progress` with `Retry-After`. A key belongs to the
  token that used it. If a request died after creating the job but before queueing it, a retry
  after five minutes finishes that same job instead of starting another.
- **Following a job.** `GET /v1/jobs/{id}/events?after=N` returns events after a cursor, the new
  cursor and the job's status, for polling. `GET /v1/jobs/{id}/events/stream` is a server-sent
  event stream of the same events: each carries its id, a reconnecting client sends `Last-Event-ID`
  (or `?after=`) and gets only what it missed, a final `end` event carries the status, and a
  comment every 15 seconds keeps proxies from closing it. A job waiting at a gate or paused for
  budget keeps its stream open; one stream lasts at most an hour. The stream checks the token again
  on every poll, so revoking a token ends it. Events carry counts and ids, never prose.
  `POST /v1/jobs/{id}/cancel`, `/resume`, `/approve` and `PUT /v1/jobs/{id}/budget` steer a job
  (editor role).
- **Canon.** `GET /v1/novels/{id}/canon` searches what the story has established: `text` (in the
  predicate or value), `subject`, `predicate`, `kind`, `status`, `origin`, and `as_of` (only what
  holds at a scene). Each result names its entities and cites the passages (revision id and span)
  that support it. Page with `after` set to the last `position`.
- **Spend.** `GET /v1/novels/{id}/usage` (and `/v1/jobs/{id}/usage`, editor role) splits cost three
  ways: *settled* (billed and known), *in flight* (reserved for a call of a job still working) and
  *unresolved* (reserved for a call that never settled after its job ended, so it may have been
  billed; it still counts against the cap). The total is the same sum the budget check uses.
- **Settings.** `GET` and `PUT /v1/novels/{id}/settings` hold a spending cap (`usd_budget`, null for
  none) and `role_tiers`, which moves a role (say `novelist` or `validator`) to another model tier.
  Reading needs an editor, writing an owner token with `If-Match`; the `PUT` replaces both. A tier
  the worker's model file does not configure is refused (`settings.tier_unconfigured`) when this
  server can read that file. **A job takes the tiers its novel had when the job started**, and a
  later change applies to jobs started after it; `GET /v1/models` (owner) lists the configured
  tiers and their models, never keys. Jobs started from the command line carry the novel's tiers
  too, because the command line goes through this API.
- **The contract.** `openapi/openapi.json` is the API's OpenAPI document, committed. Change the API
  and `uv run python scripts/export_openapi.py` rewrites it (a test fails until you do, and the
  release version is left out so a release does not count as a change). On a pull request CI
  compares it with the base branch's copy and fails on a **breaking** change: an operation or its
  `operationId` removed, a new required parameter or body property, a narrower request type or
  tighter limit, a removed or retyped response property, a success status removed, or a response
  enum that gained a value (a generated client cannot read it). A pull request that means to break
  the contract carries the `breaking-change` label. Every error is documented as
  `application/problem+json`.
- **Generated clients.** CI generates the Dart (dio) client for the Flutter app from that document
  with a pinned OpenAPI Generator and fails if it does not compile
  (`scripts/check_dart_client.sh`; it needs Java, Node and the Dart SDK). Field names that are
  also Dart built-ins break the client, which is why a diff reports `unchanged`, not `identical`.
- **Schemathesis** (`tests/integration/test_api_contract.py`) sends generated valid and invalid
  requests to a real server and fails on any 5xx, any undocumented status or content type, and any
  response that is not in the document. One check is left out on purpose: a conditional write
  without `If-Match` answers 428 (RFC 6585), not the 400 or 422 the generic check expects.
- **The reference page** loads one script from outside: a pinned Scalar version from the jsDelivr CDN,
  so the reader's browser needs internet access for it. Serve your own copy and set
  `NOVELIST_DOCS_JS_URL` to it if that is a problem. The page sends nothing else anywhere: Scalar's
  telemetry, AI agent and request proxy are off, it does not fetch a remote icon, and a token you
  paste to try a request is kept in the page only, not in the browser's storage. "Test request"
  calls this server straight from your browser.
- **Health.** `/healthz` says the process is up; `/readyz` also checks that the database answers and
  its schema is at the latest migration.
- Server-side tracing of API requests is not set up yet.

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
