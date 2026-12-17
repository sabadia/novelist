# Getting started

This page takes you from a fresh clone to a finished novel on your own machine. It uses a throwaway
PostgreSQL in a container and one model provider. Plan on about fifteen minutes plus the time the
model needs to write.

## What you need

| Need | Why |
|---|---|
| Python 3.12 or newer, and [uv](https://docs.astral.sh/uv/) | Runs Novelist |
| PostgreSQL 18 with the `pgvector` extension | Stores everything; the `pgvector/pgvector:pg18` container image has both |
| `podman` or `docker` | Only to start that PostgreSQL; use your own server if you have one |
| An API key for at least one model provider | Anthropic, Google Gemini, an OpenAI-compatible endpoint (including gateways), or a local Ollama model |

There is no PyPI package or published image yet, so you run Novelist from a clone. To run everything in
containers instead, see [Running Novelist](guides/operating.md#with-compose).

## 1. Install

```sh
git clone https://github.com/sabadia/novelist.git
cd novelist
uv sync
uv run novelist version
```

## 2. Start PostgreSQL

```sh
podman run -d --name novelist-db -p 127.0.0.1:5432:5432 \
  -e POSTGRES_PASSWORD=change-me -e POSTGRES_DB=novelist \
  pgvector/pgvector:pg18
```

(`docker` works the same.) Tell Novelist where it is, and create the tables. The first migration
also enables the `vector` and `pg_trgm` extensions, which needs a database user that may do so;
the `postgres` user of that container can.

```sh
export NOVELIST_DATABASE_URL='postgresql+asyncpg://postgres:change-me@127.0.0.1:5432/novelist'
uv run novelist db migrate
```

## 3. Choose models

Novelist never hard-codes a model. A TOML file lists, for each **tier**, an ordered chain of models;
the first is tried first and later ones only after a transient failure. Roles that need quality
(architect, outliner, novelist, validator, editor) use the `premium` tier; cheaper roles (planner,
extractor, summarizer) use `economy`. See [Models and spend](guides/models.md) for the details.

```sh
cp models.example.toml models.toml     # models.toml is git-ignored
export NOVELIST_MODELS_FILE=models.toml
export ANTHROPIC_API_KEY=...           # the variable your chosen entries name; keys are never written in the file
```

Edit `models.toml`: **delete the entries you do not use**, and keep at least one for `premium` and
one for `economy`. The worker refuses to start if *any* remaining entry (including the optional
`[embedding]` table) names an environment variable that is not set, and it reads the file only when
it starts, so restart it after editing. A `base_url` must be `https`, or `http` to the local machine.

## 4. Make your first token

The API needs a bearer token. The first one is made directly on the database; later ones can be made
through the API.

```sh
uv run novelist admin token create me --role owner
```

It prints the token **once**: keep it. Only a SHA-256 digest is stored, so it cannot be shown again.

## 5. Run the API and the worker

They are two processes that share the database. Use two terminals (or add `&`).

```sh
uv run novelist serve      # the API on http://127.0.0.1:8000
uv run novelist worker     # runs jobs with the models saved on the server, or from NOVELIST_MODELS_FILE
```

Open <http://127.0.0.1:8000/docs> for the interactive API reference. `GET /readyz` answers `ready`
once the database is reachable and migrated.

## 6. Write a novel

Save your token for the command line (it asks for it with a hidden prompt, or reads standard input,
and keeps it in a file only you can read):

```sh
uv run novelist login
```

Then create a novel, set it up from a brief, and generate it. Each job runs on the worker; `job watch`
prints its events and ends with exit code 0 when it succeeds.

```sh
NOVEL=$(uv run novelist novel create --title "Tide" --language en)

JOB=$(uv run novelist novel setup "$NOVEL" --brief "A ferry clerk finds the same midnight crossing written twice in the ledger." --chapters 3 --scenes 2 --budget 2 | head -1)
uv run novelist job watch "$JOB"

JOB=$(uv run novelist novel generate "$NOVEL" --budget 5 | head -1)
uv run novelist job watch "$JOB"
```

`--budget` is a USD cap for that job; a job that reaches it pauses instead of overspending (see
[Models and spend](guides/models.md#budgets)). Use `--language bn` for a Bangla novel, with a brief
written in Bangla.

Read the result and see what it cost:

```sh
uv run novelist novel export "$NOVEL" --out tide.md
uv run novelist novel usage "$NOVEL"
```

## Where next

- [Writing a novel](guides/writing-a-novel.md): edit the bible and outline, write prose by hand, plant
  threads, use approval gates.
- [Using the REST API](guides/api.md): the same operations over HTTP.
- [Running Novelist](guides/operating.md): tokens for other people, exposing the API, troubleshooting.
