# Troubleshooting

Find the symptom, read the likely cause, do the fix. Every API error has a stable `code`
([Errors](../reference/errors.md)); the command line prints it with a request id, and the app shows a sentence
and the id. **Quote the request id** when you ask for help: it finds the exact request in the server's logs.

First, three checks that settle most problems:

```sh
curl http://127.0.0.1:8000/readyz      # {"status":"ready"}? If not: the database or migrations
novelist server worker                 # "worker running; 0 queued, 0 running"? If not: no worker (owner token)
novelist server info --json            # versions, features, and `models_configured`
```

## The server will not start or is not ready

| You see | Likely cause and fix |
|---|---|
| `/readyz` answers `503` (`service.not_ready`) | The database is unreachable, or `novelist db migrate` has not run since the last upgrade. Check `NOVELIST_DATABASE_URL`, then run the migration. `checks` in the answer names which |
| `db migrate` fails creating extensions | The database user may not create extensions. Use a superuser for the first migration, or install `vector` and `pg_trgm` as an administrator. The `pgvector/pgvector:pg18` image works with its `postgres` user |
| `db migrate` says the `vector` extension is not available | The server is plain PostgreSQL. Use an image or package that includes pgvector, on PostgreSQL 18 |
| The API will not start and mentions `NOVELIST_SECRET_KEY` | The key is not 32 bytes (base64 or 64 hex characters). `openssl rand -base64 32` makes a good one. The message never prints the key |
| The worker logs a warning naming an environment variable, and jobs fail with `models.tier_unconfigured` | A models-file entry's `api_key_env` is not set. Every entry is checked, used or not: delete the ones you do not need (and the `[embedding]` table if you have no key for it), or set the variable. The worker keeps running (with the last configuration that worked, or none); restart it after fixing the variable, or save models in the app |
| The log says `config.models_invalid` | The models file is missing, unreadable or invalid; the message names the problem, never a value. The worker keeps running (with the last configuration that worked, or none). Fix the file and restart the worker, or save models in the app |
| The worker exits with `config.genre_pack_invalid` | A private genre pack is not valid TOML or has an unknown field. This is the one configuration error that stops the worker at start |
| Port 8000 is in use | Another program has it. `novelist serve --port 8001`, or `API_HOST_PORT` in Compose |
| Compose: `migrate` keeps failing | Read `docker compose logs migrate`. Usually the password in `.env` does not match the one the database volume was created with: remove the volume (`docker compose down -v`, **which deletes the data**) or fix `.env` |

## I cannot sign in

| You see | Likely cause and fix |
|---|---|
| `401 auth.missing_token` | No token was sent. Run `novelist login`, or set `NOVELIST_API_TOKEN`. In your code, send `Authorization: Bearer nvl_…` |
| `401 auth.invalid_token` | The token is wrong, expired or **revoked**; the server says only that. Make a new one (**Admin → Access**, `novelist token create`, or `novelist admin token create` on the server) |
| `401 pair.invalid_code` | The pairing code is wrong, already used or older than ten minutes. Make a new one |
| `429 rate.too_many_failures` | The address made too many failed sign-ins this minute, and *every* request from it is refused until the minute ends. Behind a proxy that does not forward the client address, all users share one address; fix the proxy |
| `429 rate.limited` | The caller used its request budget. Wait `retry_after_seconds`, or raise the limit (**Admin → Limits**, `novelist limits set`) |
| `403 auth.forbidden` | The token's role is too low for that action: [Roles](../reference/roles.md) |
| `404 storage.not_found` for a novel you know exists | The token was not granted that novel (the server does not reveal it exists), or the novel is explicit and the token has no consent. `novelist whoami` shows the grants |
| The app says it cannot reach the server | Wrong address, the server is not running, or a TLS error. Check the address in a browser, add `https://`, and see [Exposing the API](operating.md#exposing-the-api) |
| The app says the server needs a newer app, or uses a different API version | Update the app (or the server); the check is `GET /v1/info` |
| Command line: exit 3 "No token" | `novelist login`, or `NOVELIST_API_TOKEN` |
| Command line: exit 1 "Cannot reach the server" | The API is not at `NOVELIST_API_URL` (default `http://127.0.0.1:8000`) |

## A job does not start, stalls or fails

| You see | Likely cause and fix |
|---|---|
| The job stays `queued` | No worker is running, or it cannot start (see its log). `novelist server worker` says which. |
| Failed with `models.tier_unconfigured` | A role needs a tier that has no model. Set one up (**Admin → Models**, or the models file) and `job resume` |
| Failed with `llm.model_unpriced` | The model has no known price, so its spend cannot be limited. Add `price_ref` or both rates ([How a model is priced](models.md#how-a-model-is-priced)) |
| Failed with `llm.output_invalid` | The model keeps answering in a shape the role needs. Use a stronger model for that tier; for a model that ignores tool calls set `structured_output = "prompted"` ([details](models.md#a-model-that-ignores-tool-calls)) |
| Failed with `llm.request_failed` | The provider failed and no fallback in the tier could answer: wrong key, rate limit, outage. Check the key and the provider status, add a fallback to the chain, `job resume` |
| Failed with `draft.rejected` | The model's draft failed the draft guard every time (too short or long, wrong script, a refusal or quota notice instead of prose). Try another model; nothing was saved |
| Failed with `context.required_over_budget` | The facts a scene must carry do not fit its context budget; shorten the bible or the premise |
| `paused_for_budget` | A cap was reached. Raise it (`novelist job budget JOB USD`, or **Jobs**) then `job resume` |
| `waiting_for_approval` | A gate needs you: `novelist job approve JOB bible\|outline\|scene\|chapter` (`--reject` to stop). It waits 24 hours, then counts as a rejection |
| `409 novel.has_active_jobs` | A novel runs one job at a time. Wait, or `job cancel`. The same answer refuses a delete, a fork, and adding chapters or scenes while a job works |
| Some scenes end with `unresolved` problems | The repair loop tries twice and then commits the scene rather than loop; the chapter's editor pass revises it. See [How it works](../concepts/how-it-works.md) |
| A job lost its worker | Start a worker; the job continues (or `job resume`). Reservations a killed worker left count against the cap as *unresolved* |

The full list of job error codes is in [Errors](../reference/errors.md#job-errors).

## Editing and revisions

| You see | Likely cause and fix |
|---|---|
| `412 manuscript.stale_version` or exit 4 on an edit | Someone changed it first. Read the current version (the answer carries it) and retry. The app opens a comparison |
| `412 manuscript.stale_revision` | The scene's prose changed after you read it. Re-read, then write again |
| `428 precondition.required` | The write needs `If-Match` (the command line adds it for you) |
| `409 outline.insert_unsupported` | A scene can only be added to the last chapter; nothing is inserted in the middle |
| `409 manuscript.entity_in_use` | Canon still refers to the entity. Retract or close those facts first |
| `409 novel.content_locked` | The genre and rating cannot change once the bible or an outline exists |
| Later scenes are marked **stale** after an edit | Intended: they relied on text that changed. `novelist impact list`, then dismiss or `repair propose` |

## Exports

| You see | Likely cause and fix |
|---|---|
| `410 export.expired` | Exports are kept 24 hours. Make another |
| Bangla looks like squares in the DOCX | DOCX has no embedded fonts; install a Bangla font on the reading machine |
| The EPUB will not open | Report it with the reader and its version: it was checked as well-formed archives and XML, but not opened in every reader |

## Models and money

| You see | Likely cause and fix |
|---|---|
| Spend is higher than expected | A thinking model is billed for its reasoning tokens ([pricing](models.md#how-a-model-is-priced)); check `reasoning_in_output`. Costs are list-price estimates from reported tokens, not invoices |
| An *unresolved* amount in `usage` | A worker was killed after reserving a call's cost. It may have been billed, so it still counts. It cannot be released through the API yet |
| `409 config.invalid` saving models | The configuration cannot work; the answer lists the findings (an unpriced model, a tier with no model, a wrong embedding size…): [the list](operating.md#model-configuration-in-the-database) |
| `409 secret_store.not_configured` | Set `NOVELIST_SECRET_KEY` on the API to store provider keys |
| Provider shows "key cannot be read" | `NOVELIST_SECRET_KEY` changed or was lost. Enter the keys again |
| Model changes do not apply to a running job | By design: a job uses the configuration it started with. The next job uses the new one |

## Explicit novels

| You see | Likely cause and fix |
|---|---|
| `403 content.adult_disabled` | The server switch `NOVELIST_ADULT_CONTENT` is off |
| `403 content.consent_required` | The owner has not allowed this token explicit novels (**Admin → Access**, `novelist token adult-content`) |
| `409 model.no_uncensored_route` | A tier the job needs has no model marked `uncensored` |
| A job fails with `floor.*` | The safety floor refused the text; nothing was saved. [What each code means](adult-fiction.md) |

## The app

| You see | Likely cause and fix |
|---|---|
| The app opens in the wrong language | **Settings → Language**. (Releases up to 1.3.0 opened in Bangla on a device whose language was neither English nor Bangla; this is fixed on `main` after 1.3.0.) |
| "Your token could not be saved on this device" | The system's secure storage failed. The session works; you will sign in again next time. On Linux, install and start a keyring service (libsecret) |
| A button does nothing for a viewer | A viewer token cannot change things; the app hides or disables what a role cannot do |
| macOS or Windows warns the app is from an unknown developer | The desktop apps are not signed yet: [Downloads and releases](../releases.md#opening-an-unsigned-app) |
| The web app shows a blank page behind a proxy | Check the proxy forwards everything under `/` and does not buffer `/v1/jobs/*/events/stream` |

## Backups and upgrades

| You see | Likely cause and fix |
|---|---|
| Restore refuses (exit 3) | It restores only into an **empty** database and never deletes: [Backups and restores](operating.md#backups-and-restores) |
| After an upgrade `/readyz` is `503` | Run the migration (Compose runs it for you as the `migrate` service) |
| A rollback left the schema newer than the code | Migrations are not undone; restore the backup `deploy/deploy.sh` printed into an empty database |

## Still stuck?

Read the server's logs (`docker compose logs api worker`); they carry identifiers and counts, never prose.
Search the [issues](https://github.com/sabadia/novelist/issues), then open one with the version
(`novelist server info`), what you did, what you expected, and the request id. Never paste a token, a key or
manuscript text. For anything security-related, use [private reporting](../project/security.md) instead.
