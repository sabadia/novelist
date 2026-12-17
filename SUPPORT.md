# Getting help

Start with the documentation: <https://novelist.slog.cloud/>. Most questions are answered by one of these:

| You want | Read |
|---|---|
| To get it running | [Getting started](https://novelist.slog.cloud/getting-started/) and [Install](https://novelist.slog.cloud/install/) |
| To fix something that went wrong | [Troubleshooting](https://novelist.slog.cloud/guides/troubleshooting/) and [Errors](https://novelist.slog.cloud/reference/errors/) |
| A quick answer | The [FAQ](https://novelist.slog.cloud/faq/) |
| Examples | The [Cookbook](https://novelist.slog.cloud/guides/cookbook/) |

## Asking a question or reporting a bug

Open an [issue](https://github.com/sabadia/novelist/issues/new/choose) and choose the template that fits.
It helps to include:

- the version: `novelist version`, or **Settings → About** in the app, and where you run it (Compose, PyPI,
  source; the operating system);
- what you did, what you expected and what happened instead;
- the **request id** from the error (the command line and the app both show it), and the error `code`;
- the relevant lines of `docker compose logs api worker` (they carry identifiers and counts, never prose).

**Please never paste** a token (`nvl_…`), a provider key, your `.env` or `models.toml`, or manuscript text into an
issue. If you did, revoke the token and rotate the key.

## Suggesting a feature

Open an issue with the feature template. Say what you are trying to do, not only the change you imagine; check the
[roadmap](https://novelist.slog.cloud/roadmap/) first, which lists known limits and what is planned.

## Security problems

Do not open a public issue. Use the repository's **Security** tab → **Report a vulnerability**:
see [SECURITY.md](SECURITY.md).

## Response expectations

Novelist is maintained by volunteers. There is no service-level agreement; issues are read and triaged when
people have time, and fixes land on `main` and in the latest `1.x` release.
