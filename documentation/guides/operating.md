# Running Novelist

Novelist is built for one owner and a few collaborators on a machine they control. You can run it
[with Compose](#with-compose) (an image is built from the repository) or run the processes
[from a clone](#the-processes). No image is published to a registry yet (see the [roadmap](../roadmap.md)).

## With Compose

`compose.yaml` runs the database, a one-shot migration, the API and the worker from one image
(`Dockerfile`). It works with Docker and with Podman.

```sh
git clone https://github.com/sabadia/novelist.git && cd novelist
cp .env.example .env                  # set POSTGRES_PASSWORD and the keys your models.toml names
cp models.example.toml models.toml    # keep the entries you use
docker compose up -d --build          # or: podman compose up -d --build
docker compose exec api novelist admin token create me --role owner   # prints a token once
deploy/smoke.sh                       # checks it is ready, authenticated, writable and not exposed
```

What the stack does, and what it deliberately does not:

- **The API is published on the host's loopback only** (`127.0.0.1:8000`, or `API_HOST_PORT`). Put a TLS
  reverse proxy in front to reach it from elsewhere; the image speaks plain HTTP.
- **The database has no published port.** It lives on a private network and in a named volume (`dbdata`).
- **Migrations are their own step**: the `migrate` service runs `novelist db migrate` and exits; the API
  and worker start only after it succeeds. After an upgrade, `docker compose up -d --build` runs it again.
- **The migrate, API and worker containers run as an unprivileged user (uid 10001) with a read-only root
  filesystem**, no Linux capabilities and `no-new-privileges`; the database container is the stock pgvector
  image without that extra hardening. Keys come from `.env` and are never written into the image
  (`.dockerignore` keeps `.env` and `models.toml` out of the build).
- The command line outside the container talks to the published API like any other client.

CI builds the image and runs `deploy/smoke.sh` against this stack on every change. The smoke test
**leaves traces**: an owner token named `smoke-test` and a novel titled "Smoke" (the restore test leaves
`restore-test` the same way), and `deploy/deploy.sh` runs it on every deploy, so revoke those tokens
(`novelist admin token revoke`) and delete the novel on a stack you keep.

### Deploying and upgrading on this machine

`deploy/deploy.sh` is the whole procedure: it checks `.env` and `models.toml` exist, **takes a backup first**
when a database is already running (`BACKUP_DIR`, default `backups/`), builds the image from your checkout
(or, with a version such as `deploy/deploy.sh 1.0.0`, pulls `ghcr.io/sabadia/novelist:1.0.0`), applies
migrations and restarts, runs `deploy/smoke.sh`, and **puts the previous image back if the smoke test
fails**. Use `COMPOSE="podman compose" RUNTIME=podman` for Podman.

A rollback restores the previous *image* only. Migrations are not undone: to go back past one, restore the
backup the script printed into an empty database (`deploy/restore.sh`). Deploying to a separate server over
SSH is not built; this procedure runs on the machine that hosts the stack, so a remote host today means
running it there. (Tested by replacing the smoke command with a failing one: the previous image came back, and a smoke test
run by hand afterwards passed. The script does not re-run the smoke test after a rollback.)

## Backups and restores

```sh
deploy/backup.sh                    # backups/novelist-YYYYmmdd-HHMMSSZ.dump, readable by you only; the directory is set to mode 700
KEEP=14 deploy/backup.sh /srv/backups   # then keep only the newest 14 there
deploy/restore.sh backups/novelist-20261213-101500Z.dump
```

(`COMPOSE="podman compose"` selects Podman.)

**What a backup holds.** One PostgreSQL custom-format dump of the whole database, taken by the database
container's own `pg_dump` so the version always matches: manuscripts and every revision, canon, the story
bible, branches, jobs and their events, the spend ledger, token **digests** (never the tokens),
stored exports, and the workflow engine's state. It is a consistent snapshot taken while the stack runs.
It does **not** hold your provider keys or `models.toml` (they are in `.env` and next to it); keep those
separately. The script reads the dump back (`pg_restore --list`) before it keeps the file.

**What a backup is not.** There is no point-in-time recovery: you can go back to the moment of a backup,
not to a moment between two. The dump is **not encrypted**. It holds private manuscripts, so store copies
where you trust them, encrypted (for example `age -r KEY -o file.age file`), and do not put them in the
repository.

**Restoring** goes into an **empty** database and refuses otherwise (exit 3): it never deletes anything.
To restore over a live installation, take a fresh backup, remove the volume yourself
(`docker compose down -v`), start only the database (`docker compose up -d db`), then run
`deploy/restore.sh FILE`, which restores, starts the stack and tells you to run `deploy/smoke.sh`.

**Tested.** `deploy/test-restore.sh` (and CI) writes a novel through the API, backs it up, restores it
into a separate throwaway database and checks that the novel, the schema revision and both extensions
(`vector`, `pg_trgm`) came back, and that the backup file is mode 600. It has been run with Podman
here and with Docker in CI. A restore across PostgreSQL major versions is not tested.

**Deletion and expiry.** Deleting a novel removes it from the live database at once, **not from backups
already taken**: it stays in them until those files are deleted. To erase a novel for good, delete it,
then delete every backup that predates the deletion (or restore the newest into an empty database
without it). Backups are kept until you remove them, or until `KEEP` prunes them; choose a period you are
willing to be held to. Exports expire after 24 hours inside the database; a backup taken within that
window contains them.

## The processes

The same processes without containers:

| Process | Command | Needs |
|---|---|---|
| API | `novelist serve [--host H] [--port P]` | the database |
| Worker | `novelist worker` | the database, `NOVELIST_MODELS_FILE`, your providers' keys |
| Database | PostgreSQL 18 with `pgvector` | `novelist db migrate` run against it |

The API and the worker share the database and nothing else, so they can restart independently. A job
survives either one: the worker records each step, and after a restart a job continues instead of
repeating work or publishing twice. Run **one** worker unless you know what you are doing; it processes
two jobs at a time at most.

After upgrading the code, run `novelist db migrate` again. `GET /readyz` answers `503` until the schema
is current.

### Configuration

Settings come from `NOVELIST_*` environment variables or a `.env` file in the working directory; the
[configuration reference](../reference/configuration.md) lists them with their defaults. The ones you
usually touch: `NOVELIST_DATABASE_URL`, `NOVELIST_MODELS_FILE`, `NOVELIST_API_HOST` and
`NOVELIST_API_PORT`, and `NOVELIST_DBOS_DATABASE_URL` if the worker's workflow state should live in a
different database (it defaults to the application database). Adult fiction adds
`NOVELIST_ADULT_CONTENT` (off by default; read by the API) and `NOVELIST_GENRE_PACKS_DIR` and
`NOVELIST_FLOOR_NAMES_FILE` (read by the worker); see [Adult fiction](adult-fiction.md).

### Provider keys in the database

A provider connection (a name, a kind such as `anthropic` or `openai-compatible`, a base URL and a key) can
be kept in the database and managed with an owner token, through `/v1/admin/providers` or `novelist
provider`. The key is **write-only**: it is sealed with AES-256-GCM before it is stored and no response,
log line or audit entry carries it. A response says whether a key is stored, its last four characters
(only for keys of 12 characters or more) and whether it can still be opened.

1. **Give the server a secret key.** Generate 32 random bytes and set `NOVELIST_SECRET_KEY` for the API
   process, as base64 or 64 hex characters: `openssl rand -base64 32`. Keep it out of version control and
   out of the database. Without it a connection can be added but a key cannot be stored (409
   `secret_store.not_configured`). A key that is not 32 bytes stops the API from starting, with a message
   that does not repeat it.
2. **Add the connection and its key.** The key goes in an environment variable or standard input, never in an
   argument:

```sh
export PROVIDER_KEY=...   # your provider's key
novelist provider add main --provider openai-compatible --base-url https://gateway.example/v1 --from-env PROVIDER_KEY
novelist provider list
printf '%s' "$NEW_KEY" | novelist provider set-key CONNECTION_ID --stdin
novelist secret-store        # configured, how many keys are stored, how many cannot be opened
novelist audit               # who changed what, by field name only
```

A base URL must be HTTPS, or HTTP to `localhost`, with no credentials or query: the same rule as the models
file, answered with 422 `request.invalid` (naming the field, never echoing the value) otherwise. A sealed key is bound to its connection, so a copy moved to another row does not open.

**If the secret key is lost or changed**, the stored keys can no longer be opened. The server keeps running;
the connections show `key_readable: false` and `novelist secret-store` counts them. Enter each key again.
There is no automatic re-sealing under a new secret key. Back up the secret key separately from the database.

### Model configuration in the database

The model configuration (which connection and model serves each tier, what it costs, the embedding model
and the optional classifier) can be saved with an owner token through `/v1/admin/models`, or
`novelist config`. It has the shape of the models file, with each entry naming a provider connection
instead of an environment variable. While one is saved it replaces the file; `novelist config reset` goes
back to the file.

```sh
novelist config import            # one connection per endpoint in the file, keys from the variables it names
novelist config show              # where the models come from now, and the saved configuration
novelist config check             # findings for what is saved; add --file F.json to check another
novelist config set --file models.json
novelist limits set --requests-per-minute 300
```

`config import` reads the file the **API** process is configured with (`NOVELIST_MODELS_FILE`) and the
environment variables that API process holds; it stores each key sealed, and reports by variable name any it
could not. A configuration with an `error` finding is refused with 409 `config.invalid` and the findings,
so a worker is never given one that cannot work. `POST /v1/admin/config/validate` (`novelist config check`)
reports the same findings without saving, and calls no provider.

| Finding | Severity | Meaning |
|---|---|---|
| `provider.unknown` | error | An entry names a connection that does not exist |
| `provider.no_key` | error | The connection has no stored key (a local `ollama` connection needs none) |
| `provider.key_unreadable` | error | The stored key cannot be opened because the secret key changed: enter it again |
| `provider.url_missing` | error | An OpenAI-compatible connection (or the embedding's) has no base URL |
| `provider.url_unexpected` | error | A Gemini connection has a base URL; use an OpenAI-compatible one for a gateway |
| `model.unpriced` | error | The price catalogue does not know the model and the entry has neither a price reference nor both rates, so its requests would be refused |
| `model.name_invalid` | error | A model name or price reference contains white space |
| `model.rates_incomplete` | error | Only one of the input and output rates is given |
| `model.structured_output_unsupported` | error | `prompted` output on a connection that is not OpenAI-compatible or Ollama |
| `tier.unconfigured` | error | A tier some role uses by default (`premium`, `economy`) has no model |
| `classifier.not_uncensored` | error | The classifier reads the writer's text, so it must be marked uncensored |
| `embedding.dimension` | error | The vector column is 1024 wide; the embedding model must produce exactly that |
| `embedding.provider_unsupported` | error | Embeddings are served by an OpenAI-compatible connection |
| `chain.duplicate_model` | warning | A model is listed twice in one chain |
| `chain.no_fallback` | warning | A chain of several models whose entries are all on one connection |
| `adult.no_uncensored_route` | warning | Explicit novels are enabled but no model on a tier is marked uncensored |
| `system.rate_limit_low` | warning | A limit under 30 requests a minute can lock the owner out |
| `embedding.absent` | info | No embedding model: novels run without vector recall |

The system limits (`/v1/admin/system`, `novelist limits`) are the two rate limits; a saved change applies at
once and again whenever the API starts. A connection a saved configuration uses cannot be deleted (409
`provider.in_use`). Every change is audited by field name and moves the configuration version.

**What the worker and the API use.** A saved configuration replaces the models file for everything: the
worker's models, the tiers `GET /v1/models` lists and the checks a novel's settings and a job start make
(including the explicit-novel route). With none saved, the models file is used, as before. Deleting the saved
configuration returns to the file. The worker reads the configuration version as each job starts, so a change
applies to the **next job** and never to one that is running; nothing needs a restart. `GET /v1/info` reports
the version (`config_version`) and whether any tier is configured.

A worker also starts with **neither a saved configuration nor a models file**: a job that needs a model then
fails with `models.tier_unconfigured` (naming the role and the tier), and works once an owner saves one. If a
saved configuration cannot be built when it changes (its keys no longer open because the secret key changed,
or a connection is gone) the worker logs the reason by code, never a value, and **keeps using the last
configuration that worked**; the same finding shows in the configuration check.

**Not built yet:** a test request to a provider (opt-in, with its cost shown first).

### Exposing the API

The API binds to **loopback** (`127.0.0.1`) unless you pass `--host` or set `NOVELIST_API_HOST`.
It speaks plain HTTP, so to reach it from another machine put a reverse proxy with TLS in front of it
and keep the API itself on loopback. Tokens travel in the `Authorization` header and must not cross an
untrusted network unencrypted. Requests are limited per caller (`NOVELIST_RATE_LIMIT_PER_MINUTE`, default 600) and an address is locked out
after 30 failed sign-ins in a minute (`NOVELIST_AUTH_FAILURES_PER_MINUTE`); both counters live in the API
process.

**Browser apps on another address.** The API sends no CORS headers by default, which is right when the app is
served by the API itself or is a desktop or phone app. If a browser app is served from another origin (a
development server, a separate static host), list that origin in `NOVELIST_CORS_ORIGINS`
(comma-separated, for example `https://app.example,http://localhost:5000`). Only those origins may call the
API; preflights allow the `Authorization`, `If-Match`, `Idempotency-Key` and `Last-Event-ID` request headers,
and pages may read `ETag`, `Location`, `Retry-After` and `X-Request-ID`. `*` allows every origin (the API
uses bearer tokens, not cookies); prefer a list.

## People and tokens

Make the first owner token on the server, then create the rest through the API:

```sh
novelist admin token create ops --role owner        # direct on the database; prints the token once
novelist token create "Asha (reviewer)" --role viewer --novel NOVEL_ID:viewer --expires-in-days 90
novelist token list
novelist token revoke TOKEN_ID                      # takes effect at once, even for open streams
novelist token grant TOKEN_ID NOVEL_ID --role editor
```

`admin token ...` needs no token and works on the database, so it is also how you recover when none
works; protect shell access to the server accordingly.

### Pairing codes

A long token is awkward to type on a phone. Instead, make a **pairing code** and give that to the person:

```sh
novelist token pair "Asha's phone" --role editor --novel NOVEL_ID:editor    # prints e.g. K7M2P-9QXDT
novelist pair                                  # on the other machine: reads the code, saves the token
```

The code stands for a token described when you made it (name, role, expiry, grants); nothing exists until it
is redeemed. It works **once**, within **ten minutes**, and is stored only as a digest. The redeeming call
(`POST /v1/pair/redeem`) needs no token; a wrong, used or expired code is one and the same `401`
(`pair.invalid_code`) and counts against the address's failed-sign-in limit, so a code cannot be guessed
by trying. A code carries about 50 bits and the limit is 30 failures a minute per address, which is
enough for a ten-minute code but means: do not paste a code where others can read it, and revoke the token
if it was redeemed by someone else (`novelist token list` shows when it was made).

## The web app

The published container image carries the Novelist web app (from the release after 1.2.0; 1.2.0 and earlier
images hold the API alone, and `GET /v1/info` says which with `features.web_app`) and the API serves it at `/` (the API stays at `/v1`, its
reference at `/docs`), so one address and one origin do both and no CORS is needed. Open the server's address
in a browser, enter the address (the page's own) and a token or pairing code. Any path that is not a file gets
the app's start page, so links into the app work; a mistyped API path is still a JSON problem, and a missing
file is a `404`.

- **Turn it off or point it elsewhere:** `NOVELIST_APP_DIR` is the folder served (the image sets `/srv/app`);
  set it empty to serve only the API. A folder with no `index.html` is ignored.
- **Headers:** every page and file carries a strict `Content-Security-Policy` (only this origin; WebAssembly
  allowed for the renderer; no framing), `X-Content-Type-Options: nosniff`, `Referrer-Policy: no-referrer`
  and `X-Frame-Options: DENY`. The start page and the files that name other files are revalidated on each
  load; other files may be cached for an hour.
- **Building the image yourself:** pass the built web app as a build context,
  `docker build --build-context web=app/build/web .`. Without it the image has no app and the API runs alone.
- `GET /v1/info` reports `features.web_app`, so an app or script can tell. Each release also attaches
  `novelist-web.zip`, the same build, to the GitHub release.

## The API reference page

`/docs` is Scalar's reference for this API's OpenAPI document. It needs no token and calls nothing but
this server. It loads **one script from outside**: a pinned Scalar version from the jsDelivr CDN, so the
reader's browser needs internet access for it. Serve your own copy and set `NOVELIST_DOCS_JS_URL` to it
if that is a problem. Scalar's telemetry, AI agent and request proxy are turned off, no remote icon is
fetched, and a token you paste to try a request is not kept in browser storage.

## Is a worker running?

A job you start waits in the queue until a worker takes it; with no worker it stays `queued` without any error.
Each worker writes a heartbeat every ten seconds, and an owner can ask:

```sh
novelist server worker          # "worker running; 0 queued, 1 running"  or  "NO WORKER RUNNING; 3 queued, 0 running"
```

`GET /v1/admin/worker` (owner token) returns `alive` (a heartbeat within the last 30 seconds), the workers
(id, version, when they started and last beat) and the number of queued and running jobs. The worker's id is its
host name (the container id under Compose) and a random suffix. Rows of workers silent for a day are removed. A
failed heartbeat (the database briefly away) is logged and retried and does not stop the worker. The app uses
this to warn that jobs will not start.

## Observability

Both processes log to standard error. The **worker** can export traces and metrics to
[Logfire](https://pydantic.dev/logfire) when `LOGFIRE_TOKEN` (or the project's Logfire credentials) is
present, and only then. They describe model calls, jobs and slow or failed database statements by
identifiers, counts and durations: never prose, prompts, SQL text or values. The API process does not
export traces yet. A Logfire dashboard definition and alert queries are in `deploy/logfire/`.

## Where the data is

Everything is in PostgreSQL: novels, prose and its revisions, canon, jobs, the spend ledger and tokens
(as digests), stored exports, plus the worker's workflow state. The only files outside the database are
your `models.toml`, your `.env` and the saved client credentials. See
[Backups and restores](#backups-and-restores).

## Troubleshooting

| You see | Likely cause |
|---|---|
| `novelist ...` exits 3 with "No token" | Run `novelist login`, or set `NOVELIST_API_TOKEN` |
| Exit 1, "Cannot reach the server" | The API is not running at `NOVELIST_API_URL` (default `http://127.0.0.1:8000`) |
| `/readyz` answers 503 | The database is unreachable, or `novelist db migrate` has not been run |
| A job stays `queued` | No worker is running, or it cannot start: check its output for a missing model key or models file |
| The worker exits naming an environment variable | A model entry's `api_key_env` is not set |
| A job ends `failed` with `llm.model_unpriced` | The model has no known price: add `price_ref` or rates |
| A job is `paused_for_budget` | A cap was reached: raise it, then `job resume` |
| A job is `failed` with `models.tier_unconfigured` | A novel asks for a tier your models file lacks |
| `409 novel.has_active_jobs` | A novel runs one job at a time; wait, or `job cancel` |
| `412` or exit 4 on an edit | Someone changed it first; read the current version and retry |

The error codes are listed in [Errors](../reference/errors.md).
