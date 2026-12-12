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
- **Lets you steer.** Edit the bible, outline and prose; plant foreshadowing the writer is shown until
  it pays off; pause at approval gates; choose a model tier per role and per novel.
- **One contract for every client.** A REST API under `/v1` (OpenAPI 3.1, an interactive reference at
  `/docs`) and a command line with one command per operation, built for a future Flutter app. CI
  generates and compiles the Dart client.
- **Private by construction.** Prose and prompts never appear in logs, traces or error responses; a
  test fails if they do. See [Security](threat-model.md).

## Status

Novelist is **pre-1.0**. The pipeline, the API and the command line are built and tested, and the
pipeline has written complete three-chapter novels in English and Bangla with real models
([ADR 0010](adr/0010-generation-pipeline.md) has the runs and their costs). The quality of the prose
has been rated by hand on early runs only; automated quality evaluation is not built.

Not available yet: a container image or a package on PyPI (you run it from a clone), repair proposals for the scenes an edit
affects, branches, EPUB or DOCX export, and backups tooling. The [roadmap](roadmap.md) lists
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
