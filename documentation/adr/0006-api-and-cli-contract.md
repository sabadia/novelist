# 0006. One REST contract for the CLI and future clients

**Status:** accepted.

## Decision
The CLI is an HTTP client of the REST API, plus operator commands (serve, worker, migrate, backup).
A test will fail when an API operation has no CLI command. The API will follow these conventions, all under `/v1`:

- Opaque IDs; list responses are `items` plus a nullable `next_cursor` with stable ordering.
- Bearer tokens stored as digests, with expiry and revocation; every object and stream authorised.
- `ETag` and `If-Match` on edits; a stale edit returns `412` with the current revision.
- An `Idempotency-Key` replays the original submission; reuse with a different payload returns `409`.
- Long work returns `202` with a job; job events are ordered per job, resumable by cursor, and
  available as server-sent events and by polling.
- Errors follow [RFC 9457](https://www.rfc-editor.org/info/rfc9457/) with stable application codes
  and a request ID.
- CLI exit codes: 0 success or accepted, 1 execution failure, 2 input validation, 3 access failure,
  4 conflict or author action required; `--json` for automation.

CI will generate and compile a Dart client from the OpenAPI document to show the contract works for
Flutter.

## Consequences
The same access rules and job behaviour apply to every client. Breaking API changes are visible in an
OpenAPI diff.

## M4 readiness (2026-12-12)
Decisions the storage layer now assumes, found by auditing what the endpoints need:
- **ETag is the object's `version`.** Novels, entities, chapters and scenes carry one; an update
  applies only at the expected version and a stale one returns the current version (`412`). A write
  by the pipeline bumps it too, so an old ETag stops matching. A scene revision is immutable, so its
  id is its ETag; a human edit is a new revision on top of the head.
- **Threads and foreshadowing are canon assertions** (kinds `plan` and `foreshadow`), written and
  closed through the canon event log, so they need no table. World rules and arcs are lists on the
  novel and change with it.
- **Ordering and cursors are by id**, which is time-ordered and strictly increasing within a
  process; canon pages by log position. Jobs list newest first.
- **Idempotency keys** are per token and stored with a hash of the request. A repeat replays the
  stored answer, a repeat of an unfinished request reports "in progress", a different request is a
  `409`, and a claim nobody finished is taken over after five minutes. The job's id is derived from
  the key, so a retry after a crash finds the job it made.
- **Not decided and not built**: inserting or removing scenes in the middle of a novel (a scene's
  ordinal is a canon position, so it belongs with M5's editing and impact analysis), per-novel model
  tiers (agents are registered once at start-up, so a per-call tier means one agent per tier), a
  user-requested pause, and releasing stale reservations.

## Status of the contract gates (M4)
`openapi/openapi.json` is committed and a test keeps it equal to what the code generates. CI compares
it with the base branch's copy using `scripts/openapi_compat.py` and fails on a breaking change unless
the pull request carries the `breaking-change` label. Schemathesis runs against a real server in the
test suite, and CI generates the `dart-dio` client with a pinned OpenAPI Generator (7.28.0) and
compiles it. Between them they found and fixed: errors documented as `application/json` while sent as
`application/problem+json`; `If-Match` described as optional; a version too large for the database
answered 500; the NUL character answered 500; the job backend needed to answer an invalid request; a
money field documented as any string; and a response field named `identical` that no Dart client can
compile.

## Status of the CLI (M4)
The CLI is now an HTTP client: each of the API's operations is one command, registered with
`@operation("tag.function")`, and `tests/test_cli_parity.py` fails if an operation has no command, if a
command names an operation that no longer exists, if one lacks `--json`, or if any command takes a
credential as an argument. Credentials come from `NOVELIST_API_TOKEN`, `NOVELIST_API_TOKEN_FILE` or a
`0600` file written by `novelist login`. The operator commands (`serve`, `worker`, `db migrate`,
`admin token`) stay direct. `novel export` is composed on the client from the outline and each
scene's text, because the API has no export endpoint yet (M5).

