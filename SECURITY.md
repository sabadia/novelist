# Security policy

## Reporting a vulnerability

Use GitHub's private reporting: open the repository's **Security** tab and choose
**Report a vulnerability**. Please do not open a public issue.

Include what you found, how to reproduce it, and the version or commit. You will get an
acknowledgement, and we will tell you when it is fixed.

## Supported versions

Novelist is pre-1.0 and has no tagged release yet. Fixes land on `main`.

## Scope notes

The service handles private manuscripts and model-provider API keys. Reports about exposure of either,
authorisation bypass between users, or prompt-injection that changes stored canon are in scope. See
the [security and threat model](https://novelist.slog.cloud/threat-model/).
