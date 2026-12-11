# Threat model

Scope: a self-hosted deployment for one owner and a few collaborators. Nothing below is built yet: these are design commitments for later milestones, and each says how it will be verified.

| Threat | Planned mitigation and verification |
|---|---|
| Stolen or revoked token, guessed object ID | Token digests will be stored, credentials will expire and be revocable, and every object and stream will be authorised. Integration tests will cover revocation and cross-user access. |
| Credential or manuscript exposure | Model keys will stay server-side, remote installs will use TLS, and telemetry will carry metadata only, never prose or prompts. A test will fail if content reaches logs, spans or errors, and a mutation check will show the test catches removal of the protection. |
| Instructions hidden in imported or generated text | Authored and generated text will be treated as data. Writer agents will get no shell or credential tools. Structured proposals will be validated and policy-checked before any write. A hostile fixture must fail to publish canon or gain tools. |
| Duplicate spending or conflicting publication | Attempts will be bounded, spend reserved before each call, worker leases fenced, and input revisions compared before publication. Tests will cover lease expiry and ambiguous timeouts. |
| Data loss or leftover copies | Backups will be verified by restoring into an empty instance. Deletion of project data and temporary exports, and backup expiry, will be defined and tested. |

The API will bind to loopback by default; exposing it will be an explicit operator choice. (The settings module already defaults to `127.0.0.1`.)
