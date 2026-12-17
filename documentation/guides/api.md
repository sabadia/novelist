# Using the REST API

The API is a FastAPI application under `/v1`, described by an OpenAPI 3.1 document. A running server
serves the document at `/openapi.json` and an interactive reference at `/docs` (drawn by
[Scalar](https://scalar.com/); see [Running Novelist](operating.md#the-api-reference-page) for the one
external script it loads). The committed copy is `openapi/openapi.json`; the
[operation list](../reference/api.md) is generated from it. Everything the command line does goes through
this API, so anything you can script with `novelist` you can do over HTTP.

## Authentication and roles

Every operation except the health checks, `/docs`, `/openapi.json`, `GET /v1/info` and `POST /v1/pair/redeem`
needs a bearer token:

```sh
curl -H "Authorization: Bearer $TOKEN" http://127.0.0.1:8000/v1/me
```

```json
{"token_id": "01a26b…", "name": "me", "role": "owner", "grants": {}, "adult_content": false}
```

A token has a **role**, the most it can do: `viewer` reads, `editor` also writes, `owner` also deletes
novels, changes spending settings and manages tokens. An `owner` token reaches every novel. An
`editor` or `viewer` token reaches only the novels it was **granted**, and its role on a novel is the
lower of its own role and the grant's. A novel a token has no grant on is answered `404`, as if it did
not exist.

| Operation | Needs |
|---|---|
| Health checks, `/docs`, `/openapi.json` | nothing |
| `GET /v1/me`, `GET /v1/novels` (lists only reachable novels) | any valid token |
| Read a novel: show, outline, chapters, scenes, prose, revisions, diffs, entities, rules, arcs, threads, foreshadowing, canon, jobs and their events | `viewer` on the novel |
| Write: edit anything, append chapters and scenes, write prose, add threads, start, cancel, resume and steer jobs, read usage and settings | `editor` on the novel |
| Create a novel | an `editor` or `owner` token (the creator can then reach it) |
| Delete a novel, change its settings (cap and tiers) | `owner` on the novel |
| Tokens (`/v1/tokens`), pairing codes (`/v1/pairing-codes`), grants, explicit-novel consent, `GET /v1/models`, `GET /v1/admin/worker` | an `owner` token |
| Server configuration (`/v1/admin/providers`, `/v1/admin/models`, `/v1/admin/system`, `/v1/admin/secret-store`, `/v1/admin/audit`, `/v1/admin/config/validate`) | an `owner` token |
| `GET /v1/info`, `POST /v1/pair/redeem` | nothing |

The same table with every route is in [Roles and permissions](../reference/roles.md); tokens and pairing are in
[People, tokens and pairing](access.md).

Tokens look like `nvl_…`. Only a SHA-256 digest is stored. Unknown, revoked and expired tokens all get
the same `401`.

## Conventions

**Errors** are [RFC 9457](https://www.rfc-editor.org/info/rfc9457/) problems with the media type
`application/problem+json`. `code` is stable and meant for programs ([all codes](../reference/errors.md));
`request_id` quotes the `X-Request-ID` the response carries (send your own, 8 to 64 letters, digits, `.`,
`_` or `-`, to use it).

```json
{
  "type": "urn:novelist:problem:manuscript.stale_version",
  "title": "The object changed since it was read",
  "status": 412,
  "code": "manuscript.stale_version",
  "instance": "/v1/novels/0b1c…",
  "request_id": "01a26b…",
  "current_version": 3
}
```

A validation error (`422`, `request.invalid`) lists where and what kind of mistake
(`{"location": ["body", "title"], "type": "string_too_long"}`), never the value you sent. An
unexpected failure (`500`) says nothing about its cause.

**Versions and `If-Match`.** Novels, entities, chapters and scenes carry an integer version; reading one
returns it as the `ETag` header (`"3"`) and in the body. A change to one of these (a novel's brief, an
entity, a chapter, a scene, its prose, the rules, arcs or settings) and the deletion of an entity must
send it back in `If-Match`. Deleting a novel, a thread or foreshadowing, changing a job's budget, and the
token operations do not use versions. Missing: `428`. Malformed: `400`. Out of date: `412`, with the current version in the
body and in `ETag`. A scene's *prose* is versioned by its head revision instead: its `ETag` is the
revision id, or `"none"` before any prose exists. Rules, arcs and settings use their novel's version.

**Lists** return `{"items": [...], "next_cursor": "…"}`; send `next_cursor` back as `cursor`. `limit` is 1
to 200 (default 50). Exceptions: canon search pages with `after` and `next_after` (a position in the canon
log); job events use a numeric `after`/`cursor` (default `limit` 200, at most 500); threads and
foreshadowing use a numeric `cursor`. Novels, entities and tokens are listed in id order, a novel's jobs
newest first, and a scene's revisions oldest first.

**Ids** are UUIDs; anything else is `422`, not a database error. Text must not contain the NUL
character (`\u0000`): it is `422`.

**Starting a job** answers `202`, a `Location` and the job; the worker does the work. The routes are
`POST /v1/novels/{id}/jobs/setup`, `.../jobs/generate`, `.../jobs/repair`, `.../jobs/export` and
`POST /v1/novels/{id}/scenes/{scene_id}/revise` (job kinds `setup`, `generate`, `repair`, `export`, `revise`).
The generate, repair, revise and export routes take a `branch` query parameter. Send an `Idempotency-Key` (1 to 128 letters, digits, `.`, `:`, `-`,
`_`) to make the request safe to repeat: the same key and body return the first answer
(`Idempotency-Replayed: true`) and queue one job; the same key with a different request is `409`
(`idempotency.key_reused`); a retry while the first is still being handled is `409`
(`idempotency.in_progress`, with `Retry-After`). Keys belong to the token that used them.

**Evidence.** A fact read out of prose cites a revision and the code-point offsets of the words in it.
`GET /v1/novels/{id}/canon/{assertion_id}` also gives each citation's scene (`scene_id`,
`scene_ordinal`) and the words themselves (`quote`); a search leaves those three `null`.

**Following a job.** `GET /v1/jobs/{id}/events?after=N` returns events after a cursor, the new `cursor`
and the job's `status`. `GET /v1/jobs/{id}/events/stream` is a server-sent event stream of the same
events: each carries its `id`, a reconnecting client sends `Last-Event-ID` (or `?after=`) and receives
only what it missed, a final `end` event carries the status, and a comment every 15 seconds keeps
proxies from closing it. A job waiting at a gate or paused for budget keeps its stream open; one stream
lasts at most an hour. The token is checked again on every poll, so revoking it ends the stream.

Events carry counts and identifiers, never prose. The full list with their fields is in [Job events](../reference/events.md). Types: `status` (`from`, `to`), `setup.bible`,
`setup.outline`, `scene.committed` and `scene.edited` (scene number, words, repairs, unresolved,
claims, dropped claims, advisory), `export.ready` (export id, format, words, bytes), `repair.proposed` (scene number, words, unresolved, proposal id; never the text), `scene.revised` (the same counts, plus how many facts were
retracted and added, and how many later scenes were marked stale), and `paused_for_budget`.

**What the server is.** `GET /v1/info` needs no token and tells an app, before it signs in, the server's
version and API version, the oldest app it supports, the novel languages (`en`, `bn`), the optional features
this build has (`pairing`, `admin_config`, `web_app`, `worker_status`, `adult_content`, each `true` or `false`), the size
limits below as numbers, the largest job and novel budgets in USD, whether the worker's model file
configures any tier (`null` when this server has no model file to look at), and a `config_version` that
changes when the server's configuration does. It never includes a path, a key or an environment variable
name. On the command line: `novelist server info`.

**Limits.** Every size the API enforces (title 200 characters, prose 200,000, a rule 2,000 and so on, and the money limits) is in
[Limits](../reference/limits.md), generated from the code; `GET /v1/info` reports the same numbers.

## A worked example

```sh
API=http://127.0.0.1:8000
H="Authorization: Bearer $TOKEN"

# Create a novel; keep its id and version.
curl -s -X POST $API/v1/novels -H "$H" -H 'Content-Type: application/json' \
  -d '{"title": "Tide", "language": "en"}'
# {"id": "6f3b…", "title": "Tide", "language": "en", "premise": "", …, "version": 1}

# Start setup. The key makes a retry safe.
curl -s -i -X POST $API/v1/novels/$NOVEL/jobs/setup -H "$H" \
  -H 'Content-Type: application/json' -H 'Idempotency-Key: setup-tide-1' \
  -d '{"brief": "A ferry clerk finds the same crossing written twice.", "chapters": 3, "scenes_per_chapter": 2, "budget_usd": "2"}'
# HTTP/1.1 202 Accepted
# location: /v1/jobs/01a2…
# {"id": "01a2…", "novel_id": "6f3b…", "kind": "setup", "status": "queued", …}

# Follow it as it happens (-N: do not buffer).
curl -N $API/v1/jobs/$JOB/events/stream -H "$H"
# id: 41
# event: setup.bible
# data: {"characters": 4, "facts": 9}
#
# event: end
# data: {"status": "succeeded"}

# Change something: read the version, send it back.
curl -s -i $API/v1/novels/$NOVEL/entities/$ENTITY -H "$H" | grep -i '^etag'
curl -s -X PATCH $API/v1/novels/$NOVEL/entities/$ENTITY -H "$H" \
  -H 'Content-Type: application/json' -H 'If-Match: "1"' -d '{"description": "The keeper"}'
```

A Python client needs nothing beyond an HTTP library:

```python
import httpx

api = httpx.Client(base_url="http://127.0.0.1:8000", headers={"Authorization": f"Bearer {token}"})
novel = api.post("/v1/novels", json={"title": "Tide", "language": "en"}).raise_for_status().json()
job = (
    api.post(
        f"/v1/novels/{novel['id']}/jobs/setup",
        json={"brief": "A ferry clerk finds the same crossing written twice."},
        headers={"Idempotency-Key": "setup-tide-1"},
    )
    .raise_for_status()
    .json()
)
```

## More examples

The [Cookbook](cookbook.md) has tested recipes in `curl`, Python and the shell: a whole novel by script, following a job
with server-sent events and automatic resume, versioned edits, idempotent job starts, co-writing, branches, and a
reverse proxy that does not break the event stream.

## Generated clients

`openapi/openapi.json` is the contract. The `dart-dio` client the Flutter app uses is generated from it
with OpenAPI Generator into `app/packages/novelist_client` and **committed**. CI regenerates it and fails
if the committed copy differs, so a pull request that changes the API also commits the new client:
run `scripts/generate_app_client.sh` (needs Java, Node and the Dart SDK). The client is checked to
compile and to decode a real answer shape, not exercised against a server.

## Compatibility

A pull request that changes the API cannot merge if it breaks an existing client: CI compares the
document with the base branch's and fails on a removed operation or `operationId`, a new required
parameter or property, a narrower request, a removed or retyped response property, a removed success
status, or a response enum that gained a value. A deliberate break carries the `breaking-change`
label. The API version is `v1` (`api_version` in `GET /v1/info`); `info.version` in the served document is the release
version, and the committed contract pins it to the constant `contract`, so a release does not count as an API change. Schemathesis also sends generated valid and
invalid requests to a real server in the test suite and fails on any 5xx, undocumented status or
response outside the document. It skips the event stream (it has no single response to validate) and
two generic checks that disagree with the HTTP conventions used here (`428` for a missing `If-Match`,
`412` for a stale one).
