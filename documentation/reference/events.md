# Job events

A job writes an **event log** as it works. Clients follow it to show progress, to know when a job needs a
person, and to learn what a scene cost. Events carry **identifiers and counts, never prose**.

## Reading events

| How | Use |
|---|---|
| `GET /v1/jobs/{id}/events?after=N&limit=M` | Poll. Returns `items` (the events after cursor `N`), the new `cursor` and the job's `status`. `limit` defaults to 200 (at most 500). The command line: `novelist job events JOB --after N`, or `novelist job watch JOB` which polls and prints until the job finishes or needs you. |
| `GET /v1/jobs/{id}/events/stream` | Server-sent events. Each frame carries its `id`; a client that reconnects sends `Last-Event-ID` (or `?after=`) and receives only what it missed. A final `end` event carries the status, and a comment line every 15 seconds keeps proxies from closing the stream. One stream lasts at most an hour. The command line: `novelist job stream JOB`. |

The token is checked again on every poll, so revoking it ends a stream. A job that waits at a gate or is
paused for budget keeps its stream open.

```text
event: setup.bible
data: {"characters": 4, "facts": 9}
id: 41

event: setup.outline
data: {"chapters": 3, "scenes": 6}
id: 42

event: end
data: {"status": "succeeded"}
id: 42
```

A frame is the `event:`, `data:` and `id:` lines, then a blank line. Read lines until the blank one; do not
assume an order of the fields.

## Event types

| Type | When | Data |
|---|---|---|
| `status` | The job changes status | `from`, `to`, and `gate` when `to` is `waiting_for_approval` (`bible`, `outline`, `scene` or `chapter`). A budget pause is the `paused_for_budget` status and event, not a gate of this kind |
| `setup.bible` | The architect's story bible is stored | `characters`, `facts` |
| `setup.outline` | The outliner's chapters are stored | `chapters`, `scenes` |
| `scene.committed` | A scene is written, validated and committed | `ordinal`, `words`, `repairs` (0 to 2), `unresolved` (problems left), `claims` (facts kept), `dropped_claims`, `advisory` |
| `scene.edited` | The editor pass revised a scene | the same fields as `scene.committed` |
| `scene.revised` | A scene a person changed was read (a `revise` job, or a gated or co-write `generate` job when you approve) | `ordinal`, `words`, `claims`, `dropped_claims`, `unresolved`, `advisory`, `retracted` (facts withdrawn), `added`, `marked_stale` (later scenes marked) |
| `repair.proposed` | A repair for a stale scene is ready for your decision | `ordinal`, `proposal_id`, `words`, `unresolved` (never the text) |
| `export.ready` | An export is rendered | `export_id`, `format`, `words`, `bytes` |
| `paused_for_budget` | A model call would pass a cap; the job pauses | none |

A `revise` job that finds the revision already read emits no `scene.revised`.

## Statuses

`queued`, `running`, `waiting_for_approval`, `paused_for_budget`, `succeeded`, `failed`, `cancelled`. The
transitions are in [The data model](../concepts/data-model.md#jobs-and-events). `failed` carries an
`error_code` (the problem codes in [Errors](errors.md)). In `job watch` and `job stream`, the command ends
with exit code `0` on success, `1` on failure, and **4** when the job is cancelled or needs a person
(`waiting_for_approval`, `paused_for_budget`).

## What the app does with them

The app follows the stream, falls back to polling when a stream cannot be kept, shows each scene as it lands,
and offers the approve and decline buttons when the status is `waiting_for_approval` and a cap raise when it is
`paused_for_budget`. Writing your own client: [Cookbook](../guides/cookbook.md#follow-a-job-from-python).
