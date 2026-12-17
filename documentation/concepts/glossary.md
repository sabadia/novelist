# Glossary

| Term | Meaning |
|---|---|
| **Adult fiction / explicit novel** | A novel whose rating is `explicit`. Off by default; needs the server switch, the owner's consent per token and models marked `uncensored`. [Guide](../guides/adult-fiction.md) |
| **Advisory** | A problem the validators noticed but do not repair (a change of place between scenes); it is counted, not fixed |
| **Approval gate** | A point where a job stops with status `waiting_for_approval` until you approve or reject it. A gate waits 24 hours; silence counts as a rejection |
| **Architect** | The role that turns a brief into the story bible |
| **Arc** | One sentence about how the story is meant to move; part of the story bible |
| **Assertion** | One established fact, belief, plan, rule or planted hint, with when it holds, who knows it and the evidence for it. [Data model](data-model.md#canon-the-assertion-log) |
| **Bible** | The story bible: entities, rules, arcs, threads and foreshadowing |
| **Branch** | A fork of the manuscript at a scene, to try another direction. [Writing a novel](../guides/writing-a-novel.md#branches-what-if-the-story-went-another-way) |
| **Brief** | What you tell setup the novel is about; also the one-line description of each scene |
| **Budget / cap** | A USD limit on one job or on a whole novel. A job that would pass it pauses |
| **Canon** | Everything the story has established, kept outside the model, in the database |
| **Chain** | The ordered models of a tier: the first is tried first, the rest only after a transient failure |
| **Co-write** | A generation mode that pauses before each scene so you can direct it or write it yourself |
| **Draft guard** | A check that rejects a draft that is too short or long, in the wrong script, or not prose at all |
| **Editor** | The role that repairs a scene or revises it at the end of a chapter |
| **Entity** | A character, location, item or group in the bible |
| **Evidence** | The passage of a revision that supports an extracted fact |
| **Extractor** | The role that reads a scene and reports the facts it established |
| **Floor** | The safety rules for explicit fiction that no setting turns off |
| **Foreshadowing** | Something planted that the story must pay off; shown to the writer until you resolve it |
| **Gate** | See approval gate |
| **Grant** | The right of a token to reach one novel, with a role |
| **Heat** | How explicit a scene is planned to be, 0 to 4 (explicit novels only) |
| **Idempotency key** | A string you send when starting a job so a retry does not start a second one |
| **Job** | A queued piece of work: `setup`, `generate`, `repair`, `export` or `revise` |
| **Lease** | The number a job's worker holds; a commit from an older holder is refused, so a slow worker cannot overwrite a newer one |
| **Novelist** | The role that drafts a scene (and the name of the product) |
| **Ordinal** | A scene's number, counted from 1 across the whole novel |
| **Outliner** | The role that turns the bible into chapters and scene briefs |
| **Pairing code** | A one-time code, valid ten minutes, that stands for a token you described; redeeming it gives the token. [Guide](../guides/access.md#pairing-a-phone-or-another-computer) |
| **Planner** | The role that plans a scene's beats |
| **Premium / standard / economy / local** | The four model tiers. Roles use `premium` or `economy` by default. [Models](../guides/models.md) |
| **Provider** | A model service: `anthropic`, `gemini`, `openai-compatible` or `ollama` |
| **Repair** | A proposed rewrite of a stale scene, bounded to the sentences that conflict; nothing is published until you approve |
| **Revision** | One version of a scene's prose; never overwritten |
| **Revise** | The job that reads a scene a person changed and brings canon in line with it |
| **Role** | Two meanings. A *token role* (`viewer`, `editor`, `owner`); a *model role* (architect, outliner, planner, novelist, extractor, validator, editor, summarizer, and a reserved impact checker) |
| **Scene** | The unit of writing: a numbered part of a chapter, with a brief and a history of revisions |
| **Stale** | A later scene (or chapter summary) that relied on text that has since changed; marked for you to review |
| **Summarizer** | The role that summarises scenes and chapters for later context |
| **Tier** | A named chain of models. Configure what each tier means; roles and novels pick a tier |
| **Token** | A secret (`nvl_…`) that gives access. Only its digest is stored. [Guide](../guides/access.md) |
| **Validator** | The role (and the deterministic checks) that compare a scene with canon |
| **Worker** | The process that runs jobs and calls the models. The API never does |
