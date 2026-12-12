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
- **Containers run as an unprivileged user (uid 10001) with a read-only root filesystem**, no Linux
  capabilities and `no-new-privileges`. Keys come from `.env` and are never written into the image
  (`.dockerignore` keeps `.env` and `models.toml` out of the build).
- The command line outside the container talks to the published API like any other client.

CI builds the image and runs `deploy/smoke.sh` against this stack on every change.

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
different database (it defaults to the application database).

### Exposing the API

The API binds to **loopback** (`127.0.0.1`) unless you pass `--host` or set `NOVELIST_API_HOST`.
It speaks plain HTTP, so to reach it from another machine put a reverse proxy with TLS in front of it
and keep the API itself on loopback. Tokens travel in the `Authorization` header and must not cross an
untrusted network unencrypted. There is no rate limiting or CORS configuration yet.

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

## The API reference page

`/docs` is Scalar's reference for this API's OpenAPI document. It needs no token and calls nothing but
this server. It loads **one script from outside**: a pinned Scalar version from the jsDelivr CDN, so the
reader's browser needs internet access for it. Serve your own copy and set `NOVELIST_DOCS_JS_URL` to it
if that is a problem. Scalar's telemetry, AI agent and request proxy are turned off, no remote icon is
fetched, and a token you paste to try a request is not kept in browser storage.

## Observability

Both processes log to standard error. The **worker** can export traces and metrics to
[Logfire](https://pydantic.dev/logfire) when `LOGFIRE_TOKEN` (or the project's Logfire credentials) is
present, and only then. They describe model calls, jobs and slow or failed database statements by
identifiers, counts and durations: never prose, prompts, SQL text or values. The API process does not
export traces yet.

## Backups and data

Everything is in PostgreSQL: novels, prose and its revisions, canon, jobs, the spend ledger and tokens
(as digests), plus the worker's workflow state. Back it up with the tools you already use for
PostgreSQL (`pg_dump` or physical backups). A tested backup and restore procedure is not built yet.
The only files outside the database are your `models.toml`, your `.env` and the saved client credentials.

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
