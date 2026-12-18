# Writing with an outside LLM agent

Novelist can write a novel with its own agents, which a worker runs on the models you configure. It can
also be driven by **an outside LLM agent**: Claude, Claude Code, Codex, Hermes, Grok or any agent that can
call an HTTP API or run a command. The outside agent does the work of Novelist's role agents itself, and
Novelist gives it what it keeps outside the model: the story bible, canon with evidence, the context for
each scene, recall of earlier passages and the checks. No Novelist model runs, so nothing is spent on
Novelist's models.

The decision and its limits are in [ADR 0013](../adr/0013-external-agents.md).

## Connecting an agent

An agent that speaks the Model Context Protocol (MCP) gets Novelist as tools, prompts and resources. There
are two ways to connect, with the same tools:

- **Standard input and output.** The agent starts `novelist mcp`, which signs in with the token of
  `novelist login` or `NOVELIST_API_TOKEN` (and `NOVELIST_API_URL`) and talks to the API at that address. Use
  this when the agent runs on a machine that can reach the API.
- **HTTP.** The API serves MCP at `/mcp`. The agent sends `Authorization: Bearer nvl_…` with each request.
  There is no session: every request stands alone and is served as the token that sent it.

The tools are the loop below as one tool each (`novelist_get_playbook`, `novelist_submit_bible`,
`novelist_scene_brief`, `novelist_scene_context`, `novelist_check_scene`, `novelist_commit_scene`,
`novelist_save_chapter_summary`, `novelist_recall`, `novelist_search_canon` and a few more), and two
that reach everything else an agent may do: `novelist_find_operations` lists the operations and
`novelist_call` runs one (editing the bible, forking a branch, exporting, spend, tokens). An operation
that starts or steers Novelist's own agents is not offered at all. Prompts (`write_a_novel`,
`continue_the_novel`, `repair_stale_scenes`) and resources (`novelist://novels/{id}/outline`, `…/bible`,
`…/scenes/{scene_id}`) are offered too.

### Give the agent a token of its own

```sh
novelist token create "Claude Code" --role editor --novel NOVEL_ID:editor --agent
```

An `editor` agent token reaches only the novels it is granted, and can create novels of its own. Use
`--role owner` only if the agent should also manage tokens. The agent's token is shown once; keep it in an
environment variable (`NOVELIST_API_TOKEN`), not in a file you commit.

### Claude Code

```sh
# standard input and output (the agent runs where `novelist login` was done)
claude mcp add --transport stdio novelist -- novelist mcp

# or over HTTP
claude mcp add --transport http novelist https://YOUR-HOST/mcp \
  --header "Authorization: Bearer $NOVELIST_API_TOKEN"
```

The plugin in `integrations/claude-code` carries the skill and the standard-input-and-output server. Add the
repository as a marketplace and install it (`/plugin marketplace add ./path/to/novelist`, then
`/plugin install novelist@novelist`). To use only the skill, copy `integrations/skills/novelist` to
`~/.claude/skills/novelist`.

### Codex

```sh
codex mcp add novelist -- novelist mcp
```

or in `~/.codex/config.toml`:

```toml
[mcp_servers.novelist]
url = "https://YOUR-HOST/mcp"
bearer_token_env_var = "NOVELIST_API_TOKEN"
```

(for standard input and output, `command = "novelist"` and `args = ["mcp"]` instead of `url`). Copy
`integrations/skills/novelist` to `~/.agents/skills/novelist` (or `.agents/skills/novelist` in the project) for
the skill.

### Hermes Agent

In `~/.hermes/config.yaml`:

```yaml
mcp_servers:
  novelist:
    url: "https://YOUR-HOST/mcp"
    headers:
      Authorization: "Bearer ${NOVELIST_API_TOKEN}"
```

or `hermes mcp add novelist --command novelist --args mcp`. Hermes starts a standard-input-and-output server with
a filtered environment, so give it `env:` with `NOVELIST_API_URL` and `NOVELIST_API_TOKEN`, or use HTTP.
Hermes serves its MCP servers through its gateway, which picks up an edited config after about a minute,
and only a session that starts afterwards sees the tools (or run `/reload mcp` in a running one). A session
that starts too soon finds the server `not_connected` and an agent may then fall back to calling the server
with `curl`, which works but is not what you want. Check with `hermes mcp test novelist`. The skill goes in
`~/.hermes/skills/novelist` (`hermes skills list` shows it). This setup was run with Hermes Agent 1.0.6: the
HTTP form above connected, and Hermes wrote a two-scene Bangla novel through the native `novelist_*` tools.

### Grok Build

```sh
grok mcp add novelist -- novelist mcp
grok mcp add --transport http novelist https://YOUR-HOST/mcp --header "Authorization: Bearer ${NOVELIST_API_TOKEN}"
```

or `[mcp_servers.novelist]` in `~/.grok/config.toml` with `command = "novelist"` and `args = ["mcp"]`, or
`url` and a `[mcp_servers.novelist.headers]` table with `Authorization`. Where Grok Build reads skills is not
in the pages this guide was checked against; use the tools and the `AGENTS.md` snippet.

### Any other agent

Any MCP client that can run a command or send a bearer header can use the two forms above. An agent with a
shell and no MCP can use `novelist agent … --json` (below). Put `integrations/AGENTS.md` in the agent's
instructions file (for example `AGENTS.md`) to teach it the loop in a few lines.

### claude.ai, ChatGPT and other web chats

These chats connect from their own cloud, not from your computer, so they need two things: your Novelist
reachable on the internet over **HTTPS on port 443**, and a sign-in (OAuth) in place of a token you paste.

1. **Give Novelist a public address.** Put a reverse proxy or a tunnel service in front of the API so that
   `https://novelist.example.com` reaches it, then tell Novelist its own address:

   ```sh
   NOVELIST_PUBLIC_URL=https://novelist.example.com
   ```

   With that set, the API serves the sign-in (`/authorize`, `/token`, `/register`, `/revoke`, and the
   discovery documents under `/.well-known/`). Without it none of those exist.
2. **Add the connector.**
   - **claude.ai** (Free, Pro and Max): *Customize → Connectors → + Add → Add custom connector*, enter
     `https://novelist.example.com/mcp`, and leave the sign-in method on OAuth with automatic registration
     (DCR). On Team and Enterprise an owner adds it under *Organization settings → Connectors*.
   - **ChatGPT** (on the web): *Plugins → + → Add custom MCP server*, enter
     `https://novelist.example.com/mcp`, and choose OAuth.
3. **Sign in.** The chat sends you to a Novelist page. It asks for your **owner token** (checked once, not
   kept), then which novels the chat may work on and, if the server allows explicit novels, whether it may
   see them. Choose, and press Allow.

The chat then holds an **agent token** named `OAuth: <the chat>`. It lasts an hour and the chat renews it
(the renewal lasts 30 days); the novels it creates stay its own across renewals. See and revoke it with
`novelist token list` and `novelist token revoke`. It can do everything an agent can and nothing Novelist's
own agents can, like any agent token. It never gets the owner role.

These steps follow Anthropic's and OpenAI's documentation and the OAuth tests in this repository; a real
claude.ai or ChatGPT connection has not been run.

## What the agent can and cannot do

An agent holds an **agent token**:

```sh
novelist token create "Claude Code" --role owner --agent
```

It can do everything its role allows: create and edit novels, the bible, canon, the outline and the
prose, fork branches, export, read spend and manage agent tokens. It cannot **start or steer Novelist's own
agents**: setup, generation, repair and revision jobs, approving, resuming, cancelling or budgeting any
job but an export, the providers and models, and a novel's model tiers all answer `403`
(`auth.agent_forbidden`). A novel can be written by jobs and by an agent, but never at the same moment: a
write from an agent is refused (`409`, `novel.has_active_jobs`) while a job that writes is active on the
branch.

## The roles, and how the agent plays each one

| Role | The agent | Novelist gives it | Novelist keeps |
|---|---|---|---|
| Architect | writes the story bible | `agent playbook --role architect` | stores it after the content rules and the floor |
| Outliner | writes the chapters and scene briefs | `agent playbook --role outliner` | creates the chapters and scenes |
| Planner | plans a scene's beats | `agent brief` | |
| Novelist | drafts the prose | `agent context` | the budgeted context, canon and recall |
| Extractor | lists what the scene established, each fact with a quote | the entity table and canon in `agent check` | finds each quote, drops what it cannot find |
| Validator | reviews the scene against canon | the review tasks in `agent check` | the deterministic continuity checks |
| Editor | repairs what was flagged | the repair task in `agent check` | the same checks again |
| Impact checker | | | marks the later scenes an edit leaves out of step |
| Summarizer | summarises a finished chapter | | stores it for later scenes |

## The loop for one scene

```sh
novelist agent brief NOVEL SCENE --json                   # the scene, and the planner's task
novelist agent context NOVEL SCENE --file plan.json --json   # your plan in; context and the drafting task out
# write the prose
novelist agent check NOVEL SCENE --file submission.json --json   # nothing is saved
novelist agent commit NOVEL SCENE --file submission.json --json
```

`submission.json` holds the prose and what you read out of it:

```json
{
  "prose": "…the scene…",
  "claims": [
    {"subject": "<entity id>", "predicate": "located_at", "object_entity": "<place id>",
     "quote": "words copied exactly from the prose"}
  ],
  "delta": {"ordinal": 0, "location": "<place id>", "appearances": [{"character": "<entity id>"}]},
  "findings": [],
  "suspicion_findings": null
}
```

1. Call `check` with the **prose alone**. The report gives the extractor's task (with the entity table and the
   canon the scene may rely on) and the validator's review tasks. It also tells you if the draft is too short
   or long, in the wrong script, or not prose, and whether the safety floor refuses it.
2. Do those tasks. Send `check` again with `claims`, `delta` and your `findings`. The server finds each
   quote in the text (a claim whose quote is not there is dropped and counted in `claims_dropped`), then runs
   the continuity checks. `blocking` lists what breaks canon; `suspicion_review` is a narrow question for
   the cases that depend on how the scene was read. Answer it in `suspicion_findings`: an empty list dismisses
   the suspicion, a finding confirms it.
3. If there are problems, `repair` is the editor's task. Rewrite, then check again. The scene loop repairs at most
   twice and then commits what is left, and you can do the same: `commit --accept-unresolved N`.
4. `commit` runs the same checks and publishes in one transaction: the revision, the facts it establishes
   (what the old text established is retracted), the passages for recall and, for an edit, a mark on each
   later scene it leaves out of step. `If-Match` (the CLI fills it in) is the revision you built on; if the
   scene has moved, you get `412`.

A scene a **person** changed can be read into canon without being rewritten: `commit` with no `prose`.

At a chapter's end, `agent summary NOVEL CHAPTER --file summary.txt` saves its summary for later scenes.
`agent recall NOVEL "what to look for" --before 12` finds earlier passages, and
`agent repair-brief NOVEL SCENE` gives the task for a scene that is **stale** after an edit; rewrite it,
commit it (a new revision clears its mark). If it is fine as it is, `impact dismiss` clears the mark.

## Explicit novels

The safety floor applies to an outside agent exactly as it does to Novelist's own: the word checks run on
every text, and a text that breaks them is refused. If the server also has a safety **classifier**
configured, a commit to an explicit novel is checked by it too. That is a paid model call, charged to the
novel and stopped by its spending cap, so a dry run (`check`) leaves it to the commit (the report says
`classifier_on_commit`). A classifier that does not answer means nothing is saved
(`floor.classifier_unavailable`): try again.

## Over HTTP

The MCP tools and the commands above call the REST API; each is one operation under `/v1/novels/{novel_id}/…/agent/…`; see the
[REST reference](../reference/api.md) (tag `agent`).
