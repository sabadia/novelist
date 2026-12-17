# OpenAPI contract

`openapi.json` is the **contract** of the REST API: an OpenAPI 3.1 document generated from the code and
committed. A running server serves the same document at `/openapi.json` and an interactive reference at `/docs`.

- **Regenerate** after changing a route: `uv run python scripts/export_openapi.py`. A test and CI fail until the
  committed file matches the code (`--check`).
- **Compatibility.** CI compares the file with the base branch's (`scripts/openapi_compat.py`) and fails on a
  removed operation or `operationId`, a new required parameter or property, a narrower request, a removed or
  retyped response property, a removed success status, or a response enum that gained a value. A deliberate break
  carries the `breaking-change` label.
- **Version.** The committed file pins `info.version` to the constant `contract`, so a release does not count as an
  API change; the served document carries the release version. The API version itself is `v1`
  (`api_version` in `GET /v1/info`).
- **Generated clients.** The Dart client the app uses is generated from this file into
  `app/packages/novelist_client` (`scripts/generate_app_client.sh`) and committed; CI regenerates it and fails on a
  difference. Any other language can generate its own client from the same file.

Human-readable references generated from it: the
[REST API reference](https://novelist.slog.cloud/reference/api/) and the
[API guide](https://novelist.slog.cloud/guides/api/).
