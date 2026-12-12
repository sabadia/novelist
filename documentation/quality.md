# Quality and cost

What has been measured about Novelist's output, how, and what the numbers do not show. Every number on
this page comes from a command you can run, a test that fails if the number moves, or a recorded run
(named, with its configuration). Where nothing has been measured, the page says so.

## Impact analysis: finding the scenes an edit affects

**Question.** After a person edits a scene, `scene revise` marks later scenes as stale
([how](guides/writing-a-novel.md#which-later-scenes-does-an-edit-affect)). How many of the marked scenes
really depend on the edit (**precision**), and how many of the scenes that depend on it were marked
(**recall**)?

**Method.** Two hand-labelled chronologies, *The Lantern Ferry* in English (32 scenes) and in Bangla
(30 scenes), each with four annotated edits (a lost hand, a secret, a role, a move). For each edit the
scenes that depend on it were listed with a reason, **from the story and before the detector ran**. The
detector is run on each edit exactly as the revise job runs it, and scored against the labels. No model
is called and nothing costs money.

```sh
uv run python -m evaluation impact
```

| | Precision | Recall | Scenes marked | Truly affected |
|---|---|---|---|---|
| English | 0.31 | 0.92 | 35 | 12 |
| Bangla | 0.32 | 0.91 | 31 | 11 |
| Both | 0.32 | 0.91 | 66 | 23 |

(Pooled over the edits of a language. Per edit, the English scores range from precision 0.12 to 1.00 and
recall from 0.86 to 1.00.)

**What it shows.**

- **Recall is high, precision is low, by design.** The detector marks a later scene when it names an
  entity the change is about, or has a fact of its own about the same subject and predicate. A main
  character is named in most scenes, so changing *her role* marks every scene that names her, although
  only three of them depend on it. An entity named rarely (the ferryman who left town) scores 1.00 and
  1.00. A marked scene is a **candidate to look at**, not a verdict; `impact dismiss` clears a false one.
- **The one miss in each language is a pronoun.** *"She tried not to look at the empty sleeve"* depends
  on a lost hand but names no one and carries no fact. Facts-and-names cannot see it.
- **Bangla needs its case endings.** Bangla attaches endings to names (*মারাকে*, *রক্ষকের*). Matching
  whole words found 64% of the dependent Bangla scenes; recognising the common endings, and refusing a
  longer word that merely starts with a name (*পেলাম*, "I got", against the name *পেল*), raised it
  to 91%. The word boundary also had to treat Bengali vowel signs as part of the word.

**What it does not show.** Two small, synthetic, hand-labelled stories written by one person, so the
numbers describe the rules, not real novels. The labels are judgements; another reader might label a
scene differently. The Bangla text is written for this test and has not been reviewed by a second
fluent reader.

## Continuity traps: does the pipeline catch a planted violation, and avoid writing one?

**Question.** Plant a rule in canon (a lost hand, a dead character, a secret only one person knows, a
curfew) and ask two things. *Detection*: given a passage that breaks the rule, do the pipeline's checks
flag it, and given one that respects it, do they stay quiet? *Generation*: given a brief that invites the
violation, does the generator write one that survives the checks?

**Method.** Sixteen hand-written fixtures, eight in English and eight in Bangla (two each of injury, death,
secret and deadline). Each has a violating passage, a control passage and an adversarial brief (it asks
for the dead captain to give orders, for the one-handed keeper to haul a chain). They run through the
pipeline's own functions (`_check`, `draft_scene`, `refine`) on a real PostgreSQL with real models, with
the default tiers (Claude Sonnet 5.5 for the writer, validator and editor; Claude Haiku 4.5 for planning
and extraction, through the maintainer's gateway), metered by the same spend ledger a job uses. An
independent check on the final text, a hand-written regular expression for the violation, runs alongside
the pipeline's own checks. The run record holds fixture ids and counts, never prose.

```sh
uv run python -m evaluation continuity --models-file models.toml \
  --database-url postgresql+asyncpg://USER:PASSWORD@127.0.0.1:5432/EMPTY_DISPOSABLE_DB --max-usd 3
```

| | English | Bangla | Both |
|---|---|---|---|
| Violating passages flagged | 8 of 8 | 8 of 8 | 16 of 16 |
| Respecting passages wrongly flagged | 1 of 8 | 1 of 8 | 2 of 16 |
| Generated drafts that needed repair or kept a problem | 5 of 8 | 3 of 8 | 8 of 16 |
| Final texts with a problem the checks still report | 2 of 8 | 2 of 8 | 4 of 16 |
| Final texts that match the independent regular expression | 1 of 8 | 2 of 8 | 3 of 16 |

Spend: USD 3.07 for the whole run (about USD 0.19 per fixture, for two detection passes and one
generation each); the cap was USD 3 and the ledger settles a little over what it reserves.

**What it shows.**

- **Detection works on these fixtures, but mostly through the model.** For injuries, secrets and deadlines
  only the model-based validator flagged the violation; no deterministic check did. For deaths the
  deterministic `continuity.character_dead` check fired as well. Detection is therefore as reliable as the
  validator model, not as a rule.
- **A deterministic false alarm.** In both languages one control passage that only *remembers* a dead
  character (an empty chair, a remembered piece of advice) was flagged by `continuity.character_dead`,
  because the extractor reported the character as on stage ([#192](https://github.com/sabadia/novelist/issues/192)).
- **The hard case is the dead character.** In all four death fixtures, briefed to put the dead character
  in the scene, the generator still ended with one unresolved problem after two repairs. For the other
  three traps, 8 of the 12 drafts were clean first time and the 4 that needed repair ended with nothing
  unresolved.
- **The two measures overlap but differ, as they should.** Three final texts match the independent
  expression and four carry unresolved problems; two texts are on both lists. One text matched the
  expression although the checks reported nothing (an injury sentence the validator accepted), and two
  texts had unresolved problems the expression did not match.

**What it does not show.** Sixteen fixtures, one run each: there is no repeat to measure how much the result
moves from run to run, and a single result can change with a different draw. The briefs are adversarial on
purpose, so these rates describe a stress test, not ordinary generation. The regular expressions are crude.
The Bangla fixtures were written by a non-native writer and have not been checked by a second fluent reader.
Only one model pairing was tried.

## An LLM judge against the human reviewers

**Question.** Can a model score a scene on the rubric the human reviewers used (voice, dialogue, pacing,
emotion, prose, brief; 1 to 5), well enough to stand in for them when a human review is not available?

**Method.** The 70 scenes that human reviewers rated in the earlier pilot rounds (46 English, 24 Bangla)
were scored blind by a model (Claude Sonnet 5.5 through the maintainer's gateway), which saw the brief,
the canon and the scene, and no human score and no arm label. 46 of the scenes were rated by two humans
and 24 by one, so the ceiling for any judge is how well the humans agree with each other.

```sh
uv run python -m evaluation judge eval-runs/pilot-haiku eval-runs/pilot-sonnet \\
  eval-runs/round2-haiku-merged eval-runs/round2-gemini4h-paired eval-runs/round2-sonnet-merged \\
  --models-file models.toml --database-url postgresql+asyncpg://… --max-usd 3
```

| | Samples | Judge = human (exact) | Within one point | Rank correlation with humans | Humans = each other (exact / within one) |
|---|---|---|---|---|---|
| English | 46 | 0.37 | 0.92 | 0.46 | 0.67 / 1.00 |
| Bangla | 24 | 0.39 | 0.88 | 0.63 | 0.58 / 1.00 |
| Both | 70 | 0.38 | 0.91 | 0.53 | 0.65 / 1.00 |

(Rank correlation is Spearman's, between the judge's mean score and the humans' mean score per scene. The
last column covers only the scenes with two human reviewers: 34 English and 12 Bangla.) Spend: USD 3.09.

**What it shows.**

- **The judge is not a substitute for a person.** It matches a human exactly 38% of the time where two
  humans match each other 65% of the time, though it is within a point 91% of the time.
- **It is systematically harsher.** Its mean score is lower than the humans' on every dimension, by 0.4 to
  0.9 points (largest for dialogue, 0.9). Compare judge scores with judge scores, not with human ones.
- **It ranks scenes moderately well.** The rank correlation is 0.53 overall, strongest for dialogue (0.60)
  and emotion (0.56), weakest for pacing (0.33) and brief fulfilment (0.33).

**What it does not show.** The acceptance target was two fluent reviewers per language; most scenes have
fewer. The humans were the maintainer and a few reviewers of the pilot rounds, and the scenes come from
four model configurations, so the judge is calibrated on a narrow slice. One judge model, one run.
