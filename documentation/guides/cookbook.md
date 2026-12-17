# Cookbook

Tested recipes for the things people actually do. The shell, `curl` and Python examples were run against a
real server (no model needed unless a recipe says so); the output shown is what they printed. They assume
`NOVELIST_API_URL` and `NOVELIST_API_TOKEN` are set, as in [Getting started](../getting-started.md):

```sh
export NOVELIST_API_URL=http://127.0.0.1:8000
export NOVELIST_API_TOKEN=nvl_...      # or run `novelist login` once for the command line
API=$NOVELIST_API_URL; H="Authorization: Bearer $NOVELIST_API_TOKEN"
```

## Check who you are and what the server can do

```sh
novelist whoami
novelist server info
```

```text
token_id: 01a284c6-f8c2-7ea8-ac07-7a8407c9fe0d
name: docs-owner
role: owner
grants: {}
adult_content: False
Novelist 1.3.0 (API v1)
```

```sh
curl -s $API/v1/info | python3 -m json.tool | head -12      # no token needed
```

`features` says which optional parts this build has (`pairing`, `admin_config`, `web_app`, `worker_status`,
`adult_content`); `models_configured` says whether the worker has any model (`null` when this server cannot
tell).

## A whole novel from a shell script

```sh
#!/usr/bin/env bash
set -euo pipefail
NOVEL=$(novelist novel create --title "Tide" --language en)

run() {                       # run a job to the end; stop the script if it needs you or fails
  local job; job=$("$@" | head -1)
  novelist job watch "$job" || { code=$?; echo "job $job ended with exit code $code" >&2; exit $code; }
}

run novelist novel setup "$NOVEL" --brief "A ferry clerk finds the same crossing written twice." \
    --chapters 3 --scenes 2 --budget 2
run novelist novel generate "$NOVEL" --budget 5
novelist novel export "$NOVEL" --format epub --out tide.epub
novelist novel usage "$NOVEL"
```

`job watch` exits `0` on success, `1` on failure, `4` when the job needs a person (`waiting_for_approval`,
`paused_for_budget`) or was cancelled. This recipe needs configured models and spends the budgets shown.

## Write by hand: no model at all

You can use Novelist as a structured manuscript store with versioned prose and exports, without ever calling a
model (an export is a job, so the worker must be running). This ran exactly as shown:

```sh
NOVEL=$(novelist novel create --title "Tide" --language en)
CHAPTER=$(novelist chapter add "$NOVEL" --title "Arrival" --outline "The ferry comes in.")
SCENE=$(novelist scene add "$NOVEL" "$CHAPTER" --brief "Mara counts the ropes at dusk.")
printf 'The ferry came in at dusk. Mara counted the ropes twice.\n' | novelist text write "$NOVEL" "$SCENE" --file -   # prints the new revision's id
novelist novel export "$NOVEL"            # Markdown to standard output
```

```text
# Tide

## 1. Arrival

The ferry came in at dusk. Mara counted the ropes twice.
```

Each `text write` is a new revision attributed to a human; `novelist revision list "$NOVEL" "$SCENE"` shows
them and `revision diff` compares by paragraph. To make canon follow what you wrote, run
`novelist scene revise "$NOVEL" "$SCENE"` (this one calls the extractor and validator models).

## The same thing from Python

Only an HTTP library is needed (`pip install httpx`). This is the script that was run:

```python
import os, time
import httpx

api = httpx.Client(
    base_url=os.environ["NOVELIST_API_URL"],
    headers={"Authorization": f"Bearer {os.environ['NOVELIST_API_TOKEN']}"},
    timeout=30,
)


def ok(response: httpx.Response) -> dict:
    response.raise_for_status()
    return response.json() if response.content else {}


novel = ok(api.post("/v1/novels", json={"title": "Python Tide", "language": "en"}))
chapter = ok(
    api.post(
        f"/v1/novels/{novel['id']}/chapters",
        json={"title": "Arrival", "outline": "The ferry comes in."},
    )
)
scene = ok(
    api.post(
        f"/v1/novels/{novel['id']}/chapters/{chapter['id']}/scenes",
        json={"brief": "Mara counts the ropes."},
    )
)

# The first write to a scene sends If-Match: "none" (there is no prose yet).
text = "The ferry came in at dusk. Mara counted the ropes twice."
written = ok(
    api.put(
        f"/v1/novels/{novel['id']}/scenes/{scene['id']}/text",
        json={"text": text},
        headers={"If-Match": '"none"'},
    )
)
print("revision", written["id"], written["words"], "words")

# An export is a job. A key makes the request safe to repeat.
job = ok(
    api.post(
        f"/v1/novels/{novel['id']}/jobs/export",
        json={"format": "markdown"},
        headers={"Idempotency-Key": f"export-{novel['id']}"},
    )
)
cursor = 0
while True:
    page = ok(api.get(f"/v1/jobs/{job['id']}/events", params={"after": cursor}))
    for event in page["items"]:
        print(event["type"], event["data"])
    cursor = page["cursor"]
    if page["status"] in {"succeeded", "failed", "cancelled"}:
        break
    time.sleep(1)

exports = ok(api.get(f"/v1/novels/{novel['id']}/exports"))["items"]
body = api.get(f"/v1/exports/{exports[0]['id']}/download")
print(exports[0]["filename"], len(body.content), "bytes")
```

```text
revision 01a284ce-2c64-7f67-b82b-8f63ee9a0d54 11 words
status {'to': 'running', 'from': 'queued'}
export.ready {'bytes': 87, 'words': 11, 'format': 'markdown', 'export_id': '01a284ce-2ede-7ce9-b3cb-f4f261c964ae'}
status {'to': 'succeeded', 'from': 'running'}
python-tide.md 87 bytes
```

!!! tip "Reusing an Idempotency-Key"
    A key belongs to the token that used it. The same key with the same request returns the first answer
    (`Idempotency-Replayed: true`) and starts one job; the same key with a *different* request is
    `409 idempotency.key_reused`. Derive the key from what the request is about, as above.

## Follow a job from Python

Server-sent events with automatic resume. A frame is the `event:`, `data:` and `id:` lines and a blank line.

```python
import json, os
import httpx

headers = {"Authorization": f"Bearer {os.environ['NOVELIST_API_TOKEN']}"}
url = f"{os.environ['NOVELIST_API_URL']}/v1/jobs/{os.environ['JOB']}/events/stream"
last = 0
while True:  # reconnect until the job ends
    try:
        with httpx.stream(
            "GET", url, headers={**headers, "Last-Event-ID": str(last)}, timeout=None
        ) as r:
            kind = data = None
            for line in r.iter_lines():
                if line.startswith("id:"):
                    last = int(line[3:])
                elif line.startswith("event:"):
                    kind = line[6:].strip()
                elif line.startswith("data:"):
                    data = json.loads(line[5:])
                elif line == "" and kind:
                    print(kind, data)
                    if kind == "end":
                        raise SystemExit(0)
                    kind = data = None
    except httpx.TransportError:
        continue  # the connection dropped: resume after `last`
```

```text
status {'to': 'running', 'from': 'queued'}
export.ready {'bytes': 2225, 'words': 0, 'format': 'epub', 'export_id': '01a284ce-4ea7-707b-a63b-af6a93a4427a'}
status {'to': 'succeeded', 'from': 'running'}
end {'status': 'succeeded'}
```

With curl: `curl -N $API/v1/jobs/$JOB/events/stream -H "$H"`. The event types are in
[Job events](../reference/events.md).

## Change something safely (versions and `If-Match`)

Read an object, send its version back; a stale write is refused instead of overwriting.

```sh
curl -s -i $API/v1/novels/$NOVEL/entities/$ENTITY -H "$H" | grep -i '^etag'
# etag: "1"
curl -s -X PATCH $API/v1/novels/$NOVEL/entities/$ENTITY -H "$H" -H 'Content-Type: application/json' \
  -H 'If-Match: "1"' -d '{"description": "The ferry clerk"}'
# {... "description": "The ferry clerk", "version": 2}
```

Send the old version again and you get the current one back:

```text
HTTP/1.1 412 Precondition Failed
etag: "2"
{"type":"urn:novelist:problem:manuscript.stale_version","title":"The object changed since it was read",
 "status":412,"code":"manuscript.stale_version","instance":"/v1/novels/…/entities/…",
 "request_id":"01a284ce-4db6-75ba-be02-ccf152a3a1ea","current_version":2}
```

Leave `If-Match` out and the answer is `428`. The command line does this for you: it reads the version first,
unless you pass `--if-match`, and exits `4` on a stale edit.

## Errors a program can rely on

```sh
curl -s -X POST $API/v1/novels -H "$H" -H 'Content-Type: application/json' -d '{"title": "", "language": "fr"}'
```

```json
{
  "type": "urn:novelist:problem:request.invalid",
  "title": "The request is not valid",
  "status": 422,
  "code": "request.invalid",
  "instance": "/v1/novels",
  "request_id": "01a284ce-4e22-78ad-8c7a-3ab157bd1b05",
  "errors": [
    {"location": ["body", "title"], "type": "string_too_short"},
    {"location": ["body", "language"], "type": "…"}
  ]
}
```

Branch on `code`, not on `title` or the status text: [all codes](../reference/errors.md). The response never
repeats a value you sent. Quote `request_id` when you report a problem.

## Co-write: you and the model, scene by scene

```sh
JOB=$(novelist novel generate "$NOVEL" --cowrite --budget 5 | head -1)
novelist job watch "$JOB"                 # exits 4 when it pauses before an unwritten scene
novelist scene edit "$NOVEL" "$SCENE" --brief "Mara finds the second entry, in her own handwriting."
# or write the scene yourself and the model skips it:
novelist text write "$NOVEL" "$SCENE" --file my-scene.txt
novelist job approve "$JOB" scene         # it reads what you wrote, brings canon in line, and goes on
```

Rejecting a gate (`--reject`) or letting it wait 24 hours cancels the job; what is written stays.

## What if the story went another way? (a branch)

```sh
novelist branch fork "$NOVEL" what-if --at-scene 6          # keep scenes 1 to 6
novelist --branch what-if novel generate "$NOVEL" --budget 5
novelist --branch what-if novel export "$NOVEL" --out what-if.md
novelist branch list "$NOVEL"
```

Forking is refused while a job works on the novel. A branch cannot yet be deleted or merged.

## Keep a spending guard in a script

```sh
JOB=$(novelist novel generate "$NOVEL" --budget 5 | head -1)
while novelist job watch "$JOB" --timeout 600; [ $? -eq 4 ]; do
  state=$(novelist job show "$JOB" --json | python3 -c 'import json,sys; print(json.load(sys.stdin)["status"])')
  if [ "$state" = paused_for_budget ]; then
    novelist job usage "$JOB"             # settled, in flight, unresolved
    novelist job budget "$JOB" 8 && novelist job resume "$JOB"
  else
    break                                  # a gate: a person decides
  fi
done
```

Caps are checked before every call, so a job never goes past one; it pauses. See
[Models and spend](models.md#budgets).

## A Bangla novel

```sh
NOVEL=$(novelist novel create --title "নদীর ধারে" --language bn)
novelist novel setup "$NOVEL" --brief "একজন খেয়াঘাটের কেরানি খাতায় একই মধ্যরাতের পারাপার দুবার লেখা দেখতে পায়।" --chapters 3 --scenes 2 --budget 2
```

Write the brief in Bangla. The drafts are checked to be in Bangla script, search uses a handling suited to
Bangla, and the app has a Bangla interface (**Settings → Language**). Bangla text in DOCX needs a Bangla font
on the reader's machine.

## Use a local model (Ollama)

No key and no per-token cost. In `models.toml`:

```toml
[[tiers.premium]]
provider = "ollama"
model = "qwen3:8b"

[[tiers.economy]]
provider = "ollama"
model = "qwen3:8b"
```

Some local models ignore tool calls; if every role fails with "exceeded maximum output retries", add
`structured_output = "prompted"` to the entry ([Models](models.md#a-model-that-ignores-tool-calls)). Quality
depends on the model.

## Pair a phone

```sh
novelist token pair "My phone" --role editor        # prints a code such as EJPXB-NQDG3
```

Enter the server address and the code in the app. [Details](access.md#pairing-a-phone-or-another-computer).

## Script with `--json` and `jq`

Most client commands take `--json` (not `login`, `logout` or `novel export`); a paged list comes back as `{"items": [...], "next_cursor": ...}`:

```sh
novelist novel list --json | jq -r '.items[] | [.id, .title] | @tsv'
novelist job show "$JOB" --json | jq -r .status
```

## Back up on a schedule

```sh
# crontab -e:  every night at 02:30, keep 14 days
30 2 * * *  cd /srv/novelist && KEEP=14 deploy/backup.sh /srv/backups >> /var/log/novelist-backup.log 2>&1
```

Copy the dump off the machine, encrypted. [Backups and restores](operating.md#backups-and-restores).

## Put it behind HTTPS

The API speaks plain HTTP on loopback. Any TLS reverse proxy works; two points matter: forward the
`Authorization` header, and do **not** buffer the event stream. Standard configurations (these were not run
for this page):

=== "Caddy"

    ```text
    novelist.example.com {
        reverse_proxy 127.0.0.1:8000 {
            flush_interval -1
        }
    }
    ```

=== "nginx"

    ```nginx
    server {
        server_name novelist.example.com;
        # ... listen 443 ssl; certificates ...
        location / {
            proxy_pass http://127.0.0.1:8000;
            proxy_set_header Host $host;
            proxy_set_header X-Forwarded-For $remote_addr;
            proxy_buffering off;          # server-sent events
            proxy_read_timeout 3700s;     # a stream can last an hour
        }
    }
    ```

Rate limits count by token, or by the connecting address when there is none; behind a proxy that address is
the proxy's. See [Exposing the API](operating.md#exposing-the-api).
