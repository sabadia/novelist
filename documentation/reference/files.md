# Files, paths and ports

Everything Novelist keeps is in PostgreSQL. These are the few things that are not, and the defaults a process
uses.

## Files on the server

| What | Where | Notes |
|---|---|---|
| Models file (optional) | The path in `NOVELIST_MODELS_FILE`, usually `models.toml` | TOML. Copy `models.example.toml`. Read when the first job starts, and again when the saved configuration changes; the API reads it only to check tiers. Not needed once models are saved in the database. Keep it out of version control (`models.toml` is git-ignored). |
| `.env` (optional) | The process's working directory | `NOVELIST_*` settings and the provider keys a models file names. Compose reads it for the containers. Mode 600. Never committed. |
| Private genre packs (optional) | `NOVELIST_GENRE_PACKS_DIR` | Text for explicit fiction; keep out of version control. [Adult fiction](../guides/adult-fiction.md) |
| Floor names file (optional) | `NOVELIST_FLOOR_NAMES_FILE` | Real people's names the safety floor refuses, one per line |
| Web app build (optional) | `NOVELIST_APP_DIR` (the image sets `/srv/app`) | A folder with an `index.html`; the API serves it at `/` |
| Backups | `backups/` by default, from `deploy/backup.sh` | Custom-format `pg_dump` files, mode 600 in a mode 700 directory |

## Files on a client machine

| What | Where |
|---|---|
| Saved credentials of the command line | `~/.config/novelist/credentials.json`, mode 600 (`NOVELIST_CONFIG_DIR` changes the directory) |
| The app's settings (theme, language, servers) | The platform's preferences store |
| The app's token | The platform's secure storage, or memory only (see [People, tokens and pairing](../guides/access.md#where-a-client-keeps-its-token)) |

In the container image the working directory is `/tmp` and `NOVELIST_CONFIG_DIR` is `/tmp/novelist` (the image is meant to run
with a read-only root file system), the web app is `/srv/app`, and the process runs as user `novelist` (uid
10001).

## Ports and addresses

| What | Default | Change |
|---|---|---|
| The API | `127.0.0.1:8000` | `--host`, `--port`, `NOVELIST_API_HOST`, `NOVELIST_API_PORT`. Compose publishes `127.0.0.1:${API_HOST_PORT:-8000}` |
| PostgreSQL | `5432` | Compose does not publish it |
| The command line's API address | `http://127.0.0.1:8000` | `NOVELIST_API_URL` |

| Path on the API | Meaning |
|---|---|
| `/` and everything that is not `/v1`, `/docs`, `/openapi.json` or a health check | The web app, when present |
| `/v1/...` | The REST API |
| `/docs` | The interactive reference (Scalar) |
| `/openapi.json` | The OpenAPI 3.1 document |
| `/healthz`, `/readyz` | Liveness and readiness |

## Environment variables

The server's settings are listed with their defaults in the [configuration reference](configuration.md); the
command line's own variables (`NOVELIST_API_URL`, `NOVELIST_API_TOKEN`, `NOVELIST_API_TOKEN_FILE`,
`NOVELIST_CONFIG_DIR`, `NOVELIST_BRANCH`) are in the [command-line reference](cli.md#credentials). The
variables a models file names (`api_key_env`) are yours. `LOGFIRE_TOKEN` turns on the worker's traces.
