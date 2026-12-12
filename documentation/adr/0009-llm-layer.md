# 0009. The LLM layer: tiers, fallback, metering and privacy

**Status:** accepted for the code that exists. Section "Not yet covered" lists what does not.

## Context
Every model call must be routed to a fit tier, survive a transient provider failure, never exceed
a budget, and leave no prose in logs, traces or errors (ADRs 0002 and 0007). These are one
mechanism seen from four sides, so they are decided together.

## Decision
**Roles and tiers.** Eight roles (architect, planner, novelist, extractor, validator,
impact checker, summarizer, editor) map to a tier (`premium`, `standard`, `economy`, `local`).
The defaults put the architect, novelist, validator, impact checker and editor on `premium`, and
the planner, extractor and summarizer on `economy`. A novel can override a `(role, language)` pair.
A tier that is not configured is an error: there is no silent fall-through to another tier.

**Registry and fallback.** An operator configures an ordered chain of models per tier in a TOML file
(`NOVELIST_MODELS_FILE`; `models.example.toml` is the template, and keys are named by environment
variable, never written in the file), across four provider families (Anthropic,
OpenAI-compatible gateway, Gemini, Ollama). A chain with several models becomes a Pydantic AI `FallbackModel`. It falls back only on transient failures (HTTP 408,
429 and 5xx, connection errors, timeouts, quota, rate limit and unavailability) and never on a 400
or 401, so a bad request or a bad key is reported, not retried against another vendor.
An OpenAI-compatible endpoint is built with an explicit provider object, so a key in the shell
environment is never sent to a gateway. Endpoints must be HTTPS (loopback HTTP is allowed) with no
credentials, query or fragment.

**Metering.** `metered_chain` wraps each candidate in `MeteredModel`. Before a request leaves the
process it reserves a worst-case cost in the usage ledger; a refusal raises `BudgetExceededError`
(`llm.budget_exceeded`), pauses the job (`paused_for_budget`, one event) and sends nothing.
Because each candidate reserves on its own, a refused budget is not retried against another model,
and a failed attempt keeps its reservation: the provider may have billed it. After a successful
response the reservation is settled from the reported token usage. Client retries are switched
off, so one reservation covers one attempt.

The ceiling treats each byte of the serialized request as one token, adds 4,000 tokens for gateway
overhead (about 3,000 were measured on a one-word prompt), assumes every output token up to the
role's cap is produced, and takes the dearest of the request's own price, a million-token tier and
an all-cache-write price. Prices come from `genai-prices` list prices. A gateway model absent from
that catalogue must carry operator-declared `ModelRates`; with neither, the request is refused.
Local Ollama models cost nothing. List prices are estimates, not receipts: a gateway can bill
differently.

**Locking.** A reservation locks the novel row, then the job row, so concurrent jobs cannot
overshoot a shared novel cap. Amounts are `NUMERIC(12,6)`, rounded up. Settling the same values
twice is a no-op; settling different values is rejected.

**Batches.** A batch request reserves when it is encoded, at the full undiscounted ceiling, and
settles from its decoded usage when results are read. Catalogue models settle at the catalogue's
batch price (`genai-prices` prices a `processing: batch` response at half for Anthropic models);
declared-rate models settle at `batch_cost_factor` times the plain price, which stays at 1 until an
invoice shows the discount. `batch_create` refuses a request that holds no reservation. A refused
budget, a failed submission and an errored or expired result keep their reservations. Batch
bookkeeping lives in the model instance, so after a restart unsettled batch reservations stay at
their ceiling.

A batch is not a fallback chain, so `run_bulk_chain` runs one batch per candidate in order and
passes on only the requests that failed transiently: an expired or canceled batch request, a rate
limit, a 5xx. A rejected request (4xx), a refused budget and a returned result stay as they are.
The failure carries one bit, `transient`, and nothing else from the provider. Every model in the
chain must support batches.

A gateway model absent from the price catalogue can borrow a catalogue entry with `price_ref`, for
example `anthropic:claude-sonnet-5-5` for `cc/claude-sonnet-5-5`, instead of declaring rates.

**Caching and batch.** Role agents enable the `Caching` capability with `messages=False` and
take the stable story prefix as a run input (`RoleDeps`), which is appended to their instructions. `run_bulk` is an opt-in batch path for a model
with provider batch support; pass it a `MeteredModel` to meter it.

**Privacy.** Role agents record spans without content, binary content, request parameters or
message history. A hook replaces any provider exception with `ModelRunFailedError`
(`llm.request_failed`) raised outside the handler, so neither the message nor `__context__` can
carry a provider body. A test plants canary strings in prompts, output and a provider error body
and asserts they appear in no span, log record or traceback. Setting `include_content=True` makes
that test fail. Ledger rows hold the role, model name, amounts and token counts only.

## Use inside a durable workflow
DBOS registers agents and models before it starts, and a model instance cannot cross a step
boundary, so a per-job model is impossible. The layer is shaped for that:
- `RoleRunner` builds all sixteen agents (eight roles, two languages) once at startup, each with a
  unique name (`summarizer-en`), a fixed metered model, and an optional `DBOSDurability`.
- A metered model built without a novel and job charges the active `spend_scope(novel, job)`, a
  context variable that `RoleRunner.run` sets around each run. A request made outside a scope fails
  rather than spending unattributed.
- The story prefix is a run input, so one agent serves every novel.
- Output-validation retries are bounded at four requests per run.

Verified with a real PostgreSQL holding both the ledger and DBOS state
(`tests/integration/test_durable_spend.py`): a worker process killed between two model calls was
restarted, DBOS resumed the workflow, and the ledger held exactly two reservations, both settled, so
the completed first call was not repeated. Removing the durability capability makes that test fail.
Not tested: a kill during a model request. The step would run again and reserve again, leaving the
first reservation unsettled at its ceiling, which over-counts and never under-counts.

## Measured on the maintainer's gateway
All figures are list prices (`genai-prices`) applied to the token counts the provider reported, not a
gateway invoice. Model `cc/claude-haiku-4-5-20251001`, a 15,022-token synthetic prefix that was new
for each run (so no earlier entry could help), eight requests (`python -m evaluation.cache_savings`):

| Request | Tokens the provider reported | Cost with the cache | Cost without it (computed) |
|---|---|---|---|
| 1 and 2 | 13,007 written to the cache | USD 0.0183 each | USD 0.0150 |
| 3 to 8 | 13,007 read from the cache | USD 0.0033 each | USD 0.0150 |
| All eight | | USD 0.0566 | USD 0.1203 |

The cache saved 53.0% over the eight requests and 77.8% on each hit. The first two requests cost
22% more than uncached because a cache write is dearer than a plain input token; the second request
wrote again instead of reading in every run (four runs), which looks like a gateway behaviour
rather than something Novelist does. A stable prefix therefore pays back from the third request.
Three things this does and does not show:
- **The no-cache cost is computed.** The gateway cached a prefix even when Novelist did not ask it
  to, so a request without our cache setting is not an uncached baseline.
- **Use the gateway's Anthropic-native route for `cc/*` models** (`provider = "anthropic"` with the
  gateway's base URL and its own key). Its usage includes cache tokens. The gateway's
  OpenAI-compatible route reported only the uncached remainder for the same request (2,015 of
  15,022 tokens) and no cache fields, so a ledger settling from it would under-count a cached
  prefix. The metered chain's reservation is unaffected, but its settlement would be low.
- **Batch savings were not measured.** The gateway has no batch endpoint (`/v1/batches` and
  `/v1/messages/batches` return 404), and the maintainer's own Anthropic key was not used. The
  half price for batches is the published list price in the catalogue, unverified here.

## A gateway can return a notice as a completion
`ag/gemini-3.5-flash` on the maintainer's gateway returns "no longer available, switch to ..." as a
successful chat completion. Typed roles reject it, because it is not valid output, but a prose role
(the novelist and the editor return free text) would accept it as a scene. M3 must check drafts
before committing them: the language's script share, a minimum length, and a refusal or notice
pattern. This is tracked in its own issue and is not done here.

## Not yet covered
- **Streaming, remote token counting and compaction are refused** on a metered model, because
  they would reach the provider without a reservation. The workflow does not need them yet.
- **Batch savings are not measured**, only priced from the catalogue (see above).
- **Settlement failures are logged by attempt ID and not retried.** The reservation keeps
  counting, which errs toward pausing early.
- Prices for gateway models are only as accurate as the declared rates.

## Consequences
The budget is a hard stop on estimates, so it will sometimes pause a job that would have fit, in
exchange for never sending a request that could not be afforded. Every new way of reaching a
provider must go through `MeteredModel`; the refusals above are there so a missed path fails
loudly instead of spending unseen.

## Revisit when
Streaming is needed in the generation workflow, or measured gateway invoices disagree
with the ceiling by a wide margin.
