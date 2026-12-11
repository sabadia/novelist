# M0 architecture decisions and threat model

Status: direction approved for M0. Model and prompt choices await the bilingual comparison.

## Decisions

| Decision | Rationale | Revisit when |
|---|---|---|
| Python modular monolith with API and worker | Share application rules while allowing the worker to survive HTTP disconnects. | Independently deployed parts have a demonstrated operational benefit. |
| PostgreSQL 18 with Alembic migrations and leased steps | Keep canonical publication, revision pointers, and step completion in one transaction. Retain attempt history for reconciliation. | Queue locking or throughput becomes a measured bottleneck. |
| Pydantic AI at the model boundary | Typed extraction and review proposals, with explicit application control over context, retries, and cost. | An adapter cannot represent provider behavior safely, or a graph substantially reduces execution complexity. |
| FastAPI and an HTTP-client CLI | Exercise the same contracts, access controls, and job behavior for the CLI and future Flutter clients. | Offline local execution becomes a product requirement. |
| Evidence-linked assertions and bounded context | Compose a scene from relevant canon, viewpoint, chronology, and a source-backed subset of earlier prose. | Annotated misses show a material gap after entity lookup and text search. |

LangGraph is the alternative for durable graph replay and nested approvals. Deep Agents is the alternative for open-ended delegation and tool use. A direct provider SDK is the alternative when an adapter lacks a required capability. Each leaves manuscript revision, canon, and accounting under application control. See [Pydantic AI durable execution](https://pydantic.dev/docs/ai/capabilities/durable_execution/overview/), [LangGraph persistence](https://docs.langchain.com/oss/python/langgraph/persistence), and [Deep Agents](https://docs.langchain.com/oss/python/deepagents/overview).

## Transaction and data boundaries

- The API creates jobs with pinned inputs. A worker acquires a fenced lease, reserves model spend, and releases the transaction before any provider call.
- A fenced result can become canonical only while its lease and base revisions match. Publish the scene revision, canon deltas, step completion, and durable event together. Stale results may be reviewed as proposals.
- Facts retain evidence, story time, presentation order, POV visibility, and status. Plans and beliefs have separate visibility from established facts. Editing earlier prose marks relevant later scenes and derived summaries for revalidation.
- Maintain costs for each attempt. Preserve unsettled reservations after ambiguous timeouts. Check cancellation and current budgets before dispatch and before publication.
- Deployment starts with one owner, API access bound to loopback by default, a separate worker, and a private database. The API and worker use the same image and schema.

## Threat model

| Threat | Mitigation and verification |
|---|---|
| Stolen or revoked token, guessed object ID | Store token digests, expire and revoke credentials, and authorize every object and stream. Verify revocation and object authorization in integration tests. |
| Credential or manuscript exposure | Keep model keys server-side, use TLS for remote installations, redact telemetry, and require informed provider configuration. Test logs and release fixtures for sensitive payloads. |
| Imported or generated instructions | Treat authored and generated text as data. Give the writer no shell or credential tools. Validate structured proposals and require policy checks before writes. Verify a hostile fixture cannot publish canon or gain tools. |
| Duplicate spending or conflicting publication | Limit attempts, reserve spend transactionally, fence workers, and compare input revisions before publication. Exercise lease expiry and ambiguous timeouts. |
| Data loss or residual copies | Verify backups by restoring into an empty instance. Define deletion of project data and temporary exports, plus the expiry of backups. |

Operational boundaries and runtime protections are design commitments for subsequent milestones. The [M0 experiment](../../evaluation/m0/README.md) tests the writing approach and measures costs.
