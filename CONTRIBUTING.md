# Contributing

Thank you for helping. Novelist is a small, careful project: every change is small enough to review, tested, and
described. By taking part you agree to the [code of conduct](CODE_OF_CONDUCT.md), and your contributions are
licensed under the project's [Apache-2.0](LICENSE) license.

The [roadmap](https://novelist.slog.cloud/roadmap/) shows what is planned and what is known to be missing, and
the [development guide](https://novelist.slog.cloud/development/) covers the checks, CI and the API and CLI
contracts in more depth.

## Ways to help

- **Try it and tell us.** Install it, write a chapter, and report what confused you or broke:
  [SUPPORT.md](SUPPORT.md) says how.
- **Improve the docs.** Anything unclear, wrong or missing. Docs must be true of the code, so say where you
  checked.
- **Fix a bug or build a feature.** Pick an issue (the `priority:p1` ones first), or
  open one to discuss yours before you write a lot of code.
- **Review.** Reading a pull request and saying what you could not follow is a real contribution.
- **Translate or review wording.** The app is in English and Bangla (`app/lib/l10n/*.arb`); a native reader's
  review of the Bangla is wanted.

## Workflow

1. Open or pick an issue first. **One issue, one branch, one pull request.**
2. Branch from `main`: `feat/...`, `fix/...`, `chore/...`, `docs/...`, `ci/...`, `test/...`.
3. Use a [Conventional Commit](https://www.conventionalcommits.org/) title for the pull request
   (`feat(api): add job events`). It becomes the squash-merge commit and drives the version and release notes.
   Allowed types: feat, fix, docs, style, refactor, perf, test, build, ci, chore, eval, revert. A breaking API
   change also needs the `breaking-change` label.
4. Run the checks below. CI runs the same commands.
5. Fill in the pull request template: what changed, **what you verified**, and **what you did not**. Say it plainly
   when something was only built, not run.
6. Pull requests are squash-merged once CI is green. The branch is deleted when the pull request merges (the
   repository does it); delete your local copy with `git branch -D <branch>` after `git pull`, because a squash
   merge leaves it looking unmerged.
7. For a change of 30 lines or more, record why it exists with Intentline before you commit:
   `intentline capture --goal "..." --falsifier "..." --file <path>`, then `intentline link <id>`. With the hook installed (`intentline install-hooks`), the
   `prepare-commit-msg` hook adds an `Intentline-Id` trailer to your next commit, and the record under
   `.intentline/records/` goes in the same pull request. Records stay drafts; a maintainer affirms them.

## Local checks

### The server (Python 3.12+, [uv](https://docs.astral.sh/uv/))

```sh
uv sync
uv run ruff format --check . && uv run ruff check .
uv run ty check
uv run lint-imports
uv run pytest
```

Tests marked `integration` need PostgreSQL 18 with pgvector. If `podman` or `docker` is installed, `pytest`
starts a throwaway container (`pgvector/pgvector:pg18`, about 520 MB to pull the first time) and removes it
afterwards. To use your own empty, disposable database instead, set
`NOVELIST_TEST_DATABASE_URL=postgresql+asyncpg://user:password@host:5432/dbname`; the tests empty its tables.
With neither available, those tests are skipped. A full run takes several minutes.

### The app (Flutter 3.50.3)

```sh
cd app
flutter pub get
flutter analyze
dart format --output=none --set-exit-if-changed lib/core lib/design lib/features lib/l10n/l10n.dart lib/app.dart lib/main.dart test integration_test
flutter test
```

A change to the API also commits the regenerated Dart client (`scripts/generate_app_client.sh`, which needs Java,
Node and the Dart SDK) and, if it adds an operation, an entry in `app/lib/feature_map.dart`: CI fails until you do.
The end-to-end run against a real API and worker is `scripts/e2e_app.sh` (see the development guide).

### The docs

```sh
uv run python scripts/build_docs.py && uv run zensical build --clean --strict
```

The command-line, REST, configuration and limits pages are **generated** from the code: never edit them by hand.
A broken link or anchor fails the build.

## Design rules that CI enforces or reviewers will ask about

- **Layers import downward only:** `api | cli` → `adapters` → `workflows` → `agents | memory` → `application` →
  `domain`.
- **Privacy by construction.** Manuscript text, prompts and model output must never appear in logs, traces, job
  events or error messages. Use identifiers and counts. A test searches for planted prose.
- **Every API operation has a CLI command and an entry in the app's feature map.** `tests/test_cli_parity.py` and the app's
  feature-map test fail otherwise.
- **Tests use synthetic fixtures.** Do not commit real manuscripts, secrets, generated artifacts, or explicit
  text. A test you add should be one you have seen fail (change the code, watch it fail, restore it).
- **Documentation must be true of the code.** Take facts from the code, not memory; do not describe a planned
  feature as built; put real command output in examples.
- **Small, reversible changes.** Bugs you find while doing something else get their own issue and pull request.

## Releases

Maintainers cut releases: merging the release pull request that the release bot keeps up to date tags the
version and the release workflow publishes the wheel, the image and the apps. See the
[development guide](https://novelist.slog.cloud/development/#releases).

## Reporting security problems

See [SECURITY.md](SECURITY.md). Do not open a public issue for a vulnerability.
