# 0006. One REST contract for the CLI and future clients

**Status:** accepted and implemented (M4).

## Context
The system is driven by a command line today and by a Flutter app later. If each had its own path into
the code, the access rules, job behaviour and error handling would drift apart.

## Decision
**The command line is an HTTP client of the REST API**, plus a few operator commands that work on the
database or run a process (`serve`, `worker`, `db migrate`, `admin token`). Each API operation is exactly
one command, registered with `@operation("tag.function")`. All under `/v1`:

- **Ids and lists.** Opaque UUIDs, validated at the door (a malformed id is `422`, not a database
  error). Lists return `items` and a nullable `next_cursor`, with a stable order: by id, which is
  time-ordered and strictly increasing within a process; a novel's jobs newest first; canon by its log position.
- **Authentication.** Bearer tokens stored as SHA-256 digests, with expiry, revocation, roles (owner,
  editor, viewer) and per-novel grants. Every object and every stream is authorised; a novel without a
  grant is `404`; a stream re-checks its token on every poll.
- **Versions.** `ETag` is the object's integer `version` (novels, entities, chapters, scenes). A write
  sends it in `If-Match`; missing is `428`, malformed `400`, stale `412` with the current version. A
  scene revision is immutable, so a scene's prose has the head revision id as its ETag and a human edit
  is a new revision on top of the head, checked by compare-and-swap.
- **Idempotency.** An `Idempotency-Key` is per token and stored with a hash of the request. A repeat
  replays the first answer, a repeat of an unfinished request reports "in progress", a different request
  is `409`, and a claim nobody finished is taken over after five minutes. The job's id is derived from
  the token and key, so a retry after a crash finds the job it made.
- **Long work** returns `202` with a job. Job events are ordered per job and resumable by cursor, as
  server-sent events (`Last-Event-ID`) and by polling.
- **Errors** follow [RFC 9457](https://www.rfc-editor.org/info/rfc9457/) as `application/problem+json`
  with a stable application code and a request id; they never repeat a request value or a cause.
- **Exit codes.** 0 success or accepted, 1 execution failure, 2 input validation, 3 access failure, 4
  conflict or author action required; `--json` on every command that is an API operation.
- **Credentials are never command-line arguments**: environment variables or a `0600` file written by
  `novelist login`.
- **Threads and foreshadowing are canon assertions** (kinds `plan` and `foreshadow`) written and closed
  through the canon event log, so they need no table. World rules and arcs are lists on the novel.
- **A job takes the model tiers its novel had when it started**, so a replayed workflow chooses the
  agents it chose the first time.

**The contract is enforced.** `openapi/openapi.json` is committed and a test keeps it equal to what the
code generates (the release version is left out). CI compares it with the base branch's copy
(`scripts/openapi_compat.py`) and fails on a breaking change unless the pull request carries the
`breaking-change` label. Schemathesis sends generated valid and invalid requests to a real server in the
test suite. CI generates the `dart-dio` client with a pinned OpenAPI Generator (7.28.0) and compiles it.
`tests/test_cli_parity.py` fails if an operation has no command, a command claims no operation, one lacks
`--json` or help text, or any command takes a credential.

## What the gates found
Between them they found and fixed: errors documented as `application/json` while sent as
`application/problem+json`; `If-Match` documented as optional; a version too large for the database
answered `500`; a NUL character in text answered `500`; the job backend being needed to reject an invalid
request; a money field documented as any string; and a response field named `identical` that no Dart
client can compile.

## Consequences
The same access rules and job behaviour apply to every client, and a breaking API change is visible in an
OpenAPI diff before it merges. The cost: the command line needs a running API, even on one machine, and
`novel export` is composed on the client because the API has no export operation yet.

## Not built
Inserting or removing scenes in the middle of a novel (a scene's ordinal is a canon position, so it
belongs with editing and impact analysis, M5); a user-requested pause; releasing a spend reservation
left by a killed worker; server-sent events pushed rather than polled; rate limiting and CORS.
