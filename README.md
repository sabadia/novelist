<div align="center">

# Novelist

**Write long, consistent novels with AI, in English and Bangla. Self-hosted, open source.**

[![CI](https://github.com/sabadia/novelist/actions/workflows/ci.yml/badge.svg)](https://github.com/sabadia/novelist/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/sabadia/novelist?label=release)](https://github.com/sabadia/novelist/releases/latest)
[![PyPI](https://img.shields.io/pypi/v/novelist.svg)](https://pypi.org/project/novelist/)
[![Container image](https://img.shields.io/badge/image-ghcr.io%2Fsabadia%2Fnovelist-blue)](https://github.com/sabadia/novelist/pkgs/container/novelist)
[![Python 3.12+](https://img.shields.io/badge/python-3.12%2B-blue.svg)](pyproject.toml)
[![License: Apache-2.0](https://img.shields.io/badge/license-Apache--2.0-blue.svg)](LICENSE)
[![Docs](https://img.shields.io/badge/docs-novelist.slog.cloud-informational.svg)](https://novelist.slog.cloud/)

[Documentation](https://novelist.slog.cloud/) ·
[Getting started](https://novelist.slog.cloud/getting-started/) ·
[Install](https://novelist.slog.cloud/install/) ·
[Downloads](https://github.com/sabadia/novelist/releases/latest) ·
[Changelog](CHANGELOG.md) ·
[Roadmap](https://novelist.slog.cloud/roadmap/)

</div>

---

Novelist plans a story, writes it scene by scene, checks every scene against what the story has already
established, and keeps each fact **and the passage that supports it** in a database. A novel can therefore grow
past any model's context window without a dead character speaking again or a lost hand reappearing.

You host it yourself and use it from an **app** (web, Windows, macOS, Linux, Android, iOS), a **command line**,
or your own code through a **REST API**. All three are the same system, so anything you can click you can script.
An outside LLM agent (Claude Code, Codex, Hermes, Grok and others) can also write a novel with it, through **MCP**, the
`novelist agent` commands or a skill, doing the work of Novelist's own agents itself. See
[Writing with an outside LLM agent](documentation/guides/external-agents.md).

## Contents

[Why](#why-novelist) · [Features](#features) · [How it works](#how-it-works) · [Get it](#get-it) ·
[Quick start](#quick-start) · [The apps](#the-apps) · [Models and cost](#models-cost-and-privacy) ·
[Documentation](#documentation) · [Status](#status) · [Layout](#repository-layout) ·
[Development](#development) · [Contributing, support and security](#contributing-support-and-security) · [License](#license)

## Why Novelist

A model has no memory between calls and a limited window. A novel of a few hundred pages does not fit, and a
model asked to "remember" will quietly contradict itself: a character who died speaks again, a hand lost in
chapter 3 is used in chapter 9. Novelist keeps the story's state **outside** the model, as evidence-linked facts
("Mara's right hand is lost, from scene 12, known to everyone, here is the sentence"), and shows each call only
what it needs. Every scene is checked against those facts before it is committed, and contradictions are
repaired.

It is built for **one owner and a few collaborators on a machine they control**: your manuscripts and your
provider keys stay with you.

## Features

**Writing**

- **Two languages, first class.** English and Bangla have their own prompts and script checks, and the app's interface is in both.
- **Setup and generation as jobs.** A story bible and chapter outline from a brief, then a scene loop: plan,
  build a context from canon, draft, extract facts, validate, repair (up to twice), commit. Chapter summaries
  follow, and an editor pass when a scene was committed with unresolved findings.
- **Steer it your way.** Fully automatic, **approval gates** after each scene or chapter, or **co-write**:
  it stops before each scene so you can direct it or write it yourself.
- **Edit anything.** Edit the bible, outline and prose; canon follows your edit, later scenes that relied on the
  old text are marked **stale**, and the editor proposes bounded **repairs** you approve.
- **Branches.** Fork the manuscript at any scene to see what if, without touching the original.
- **Export** to Markdown, EPUB and DOCX.

**Control**

- **Spend you control.** Every model call reserves its cost first. A job or a whole novel can have a USD cap;
  a job that reaches it **pauses** instead of overspending.
- **Bring your own models.** Anthropic, Google Gemini, any OpenAI-compatible endpoint (gateways included) and
  Ollama, with ordered fallbacks per tier and a model tier per role and per novel. Configure them in a file or
  in the app.
- **Durable.** Kill the worker mid-scene and the job resumes without publishing twice.

**Operation**

- **Access without accounts.** Tokens with owner, editor and viewer roles and per-novel grants; one-time
  **pairing codes** (shown with a QR code; the app cannot scan it yet, so you type the code) to sign a phone in.
- **Owner's Admin area.** Providers with keys sealed in the database (AES-256-GCM), saved model configuration,
  rate limits, worker status and an audit trail, in the app, the CLI and the API.
- **Backups with a tested restore**, a hardened Compose stack, a smoke test and a deploy script that rolls back.
- **Private by construction.** Prose and prompts never reach logs, traces, events or error responses, and a
  test fails if they do.
- **One contract.** A REST API under `/v1` (OpenAPI 3.1, interactive reference at `/docs`) and a command line
  with one command per operation. CI blocks breaking API changes and checks that the committed Dart client is the generated one.
- **Adult fiction as an opt-in.** Off by default; needs the operator's switch, the owner's consent per token,
  models marked `uncensored`, and a safety floor no setting turns off.
  [Read the guide](https://novelist.slog.cloud/guides/adult-fiction/) before turning it on.

## How it works

```mermaid
flowchart LR
  subgraph clients["Clients"]
    app["App: web, desktop, Android, iOS"]
    cli["novelist command line"]
    code["your scripts"]
  end
  subgraph server["Your server"]
    api["API<br/>novelist serve"]
    worker["Worker<br/>novelist worker"]
    db[("PostgreSQL + pgvector<br/>manuscript, canon, queue, ledger")]
  end
  models["Model providers"]
  app --> api
  cli --> api
  code --> api
  api --> db
  worker <--> db
  worker --> models
```

The **API never calls a model**; it validates, reads and writes the database and queues jobs. The **worker**
takes jobs from the queue, builds each scene's context within a token budget (the novel's rules, the canon for the
characters on stage, recalled passages, summaries, the end of the previous scene), calls the models, validates
the result against canon and commits it in one transaction. Both share only the database, so they can restart
independently. Read [How it works](https://novelist.slog.cloud/concepts/how-it-works/) and
[Architecture](https://novelist.slog.cloud/architecture/) for the detail and the reasons
([decision records](https://novelist.slog.cloud/adr/)).

## Get it

| You want | Do this |
|---|---|
| **To run the server** | The published image with Compose: [Install → Published image](https://novelist.slog.cloud/install/#published-image-with-compose) |
| **The command line** | `uv tool install novelist` (or `pipx install novelist`, `pip install novelist`) |
| **An app** | Download from the [latest release](https://github.com/sabadia/novelist/releases/latest), or open the web app your server serves at `/` |
| **To hack on it** | `git clone https://github.com/sabadia/novelist && cd novelist && uv sync` |

The server needs **PostgreSQL 18 with pgvector** (the `pgvector/pgvector:pg18` image has both) and a model
provider key (or a local Ollama model). [Install](https://novelist.slog.cloud/install/) compares every route.

### Downloads

Attached to each [release](https://github.com/sabadia/novelist/releases/latest). The app files (six files, five platforms) carry
`SHA256SUMS` and build attestations, and the image is attested in the registry
([how to verify](https://novelist.slog.cloud/releases/#verify-what-you-downloaded)); the web zip and the Python
package are not covered by them:

| Platform | File |
|---|---|
| Linux (x64) | `novelist-app-linux-x64-vX.Y.Z.tar.gz` |
| Windows (x64) | `novelist-app-windows-x64-vX.Y.Z.zip` |
| macOS | `novelist-app-macos-vX.Y.Z.dmg` or `.zip` |
| Android | `novelist-app-android-vX.Y.Z.apk` (signed) |
| iOS / iPadOS | `novelist-app-ios-unsigned-vX.Y.Z.ipa` (**unsigned**: sideload) |
| Web | Served by the API at `/`; `novelist-web.zip` to host it yourself |
| Server image | `ghcr.io/sabadia/novelist:latest` (`linux/amd64`, `linux/arm64`) |

The desktop and iOS apps are **not signed yet**, so your system will warn:
[how to open them](https://novelist.slog.cloud/releases/#opening-an-unsigned-app).

## Quick start

With containers (about five minutes). Save the Compose file and `.env` from
[Install](https://novelist.slog.cloud/install/#published-image-with-compose), then:

```sh
docker compose up -d                       # or: podman compose up -d
docker compose exec api novelist admin token create me --role owner    # prints a token once
```

Open <http://127.0.0.1:8000>, enter the address and the token, and set up a model under **Admin → Providers**
and **Models**. Then **New novel → Set up this novel → Write scenes**.

Or from the command line, with `uv`, PostgreSQL running and a models file or saved models:

```sh
uv tool install novelist
export NOVELIST_DATABASE_URL='postgresql+asyncpg://postgres:change-me@127.0.0.1:5432/novelist'
novelist db migrate
export NOVELIST_MODELS_FILE=models.toml           # a models file (copy models.example.toml), or save models in the app later
novelist admin token create me --role owner      # prints a token once
novelist serve &                                  # the API on 127.0.0.1:8000
novelist worker &                                 # runs the jobs
novelist login                                    # paste the token

NOVEL=$(novelist novel create --title "Tide" --language en)
JOB=$(novelist novel setup "$NOVEL" --brief "A ferry clerk finds the same crossing written twice." --budget 2 | head -1)
novelist job watch "$JOB"
JOB=$(novelist novel generate "$NOVEL" --budget 5 | head -1)
novelist job watch "$JOB"
novelist novel export "$NOVEL" --out tide.md
```

[Getting started](https://novelist.slog.cloud/getting-started/) explains each step, including how to start
PostgreSQL and choose models. No model yet? You can still try the manuscript, bible, revisions and exports by
writing scenes yourself: [Cookbook](https://novelist.slog.cloud/guides/cookbook/#write-by-hand-no-model-at-all).

## The apps

One Flutter app for every platform, in English and Bangla, light and dark, with an accent you can pick:

<p align="center">
  <img src="documentation/assets/screens/overview-light.png" alt="A novel's overview in the light theme: progress, chapters, scenes, words, scenes to review and spend" width="49%">
  <img src="documentation/assets/screens/library-dark.png" alt="The library in the dark theme" width="49%">
</p>
<p align="center">
  <img src="documentation/assets/screens/outline-light.png" alt="A novel's outline in the light theme" width="49%">
  <img src="documentation/assets/screens/admin-status-dark.png" alt="The owner's Admin status page in the dark theme" width="49%">
</p>

<sub>Rendered by the app's own tests from synthetic data (a novel called "The Lighthouse"), to show the look; not a
recording of a real server. From `app/`, `NOVELIST_SCREENSHOTS=../documentation/assets/screens flutter test test/screenshots_test.dart` remakes them (all screens, light and dark).</sub>


- **Library and novel overview** with progress, spend and what is running.
- **Outline** (chapters and scenes) and the **story bible** (characters, places, items, groups, rules, arcs,
  plot threads, foreshadowing).
- **Write** with revision history and a comparison when someone else changed the scene; **Read** with your
  reading settings.
- **Jobs**: live progress, approvals, budget pauses, cancel and resume; a history of every job.
- **Canon** search and corrections; **Review** of stale scenes and repair proposals; **Branches**; **Exports**.
- **Spend and models** per novel.
- **Admin** (owner): tokens and pairing, providers, models, limits, worker status, audit trail.
- **Keyboard** reachable on every main screen, a command palette (Ctrl or Cmd+K), screen-reader names, text up to 200%.

[The app guide](https://novelist.slog.cloud/guides/app/) describes every screen and what has not been verified.

## Models, cost and privacy

- **Nothing is hard-coded.** Roles (architect, outliner, planner, novelist, extractor, validator, editor,
  summarizer, and a reserved impact checker) use tiers you define. [Models and spend](https://novelist.slog.cloud/guides/models/).
- **Costs are visible and capped.** `novelist novel usage NOVEL` shows settled, in-flight and unresolved spend,
  words written and the cost per 1,000 words; `job usage JOB` shows the three spend states and the breakdown by role. They are list-price estimates from reported tokens, not
  invoices. In the recorded runs a three-chapter novel of 3,000 to 5,000 words cost between about USD 0.5 and
  USD 3.3 ([ADR 0010](documentation/adr/0010-generation-pipeline.md)); always set a cap.
- **Your text goes only to the providers you configure.** Nothing is sent anywhere else unless you configure it (the worker can export metadata-only traces to Logfire if you give it a token). A local Ollama model keeps
  everything on your machine. [Security](https://novelist.slog.cloud/threat-model/).

## Documentation

Everything is at **<https://novelist.slog.cloud/>**; the sources are in [`documentation/`](documentation/) and
the command-line, REST, configuration and limits references are generated from the code.

| | |
|---|---|
| **Start** | [Getting started](https://novelist.slog.cloud/getting-started/) · [Install](https://novelist.slog.cloud/install/) · [FAQ](https://novelist.slog.cloud/faq/) |
| **Use** | [Writing a novel](https://novelist.slog.cloud/guides/writing-a-novel/) · [The app](https://novelist.slog.cloud/guides/app/) · [Models and spend](https://novelist.slog.cloud/guides/models/) · [Cookbook](https://novelist.slog.cloud/guides/cookbook/) |
| **Run** | [Running Novelist](https://novelist.slog.cloud/guides/operating/) · [People, tokens and pairing](https://novelist.slog.cloud/guides/access/) · [Troubleshooting](https://novelist.slog.cloud/guides/troubleshooting/) · [Downloads and releases](https://novelist.slog.cloud/releases/) |
| **Build on it** | [REST API guide](https://novelist.slog.cloud/guides/api/) · [CLI](https://novelist.slog.cloud/reference/cli/) · [REST reference](https://novelist.slog.cloud/reference/api/) · [Events](https://novelist.slog.cloud/reference/events/) · [Errors](https://novelist.slog.cloud/reference/errors/) |
| **Understand** | [How it works](https://novelist.slog.cloud/concepts/how-it-works/) · [Data model](https://novelist.slog.cloud/concepts/data-model/) · [Architecture](https://novelist.slog.cloud/architecture/) · [Decisions](https://novelist.slog.cloud/adr/) · [Quality and cost](https://novelist.slog.cloud/quality/) |

## Status

Novelist is in the **1.x** series. The `/v1` REST contract is **stable** (CI blocks breaking changes) and the command
line is meant to stay stable too. The pipeline, revision tools, exports, container stack, backups, web app and the desktop
and phone apps are built and tested. That is a statement about the interface and the engineering, **not about
output quality**: the pipeline has written complete three-chapter novels in English and Bangla and one
26-chapter economy-tier run with real models. What has been measured about quality, and what has not, is on
[Quality and cost](https://novelist.slog.cloud/quality/).

**Not available yet:** merging or deleting branches, inserting or removing chapters and scenes in the middle,
encrypted backups, an automated deploy to a remote server, signed desktop and store releases of the app, and a
person's pass with a screen reader or a native Bangla reader over the app. The [roadmap](https://novelist.slog.cloud/roadmap/)
lists known limits and what is next; the [changelog](CHANGELOG.md) lists what shipped.

## Repository layout

```text
src/novelist/      the Python package: api, cli, adapters, workflows, agents, memory, application, domain
tests/             unit and integration tests (integration needs PostgreSQL)
app/               the Flutter app, its tests, and the generated Dart client in app/packages/novelist_client
documentation/     the docs site's sources and the decision records
scripts/           docs build, OpenAPI export and compatibility check, client generation, the app's e2e run
openapi/           the committed OpenAPI contract
clients/dart/      the pinned generator for the Dart client
deploy/            deploy, backup, restore and smoke-test scripts; the Logfire dashboard
evaluation/        the harness that compares ways of writing a scene and prepares blinded human review
compose.yaml       the container stack; Dockerfile builds the image
models.example.toml  a documented model configuration to copy
```

Each folder has its own README.

## Development

```sh
uv sync
uv run ruff format --check . && uv run ruff check .
uv run ty check
uv run lint-imports      # the layers import only downward
uv run pytest            # integration tests start a throwaway PostgreSQL via podman or docker
cd app && flutter analyze && flutter test      # the app (Flutter 3.50.3)
```

CI runs the same, plus the contract and compatibility checks, the generated client, builds of the app for every
platform, and an end-to-end run of the app against a real API and worker. [Development](https://novelist.slog.cloud/development/)
explains the layering rules, the contracts and how a release is made.

## Contributing, support and security

- **Contribute:** read [CONTRIBUTING.md](CONTRIBUTING.md). Open or pick an issue, branch, and send a pull request
  with a [Conventional Commit](https://www.conventionalcommits.org/) title. Be kind: [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md).
- **Ask or report a bug:** [SUPPORT.md](SUPPORT.md) says where. Open an [issue](https://github.com/sabadia/novelist/issues)
  with the version, what you did and the request id; never paste a token, a key or manuscript text.
- **Report a vulnerability** privately through the repository's **Security** tab: [SECURITY.md](SECURITY.md).

## License

[Apache-2.0](LICENSE). Novelist stands on FastAPI, Pydantic AI, DBOS, PostgreSQL with pgvector, Flutter,
shadcn_ui and many other open-source projects; thank you to their authors.
