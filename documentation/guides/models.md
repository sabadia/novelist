# Models and spend

Novelist calls a model for nine **roles**. Which model answers a role is decided by **tiers** that you
configure in a TOML file, never by the code, and every call is metered against a **budget**.

## Roles and tiers

| Role | Does | Default tier |
|---|---|---|
| architect | Turns a brief into the story bible | premium |
| outliner | Turns the bible into chapters and scene briefs | premium |
| planner | Plans the beats of a scene | economy |
| novelist | Drafts a scene | premium |
| extractor | Reads a scene and reports the facts it established | economy |
| validator | Checks a scene against canon and the rules | premium |
| editor | Repairs a scene or revises it at chapter end | premium |
| summarizer | Summarises scenes and chapters | economy |
| impact_checker | Reserved for checking the effect of an edit | premium |

The tiers are `premium`, `standard`, `economy` and `local`. A role whose tier has no models configured
cannot run, so configure at least `premium` and `economy`. Each role and language has its own agent and
English or Bangla instructions; the language is the novel's.

## Two ways to say which models: the app or a file

- **In the app (or the API and CLI), saved on the server.** An owner opens **Admin → Providers** to add
  connections (a kind such as `anthropic`, `openai-compatible`, `gemini` or `ollama`, a base URL and a key that is
  sealed and write-only) and **Admin → Models** to choose, for each tier, the ordered chain of models, what each
  costs, the embedding model and the optional classifier. **Check** reports findings before **Save**. The saved
  configuration applies to the next job and needs no restart. It needs `NOVELIST_SECRET_KEY` on the server to keep
  keys. The same is `novelist provider ...`, `novelist config ...` and `/v1/admin/*`; the findings and the details
  are in [Running Novelist](operating.md#model-configuration-in-the-database).
- **In a file.** `NOVELIST_MODELS_FILE` names a TOML file (below). It is used when nothing is saved on the server.
  `novelist config import` (or **Import the models file** in the app) copies a file into the database.

While a configuration is saved it replaces the file; resetting it (`novelist config reset`, **Use the models file
again**) goes back.

## The models file

`NOVELIST_MODELS_FILE` names a TOML file; start from `models.example.toml`, which documents every
field, and keep your copy (`models.toml` is git-ignored). Each tier is an **ordered chain**:

```toml
[[tiers.premium]]
provider = "anthropic"
model = "claude-sonnet-5-5"
api_key_env = "ANTHROPIC_API_KEY"

[[tiers.premium]]                 # tried only if the first fails with a transient error
provider = "openai-compatible"
model = "vendor/some-model"
base_url = "https://gateway.example/v1"
api_key_env = "GATEWAY_API_KEY"
input_usd_per_mtok = "1.00"
output_usd_per_mtok = "4.00"

[[tiers.economy]]
provider = "anthropic"
model = "claude-haiku-4-5"
api_key_env = "ANTHROPIC_API_KEY"
```

- **Providers:** `anthropic`, `openai-compatible` (OpenAI and gateways), `gemini`, `ollama`.
- **Keys are never in the file.** An entry names the environment variable that holds its key
  (`api_key_env`). Loading fails, naming only the variable, if it is unset (or empty) for *every* entry that
  names an `api_key_env` (and the `[embedding]` and `[classifier]` tables), used or not: delete what you do not
  need. A file that fails to load does not stop the worker: it logs the problem by code and keeps the last
  configuration that worked, or, if none had loaded yet, runs with no models, so jobs that need one fail with
  `models.tier_unconfigured`. The file is read when the first job starts and again when the saved configuration
  changes; after a failed load it is not looked at again until then or until the worker restarts.
- **Endpoints must be safe.** A `base_url` must be `https`, or `http` to `localhost`, with no
  credentials, query or fragment in it.
- **Fallback is for transient failures only** (rate limits, timeouts, 5xx). A model that answers
  badly is not replaced silently, and a missing tier never crosses to another provider.
- **A gateway** that speaks the Anthropic protocol is reached with `provider = "anthropic"` and the
  gateway's root URL as `base_url`, which keeps cache-token reporting.
- **Optional embeddings** for vector recall: an `[embedding]` table (`model`, `base_url`, `api_key_env`,
  `dimension = 1024`) for an OpenAI-compatible embeddings endpoint. Without it recall still uses
  entities, full-text and similar-word matching. The 1024 width is fixed by the database column.

### How a model is priced

A call is refused unless its price is known, because spend cannot be limited without it. A price is
found, in order, from: declared `input_usd_per_mtok` and `output_usd_per_mtok`; zero for `ollama`; or
the built-in catalogue (`genai-prices`), looked up by `price_ref = "provider:model"` if you give one
(use it to borrow an entry for a model name the catalogue does not know), otherwise by the model name
for the `anthropic` and `gemini` providers only. An `openai-compatible` entry therefore needs `price_ref`
or declared rates. Otherwise the request fails with `llm.model_unpriced`. A model that reasons before answering is billed for its reasoning tokens: set
`reasoning_in_output = true` when the provider's output count already includes them (OpenAI does) and
`false` when it reports them apart; leave it out when unsure and they are added, which can only over-count.

## Budgets

Before each model call the worker **reserves** the call's worst-case cost in the ledger; after the call
it **settles** the real cost. A call is refused if it would take total spend past a cap:

- a **job cap**: `--budget USD` when starting a job, or `novelist job budget JOB USD`;
- a **novel cap**: `novelist novel set NOVEL --budget USD` (owner).

When a call is refused the job moves to `paused_for_budget` and waits at the `budget` gate. Raise the
cap, then `novelist job resume JOB` (or `job approve JOB budget`): the job continues the same scene.
Declining ends the job as paused. Setting a cap below what was already spent is allowed; it only blocks
further calls.

`novelist novel usage NOVEL` (and `job usage JOB`) reports cost in three states:

| State | Meaning |
|---|---|
| settled | Billed and known |
| in flight | Reserved for a call of a job that is still working |
| unresolved | Reserved for a call that never settled although its job ended (a killed worker): it may have been billed, so it still counts against the cap |

The total is the sum the budget check uses. The novel's report also gives words written and the cost per 1,000
words; a job's report gives the three spend states and the breakdown by role. Costs are **list-price estimates** from reported tokens, not invoices. Releasing an unresolved
reservation is not yet possible from the API.

## Models for an explicit novel

A novel rated explicit runs only on entries you marked `uncensored = true`, for every role. An optional
`[classifier]` table adds a second safety check and must be marked too. It uses an embedding model only if that is marked; with
none marked it runs without vector recall. See [Adult fiction](adult-fiction.md).

## A model that ignores tool calls

Every role returns structured output (a draft, a plan, a verdict). By default that is a forced tool
call, which most hosted models support. Some endpoints, and many local or uncensored models, ignore tool
definitions and answer in plain text, so every role fails with "exceeded maximum output retries". For an
`openai-compatible` or `ollama` entry, set `structured_output = "prompted"`: Novelist then sends no tools,
asks for a JSON object, puts the schema in the instructions and reads the reply as JSON. It is less
reliable than a tool call, since the model is not forced to follow the schema; it only helps where the
tool call does not work. The default is `"tool"`; other providers refuse the setting.

## Choosing a different tier for one novel

`novelist novel set NOVEL --tier novelist=economy` makes that role use another tier for this novel
(`--remove-tier ROLE` undoes it; `novel settings NOVEL` shows what is set). Only roles you name change.
Rules:

- **A job takes the tiers its novel had when the job started.** A later change applies to jobs started
  after it, so a running or replayed job never switches models half way.
- The API refuses a tier your models file does not configure (`settings.tier_unconfigured`, with the
  tier names) when the server can read the file. If it cannot, the worker fails the job with
  `models.tier_unconfigured` instead of using another model.
- `novelist models` (owner token) lists the configured tiers and their models, never the keys.

## Prompt caching and what is never sent

Each role's long, stable instructions form a cached prefix (prompt caching on providers that support
it). Prompts and manuscript text are never written to logs, traces or error messages: see
[Security](../threat-model.md).
