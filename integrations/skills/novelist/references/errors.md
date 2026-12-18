# What a refusal means

Errors name a stable `code`. They never repeat your text.

| Code | What to do |
|---|---|
| `agent.submission_refused` | Read `draft_problems`, `floor_codes` and `unresolved`. Fix the text, or commit with `accept_unresolved`. |
| `manuscript.stale_revision` (412) | The scene changed since you read it. Read `current_revision`, read the scene again, and rebuild on it. |
| `novel.has_active_jobs` (409) | A Novelist job is writing to this novel. Wait until it is done. |
| `agent.already_there` (409) | The novel has a bible (or an outline) already. Change it with `novelist_call` (entities, rules, arcs, chapters, scenes). |
| `agent.invalid_outline` (409) | A chapter's `scene_heat` has a different number of levels than it has scenes. |
| `floor.violation` (422) | The text broke the safety floor; `codes` says which rule (`floor.minor`, `floor.age_vague`, `floor.age_missing`, `floor.bestiality`, `floor.real_person`). Rewrite what that rule names; every adult character needs a clear age. |
| `floor.classifier_unavailable` (409) | The server's safety classifier did not answer, so nothing was saved. Try the commit again; if it keeps failing, tell the person. |
| `llm.budget_exceeded` (409) | The novel's spending cap blocks the safety check. Tell the person. |
| `auth.agent_forbidden` (403) | You tried to start or steer Novelist's own agents, or to change models. You cannot, and do not need to. |
| `auth.forbidden` (403) | The token's role is too low for this. Tell the person. |
| `storage.not_found` (404) | There is no such id, or the token cannot reach it. Check the id. |
| `manuscript.no_prose` (404) | The scene has no prose yet. |
| `request.invalid` (422) | A field is wrong; `errors` names the places. |

The draft guard's problems (`draft_problems`) are `draft.too_short`, `draft.too_long`, `draft.wrong_script`,
`draft.notice_or_refusal` (it reads like a refusal or a quota notice), `draft.not_plain_prose` (a code fence,
or a preamble such as "Here is the scene"), `draft.no_script_dialogue` (a novel with script-style dialogue
has none) and `draft.faded` (a scene planned at heat 3 or more fades out instead of being written). Send
only the scene's prose, with no notes. A scene has a word range (in the drafting task); write inside it.
