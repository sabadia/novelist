# Security policy

## Reporting a vulnerability

Use GitHub's private reporting: open the repository's **Security** tab and choose **Report a vulnerability**
(<https://github.com/sabadia/novelist/security/advisories/new>). Please do not open a public issue, and do not
include real manuscripts, tokens or provider keys in a report; a minimal synthetic reproduction is best.

Include what you found, how to reproduce it, the version or commit, and what you think an attacker gains. You
will get an acknowledgement, and we will tell you when it is fixed and, with your agreement, credit you in the
release notes.

## Supported versions

Fixes land on `main` and in the latest `1.x` release. Older releases are not patched.

## Scope

Novelist is a **self-hosted** service for one owner and a few collaborators. It holds private manuscripts and
your model providers' API keys. In scope:

- exposure of a manuscript, a token, a pairing code or a provider key (in a response, a log, a trace, an event
  or a backup);
- authorisation bypass between tokens or novels, or from a lower role to a higher one;
- a way to read or change a novel the token was not granted, or an explicit novel without the owner's consent;
- bypass of the explicit-fiction safety floor;
- prompt injection that changes stored canon;
- anything that lets an unauthenticated caller do more than the documented health, info, docs and pairing routes;
- supply-chain problems in a release (a file that does not match its checksum or attestation).

Out of scope: the unsigned state of the desktop and iOS apps (documented); weaknesses that need shell access to the
server (that is the root of trust); the plain-HTTP API (it is meant to sit behind a TLS proxy); denial of service
that needs more than the documented rate limits already refuse; findings in a model provider's own service.

## Where to read more

[Security and threat model](https://novelist.slog.cloud/threat-model/) lists what the design defends against, what
is tested, and what is **not** built. [People, tokens and pairing](https://novelist.slog.cloud/guides/access/)
and [Running Novelist](https://novelist.slog.cloud/guides/operating/) say how to run it safely, and
[Downloads and releases](https://novelist.slog.cloud/releases/#verify-what-you-downloaded) how to verify a download.
