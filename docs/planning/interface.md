# M0 initial REST and CLI contract

This contract guides the first vertical slice. Publish generated OpenAPI and verify client compatibility when the service exists. All routes are relative to `/v1`. Local and remote CLI use the same HTTP operations.

| Operation | Initial HTTP contract | CLI |
|---|---|---|
| Create a novel | `POST /novels` with title and language tag returns `201` and the novel ID | `novelist novel create` |
| List or inspect novels | `GET /novels`, `GET /novels/{id}` | `novelist novel list/show` |
| Manage brief | `GET/PUT /novels/{id}/brief` with premise, language, genre, POV, tense, target length and optional style notes | `novelist brief show/set` |
| Queue writing | `POST /novels/{id}/jobs` with kind, mode and optional budget. Returns `202` and job location | `novelist generate` |
| Inspect progress | `GET /jobs/{id}` and `GET /jobs/{id}/events` | `novelist job show/watch` |
| Control work | `POST /jobs/{id}/cancel` and `POST /jobs/{id}/resume` | `novelist job cancel/resume` |
| Navigate manuscript | `GET /novels/{id}/chapters` and `GET /chapters/{id}/scenes`, separate scene detail | `novelist chapter list`, `novelist scene list/show` |
| Export | `POST /novels/{id}/exports` and authorized download once ready | `novelist export` |
| Inspect spend | `GET /jobs/{id}/usage` with settled, reserved, and unresolved costs | `novelist usage show` |

Later parity work covers revision, impact, outline and canon editing, approvals, search, import, model settings, and credential management. Local bootstrap, recovery, and migrations belong to the operator CLI.

## Shared behavior

- Novel, scene, revision, and job IDs are opaque strings. A list response contains `items` and nullable `next_cursor`. List order must stay stable across page requests.
- Use bearer authentication and authorize each resource. The CLI keeps credentials out of command arguments and output. A future web client can add same-origin sessions and CSRF protection.
- Use `ETag` and `If-Match` on edits. A stale edit returns `412` with the current revision. An idempotency key scoped to owner and operation replays the original submission result. Reuse with a different payload returns `409`.
- Job state is queued, running, waiting for approval, paused for budget, failed, cancelled, or completed. A job snapshot exposes status, state reason, completed steps and latest event cursor. Resume continues from the last valid checkpoint. Events are ordered per job and can be resumed by cursor. Polling is available alongside authenticated streaming.
- Errors use RFC 9457 with a stable application code, request ID, and field errors where applicable. Default CLI output is human-readable, with `--json` for automation. Exit codes are 0 for success or accepted submission, 1 for execution failure, 2 for input validation, 3 for access failures, and 4 for conflicts or required author action.
- Future Flutter clients use the same OpenAPI and verify typed handling of cursors, problem responses, streaming reconnect, and stale revision conflicts.

References: [RFC 9457](https://www.rfc-editor.org/info/rfc9457/) and [FastAPI SDK generation](https://fastapi.tiangolo.com/advanced/generate-clients/).
