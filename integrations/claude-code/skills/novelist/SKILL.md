---
name: novelist
description: Write, continue, edit and manage a whole novel, in English or Bangla, with Novelist, a server that keeps a novel's story bible, canon (facts with evidence) and continuity checks outside the model. Use when asked to write, continue, revise or manage a novel or story with Novelist, or when novelist_* tools or the `novelist` command are available.
---

# Writing a novel with Novelist

Novelist remembers the story so you do not have to: the bible, every fact the story has established with
the words that show it, the context for each scene, earlier passages, and checks that catch a dead character
speaking or a lost hand being used. **You play the roles of its writing agents**; it stores what you send
after checking it. You cannot start Novelist's own agents (setup, generate, repair, revise jobs, models):
those are refused, and you do not need them.

## Two ways to reach it

- **MCP tools** named `novelist_*` (preferred): `novelist_get_playbook`, `novelist_scene_brief`, and so on.
- **The command line**, when there are no tools: `novelist agent playbook|bible|outline|brief|context|check|commit|summary|recall|repair-brief`, each with `--json`, and `--file -` to send JSON on standard input.

Both do the same thing. The names below are the tools; the command is the same word after `novelist agent`.
Your client may show a tool under a longer name (for example with the server's name in front, such as
`mcp__novelist__novelist_scene_brief`): it is the same tool. Use ids exactly as given. Never guess an id.

If you have neither the tools nor the command, you are not connected: tell the person, and point them to
the guide "Writing with an outside LLM agent" in Novelist's documentation. A chat that runs in a browser has
the tools only, no command line.

## The loop

1. **Start.** `novelist_list_novels`, or `novelist_create_novel(title, language, premise)` (`en` or `bn`).
   Ask the person for the premise if you do not have one.
2. **Bible.** `novelist_get_playbook(role="architect")` returns the task, the instructions and the JSON Schema
   of your answer. Write the bible and send it with `novelist_submit_bible`. Give every character a clear
   description, put hard facts in `facts` (an injury is predicate `injury`, value `right_hand:lost`; a secret
   lists who knows it in `known_to`).
3. **Outline.** `novelist_get_playbook(role="outliner", chapters=N, scenes_per_chapter=M)`, then
   `novelist_submit_outline`. Each scene brief names who is on stage and where.
4. **Each scene, in order** (read `references/claims.md` before your first):
   1. `novelist_scene_brief`: the planner's task and `head_revision_id`. Make the plan (goal, viewpoint, beats).
   2. `novelist_scene_context(plan)`: the context to write from and the drafting task with the word range.
      Write the scene in the novel's language, as prose only.
   3. `novelist_check_scene(prose)`: returns the extractor's task (entity ids, canon) and review tasks, and
      says if the draft is too short or long, in the wrong script, or not prose.
   4. Do those tasks: `claims` (new facts, each with a `quote` copied exactly from your prose), `delta` (who
      appears, what is used) and `findings` (your review against canon). Check again with all of it.
   5. If it is not `ready`, fix what `blocking` and `problems` say (the `repair` task shows how), changing
      only what conflicts, and check again. **Repair at most twice.** Then commit, accepting what is
      left with `accept_unresolved`, or ask the person.
   6. `novelist_commit_scene` with the same content and `base_revision` = `head_revision_id` from the brief.
5. **After the last scene of a chapter:** `novelist_save_chapter_summary` (a short paragraph).
   When you finish what the person asked for, say what you wrote and offer the text or an export.
6. **Continuing a novel:** `novelist_get_outline` shows each scene's head revision; the first without one is next.
   Use `novelist_recall(query)` to find earlier passages and `novelist_search_canon` to look up a fact.

## Editing, and what an edit leaves behind

A committed edit retracts what the old text established and marks later scenes that may now be out of
step. `novelist_get_impact` lists them. For each: `novelist_repair_brief` says what changed; rewrite only
the sentences that conflict and `novelist_commit_scene` (a new revision clears the mark). If a scene is
fine as it is, `novelist_dismiss_impact` clears its mark without a rewrite. A scene a person
changed by hand is read into canon with `novelist_commit_scene` and **no** `prose`.

## Everything else

`novelist_find_operations(query)` lists the other operations and `novelist_call(operation, ...)` runs one:
edit the bible (entities, rules, arcs), threads and foreshadowing, canon, branches, exports (Markdown,
EPUB, DOCX), spend, tokens. Use `operation=` in `novelist_find_operations` for the parameters and the
body schema. `If-Match` is found for you.

## Rules

- **Never invent a quote.** A claim whose quote is not in your prose is dropped, and the server tells you.
- **Use entity ids, never names,** in claims and the delta.
- **Do not skip the check.** The server runs everything again on commit and refuses a text that breaks the
  draft guard or the safety floor. Read `references/errors.md` when something is refused.
- **Do not work around a refusal of the safety floor** (`floor.*`). It is not a draft problem to
  rephrase past; say what was refused and ask the person how to go on.
- **Ask the person before deleting** a novel, a fact, an entity or a branch, and before spending the
  person's choices (genre, rating, who the characters are) on a guess.
- **One writer at a time.** If a Novelist job is writing to the novel you get `409 novel.has_active_jobs`:
  wait, do not retry in a loop.
- **Bangla:** read `references/bangla.md`.
- Never put a token, a key or the novel's text anywhere but Novelist. Do not print the token.
