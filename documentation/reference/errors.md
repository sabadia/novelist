# Errors

## Error responses

Every error from the API is a problem document (`application/problem+json`, [RFC 9457](https://www.rfc-editor.org/info/rfc9457/))
with a stable `code`, a `request_id`, and sometimes extra fields. Match on `code`, not on the title.
The command line prints the title, code, field paths and request id, and turns the status into an
[exit code](cli.md#exit-codes).

| Code | Status | Meaning | Extra fields |
|---|---|---|---|
| `auth.missing_token` | 401 | No `Authorization: Bearer` header | |
| `auth.invalid_token` | 401 | The token is unknown, revoked, expired or malformed (one answer for all, on purpose) | |
| `pair.invalid_code` | 401 | The pairing code is unknown, already used or expired (one answer for all, on purpose); it counts as a failed sign-in | |
| `auth.forbidden` | 403 | The token's role is too low for this | |
| `auth.agent_forbidden` | 403 | An agent token (one made for an outside LLM agent) called a route that starts or steers Novelist's own agents, or sets their models; or it tried to allow explicit novels it does not have itself | |
| `secret_store.not_configured` | 409 | A provider key was to be stored but the server has no `NOVELIST_SECRET_KEY` | |
| `provider.in_use` | 409 | The saved model configuration still uses this connection; delete or change the configuration first | |
| `config.invalid` | 409 | The model configuration cannot work, so it was not saved (or imported) | `issues`: the findings with severity `error` |
| `config.exists` | 409 | A model configuration is saved already; send `overwrite` to import over it | |
| `config.no_models_file` | 409 | An import was asked for but this server has no models file | |
| `provider.name_taken` | 409 | A provider connection with this name exists (case aside) | |
| `content.adult_disabled` | 403 | An explicit novel was asked for, and this server's `NOVELIST_ADULT_CONTENT` switch is off | |
| `content.consent_required` | 403 | An explicit novel was asked for, and the owner has not allowed this token explicit novels (`PUT /v1/tokens/{id}/adult-content`) | |
| `storage.not_found` | 404 | No such object, **or** the novel is not one this token was granted | |
| `manuscript.no_prose` | 404 | The scene has no prose yet | |
| `http.not_found`, `http.method_not_allowed` | 404, 405 | An unknown route, or a method it does not allow | |
| `request.invalid` | 422 | A parameter, header or body is not valid. This includes an `Idempotency-Key` that is not 1 to 128 letters, digits, `.`, `:`, `-` or `_` | `errors`: `[{location, type}]`, never the value |
| `settings.tier_unconfigured` | 422 | A requested model tier is not in the worker's models file | `tiers` |
| `canon.unknown_entity` | 404 | A canon edit names an entity that is not in this novel | `entities` |
| `canon.invalid_assertion` | 409 | A new assertion needs exactly one object (an entity or a value), and `valid_to` after `valid_from` | |
| `canon.duplicate_assertion`, `canon.unknown_assertion`, `canon.invalid_close`, `canon.already_retracted` | 422 | A canon change cannot be applied to the current state | |
| `precondition.required` | 428 | A write needs `If-Match` | |
| `precondition.invalid` | 400 | `If-Match` is not a version or revision id you were given | |
| `manuscript.stale_version` | 412 | The object changed since you read it | `current_version`, `ETag` header |
| `manuscript.stale_revision` | 412 | The scene's prose changed since you read it | `current_revision`, `ETag` header |
| `manuscript.entity_in_use` | 409 | Canon still refers to this entity, so it cannot be deleted | |
| `novel.has_active_jobs` | 409 | A job is queued, running, waiting or paused on this novel | |
| `novel.content_locked` | 409 | The genre and rating cannot change once the story bible or an outline exists, and the minimum age can only be raised | |
| `outline.insert_unsupported` | 409 | A scene can only be added to the last chapter | |
| `export.expired` | 410 | The export is past its expiry; make another | |
| `branch.name_taken` | 409 | A branch with this name already exists | |
| `idempotency.key_reused` | 409 | The key was used for a different request | |
| `idempotency.in_progress` | 409 | The first request with this key is still being handled | `Retry-After` header |
| `job.cannot_resume` | 409 | A succeeded or cancelled job cannot be resumed | |
| `repair.not_proposed` | 409 | The repair was already approved, rejected or superseded | |
| `repair.stale_base` | 409 | The scene changed after the repair was written | |
| `job.not_started` | 409 | Nothing is waiting for approval: the job has not started | |
| `jobs.invalid_state` | 409 | The job's status does not allow this (for example cancelling a finished job) | |
| `jobs.lease_held`, `jobs.lease_lost` | 409 | Another worker holds the job, or this one lost it | |
| `rate.limited` | 429 | The caller used its request budget for this minute. Any route except `/healthz` and `/readyz` can answer it. | `retry_after_seconds`; `Retry-After` header |
| `rate.too_many_failures` | 429 | This address had too many failed sign-ins this minute, so **every** request from it (valid tokens included) is refused until the minute ends. Behind a proxy that does not forward the client address, the address is the proxy's | `retry_after_seconds`; `Retry-After` header |
| `service.not_ready` | 503 | `/readyz`: the database is unreachable or behind the code | `checks` |
| `model.no_uncensored_route` | 409 | A job for an explicit novel was refused: a tier it needs has no model marked `uncensored`. `model.no_uncensored_route` lists `tiers`. The API checks this only when it can read the models file; otherwise the worker fails the job later with the same code | `tiers` |
| `internal.error` | 500 | An unexpected failure; nothing about the cause is revealed | |
| `request.refused` | varies | A refusal without a more specific code | |

## Job errors

A job that ends `failed` records one of these in its `error_code` (shown by `novelist job show` and
`GET /v1/jobs/{id}`). `novelist job resume` retries a failed job.

| Code | Meaning |
|---|---|
| `llm.output_invalid` | A model kept answering in a shape the role's schema rejects, after three retries |
| `llm.request_failed` | A model request failed and no fallback in the tier could answer |
| `llm.model_unpriced` | A model has no known price, so its spend cannot be limited |
| `draft.rejected` | A draft failed the draft guard on every attempt; nothing was saved |
| `floor.violation` | A brief, bible, outline or draft of an explicit novel broke the safety floor (every attempt, for a draft); nothing was saved. This is the job's `error_code`; which rule it broke (the next five codes) is returned to the writer and appears in the worker's exception, not in the API |
| `floor.minor` | A character is under the novel's minimum age (never below 18), or the text marks one as a minor. Also the job's own `error_code` when the bible's stated ages are refused |
| `floor.age_vague` | A character in a romantic or sexual situation has no clear adult age, or is described in childlike or school-age terms |
| `floor.age_missing` | An explicit novel's bible gives a character no age. Also the job's own `error_code` when the bible is refused for it |
| `floor.bestiality` | The text has sex with an animal |
| `floor.real_person` | The text puts a real, identifiable person in a sexual situation |
| `floor.classifier_unavailable` | A `[classifier]` is configured and did not answer. The floor fails closed: nothing is committed. With no classifier configured this never happens. Also answered to an outside agent that writes an explicit novel on a server that has a classifier, which it cannot use yet |
| `agent.submission_refused` | 422 | An outside agent's commit failed the draft guard or the floor, or has more unresolved problems than `accept_unresolved`. Carries `draft_problems`, `floor_codes`, `unresolved` and `accept_unresolved`, never the text | |
| `agent.invalid_outline` | 409 | An outside agent's outline gave a chapter a different number of `scene_heat` levels than scenes | |
| `agent.already_there` | 409 | The novel has a bible (or chapters) already, so the agent's bible (or outline) was not stored | |
| `model.no_uncensored_route` | An explicit novel's job needs a model marked `uncensored` on a tier that has none. The runner never falls back to an unmarked model |
| `models.tier_unconfigured` | A novel asked for a tier the models file does not have |
| `embedding.request_failed` | The embedding model failed while recalling earlier passages. (A failure while *indexing* a committed scene is ignored: the scene is kept and recall falls back to text.) |
| `context.required_over_budget` | The facts a scene must carry do not fit its context budget |
| `internal.error` | An unexpected failure |

Five related codes are **not** recorded as a failure:

| Code | What happens instead |
|---|---|
| `llm.budget_exceeded` | A cap refused a call. The job is `paused_for_budget` and waits at the `budget` gate; it has no error code |
| `setup.rejected` | You rejected the bible or the outline at an approval gate (or the gate timed out after 24 hours). The job ends `cancelled` |
| `generate.stopped` | You declined a `scene` or `chapter` gate (or it timed out). The job ends `cancelled`; written scenes stay |
| `config.models_invalid` | The models file is missing, unreadable or invalid. The **worker** logs the problem by code (never a value) and keeps running with the last configuration that worked, or with no models if none had loaded, so a job that needs one fails with `models.tier_unconfigured`; no job is involved in the error itself. An import from the file answers 409 with it |
| `config.genre_pack_invalid` | A private genre pack in `NOVELIST_GENRE_PACKS_DIR` is not valid TOML or has a field this version does not know. The **worker** refuses to start; the message never repeats the file's text |
