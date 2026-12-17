# Frequently asked questions

## The basics

**What is Novelist?** A self-hosted system that plans and writes long novels with AI in English and Bangla,
keeping the story's facts in a database so it stays consistent. You use it from an app, a command line or an
API. [Overview](index.md).

**Is it free?** The software is free (Apache-2.0). Hosted models are not: you pay your provider for what the
models read and write. Novelist meters every call and enforces a USD cap you set. A local model through
Ollama costs nothing per token.

**Is there a hosted version?** No. You run it yourself, on a laptop, a home server or a VPS.

**Which languages?** Novels in **English** and **Bangla**. The app's interface is in the same two. Other
languages are not supported: the prompts and script checks are written per language, and search has been verified for these two only.

**Which models?** Anthropic, Google Gemini, any OpenAI-compatible endpoint (including gateways and many hosted
or local servers) and Ollama. You choose per tier and per role; nothing is hard-coded.
[Models and spend](guides/models.md).

**Can I use it without any AI model?** Yes, as a versioned manuscript store with revisions, a story bible,
canon, branches and exports: you write the scenes yourself. [Cookbook](guides/cookbook.md#write-by-hand-no-model-at-all).
Generation, extraction and validation need models.

## Writing

**How good is the prose?** It depends on the models you choose. The pipeline has written complete
three-chapter novels in both languages and one 26-chapter run with real models; quality was rated by hand on
early runs and an LLM judge agrees with humans only 38% of the time, so nothing scores quality
automatically. Read [Quality and cost](quality.md) for what was measured and what was not.

**How does it stop a dead character from talking?** Every fact is stored with when it holds and who knows it;
each scene is checked against them before it is committed, and contradictions are repaired. [How it works](concepts/how-it-works.md).

**Can it check everything?** No. Deterministic checks catch dead or absent characters, contradicted injuries,
leaked secrets and conflicting facts; a model-based check reads the canon about the characters on stage. A
scene that still has problems after two repairs is committed with its *unresolved* count, and the chapter's
editor pass revises it. Stale detection finds the later scenes an edit affects by facts and names; a scene
that depends on an edit without either is missed.

**How long and how expensive is a novel?** In the recorded runs, three chapters (3,000 to 5,000 words) cost
between about USD 0.5 and USD 3.3 depending on the language, the models and how often scenes needed repair;
the 26-chapter economy-tier run is in [Quality and cost](quality.md#a-long-run-on-the-economy-tier). Prices change, so
treat these as orders of magnitude, and always set `--budget`.

**Can I edit what it wrote?** Yes: in the app's editor or with `novelist text write`. Each save is a new
revision; run `scene revise` (the app does this when you ask) so canon follows your edit, then repair the
scenes it marks stale if you wish. [Writing a novel](guides/writing-a-novel.md).

**Can I import an existing manuscript?** There is no importer. You can create chapters and scenes and write
or paste each scene's text (app, command line or API), then `scene revise` to build canon from it.

**Can I reorder or delete chapters and scenes?** Not yet: they are only appended, because canon is anchored to
scene numbers. Branches let you explore another direction. [Roadmap](roadmap.md).

**What is a branch for?** Trying another direction from a scene without touching the original.
[Branches](guides/writing-a-novel.md#branches-what-if-the-story-went-another-way).

**What formats can I export?** Markdown, EPUB 3 and DOCX, kept for 24 hours.

## Privacy and safety

**What leaves my machine?** The prompts for your novel, including your text, go to the model providers you
configure and nowhere else. Logs, traces, events and errors carry identifiers and counts, never prose; a test
enforces it. Only the worker can send traces, and only if you set a Logfire token.
[Security](threat-model.md).

**Where are my provider keys?** In environment variables a models file names, or sealed with AES-256-GCM in
the database (`NOVELIST_SECRET_KEY`). They are write-only: no API response, log or audit entry carries one.

**Does it phone home?** No telemetry. The `/docs` page loads one pinned script from a CDN (set
`NOVELIST_DOCS_JS_URL` to host it yourself); the web app bundles its fonts.

**Who owns the output?** Ask a lawyer. Novelist does not claim anything; your rights depend on the law where
you live and on your model providers' terms.

**Is adult fiction supported?** As an opt-in with safeguards, off by default: the operator turns it on, the
owner consents per token, and only models marked `uncensored` write it, behind a safety floor no setting
turns off. [Adult fiction](guides/adult-fiction.md).

## Running it

**What do I need?** PostgreSQL 18 with `pgvector`, and either Docker/Podman or Python 3.12+. [Install](install.md).

**Can I run it on a Raspberry Pi?** The image is published for `arm64`. The models are remote (or local if the
hardware can serve one), so the server's own load is small, but PostgreSQL with pgvector must run there too.
This has not been tested on one.

**Can several people use one server?** Yes: tokens with roles and per-novel grants.
[People, tokens and pairing](guides/access.md). A single worker is the supported setup; a novel runs one job
at a time.

**Can I expose it to the internet?** Behind a TLS reverse proxy, with tokens, and with the rate limits on. The
API itself speaks plain HTTP. [Exposing the API](guides/operating.md#exposing-the-api).

**How do I back it up?** `deploy/backup.sh`; restore with `deploy/restore.sh` into an empty database. Backups
are plain dumps: encrypt copies. [Backups and restores](guides/operating.md#backups-and-restores).

**How do I upgrade?** [Downloads and releases → Upgrading](releases.md#upgrading).

**Why PostgreSQL and a separate worker?** One database holds the manuscript, canon, vectors, search, the job
queue and the durable workflow state, so there is one thing to back up and a crash resumes a job without
publishing twice. [Architecture](architecture.md).

## The app

**Which platforms?** Web, Windows, macOS, Linux, Android and iOS. [Downloads](releases.md).

**Why does my OS warn about the app?** The desktop and iOS apps are not signed yet (it needs paid developer
accounts). [Opening an unsigned app](releases.md#opening-an-unsigned-app).

**Does it work offline?** No: it is a client of your server.

**Can I use it on my phone with my home server?** Yes, if the phone can reach the server (same network, VPN or
a TLS proxy). Pair it with a code instead of typing a token. [Pairing](guides/access.md#pairing-a-phone-or-another-computer).

**Is it accessible?** Controls are named for screen readers, text scales to 200%, targets meet WCAG 2.2 AA's
24 px, contrast is held to 4.5:1, and everything is reachable from the keyboard. A screen-reader pass by a
person, the tab order and the Bangla wording by a native reader have not been done yet.
[The app](guides/app.md#what-is-not-verified).

## Contributing and support

**How do I report a bug or ask a question?** [Support](project/support.md). Security problems go through
[private reporting](project/security.md).

**How do I contribute?** [Contributing](project/contributing.md) and [Development](development.md).
