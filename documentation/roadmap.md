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

## Planned

| Milestone | Planned |
|---|---|
| M7 Production 1.0 | Done so far: a Compose stack, rate limits and scanning, a release workflow, backups with a tested restore, a local deploy script, a Logfire dashboard. Left: the first release itself |

## Known limits today

- **No release has been published.** There is a Dockerfile and a Compose stack you build yourself. The
  release workflow exists: its release-please job runs on every push to `main`, but the publishing jobs
  (wheel, GHCR image with SBOM and provenance, optional PyPI) have not run because no release has been cut.
  The release-please job cannot open its pull request until the repository setting "Allow GitHub Actions
  to create and approve pull requests" is on. There is no automated deploy to a remote
  server; `deploy/deploy.sh` deploys on the machine that runs it.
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
- **Plot threads do not yet influence generation.** They are stored and searchable, but only
  foreshadowing is shown to the writer ([#181](https://github.com/sabadia/novelist/issues/181)).
- **Branches cannot be merged or deleted.** A fork shares revisions with its parent, and revisions are
  append-only, so deleting a branch would need a garbage-collection step that is not built. Regeneration on
  a branch is a new job; it is not a DBOS `fork_workflow` of an earlier run, because a job's lease and
  spend ledger belong to the job.
- **Events are polled** from the database about once a second, not pushed.
- **A single worker** is the supported setup.
