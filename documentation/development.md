# Development

Contributions follow [CONTRIBUTING.md](https://github.com/sabadia/novelist/blob/main/CONTRIBUTING.md):
one issue, one branch, one pull request, a [Conventional Commit](https://www.conventionalcommits.org/)
title, and green CI before a squash merge. This page is the practical side.

## Set up

Python 3.12 or newer and [uv](https://docs.astral.sh/uv/).

```sh
git clone https://github.com/sabadia/novelist.git
cd novelist
uv sync
uv run novelist version
```

## The checks

CI runs exactly these.

```sh
uv run ruff format --check .
uv run ruff check .
uv run ty check
uv run lint-imports          # layers import only downward
uv run pytest
```

Tests marked `integration` need PostgreSQL 18 with pgvector. If `podman` or `docker` is installed,
`pytest` starts a throwaway `pgvector/pgvector:pg18` container (about 520 MB to pull the first time) and
removes it afterwards. To use your own empty, disposable database instead, set
`NOVELIST_TEST_DATABASE_URL=postgresql+asyncpg://user:password@host:5432/dbname`; the tests empty its
tables. With neither available those tests are skipped. A full run takes several minutes: it starts
real servers and workers.

The app has its own checks (`cd app && flutter analyze && flutter test`) and an end-to-end run against a
real API and worker:

```sh
NOVELIST_DATABASE_URL=postgresql+asyncpg://user:password@host:5432/dbname scripts/e2e_app.sh [device]
```

The database must be an empty throwaway one with pgvector. The script migrates it, starts the API and the
worker on loopback, makes an owner and a one-time pairing code, and runs `app/integration_test` on the device
(default `flutter-tester`, Flutter's own windowless test device; CI uses `linux` under a virtual screen). It
calls no model. Everything it starts is stopped when it ends.

### Tests that call real models

Three test files skip themselves unless their environment is set; each sends only short synthetic
text. Keep the variables in your git-ignored `.env` and load it for the run.

| Test | Needs |
|---|---|
| `tests/test_local_embedder.py` | `NOVELIST_TEST_EMBEDDING_MODEL=BAAI/bge-m3`, `HF_HOME` for the weights, and `uv run --with sentence-transformers` |
| `tests/test_gateway_embedder_live.py` | `OPENAI_BASE_URL`, `OPENAI_API_KEY`, `NOVELIST_TEST_GATEWAY_EMBEDDING_MODEL` |
| `tests/integration/test_live_models.py` | `NOVELIST_LIVE_MODELS_FILE=models.toml` and the key variables that file names |

## What CI checks

| Job | Fails when |
|---|---|
| Lint, types and layering | formatting, `ruff`, `ty` or the import-linter contract fails |
| Tests (Python 3.12 and 3.13) | any test fails, against a real PostgreSQL |
| API contract | `openapi/openapi.json` differs from what the code produces, or (on a pull request) the change breaks the base branch's contract without the `breaking-change` label |
| What changed | decides which jobs run (`scripts/ci_changes.sh`); see below |
| App (format, analyze, test, web build) | the generated localizations are stale, `dart format` or `flutter analyze` fails, a test fails, or the release web build fails |
| App client is current | the committed `app/packages/novelist_client` is not what the generator makes from `openapi/openapi.json` |
| App builds (linux, windows, macos, android, android-release, ios) | the app does not compile for that platform (a debug APK and a release APK; iOS without code signing) |
| App end to end (real API and worker) | `scripts/e2e_app.sh` fails: the Linux desktop app, on a virtual screen, cannot pair with a real API, make a novel, write and read it back, get an export from the worker, use the owner's pages or sign out. No model is called. It runs when either half changes |
| Container image and Compose stack | the image does not build, the stack does not become ready, `deploy/smoke.sh` fails, or a backup does not restore (`deploy/test-restore.sh`) |
| Conventional Commit title (its own workflow) | the pull request title is not one |
| Build site (the docs workflow, run when docs, scripts, the contract or the code change) | the site does not build in strict mode: a broken link or anchor fails it |

CI runs only the half a change touches, on pull requests and on pushes to `main` (the `.intentline/`
records that come with commits are ignored):

| A change to | Runs |
|---|---|
| only `app/`, `clients/`, `scripts/generate_app_client.sh` or `.github/actions/setup-flutter/` | the four app jobs (including the end-to-end run) |
| `openapi/`, `.github/workflows/ci.yml`, `scripts/ci_changes.sh`, or files from both of the other rows | everything |
| anything else (any other file, including new ones) | lint, tests, contract, container and the end-to-end run |

`CI passed` is the single check required on `main`. It fails unless every job that should have run
succeeded and every other one was skipped. CodeQL and the documentation site have their own workflows
and are not part of this rule.

## Working on the API and CLI

- A new or changed route changes the contract: run `uv run python scripts/export_openapi.py` and commit
  `openapi/openapi.json`. A test and CI fail until you do.
- Every API operation needs a CLI command: decorate it with `@operation("tag.function")`, give every
  option help text and a `--json` flag. `tests/test_cli_parity.py` fails if one is missing, if two
  commands claim one operation, or if any command takes a credential as an argument.
- Error responses go through `novelist.api.problems`; give a new failure a stable `code` and list it in
  [Errors](reference/errors.md) (a test fails if a documented code does not exist in the source).
- Authorisation is per novel: use the `novel_role(...)` dependency and add the route to the role
  matrix tests.
- Never put prose, prompts, model output or request values in a log, a span, an event or an error. Use
  identifiers and counts. Tests use synthetic fixtures.

## Releases

Versions follow [Semantic Versioning](https://semver.org/) and commit titles drive them
([Conventional Commits](https://www.conventionalcommits.org/)). `.github/workflows/release.yml` runs on
every push to `main`:

1. **release-please** keeps one pull request titled `chore(main): release X.Y.Z` up to date with the version bump
   and changelog (it also bumps `app/pubspec.yaml`). Merging it creates the tag and the GitHub release. A
   small job keeps `uv.lock` in step with the release pull request.
2. The same workflow then builds, from the tag:
    - the **wheel** and sdist (the wheel is installed in a clean environment to run `novelist version`), attached
      to the release, and published to **PyPI** with Trusted Publishing (no token is stored; the job runs when
      the repository variable `PUBLISH_PYPI` is `true`);
    - the **web app** (`flutter build web`, held to a size budget by `scripts/check_web_size.sh`), attached as
      `novelist-web.zip` and passed to the image build as a build context;
    - the **image** `ghcr.io/sabadia/novelist` for `linux/amd64` and `linux/arm64` with an SBOM and build
      provenance (tags `X.Y.Z`, `X.Y` and `latest`);
    - the **apps**: Linux (`.tar.gz`), Windows (`.zip`), macOS (`.dmg` and `.zip`), iOS (an unsigned `.ipa`) and
      Android (an `.apk` signed with the key in the repository secrets `ANDROID_KEYSTORE_BASE64`,
      `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` and `ANDROID_KEY_PASSWORD`; the job fails if `apksigner`
      shows the debug key), attached with a `SHA256SUMS` file and build attestations.

A failed publish is re-run with `gh workflow run release.yml -f tag=vX.Y.Z`; add `-f apps_only=true` to rebuild
and attach only the apps, without publishing the wheel or the image again. Most actions in the
workflows are pinned to commits (`checkout`, `cache` and the Pages actions use version tags); Dependabot proposes updates. The repository
only allows actions from GitHub, from verified creators and from itself, so Flutter is installed by the local action
`.github/actions/setup-flutter` (a pinned SDK cloned from the official repository) instead of a community action.
What a release contains and how to verify it: [Downloads and releases](releases.md).

## Working on these docs

Hand-written pages are in `documentation/`. Four reference pages are generated from the code by
`scripts/build_docs.py` (settings, command line, REST operations, limits) and must not be edited by hand; the same script
copies the repository's changelog, contributing, security, support and code-of-conduct files into the site under
`project/`, so the site and the repository say one thing.

```sh
uv run python scripts/build_docs.py     # writes the git-ignored docs/
uv run zensical build --clean --strict  # builds site/; a broken link or anchor fails
uv run zensical serve                   # a live preview
```

The site is published to GitHub Pages by `.github/workflows/docs.yml` on every push to `main`.
Documentation must be true of the code: take facts from the code, not memory, and do not describe a
planned feature as built.

## Layout

```text
src/novelist/        the package (layers: see Architecture)
tests/               unit tests; tests/integration needs PostgreSQL; tests/support has the scripted worker
documentation/       the hand-written docs and the decision records (this site's sources)
scripts/             docs build, OpenAPI export and breaking-change check, app client generation,
                     the web size budget, the app's end-to-end run
openapi/             the committed OpenAPI contract
clients/dart/        the pinned OpenAPI Generator version for the app's Dart client
app/                 the Flutter app, its tests, integration_test/ (the real-server run) and
                     app/packages/novelist_client (the generated client)
deploy/              deploy, backup, restore and smoke-test scripts; the Logfire dashboard
evaluation/          the harness that compares ways of writing a scene and prepares blinded human review
compose.yaml         the container stack (database, migrate, API, worker)
Dockerfile           the image: API, worker and operator commands, and the web app when given
models.example.toml  a documented model configuration to copy
.github/workflows/   CI, docs publishing, release, CodeQL and the PR-title check
```

Each of these folders has its own `README.md`.
