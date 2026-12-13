# Novelist

Novelist is an open-source (Apache-2.0) backend that writes long novels with AI, in **English and
Bangla**. It plans a story, writes it scene by scene, checks each scene against what the story has
already established, and keeps every fact and its supporting passage in a database, so a novel can grow
past any model's context window without contradicting itself. You run it yourself and drive it through
a REST API or an equivalent command line.

## What it does

- **Writes a novel in stages.** *Setup* turns your brief into a story bible (characters, places, hard
  facts) and a chapter outline. *Generation* writes each scene, then extracts the facts it established,
  validates them against canon, repairs what contradicts, and commits the scene. Chapters get
  summaries and, where needed, an editor pass.
  See [How it works](concepts/how-it-works.md).
- **Keeps canon.** Facts are stored as evidence-linked assertions with who knows them and when they
  hold, not left to a model's memory. A dead character stays dead; a lost hand stays lost; a secret
  stays secret until someone is told.
- **Survives crashes and spends within a limit.** Jobs run on a durable worker: kill it mid-scene and
  the job resumes without publishing twice. Every model call reserves its cost first, and a job or a
  whole novel can have a USD cap.
- **Lets you steer, and revise.** Edit the bible, outline and prose; after an edit, canon follows it,
  later scenes that relied on the old text are marked stale and the editor proposes bounded repairs you
  approve; fork a branch to try another direction; pause at approval gates or co-write scene by scene;
  choose a model tier per role and per novel.
- **Exports.** Markdown, EPUB and DOCX, rendered by a job and kept for 24 hours.
- **One contract for every client.** A REST API under `/v1` (OpenAPI 3.1, an interactive reference at
  `/docs`) and a command line with one command per operation, built for a future Flutter app. CI
  generates and compiles the Dart client.
- **Private by construction.** Prose and prompts never appear in logs, traces or error responses; a
  test fails if they do. See [Security](threat-model.md).

## Status

Novelist is at **version 1.0**: the `/v1` REST contract and the command line are stable (CI blocks
breaking changes), and the pipeline, revision tools, exports, container stack and backups are built and
tested. That is a statement about the interface, not about output quality. The pipeline has written complete
three-chapter novels in English and Bangla and one 26-chapter economy-tier run with real models
([ADR 0010](adr/0010-generation-pipeline.md) and [Quality and cost](quality.md) have the runs and costs). The quality of the prose
has been rated by hand on early runs; [Quality and cost](quality.md) reports what has been measured since
(continuity traps, impact analysis, an LLM judge) and what those numbers do not show.

Not available: PyPI publishing (the image is on GHCR), merging or
deleting branches, encrypted backups, and a deploy to a remote server. The [roadmap](roadmap.md) lists
what is planned and what is known to be missing.

## Where to go next

| If you want to | Read |
|---|---|
| Run it and write a first novel | [Getting started](getting-started.md) |
| Learn the day-to-day commands | [Writing a novel](guides/writing-a-novel.md) |
| Build a client or script against the API | [Using the REST API](guides/api.md) |
| Choose models, tiers and budgets | [Models and spend](guides/models.md) |
| Run it for other people | [Running Novelist](guides/operating.md) |
| Understand the design | [How it works](concepts/how-it-works.md), [Architecture](architecture.md), [decisions](adr/index.md) |
| Look something up | [Command line](reference/cli.md), [REST API](reference/api.md), [configuration](reference/configuration.md), [errors](reference/errors.md) |
| Contribute | [Development](development.md) |
