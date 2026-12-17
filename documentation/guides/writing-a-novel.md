# Writing a novel

This guide covers the everyday commands. Everything here is also a REST operation: the
[command-line reference](../reference/cli.md) lists which one, and [Using the REST API](api.md) shows
the HTTP side. All examples assume you have followed [Getting started](../getting-started.md): the API
and the worker are running and `novelist login` has been done.

## Where this is in the app

Everything below can be done in [the app](app.md) too. The tabs of a novel map onto the commands like this:

| App tab | What it does | Commands |
|---|---|---|
| Overview | Progress, spend, what is running, **Set up this novel** / **Write scenes** | `novel show`, `novel setup`, `novel generate` |
| Outline | Chapters and scenes; add and edit them | `novel outline`, `chapter ...`, `scene ...` |
| Bible | Characters, places, items, groups, rules, arcs, threads, foreshadowing | `entity`, `rules`, `arcs`, `thread`, `foreshadow` |
| Canon | Search facts, state, close or retract one | `canon ...` |
| Read, Write | The prose, the editor with revision history | `text ...`, `revision ...`, `scene revise` |
| Jobs | Live progress, approvals, budget, cancel, resume | `job ...` |
| Review | Stale scenes and repair proposals | `impact ...`, `repair ...` |
| Branches | Fork and switch | `branch ...`, `--branch` |
| Exports | Make and download Markdown, EPUB or DOCX | `export ...`, `novel export` |
| Brief, Spend and models | The novel's brief and content settings; its cap and tiers | `novel edit`, `novel set`, `novel settings`, `novel usage` |

## How a novel is organised

A **novel** has a language (`en` or `bn`), a premise and style notes, a **story bible**, and a manuscript.
The manuscript is **chapters**, each with **scenes**. A scene's number (its *ordinal*) counts from 1
across the whole novel, and canon is anchored to it: a fact "holds from scene 12". For that reason
chapters and scenes are only ever **appended**: a scene can be added to the last chapter, and nothing can be
inserted or removed in the middle yet.

The **story bible** is:

| Part | What it holds | Commands |
|---|---|---|
| Entities | Characters, locations, items and groups, with aliases and a description | `novelist entity ...` |
| Rules | Hard rules of the world, one sentence each | `novelist rules show\|set` |
| Arcs | The story's arcs, one sentence each | `novelist arcs show\|set` |
| Threads | Plot threads you want opened and later resolved | `novelist thread ...` |
| Foreshadowing | Things planted that must pay off | `novelist foreshadow ...` |

Threads and foreshadowing are stored as canon written by the author. **Open foreshadowing and open
plot threads are shown to the writer** of each scene, from the scene after the one they open at until you
resolve them; the writer may advance a thread or leave it alone. **The validators do not check against threads**:
a thread is what you intend, not something the story has established. **Canon** is everything the
story has established; search it with `novelist canon search`.

## 1. Set up from a brief

```sh
JOB=$(novelist novel setup "$NOVEL" --brief "…" --chapters 3 --scenes 3 | head -1)
novelist job watch "$JOB"
```

Setup asks the *architect* role for the bible (characters, places and hard facts, such as an injury or
a secret and who knows it) and the *outliner* role for chapters, each with a one-line brief per scene.
`--chapters` takes 1 to 40 and `--scenes` (per chapter) 1 to 12. Setup **replaces** the novel's premise,
style guide, rules and arcs with the architect's, so run it before you write your own. It is also
idempotent: if the novel already has entities the architect step is skipped, and if it already has
chapters the outliner step is skipped, so a repeat never pays twice. Read what it made:

```sh
novelist entity list "$NOVEL"
novelist novel outline "$NOVEL"
```

### Approval gates

Add `--gate-bible` and/or `--gate-outline` and the job stops after that step with status
`waiting_for_approval`. Review the bible or outline (edit it if you like), then answer:

```sh
novelist job approve "$JOB" bible          # carry on
novelist job approve "$JOB" outline --reject   # reject: the job is cancelled
```

While a job waits, `job watch` ends with exit code 4. **A gate waits 24 hours.** If nobody answers, it
counts as a rejection: a bible or outline gate cancels the job, and a budget gate leaves it paused.

## 2. Generate

```sh
JOB=$(novelist novel generate "$NOVEL" --budget 5 | head -1)
novelist job watch "$JOB"
```

For each scene the worker plans it, builds a context from canon and earlier passages, drafts it,
extracts the facts it established, validates them, repairs contradictions (at most twice), and commits
it. At the end of a chapter it writes a summary and, if scenes were left with unresolved problems, an
editor pass. See [How it works](../concepts/how-it-works.md).

A scene that **already has prose is skipped**, including prose you wrote yourself, so generating again
continues after the last finished scene. Options: `--only 1,2` writes only those chapters; `--editor` forces the editor pass; `--budget USD`
caps the job. A novel runs **one job at a time**: starting another while one is queued, running,
waiting or paused is refused (exit code 4).

### Gated and co-write generation

By default generation runs without stopping. Two other modes pause for you:

```sh
novelist novel generate "$NOVEL" --gate chapter        # pause after each chapter
novelist novel generate "$NOVEL" --gate scene          # pause after each scene (--gate scene --gate chapter for both)
novelist novel generate "$NOVEL" --cowrite             # pause before each scene (not with --gate)
novelist job approve "$JOB" scene                      # or: chapter; add --reject to stop
```

While the job waits (status `waiting_for_approval`, `job watch` exits 4) you can read, edit prose, change
the next scene's brief or write the next scene yourself. When you approve, the job **reads what you wrote**
(the same job as `scene revise`: it re-extracts canon, and marks later scenes that depended on an edit
stale) and carries on. In **co-write** the pause comes *before* each scene, so you can direct it by
editing its brief or write it by hand, in which case the model skips it. Rejecting a gate, or letting it
time out after 24 hours, **cancels** the job; the scenes already written stay, and another `generate`
continues after the last one. Gates work on a branch too (`--branch`).

Each scene commit is an event, so progress is visible: `scene.committed` reports the scene's number
and word count, how many repairs it needed, how many problems were left unresolved, and how many claims
were kept or dropped.

### Following, pausing and stopping a job

| You want to | Command |
|---|---|
| See a job's status | `novelist job show JOB` |
| Print events as they happen, until it finishes | `novelist job watch JOB` (polls) or `novelist job stream JOB` (server-sent events; reconnects from the last event) |
| Read events once | `novelist job events JOB --after N` |
| Stop it | `novelist job cancel JOB` |
| Continue one that failed, lost its worker, or paused for budget | `novelist job resume JOB` |
| Change its cap | `novelist job budget JOB USD` |
| See what it cost | `novelist job usage JOB` |

A job that fails keeps everything it already committed, and `job resume` continues from there. If the
worker is killed, the job continues when a worker runs again.

## 3. Read and edit the result

```sh
novelist novel export "$NOVEL" --out tide.md                  # the manuscript as Markdown
novelist novel export "$NOVEL" --format epub --out tide.epub  # or --format docx
novelist text show "$NOVEL" "$SCENE"                          # one scene's prose
```

### Exports

An export is a **job**: the server renders the branch's current prose and keeps the file for **24 hours**.
`novel export` starts the job, waits for it and saves the file; the pieces are available separately:

```sh
novelist export start "$NOVEL" --format epub      # a job; follow it with `job watch`
novelist export list "$NOVEL"                     # files that can still be downloaded
novelist export download "$EXPORT" --out tide.epub
```

Markdown, EPUB 3 and DOCX are built without extra libraries. EPUB has a title page, a table of contents
and a file per chapter; DOCX has a title, a page-breaking heading per chapter and Word's language tag
(`en-US` or `bn-BD`); scenes are separated by `* * *`. Anyone who can read the novel can download its
exports (a token with no access gets 404), and a download is refused once the export has expired (`410`,
`export.expired`); expired files are also deleted whenever another export runs. The files have been
checked as well-formed archives and XML by the tests; they have not been opened in Word, Calibre or an
e-reader here, and DOCX has no embedded fonts, so Bangla needs a Bangla font on the reader's machine.

You can change almost everything:

```sh
novelist novel edit "$NOVEL" --premise "…" --style-guide "…"
novelist entity add "$NOVEL" --kind character --name "Mara" --description "The lighthouse keeper"
novelist rules set "$NOVEL" --item "The ferry does not run after dusk." --item "…"   # replaces the whole list
novelist chapter edit "$NOVEL" "$CHAPTER" --outline "…"
novelist scene edit "$NOVEL" "$SCENE" --brief "…"
novelist thread add "$NOVEL" --text "Who wrote the second entry?" --opens-at 1
novelist thread resolve "$NOVEL" "$THREAD" --at 5
```

**Edits are versioned.** Every object carries a version (its ETag). A command that changes something
sends the version it read, so two people cannot overwrite each other: by default it reads the current
version first, and `--if-match` takes the one you saw. A stale edit fails with exit code 4 and tells you
the current version.

### Writing prose yourself

```sh
novelist text write "$NOVEL" "$SCENE" --file chapter1-scene2.txt
novelist revision list "$NOVEL" "$SCENE"
novelist revision diff "$NOVEL" "$SCENE" "$REVISION"      # by paragraph, against its parent
```

Each write is a new **revision** attributed to a human; earlier text is never lost. The write is
checked against the revision it was based on, so it cannot silently replace prose the worker wrote in
the meantime.

### Bringing canon in line with an edit

A prose edit changes the text only. Run `revise` afterwards so the story's memory follows it:

```sh
novelist scene revise "$NOVEL" "$SCENE"
novelist job watch "$JOB"
```

The job reads the scene's current text, **retracts** the facts the earlier revisions established,
records what the new text establishes (each with its quoted evidence), and re-indexes the prose for
recall. It never rewrites your words, and it reports a count of problems the validators would have
flagged rather than repairing them. It is safe to run twice: a revision that was already read changes
nothing (no `scene.revised` event is emitted then). Otherwise the job ends with a `scene.revised` event
(claims, dropped claims, unresolved, advisory, how many facts it retracted and added).

### Which later scenes does an edit affect?

When the facts differ, `revise` also looks for **later scenes that relied on the old text** and marks
them *stale*. A later scene is marked when

- it has facts of its own about the same subject and predicate that moved (a healed hand written against
  a hand that was lost), or
- its text names an entity the change is about (by name or alias, whole words), at a point where the
  changed fact would have held.

An edit that keeps every fact marks nothing. The chapters holding a stale scene have a stale summary.

```sh
novelist impact list "$NOVEL"              # each stale scene, why, and which edit caused it
novelist impact dismiss "$NOVEL" "$SCENE"  # you looked: it is fine as it is
```

`outline` shows `stale` on scenes and `summary_stale` on chapters. A mark clears when the scene gets a new
revision (rewritten by you or the editor pass) or when you dismiss it. Nothing is rewritten for you.
On two small hand-labelled stories the rules found 91% of the dependent scenes, but only about a third
of the scenes they marked really depended on the edit: a marked scene is a candidate to look at
([Quality and cost](../quality.md#impact-analysis-finding-the-scenes-an-edit-affects)).

### Repairing stale scenes

Ask the editor to propose a repair for each stale scene, then decide:

```sh
novelist repair propose "$NOVEL"                 # a job; follow it with `job watch`
novelist repair list "$NOVEL" --status proposed
novelist repair show "$NOVEL" "$REPAIR"          # the proposed text, by paragraph
novelist repair approve "$NOVEL" "$REPAIR"       # publishes it as the scene's next revision
novelist repair reject "$NOVEL" "$REPAIR"
```

A repair is **bounded**: the editor is told which facts changed and to rewrite only the sentences that
conflict; the result must stay within 35% of the scene's length and pass the draft guard, or nothing is
proposed. The validators then count what is still wrong with it (`unresolved`). **Nothing is published
until you approve.** Approving publishes a new revision (attributed to the model), clears the scene's
stale mark, and refuses if the scene changed after the repair was written. Run `novelist scene revise`
afterwards so canon follows the approved text. Writing the scene yourself supersedes its open proposals.

### Branches: what if the story went another way?

A **branch** is a fork of the manuscript at any scene. It shares the scenes up to the fork point with its
parent (the same immutable revisions, not copies), starts with the canon and recall index as they were
there, and has its own chapter summaries. Scenes after the fork point have no prose on the new branch, so
generating on it writes them again.

```sh
novelist branch fork "$NOVEL" what-if --at-scene 6      # keep scenes 1 to 6
novelist --branch what-if novel generate "$NOVEL"       # writes scenes 7 onward on the branch
novelist --branch what-if novel export "$NOVEL" --out what-if.md
novelist branch list "$NOVEL"
```

`--branch NAME` (or `NOVELIST_BRANCH`) makes any command read and change that branch of the novel; main
is the default. Over HTTP it is the `branch` query parameter. It is accepted by canon, impact, the
outline and scene reads, a scene's text and revisions, repair list, show and approve, and the generate,
repair, export and revise job routes. **Prose, revisions, canon, stale marks, repairs, summaries and
exports belong to a branch and never touch another; briefs, outlines, the story bible, threads,
foreshadowing and settings are shared by every branch.** Chapters and scenes are added to the whole novel. Forking is refused while a job works on the novel. A branch cannot be deleted or merged yet
([roadmap](../roadmap.md)). Branch names are letters, digits, `.`, `_` and `-`.

You can also correct canon directly, without touching prose:

```sh
novelist canon add "$NOVEL" --subject "$MARA" --predicate located_at --object-entity "$HARBOR" --valid-from 5
novelist canon close "$NOVEL" "$ASSERTION" --at 9      # it stops holding at scene 9
novelist canon retract "$NOVEL" "$ASSERTION"           # it was wrong
```

These record author-origin assertions in the same log as the extracted ones.

Chapters and scenes can be added but not removed: `chapter add`, and `scene add` to the last chapter.
Neither is allowed while a job is working on the novel.

## 4. Spend and settings

```sh
novelist novel usage "$NOVEL"                         # settled, in flight, unresolved; cost per 1,000 words
novelist novel settings "$NOVEL"
novelist novel set "$NOVEL" --budget 10 --tier novelist=economy
```

See [Models and spend](models.md) for budgets and per-novel tiers.

## 5. Delete

`novelist novel delete NOVEL --yes` removes a novel and everything under it. It needs an owner token
and is refused while a job is running. It cannot be undone.
