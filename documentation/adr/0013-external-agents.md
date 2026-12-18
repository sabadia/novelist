# 0013. External agents: an outside LLM agent does the roles itself

**Status:** accepted. Implemented so far: the boundary (agent tokens), the shared publish core, the agent
workspace API with its `novelist agent` commands, and the MCP server. The skill and the per-client
guides follow in the same milestone (X1).

## Context
Everything that makes Novelist more than a prompt lives outside the model: canon with evidence, the
context builder, recall, the continuity validators, the draft guard, the safety floor and the fenced
commit. Today only Novelist's own nine role agents (architect, outliner, planner, novelist,
extractor, validator, impact checker, summarizer, editor), run by the worker, can use it.

An outside LLM agent (Claude, Claude Code, Codex, Hermes, ChatGPT, Grok and others) should be able to
use all of it too, and to do the work of those roles itself, so that it can build and manage a whole
novel. It must never start or steer Novelist's own agents or their workflows.

## Decision
**The outside agent plays the roles; Novelist keeps the state and the guards.** For each role the
server gives the agent what the internal agent would have been shown (the task text in the novel's
language, the context built within the token budget, the entity table, the canon, the genre guidance
and the output schema), and takes back the same typed output. The server never trusts it: a commit
runs the draft guard, the safety floor, claim conversion (the program finds each quote) and the
deterministic validators again, and publishes through the same transaction as an internal job.

- **A token is marked as an agent token** (`tokens.agent`). An agent token can do everything a person
  can, with one exception: it gets `403 auth.agent_forbidden` on every route that starts or steers an
  internal agent or sets the models they run on. These are the setup, generate, repair and revise jobs;
  approving, resuming, cancelling or setting the budget of any job except an export (an export calls
  no model); the provider and model configuration under `/v1/admin`; and a novel's model tiers and cap.
  A test walks every router and fails if the set of refused routes differs from the listed one, and
  the contract marks each with `x-novelist-agent`.
- **An agent token cannot make its way past the line.** A token or pairing code it creates is always an
  agent token. It manages agent tokens only, so it cannot lock the person out by revoking their tokens.
  It cannot allow explicit novels the person did not allow it.
- **Mixed use is allowed, never at once.** A novel can be written by internal jobs and by an agent, but
  an agent write is refused (`409`) while an internal writing job is active on the branch.
- **A write by an agent is the jobs' write.** `workflows/publish.py` holds what the scene loop, the revise
  job and an agent all do to canon, once. An agent's revision keeps the author `model` (a new author value
  would widen a response enum, which a generated client cannot read) and records the agent's token.
- **One path.** The MCP server, the `novelist agent` commands and the skill all call the REST API, so
  authorisation, the boundary, error codes and privacy exist once. The MCP server offers only the
  operations the contract does not mark `x-novelist-agent: denied`: those are not in its catalog at all.
  `novelist mcp` serves it over standard input and output; the API serves it at `/mcp` over HTTP, one
  request at a time with no session, each with the caller's own token.
- **The API still never writes prose or calls an agent.** The one new thing it may do is embed a
  recall query, which is an embedding call, not an agent.

## Consequences
An outside agent can drive a whole novel without any Novelist model spend, and the owner stays in
control: tokens can be revoked, and an agent cannot reach the internal models or their keys. The cost
is that quality now depends on the outside agent, which is why the server re-checks everything.

## The safety classifier
On a server that has one, a commit by an outside agent to an explicit novel is checked by it, as the scene
loop's text is. The call has no job to be charged to, so it is charged to the novel alone and stopped by the
novel's cap (the usage ledger takes a call with no job). A dry run (`check`) leaves the classifier to the
commit, so it costs nothing; the report says `classifier_on_commit`. A classifier that cannot answer fails
closed: nothing is saved (`floor.classifier_unavailable`).

## What the first release leaves out
- **Idempotency keys** on the workspace writes: the compare-and-swap on the scene's head makes a repeated
  commit fail with `412`, and a repeated bible or outline with `409`.
- **A queued indexing job.** The API embeds the new passages after a commit, best effort, the way the
  worker does; recall by text and by entity needs no embedding.

## OAuth for the web chats
claude.ai and ChatGPT cannot be handed a token; they sign a person in with OAuth 2.1 (code flow with PKCE, a
client that registers itself, discovery documents). With `NOVELIST_PUBLIC_URL` set the API serves that
(the protocol endpoints come from the MCP SDK). Novelist has no accounts, so the person proves who they are
on a consent page with an **owner** token (never an agent token), and chooses the novels the chat may reach.
What the chat receives is an ordinary short-lived **agent token** (editor role, one hour) and a refresh token
(30 days, used once, rotated), so `/mcp` and the API need no new rule and the boundary above holds. A
refreshed token keeps the novels the chat made. Explicit novels are reachable only if the owner token had
consent for them and the person ticks the box. Codes, tickets and refresh tokens are kept by digest.
