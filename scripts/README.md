# Scripts

Run from the repository root.

| Script | What it does |
|---|---|
| `build_docs.py` | Assembles the docs site's sources into the git-ignored `docs/`: copies `documentation/`, **generates** the configuration, command-line, REST and limits reference pages from the code, and copies the changelog, contributing, security, support and code-of-conduct files in as pages. Then `uv run zensical build --clean --strict` builds the site |
| `export_openapi.py` | Writes the API's OpenAPI document to `openapi/openapi.json`, or with `--check` fails if the file is stale. The committed file is the contract |
| `openapi_compat.py` | Compares two OpenAPI documents and lists changes that would break an existing client. CI runs it against the base branch; `ALLOW_BREAKING=1` is for a deliberate break |
| `generate_app_client.sh` | Generates the Dart client from `openapi/openapi.json` into `app/packages/novelist_client` and proves it compiles. Needs Java, Node and the Dart SDK; the generator version is pinned in `clients/dart/openapitools.json` |
| `ci_changes.sh` | Decides which halves of CI a change needs (backend, app) from the changed paths |
| `check_web_size.sh` | Fails when the Flutter web build grows past its size budget |
| `e2e_app.sh` | Runs the app's end-to-end test against a real API, worker and database. `NOVELIST_DATABASE_URL=... scripts/e2e_app.sh [device]` |

The deploy, backup and restore scripts are in [`deploy/`](../deploy/README.md).
