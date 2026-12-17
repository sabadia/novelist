# Install

Novelist has two halves: a **server** (the API, the worker and a PostgreSQL database) and **clients** (the
app, the command line, your own code). This page lists every way to get each. If you only want to try it,
use [Getting started](getting-started.md).

## What the server needs

| Need | Why |
|---|---|
| PostgreSQL 18 with the `pgvector` extension | Stores everything. The `pgvector/pgvector:pg18` image has both; `pg_trgm` ships with PostgreSQL. The first migration enables `vector` and `pg_trgm`, so the database user must be allowed to create extensions. |
| A model provider key | Anthropic, Google Gemini, an OpenAI-compatible endpoint (gateways included) or a local Ollama model. Without a model the server runs, but a job that needs one fails with `models.tier_unconfigured`. Models can be set up in the app or in a file: [Models and spend](guides/models.md). |
| Python 3.12 or newer | Only for the pip, `uv` and source routes. The image brings its own. |

## Platform notes

| Where | What is known |
|---|---|
| **Linux** (x64) | The platform CI tests: when the server changes, the image is built and the Compose stack, the smoke test and a backup restore run there |
| **macOS** | Used by the maintainer for development (the command line, the server from source, Podman). Compose works with Docker Desktop or Podman |
| **Windows** | Run the server with Docker Desktop (or inside WSL 2); the command line should run natively with Python 3.12+ but is not tested there. The desktop app is built on Windows by CI |
| **arm64** (Raspberry Pi, arm VMs) | The image is built for `arm64` at release time (not run in CI) and was not tested on such hardware. PostgreSQL with pgvector must run there too |

## Pick a server route

| Route | Best for | You get |
|---|---|---|
| [**Published image + Compose**](#published-image-with-compose) | Running it for real, on a home server or a VPS | The API, worker and database as containers, with the web app served at `/` |
| [**PyPI package**](#from-pypi) | A developer machine; scripting; using the command line | The `novelist` command (server, worker and client) |
| [**Compose from a clone**](#compose-from-a-clone) | Contributors; building your own image | The same stack, built from your checkout |
| [**From source**](#from-source) | Contributors | A development environment with every check |

All routes run the same code. The image and the PyPI package are published for every release; see
[Downloads and releases](releases.md).

### Published image with Compose

The image is `ghcr.io/sabadia/novelist` for `linux/amd64` and `linux/arm64`, tagged with the full version
(`1.3.0`), the minor version (`1.3`) and `latest`. It runs as an unprivileged user, serves the web app, and
one image does every job: `serve` (the default), `worker`, `db migrate` and the operator commands.

Make an empty directory and save this as `compose.yaml`:

```yaml
name: novelist

services:
  db:
    image: docker.io/pgvector/pgvector:pg18
    restart: unless-stopped
    environment:
      POSTGRES_USER: novelist
      POSTGRES_DB: novelist
      POSTGRES_PASSWORD: ${POSTGRES_PASSWORD:?set POSTGRES_PASSWORD in .env}
    volumes:
      - dbdata:/var/lib/postgresql
    healthcheck:
      test: ["CMD-SHELL", "pg_isready -U novelist -d novelist"]
      interval: 5s
      timeout: 5s
      retries: 20

  migrate:
    image: ghcr.io/sabadia/novelist:${NOVELIST_VERSION:-latest}
    command: ["db", "migrate"]
    restart: "no"
    environment: &app-env
      NOVELIST_DATABASE_URL: postgresql+asyncpg://novelist:${POSTGRES_PASSWORD}@db:5432/novelist
    env_file: [.env]
    depends_on:
      db: {condition: service_healthy}

  api:
    image: ghcr.io/sabadia/novelist:${NOVELIST_VERSION:-latest}
    command: ["serve", "--host", "0.0.0.0"]
    restart: unless-stopped
    environment: *app-env
    env_file: [.env]
    ports:
      - "127.0.0.1:${API_HOST_PORT:-8000}:8000"
    depends_on:
      migrate: {condition: service_completed_successfully}

  worker:
    image: ghcr.io/sabadia/novelist:${NOVELIST_VERSION:-latest}
    command: ["worker"]
    restart: unless-stopped
    environment: *app-env
    env_file: [.env]
    depends_on:
      migrate: {condition: service_completed_successfully}

volumes:
  dbdata:
```

and a `.env` next to it (keep it private: `chmod 600 .env`):

```sh
POSTGRES_PASSWORD=change-me-to-a-long-random-string
# Needed to keep provider API keys in the database (the app's Admin area). Make one: openssl rand -base64 32
NOVELIST_SECRET_KEY=
# Pin a release instead of following "latest":
# NOVELIST_VERSION=1.3.0
```

Then:

```sh
docker compose up -d            # or: podman compose up -d
docker compose exec api novelist admin token create me --role owner    # prints a token once
```

Open <http://127.0.0.1:8000>, enter the address and the token, and set up your models in the app
(**Admin → Providers**, then **Models**). The API listens on the host's loopback only; to reach it from
elsewhere, put a TLS reverse proxy in front: [Running Novelist](guides/operating.md#exposing-the-api).

!!! note "This file is the minimal one"
    The repository's own `compose.yaml` adds hardening (read-only root filesystem, no capabilities,
    a private network) and builds the image from your checkout. For a server you keep, start from
    [Compose from a clone](#compose-from-a-clone), or copy its hardening settings (`read_only`, `cap_drop`, `no-new-privileges`, a `tmpfs` for `/tmp`).

To use a models **file** instead of the app, mount it and name it:
`NOVELIST_MODELS_FILE=/etc/novelist/models.toml` plus a volume `./models.toml:/etc/novelist/models.toml:ro`
on the `api` and `worker` services (the keys it names go in `.env`).

To upgrade: change `NOVELIST_VERSION` (or pull `latest`) and run `docker compose up -d`; the `migrate`
service runs first. Back up before you do: [Backups and restores](guides/operating.md#backups-and-restores).

### From PyPI

```sh
uv tool install novelist        # or: pipx install novelist    or: pip install novelist
novelist version                # 1.3.0
```

`uvx novelist ...` runs it without installing. The package contains the server, the worker and the command
line. You still need PostgreSQL with `pgvector`:

```sh
podman run -d --name novelist-db -p 127.0.0.1:5432:5432 \
  -e POSTGRES_PASSWORD=change-me -e POSTGRES_DB=novelist pgvector/pgvector:pg18
export NOVELIST_DATABASE_URL='postgresql+asyncpg://postgres:change-me@127.0.0.1:5432/novelist'
novelist db migrate
novelist admin token create me --role owner
novelist serve &      # the API on http://127.0.0.1:8000
novelist worker &     # runs the jobs
```

The PyPI package does not include the web app. Use the image, or unpack `novelist-web.zip` from a release
somewhere (it contains a `web` folder) and set `NOVELIST_APP_DIR` to that `web` folder.

### Compose from a clone

```sh
git clone https://github.com/sabadia/novelist.git && cd novelist
cp .env.example .env                  # set POSTGRES_PASSWORD
cp models.example.toml models.toml    # keep only the entries you have keys for (or set models up in the app instead)
docker compose up -d --build          # or: podman compose up -d --build
docker compose exec api novelist admin token create me --role owner
deploy/smoke.sh                       # checks it is ready, authenticated, writable and not exposed
```

This is the stack CI builds and smoke-tests whenever the server changes. Details, backups, upgrades and rollback:
[Running Novelist](guides/operating.md).

!!! note "The built image has no web app"
    `docker compose up --build` builds the API only, because the web app is built by a separate Flutter step.
    To include it, build the web app (`cd app && flutter build web --release --no-web-resources-cdn`) and
    pass it as a build context and tag the result as the image Compose uses:
    `docker build --build-context web=app/build/web -t novelist:local .`. The published image already has it.

### From source

```sh
git clone https://github.com/sabadia/novelist.git && cd novelist
uv sync
uv run novelist version
```

[Development](development.md) lists the checks (`ruff`, `ty`, `lint-imports`, `pytest`).

## Pick a client

| Client | Platforms | Get it |
|---|---|---|
| **Web app** | Any modern browser | Served by the API at `/` (the published image has it); also `novelist-web.zip` |
| **Desktop app** | Linux (x64), Windows (x64), macOS | `novelist-app-linux-x64-*.tar.gz`, `novelist-app-windows-x64-*.zip`, `novelist-app-macos-*.dmg` or `.zip` |
| **Android** | Android phones and tablets | `novelist-app-android-*.apk`, signed with the project's key |
| **iOS** | iPhone and iPad | `novelist-app-ios-unsigned-*.ipa`, **unsigned**: it must be sideloaded |
| **Command line** | Anything that runs Python 3.12+ | `novelist` from PyPI (above) |
| **REST API** | Anything | [Using the REST API](guides/api.md); `/openapi.json` on your server |

Files are attached to each [GitHub release](https://github.com/sabadia/novelist/releases) with a
`SHA256SUMS` file and build attestations; [Downloads and releases](releases.md) says how to verify them and
what the OS warnings about unsigned apps mean. Using the app: [The app](guides/app.md).

## Check that it works

```sh
curl http://127.0.0.1:8000/healthz     # {"status":"ok"}: the process is up
curl http://127.0.0.1:8000/readyz      # {"status":"ready"}: the database is reachable and migrated
curl http://127.0.0.1:8000/v1/info     # the version, the API version and what this build can do
```

`/readyz` answers `503` until `novelist db migrate` has run. If something does not come up, see
[Troubleshooting](guides/troubleshooting.md).
