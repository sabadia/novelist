# Contributing

Thanks for helping. Novelist is pre-1.0; the [roadmap](https://novelist.slog.cloud/roadmap/) and the
[project board](https://github.com/users/sabadia/projects/7) show what is planned. The
[development guide](https://novelist.slog.cloud/development/) covers the checks, CI and the API and
CLI contracts in more detail.

## Workflow

1. Open or pick an issue first. One issue, one branch, one pull request.
2. Branch from `main`: `feat/...`, `fix/...`, `chore/...`, `docs/...`, `ci/...`.
3. Use a [Conventional Commit](https://www.conventionalcommits.org/) title for the pull request
   (`feat(api): add job events`). It becomes the squash-merge commit and drives release notes.
   Allowed types: feat, fix, docs, style, refactor, perf, test, build, ci, chore, eval, revert.
4. Run the checks below. CI runs the same commands.
5. Pull requests are squash-merged once CI is green. The branch is deleted when the pull request
   merges (the repository does it); delete your local copy with `git branch -D <branch>` after
   `git pull`, because a squash merge leaves it looking unmerged.
6. For a change of 30 lines or more, record why it exists with Intentline
   before you commit: `intentline capture --goal "..." --falsifier "..." --file <path>`, then
   `intentline link <id>`. The installed `prepare-commit-msg` hook adds an `Intentline-Id` trailer
   to your next commit, and the record under `.intentline/records/` goes in the same pull request.
   Records stay drafts; a maintainer affirms them. When merging, keep the trailer in the squash
   message. `intentline why <file>` then explains the change.

## Local checks

Requires Python 3.12+ and [uv](https://docs.astral.sh/uv/).

```sh
uv sync
uv run ruff format --check . && uv run ruff check .
uv run ty check
uv run lint-imports
uv run pytest
```

Tests marked `integration` need PostgreSQL 18 with pgvector. If `podman` or `docker` is installed,
`pytest` starts a throwaway container (`pgvector/pgvector:pg18`, about 520 MB to pull the first time)
and removes it afterwards. To use your own empty, disposable database instead, set
`NOVELIST_TEST_DATABASE_URL=postgresql+asyncpg://user:password@host:5432/dbname`; the tests empty
its tables. With neither available, those tests are skipped.

## Design rules that CI enforces or reviewers will ask about

- Layers import downward only (`api | cli` → `adapters` → `workflows` → `agents | memory` →
  `application` → `domain`).
- Manuscript text, prompts and model output must never appear in logs, traces or error messages.
  Use identifiers and counts.
- Tests use synthetic fixtures. Do not commit real manuscripts, secrets, or generated artifacts.
- Documentation must be true of the code. Reference pages are generated, not hand-copied.

## Reporting security problems

See [SECURITY.md](SECURITY.md). Do not open a public issue for a vulnerability.
