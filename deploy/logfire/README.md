# Logfire dashboard and alerts

Only the **worker** exports telemetry (when `LOGFIRE_TOKEN` is set); the API does not. Spans carry ids, counts
and durations, never prose or prompts. What exists:

| Span | Attributes |
|---|---|
| `job.setup`, `job.generate`, `job.revise`, `job.repair`, `job.export` | none; the span is marked as an exception whenever the job body raises, which includes a budget pause, a declined gate and a lost lease, not only a failed job |
| `scene.revise`, `scene.repair`, `export.render` | `scene.revise` and `scene.repair` carry the scene's id; `export.render` the format |
| `scene.write` | `scene.ordinal`, `scene.words`, `scene.repairs`, `scene.unresolved`, `scene.committed` |
| `chat <model>` | `gen_ai.usage.input_tokens`, `gen_ai.usage.output_tokens` |

**Dashboard.** `dashboard.json` is a Perses definition (jobs by kind, failed jobs, repairs and unresolved
problems per time bucket, tokens by model, slowest jobs). It was created in the maintainer's `novelist`
Logfire project; import it into yours with the Logfire dashboards page or API.

**Cost is not a span attribute.** Spend is in the database ledger: `GET /v1/novels/{id}/usage`, or
`novelist novel usage NOVEL`. The dashboard shows token volume instead.

**Alerts** (create them in Logfire, with your own notification channel):

| Alert | Query | Window / frequency | Notify |
|---|---|---|---|
| A job failed | `select span_name as job, start_timestamp, trace_id from records where span_name like 'job.%' and is_exception` | 15 min / 15 min | when it starts having matches |
| Scenes are being left unresolved | `select count(*) as scenes from records where span_name = 'scene.write' and cast(attributes->>'scene.unresolved' as int) > 0 having count(*) >= 3` | 1 h / 15 min | when it starts having matches |

The *A job failed* alert therefore also fires on a budget pause or a declined gate; check the job's status
(`novelist job show`) to tell them apart. A budget pause is a job status, not a span: it shows as `paused_for_budget` in `novelist job show`
and in the job's events.

**Not created.** The alerts above were *not* created in the maintainer's project: its organization is at
the plan's limit of 10 alerts. They are queries to paste, not running monitors.
