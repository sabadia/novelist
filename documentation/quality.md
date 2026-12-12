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
