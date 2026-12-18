# Novelist

Novelist is an open-source (Apache-2.0) system that writes **long novels with AI, in English and Bangla**.
It plans a story, writes it scene by scene, checks every scene against what the story has already
established, and keeps each fact and the passage that supports it in a database. A novel can therefore grow
past any model's context window without a dead character speaking again or a lost hand reappearing.

You host it yourself. You drive it from the **app** (web, Windows, macOS, Linux, Android, iOS), from the
**command line**, or from your own code through a **REST API**: all three are the same system.

!!! tip "In a hurry?"
    Run the stack with the published image, make a token, open the web app. About ten minutes:
    [Getting started](getting-started.md#path-a-containers-the-published-image).

## What it does

- **Writes a novel in stages.** *Setup* turns your brief into a story bible (characters, places, hard
  facts) and a chapter outline. *Generation* writes each scene, extracts the facts it established,
  validates them against canon, repairs what contradicts, and commits the scene. Chapters get summaries and,
  where needed, an editor pass. See [How it works](concepts/how-it-works.md).
- **Keeps canon.** Facts are stored as evidence-linked assertions with who knows them and when they hold, not
  left to a model's memory. A dead character stays dead; a lost hand stays lost; a secret stays secret until
  someone is told. See [The data model](concepts/data-model.md).
- **Survives crashes and spends within a limit.** Jobs run on a durable worker: kill it mid-scene and the job
  resumes without publishing twice. Every model call reserves its cost first, and a job or a whole novel can
  have a USD cap. See [Models and spend](guides/models.md).
- **Lets you steer and revise.** Edit the bible, outline and prose; after an edit canon follows it, later
  scenes that relied on the old text are marked stale and the editor proposes bounded repairs you approve;
  fork a **branch** to try another direction; pause at approval gates or **co-write** scene by scene;
  choose a model tier per role and per novel. See [Writing a novel](guides/writing-a-novel.md).
- **Exports.** Markdown, EPUB and DOCX, rendered by a job and kept for 24 hours.
- **An app on every platform.** Library, outline, a prose editor with revision history, live job view with
  approvals and budgets, the story bible, canon search, review of stale scenes, branches, exports, spend, and
  an owner's **Admin** area for tokens, providers, models and limits. English and Bangla, light and dark.
  See [The app](guides/app.md).
- **One contract for every client.** A REST API under `/v1` (OpenAPI 3.1, an interactive reference at
  `/docs`) and a command line with one command per operation. CI generates and compiles the Dart client and
  blocks breaking API changes. See [Using the REST API](guides/api.md).
- **Adult fiction, as an opt-in.** Off by default; when the operator turns it on, the owner consents per
  token and only models marked `uncensored` write it, behind a safety floor no setting turns off. See
  [Adult fiction](guides/adult-fiction.md).
- **Private by construction.** Prose and prompts never appear in logs, traces or error responses; a test fails
  if they do. Provider keys kept in the database are sealed with AES-256-GCM. See
  [Security](threat-model.md).

## Status

Novelist is in the **1.x** series (see [Downloads and releases](releases.md) for the current version). The `/v1` REST
contract is stable (CI blocks breaking changes) and the command line is meant to stay stable too. The pipeline, revision tools, exports, container stack, backups, web app and
the desktop and phone apps are built and tested. That is a statement about the interface and the
engineering, not about output quality: the pipeline has written complete three-chapter novels in English and
Bangla and one 26-chapter economy-tier run with real models ([Quality and cost](quality.md) has the
measurements and what they do not show).

What is **not** available is listed honestly on the [roadmap](roadmap.md): merging or deleting branches,
encrypted backups, an automated deploy to a remote server, and signed desktop or store releases of the app.
Each release page says [what to download](releases.md).

## Where to go next

| If you want to | Read |
|---|---|
| Try it in ten minutes | [Getting started](getting-started.md) |
| Choose between pip, the image, Compose and a source checkout | [Install](install.md) |
| Write a first novel and learn the day-to-day commands | [Writing a novel](guides/writing-a-novel.md) |
| Let Claude, Codex, Hermes or another LLM agent write a novel with Novelist's memory and checks | [Writing with an outside LLM agent](guides/external-agents.md) |
| Use the app on a desktop, phone or browser | [The app](guides/app.md) |
| Give other people access, pair a phone | [People, tokens and pairing](guides/access.md) |
| Build a client or script against the API | [Using the REST API](guides/api.md), [Cookbook](guides/cookbook.md) |
| Choose models, tiers and budgets | [Models and spend](guides/models.md) |
| Run it for other people, back it up, upgrade it | [Running Novelist](guides/operating.md) |
| Something is wrong | [Troubleshooting](guides/troubleshooting.md), [FAQ](faq.md) |
| Understand the design | [How it works](concepts/how-it-works.md), [Data model](concepts/data-model.md), [Architecture](architecture.md), [Decisions](adr/index.md) |
| Look something up | [Command line](reference/cli.md), [REST API](reference/api.md), [Configuration](reference/configuration.md), [Errors](reference/errors.md), [Events](reference/events.md), [Limits](reference/limits.md), [Roles](reference/roles.md), [Files](reference/files.md), [Glossary](concepts/glossary.md) |
| Download a release | [Downloads and releases](releases.md) |
| Contribute | [Development](development.md), [Contributing](project/contributing.md) |
