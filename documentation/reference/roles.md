# Roles and permissions

Every route except the two health checks, `/docs`, `/openapi.json`, `/v1/info` and the pairing redeem
call needs a bearer token. A token has a role (`viewer`, `editor` or `owner`) and, for the first two, a set of
per-novel **grants**. On a novel a token's power is the lower of its role and the grant's; an `owner` token
reaches every novel. A novel the token cannot reach answers `404`.
See [People, tokens and pairing](../guides/access.md).

| Operation | Needs |
|---|---|
| `GET /healthz`, `GET /readyz`, `GET /docs`, `GET /openapi.json`, `GET /v1/info`, `POST /v1/pair/redeem` | nothing |
| `GET /v1/me`, `GET /v1/novels` (lists only the novels the token can reach) | any valid token |
| Read a novel: show, outline, chapters, scenes, prose, revisions and diffs, entities, rules, arcs, threads, foreshadowing, canon, impact, repairs, branches, jobs and their events, and list and download exports that exist | `viewer` on the novel |
| Write: edit the brief, bible, outline and prose, append chapters and scenes, add threads, foreshadowing and canon, fork branches, start, cancel, resume and steer jobs, approve gates and repairs, read spend and settings (starting an export is a job, so it is an editor action) | `editor` on the novel |
| Create a novel | an `editor` or `owner` token (the creator can then reach it) |
| Delete a novel; change its spending cap and tiers | `owner` on the novel |
| Tokens (`/v1/tokens`, `/v1/pairing-codes`, grants, explicit-novel consent) | an `owner` token |
| Agent workspace, reads: `agent/playbook`, `agent/brief`, `agent/repair-brief`, `agent/recall` | `viewer` on the novel |
| Agent workspace, writes: `agent/bible`, `agent/outline`, `agent/context`, `agent/check`, `agent/commit`, `agent/summary` | `editor` on the novel |
| `GET /v1/models`, `GET /v1/admin/worker` | an `owner` token |
| Server configuration: `/v1/admin/providers`, `/v1/admin/models`, `/v1/admin/system`, `/v1/admin/secret-store`, `/v1/admin/audit`, `/v1/admin/config/validate` | an `owner` token |

## Agent tokens

A token can be marked as an **agent token** (`--agent`), for an outside LLM agent. It has a role like any
other token and can do everything that role allows, except use Novelist's own agents: starting setup,
generation, repair or revision jobs, approving, resuming, cancelling or budgeting any job but an export,
the provider and model configuration, and a novel's model tiers all answer `403`
(`auth.agent_forbidden`). A token an agent token creates is also an agent token, and an agent token
manages agent tokens only. See [ADR 0013](../adr/0013-external-agents.md).

## Explicit novels

Whatever the role, a token without the owner's **explicit-novel consent** cannot see an explicit novel or any
job on one: they are `404`. See [Adult fiction](../guides/adult-fiction.md).

## What a role cannot do

- A `viewer` cannot change anything, including starting a job that would spend money. The app hides what a
  role cannot do, but the server is the authority: a forbidden action is refused with `403`
  (`auth.forbidden`), never silently.
- An `editor` cannot read or change tokens, providers, models, limits or the audit trail, and cannot delete
  a novel.
- No role can read a stored provider key: keys are write-only.

The error codes are in [Errors](errors.md).
