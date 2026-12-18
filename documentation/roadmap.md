# Roadmap and known limits

Work is tracked in the [Novelist Backend project](https://github.com/users/sabadia/projects/7) and its
milestones. This page says where things stand; the issues are the source of truth for what is next.

## Done

| Milestone | What it delivered |
|---|---|
| M0 Foundation | Layered code base enforced by import-linter, CI, this site, the decision records |
| M1 Narrative memory | The database schema, evidence-linked canon, continuity validators, hybrid recall, the context builder |
| M2 LLM layer | Role and tier routing with fallback, English and Bangla role instructions, the spend ledger, prompt caching, metadata-only telemetry |
| M3 Generation pipeline | Durable setup and scene loop, the fenced commit, approval gates and budgets; complete three-chapter novels in English and Bangla with real models |
| M4 API and CLI parity | The REST API, bearer tokens and roles, the command line as a client, the OpenAPI contract gates and generated Dart client check |
| M5 Revision | Editing prose and canon as new revisions with re-extraction, impact analysis and stale marking, repair proposals and approval, branches, gated and co-write generation, Markdown, EPUB and DOCX export |
| M6 Quality and cost | Evaluations in English and Bangla (continuity traps, impact analysis, an LLM judge against human reviews, a polish-pass measurement) and an economy-tier long run (26 chapters, not the 60 planned); see [Quality and cost](quality.md) |
| M7 Production 1.0 | A Compose stack, rate limits and scanning, a release workflow, backups with a tested restore, a local deploy script, a Logfire dashboard, the 1.0.0 release |
| A0 Adult fiction (backend) | The opt-in explicit-fiction mode: a server switch, per-token consent, uncensored model routing, the safety floor and genre packs ([ADR 0012](adr/0012-adult-fiction.md)) |
| F0 to F7 The app | One Flutter app for web, desktop and phones: the library, outline, editor with revisions, live jobs with approvals and budgets, bible, canon, review, branches, exports, spend; pairing; the owner's Admin area (providers with sealed keys, saved model configuration, limits, audit); English and Bangla; accessibility and layout sweeps; a real-server end-to-end test in CI |
| A1 Adult fiction (app) | Content settings, heat, the consent flow and the 18+ confirmation in the app |
| F8 App release | Release builds for every platform with checksums and attestations, a signed Android APK, the web app inside the image, the app guide with an independent fact-check; first shipped in 1.3.0 |
| X1 External agents | An outside LLM agent does the roles of Novelist's own agents itself, with its memory and checks: agent tokens that cannot start the internal agents, the agent workspace API and `novelist agent` commands, an MCP server (`novelist mcp` and `/mcp`), a skill, a Claude Code plugin and the safety classifier for explicit novels, an OAuth sign-in for claude.ai and ChatGPT, and setup for Claude Code, Codex, Hermes and Grok ([ADR 0013](adr/0013-external-agents.md)) |
| Packaging | The package is on PyPI and the image on GHCR with SBOM and provenance, published by the release workflow; releases are cut from a release-please pull request |

## In progress and next

| Area | What is left |
|---|---|
| App quality | A screen-reader pass and a person judging the tab order; Bangla wording reviewed by a native reader; measured performance on a 300-chapter novel; the Android 48 px target size (buttons meet WCAG 2.2 AA's 24 px) |
| Adult fiction | A live red-team of the safety floor against a model, a review page for the generated scenes, tuning the register check against real output (issue #326) |
| Providers | A test request to a provider (opt-in, with its cost shown first), and a paired comparison of a Gemini tier (needs a paid Google key) |
| Outside agents | Codex and Grok Build run live; claude.ai and ChatGPT connected for real (the OAuth sign-in is built and tested against the SDK's client, not yet against them); a run against a real hosted embedding model |
| Signed apps | Developer ID and notarisation for macOS, a Windows code-signing certificate, TestFlight and the Play Store: these need paid accounts |

## Known limits today

- **No automated deploy to a remote server.** `deploy/deploy.sh` deploys on the machine that runs it; for a remote host, run it there.
- **The desktop and iOS apps are unsigned**, so the operating system warns; the iOS app cannot be installed from the App Store or TestFlight yet. See [Downloads](releases.md#opening-an-unsigned-app).
- **No point-in-time recovery or encrypted backups.** Backups are plain logical dumps; see
  [Running Novelist](guides/operating.md#backups-and-restores).
- **Stale detection uses facts and names.** `scene revise` marks the later scenes that relied on the old
  text (`impact list`); a scene that depends on an edit without naming the entity or having a fact about
  it is missed. Repairs are proposed one scene at a time and are not re-checked against the scenes after.
- **Chapters and scenes can only be appended.** Nothing can be inserted or removed in the middle.
- **One job per novel at a time**, and chapters and scenes cannot be added while a job works on the novel
  (editing a brief or an outline is allowed).
- **Exports are stored in the database for 24 hours**, not on disk or object storage, and EPUB and DOCX
  have not been validated with `epubcheck`, Word or an e-reader.
- **Output quality is judged by people and by an LLM judge that agrees with them only 38% of the time**
  ([Quality and cost](quality.md)); nothing scores quality inside the pipeline or in CI. Cost
  per 1,000 words depends heavily on the models you choose ([ADR 0010](adr/0010-generation-pipeline.md)
  lists real runs).
- **Two kinds of reservation cannot be released through the API**: a spend reservation left by a killed
  worker stays counted against the cap (reported as *unresolved*), and a job cannot be paused on request
  (only by a budget or an approval gate).
- **Plot threads reach the writer but not the validators.** An open thread is shown to the writer of each
  scene; the continuity validators do not check against threads, because a thread is intent, not a fact the
  story has established, and checking it would raise false alarms.
- **Branches cannot be merged or deleted.** A fork shares revisions with its parent, and revisions are
  append-only, so deleting a branch would need a garbage-collection step that is not built. Regeneration on
  a branch is a new job; it is not a DBOS `fork_workflow` of an earlier run, because a job's lease and
  spend ledger belong to the job.
- **Events are polled** from the database about once a second, not pushed.
- **A single worker** is the supported setup.
