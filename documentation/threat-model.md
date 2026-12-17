# Security and threat model

Scope: a **self-hosted** deployment for one owner and a few collaborators. The service holds private
manuscripts and your model providers' API keys. This page says what the design defends against, what
is built and tested today, and what is not. To report a vulnerability, see
[SECURITY.md](https://github.com/sabadia/novelist/blob/main/SECURITY.md); do not open a public issue.

## What is built

| Threat | Defence | Evidence |
|---|---|---|
| Stolen token | A token is 256 random bits; only its SHA-256 digest is stored. Tokens can expire and be revoked, and revocation applies at once, including to open event streams. An unknown, revoked or expired token gets the same `401`. | Integration tests for every token state and for revocation ending a live stream |
| Reading or changing someone else's novel | Every route checks the caller's role on the specific novel. A novel the token was not granted is `404`, so its existence is not revealed. A grant never lifts a token above its own role. | A per-route authorisation matrix over every novel route; each check was confirmed by temporarily removing it and watching tests fail |
| Credentials in files or logs | Model keys are read from environment variables named in the models file, never stored in it. A key given to the admin API is kept in the database only sealed with AES-256-GCM under `NOVELIST_SECRET_KEY`, bound to its row, and is never returned, logged or written to the audit trail (a response says only that a key exists and its last four characters). The client keeps its token in a file only the user can read, refuses a file others can read, and has no command-line argument for a token or a key. | Tests for each, mutation-checked |
| A copy of the database | A dump of the database alone holds no usable provider key: the keys are sealed and the secret key lives outside it. Keep the two apart, back both up, and note that losing the secret key loses the stored keys (they must be entered again). | Tests (sealed, wrong key, moved row) |
| Manuscript or prompt exposure | Logs, traces, job events and error responses carry identifiers, counts and durations, never prose, prompts, model output, SQL text or request values. A validation error names the field, not the value; an unexpected error says nothing about its cause. | A test plants prose in a whole run and searches every exported span; response tests send canary text and look for it; each was confirmed the same way |
| Malformed or hostile requests | Ids must be UUIDs, text may not contain NUL, sizes are bounded, `If-Match` values are bounded, the job backend is not touched until a request is valid. | Schemathesis sends generated valid and invalid requests to a real server and fails on any server error, undocumented status or response outside the document |
| Hidden instructions in text | Role agents are given no tools: they can only return a typed result. Output is parsed against a schema, drafts pass a draft guard, and an extracted claim is dropped unless its quote is found in the text and it names a known entity. | A hostile-input suite (`tests/test_prompt_injection.py`): every role has no tool; a claim that obeys an injected instruction (an unknown entity, a quote that is not in the scene, a stranger in `known_to`) is dropped; everything accepted is marked as read from prose with its evidence, never as author canon. Whether a *model* resists an injection in practice is not measured |
| Duplicate spend or conflicting publication | Spend is reserved before each call; a job's worker holds a fenced lease, so a late commit from an older holder is refused; a replayed step does not run twice; a job start with an `Idempotency-Key` creates one job. | A suite that kills real worker processes at each stage and compares with an undisturbed run |
| Password-guessing and floods | A request budget per caller (a digest of the token, or the address without one; 600 a minute by default) and a lock-out of an address after 30 failed sign-ins in a minute, both answered `429` with `Retry-After`. `/healthz` and `/readyz` are not counted. Counters live in the API process's memory | `tests/test_ratelimit.py`; the token itself is never kept in a counter. With more than one API process each counts alone |
| Exposure of the API | It binds to loopback by default; exposing it is an explicit choice (`--host`). | A settings test |
| Explicit novels reaching a person or a model they should not | A server switch (off by default) and the owner's consent per token. A token without consent gets `404` for an explicit novel and every job on one, whatever it was granted. An explicit novel runs only on models the operator marked `uncensored`, never falls back to an unmarked one, and its job is refused with `409` before it starts if none exists. See [Adult fiction](guides/adult-fiction.md) | Integration tests over HTTP (list, read, jobs, streams, withdrawal at once, pairing); the routing and consent checks were each mutation-checked by the author when written (removed once to see a test fail; not recorded in the repository) |
| Prohibited content in an explicit novel | A floor no setting turns off: no character under the minimum age (never below 18) or with a vague age, no real identifiable person, no sex with an animal. Deterministic English and Bangla checks, then an optional classifier model; a configured classifier that cannot answer fails closed. Errors and logs carry codes, never text | Tests for each check and for the gate in setup, the scene loop and repair proposals; each was mutation-checked by the author when written. The classifier has been run only against a mock transport in tests |

## What is not built

- **Proof that the adult-fiction floor holds against a live model.** Its word lists are blunt on
  purpose and are the first layer; the classifier is a prompt to a chat model and can be wrong or
  fooled; and text a person writes is not checked. See
  [Adult fiction](guides/adult-fiction.md#what-is-not-verified).

- **Transport security.** The API speaks plain HTTP. For remote use, run it behind a TLS reverse proxy.
- **CORS and an HTTP request-size limit** (field sizes are bounded; a reverse proxy should cap bodies).
- **Tracing of the API process.** The worker exports traces when Logfire is configured; the API does not.
- **Encrypted backups and point-in-time recovery** (backups are plain dumps; see
  [Running Novelist](guides/operating.md)).
- **Audit log** of who changed what.
- **An independent security review.** This page is the maintainers' own review of the design; CodeQL
  (Python and GitHub Actions, weekly and on every pull request), Dependabot alerts and security updates,
  secret scanning with push protection are on, but no outside review or penetration test has been done.
- **Scalar's script** on `/docs` is loaded from a CDN, pinned; see
  [Running Novelist](guides/operating.md#the-api-reference-page).

## What you are trusting

The model providers you configure receive the prompts for your novel, including your text. Choose them
accordingly; `ollama` keeps everything on your machine. For an explicit novel, the providers behind the models you mark `uncensored` receive that text: read
their terms first. Your private genre pack, if you use one, lives in a directory you must keep out of
version control. Anyone with shell access to the server can make
an owner token (`novelist admin token create`) and read the database.
