## Novelist

This project writes a novel with Novelist. Novelist keeps the story (bible, canon with evidence, context,
recall, continuity checks); you play its writing roles. If the `novelist_*` MCP tools are available use them;
otherwise use `novelist agent ... --json` in the shell (the `novelist` command is signed in).

Per scene: `scene_brief` (plan) -> `scene_context` (write the prose) -> `check_scene` with the prose alone
(get the extractor and review tasks) -> do them -> `check_scene` with claims, delta and findings ->
fix what is reported, at most twice -> `commit_scene` with `base_revision` = the brief's
`head_revision_id`. Save a chapter summary after its last scene.

Rules: copy each claim's `quote` exactly from the prose; use entity ids, never names; do not skip the
check; ask before deleting anything; if a Novelist job is writing (`novel.has_active_jobs`) wait.
You cannot start Novelist's own agents (setup, generate, repair, revise) and do not need to.
Full instructions: the `novelist` skill (integrations/skills/novelist/SKILL.md).
