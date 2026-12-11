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
