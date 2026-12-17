# Getting started

This page takes you from nothing to a finished first chapter. Pick **one** path to get a server running
(about ten minutes), then follow [Write your first novel](#write-your-first-novel) in the app or on the
command line. The outputs shown were captured from a real server.

## Before you start

You need a model provider key (Anthropic, Google Gemini, an OpenAI-compatible endpoint or a local Ollama).
Writing costs money with a hosted model. In the runs recorded in [ADR 0010](adr/0010-generation-pipeline.md) a
three-chapter novel of 3,000 to 5,000 words cost between about USD 0.5 (English) and USD 3.3 (Bangla, an early run) at
the prices of the time. You set a cap per job so it cannot cost more ([Models and spend](guides/models.md)). To
try the whole flow without spending, use a local model through Ollama.

Everything else is free software: Apache-2.0, nothing phones home, and your text goes only to the providers
you configure.

## Path A: containers, the published image

Needs Docker or Podman with Compose. About five minutes.

1. Save the Compose file and `.env` from [Install → Published image with Compose](install.md#published-image-with-compose)
   in an empty directory. **Fill in `NOVELIST_SECRET_KEY`** in `.env` (`openssl rand -base64 32`): without it step 3
   fails with `secret_store.not_configured`. Then:

    ```sh
    docker compose up -d
    docker compose exec api novelist admin token create me --role owner
    ```

    The second command prints a token that starts with `nvl_`. **Keep it: it is shown once.**

2. Open <http://127.0.0.1:8000> in a browser. Enter the server address (`http://127.0.0.1:8000`), press
   **Check server**, choose **Token**, paste the token and sign in.

3. Set up a model. **Admin → Providers → New provider**: choose the kind (for example `anthropic`), paste
   the key (it is sealed with `NOVELIST_SECRET_KEY` and never shown again), save. Then **Admin → Models**:
   choose a model for each tier. The `premium` and `economy` tiers must each have a model. **Check** shows
   any problem before you **Save**. The change applies to the next job.

   Prefer a file? [Models and spend](guides/models.md#the-models-file) shows `models.toml`; skip this step.

You are ready: continue at [Write your first novel](#write-your-first-novel).

## Path B: the command line from PyPI

Needs Python 3.12+, [uv](https://docs.astral.sh/uv/) and a PostgreSQL with `pgvector` (one `podman run`
below). About ten minutes.

```sh
uv tool install novelist
novelist version
```

```text
1.3.0
```

Start PostgreSQL and point Novelist at it (the first migration enables the `vector` and `pg_trgm`
extensions, which the `postgres` user of this image is allowed to do):

```sh
podman run -d --name novelist-db -p 127.0.0.1:5432:5432 \
  -e POSTGRES_PASSWORD=change-me -e POSTGRES_DB=novelist pgvector/pgvector:pg18   # docker works the same
export NOVELIST_DATABASE_URL='postgresql+asyncpg://postgres:change-me@127.0.0.1:5432/novelist'
novelist db migrate
```

Make your first token. The first one is made directly on the database; later ones can be made through the
API or the app.

```sh
novelist admin token create me --role owner
```

It prints `nvl_…` once; only a SHA-256 digest is stored, so it cannot be shown again.

Choose models with a file (or skip this and use the app, as in Path A):

```sh
curl -fsSLO https://raw.githubusercontent.com/sabadia/novelist/main/models.example.toml
cp models.example.toml models.toml          # delete every entry (and the [embedding] table) you have no key for; keep premium and economy
export NOVELIST_MODELS_FILE=models.toml
export ANTHROPIC_API_KEY=...                # the variable your entries name; keys are never in the file
```

Run the two processes (two terminals, or add `&`):

```sh
novelist serve      # the API on http://127.0.0.1:8000, docs at /docs
novelist worker     # runs the jobs
```

Save your token for the command line. It asks with a hidden prompt, or reads standard input, and keeps it in a
file only you can read:

```sh
novelist login
novelist whoami
```

```text
token_id: 01a284c6-f8c2-7ea8-ac07-7a8407c9fe0d
name: me
role: owner
grants: {}
adult_content: False
```

## Path C: from a clone

For contributors: `git clone https://github.com/sabadia/novelist.git && cd novelist && uv sync`, then
run the Path B commands with `uv run` in front of `novelist`. See [Development](development.md).

## Write your first novel

=== "In the app"

    1. **New novel** in the library: a title, the language (English or Bangla, fixed once chosen), and a
       premise.
    2. On the novel's **Overview**, choose **Set up this novel**. Give it a brief and how many chapters and
       scenes per chapter (start with 3 and 2), set a spending cap (for example 2 US dollars) and tick
       *Pause for my approval after the story bible* if you want to read it first.
    3. When it finishes, read **Bible** and **Outline**. Edit what you like.
    4. On the Overview (or the **Jobs** tab) choose **Write scenes**: choose the chapters and a mode. *On its own* writes everything; *Pause for
       approval* stops after each scene or chapter; *Write together* stops before each unwritten scene so
       you can direct it or write it yourself. Set a cap.
    5. Watch the job. **Read** shows the prose as it lands. **Exports** makes Markdown, EPUB or DOCX.

    More: [The app](guides/app.md).

=== "On the command line"

    ```sh
    NOVEL=$(novelist novel create --title "Tide" --language en)
    JOB=$(novelist novel setup "$NOVEL" --brief "A ferry clerk finds the same midnight crossing written twice in the ledger." --chapters 3 --scenes 2 --budget 2 | head -1)
    novelist job watch "$JOB"
    ```

    `job watch` prints the job's events and ends with exit code 0 when it succeeds (4 when it needs you,
    1 when it fails). Read what setup made, then write:

    ```sh
    novelist entity list "$NOVEL"
    novelist novel outline "$NOVEL"
    JOB=$(novelist novel generate "$NOVEL" --budget 5 | head -1)
    novelist job watch "$JOB"
    novelist novel export "$NOVEL" --out tide.md
    novelist novel usage "$NOVEL"
    ```

    `--budget` is a USD cap for that job; a job that reaches it pauses instead of overspending. Use
    `--language bn` with a brief written in Bangla for a Bangla novel.

=== "Over HTTP"

    ```sh
    API=http://127.0.0.1:8000
    H="Authorization: Bearer $TOKEN"
    NOVEL=$(curl -s -X POST $API/v1/novels -H "$H" -H 'Content-Type: application/json' \
      -d '{"title": "Tide", "language": "en"}' | python3 -c 'import json,sys; print(json.load(sys.stdin)["id"])')
    curl -s -X POST $API/v1/novels/$NOVEL/jobs/setup -H "$H" -H 'Content-Type: application/json' \
      -H 'Idempotency-Key: setup-tide-1' \
      -d '{"brief": "A ferry clerk finds the same crossing written twice.", "chapters": 3, "scenes_per_chapter": 2, "budget_usd": "2"}'
    ```

    More: [Using the REST API](guides/api.md) and the [Cookbook](guides/cookbook.md).

## What it costs, and what you get

Real runs, with the models and prices at the time, are in [ADR 0010](adr/0010-generation-pipeline.md) and
[Quality and cost](quality.md); the cost depends heavily on the models you choose and on how often the repair
loop runs. After any job, `novelist job usage JOB` and `novelist novel usage NOVEL`
show the cost by state (settled, in flight, unresolved) and per 1,000 words. Costs are list-price estimates
from reported tokens, not invoices.

## Where next

- [Writing a novel](guides/writing-a-novel.md): edit the bible and outline, write prose by hand, plant threads,
  use approval gates, branches, repairs and exports.
- [The app](guides/app.md): every screen, the Admin area, keyboard use, appearance and language.
- [People, tokens and pairing](guides/access.md): give a collaborator or your phone access.
- [Running Novelist](guides/operating.md): exposing the API safely, backups, upgrades, monitoring.
- Something went wrong? [Troubleshooting](guides/troubleshooting.md) and the [FAQ](faq.md).
