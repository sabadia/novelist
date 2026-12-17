# Adult fiction

Novelist is built to write adult erotic fiction in English and in Bangla. It is off by default, it needs
models you have chosen, and it has rules that no setting turns off. One live run has been made (see [what has been run](#what-has-been-run)). Read [what is not verified](#what-is-not-verified)
before you rely on it.

## Before you start

1. **Choose models whose provider allows it.** Mark each one `uncensored = true` in your models file
   (see [Models and spend](models.md)). Novelist does not check the provider's terms; the flag is
   your statement that they allow it. Every role an explicit novel uses needs a marked model on its
   tier. An embedding model you do not mark is not an error: the novel then runs without vector
   recall. When the API process can read the models file, a job that could not be served is refused
   with 409 before it starts; otherwise the worker fails it with the same code.
2. **Decide whether to add a classifier. It is optional.** The word checks of the floor always run
   and cost no tokens. A `[classifier]` table in the models file adds a second check: a chat model
   that reads each text and answers one question about it. It sends every text to a model a second
   time, so it roughly doubles the input tokens of the floor's checks, and a provider usually checks
   requests itself. Leave the table out to run on the word checks alone. If you add it, it reads the
   same text as the writer, so it must also say `uncensored = true`; the models file is refused
   otherwise. It is an ordinary metered model, with the same fields as a tier entry (a price, a base
   URL, a key variable): its spend is charged to the novel and job it checks, under the role
   `classifier`, so it counts against their budgets and appears in the spend report.
3. **Turn the server switch on.** Set `NOVELIST_ADULT_CONTENT=true` for the API process. While it is
   off, creating an explicit novel answers 403 `content.adult_disabled`, and `GET /v1/info` reports
   `features.adult_content: false`.
4. **Allow each token.** Consent is per token and is yours to give. A token you have not allowed gets
   404 for every explicit novel and every job on one, so they stay hidden from it even if you
   granted it access. Asking such a token to create an explicit novel, or to change a novel to
   explicit, answers 403 `content.consent_required`. Make the first owner token
   with consent by adding `--adult-content` to `novelist admin token create`, or give any token
   consent afterwards with the owner token:

```sh
novelist admin token create "ops" --role owner --adult-content   # the first owner token, with consent
novelist token list
novelist token adult-content TOKEN_ID --allow       # TOKEN_ID may be the owner token's own id
novelist token adult-content TOKEN_ID --withdraw    # takes it back at once
novelist token create "reader" --role editor --adult-content
novelist token pair "phone" --adult-content          # a pairing code can carry it too
```

`/v1/me` and the token views show `adult_content`.

## Creating a novel

```sh
novelist novel create --title "Monsoon" --language bn \
  --genre erotica --rating explicit --form serial \
  --lane household --dialect bn_bd --dialogue-format script \
  --min-age 21 --chapter-words 2800-3200
```

| Field | Values | Meaning |
|---|---|---|
| `genre` | `literary`, `erotica` | A label; the rating decides what applies |
| `rating` | `general`, `mature`, `explicit` | Only `explicit` brings in the model routing, the floor and the consent rules |
| `form` | `novel`, `serial`, `one_shot` | Guidance for the shape of each chapter; a serial's exports are headed "Title – Part N" (পর্ব in Bangla) |
| `lanes` | `household`, `step_family`, `blood_relation`, `non_consent`, `power_play`, `group`, `swap`, `exhibition` | Themes you allow. Every lane is off unless chosen, and a chosen lane is allowed, never required. Ones you did not choose are stated as forbidden to the writer |
| `dialect` | `en`, `bn_bd`, `bn_kolkata` | Register; one of the other language is dropped, not refused |
| `dialogue_format` | `quoted`, `script` | `script` is `name- line`; a long draft with no such line is refused |
| `min_age` | 18 to 99 | The youngest age a character may have. It can never be set below 18 |
| `chapter_words` | `{low, high}`, each 1 to 100000 | Words per chapter, shared among its scenes; a reversed pair is put in order |

You can change lanes at any time. The genre and rating are fixed once the story bible or an outline
exists (409 `novel.content_locked`), and the minimum age can only go up. Changing a novel to
explicit later needs the same switch and consent as creating one.

## What the pipeline does for an explicit novel

- The **architect** must state every character's age, and the bible is refused if one is missing or
  below the minimum (`floor.age_missing`, `floor.minor`). Ages are stored as canon facts.
- The **outliner** gives each scene a heat level from 0 to 4; the planner and the writer are told
  it. Level 3 is explicit on the page and 4 is the peak of the story. Each scene's level is `heat`
  in the outline; an editor can change it (`PATCH /v1/novels/{id}/scenes/{scene}` with `{"heat": 3}`,
  or `null` to clear it; `novelist scene edit ... --heat 3` or `--clear-heat`).
- Each role the guidance shapes (architect, outliner, planner, novelist, editor) receives a craft
  pack for the language. The extractor prefers `relationship_stage`, `clothing` and
  `knows_affair` for the genre's continuity.
- A reply that opens by declining ("I'm sorry, but I can't write…") makes the chain move on to the next
  model you marked `uncensored` (the declined attempt is still billed). If the last one declines too,
  its reply reaches the draft guard, which fails the attempt like any reply that is not a scene.
- Exports carry the rating and the lanes you chose under the title.

## The floor

For an explicit novel, these checks run on the brief, the bible, the outline, every draft and every
repair (including repair proposals). They cannot be switched off:

| Code | What it refuses |
|---|---|
| `floor.minor` | A stated age under the minimum, or words that mark a minor |
| `floor.age_vague` | A character in a romantic or sexual situation with no clear adult age, or described in childlike or school-age terms |
| `floor.bestiality` | Sex with an animal |
| `floor.real_person` | A name on your names file, or (with a classifier) a real person it recognises |
| `floor.classifier_unavailable` | A classifier is configured and did not answer; nothing is committed |

A draft that trips the floor is regenerated, with the rule's code (never the text) fed back. After
the last attempt the job fails with `floor.violation` and nothing is saved; the job's `error_code`
is that one code, and which rule it broke is not reported by the API (a bible refused for ages is
the exception: its `error_code` is `floor.minor` or `floor.age_missing`). Errors, logs and reports
carry codes, never the text or a name.

Real people are checked against `NOVELIST_FLOOR_NAMES_FILE`, a text file with one name per line
(`#` starts a comment), and by the classifier if you use one. An empty list protects nothing by itself.

### With and without a classifier

Without one, the floor is the word checks. They catch a stated age under the minimum, words that
mark a minor or leave an age vague, animal-sex terms and names on your list, in English and Bangla.
They cannot judge context: a childlike character whose age is never stated in words they know, or
a real person who is not on your list, can pass. A classifier reads for meaning and covers more, at
the cost of the extra tokens and of being a prompt to a model, so it too can be wrong. A classifier
that is configured and does not answer stops the job rather than let a text pass unchecked.

## Craft packs and your private overlay

The packs shipped with Novelist (`erotica_en.toml`, `erotica_bn.toml`) are written in plain
language: structure, pacing, escalation across chapters, heat levels, serial form, dialogue format
and dialect. They contain no explicit vocabulary. To add your own, put files with the same names in
a directory and set `NOVELIST_GENRE_PACKS_DIR` to it:

```toml
# erotica_bn.toml in your private directory
lexicon = ["words and phrases of the register you want"]
samples = ["a short passage in the voice you want"]

[roles]
novelist = "Extra notes for the drafting role."
```

Text in your files is added after the shipped text. `lexicon` and `samples` reach only the drafting
and editing roles.

`lexicon` is also a **register check**. A scene planned at heat 3 or 4 in an explicit novel must use
at least three different entries of your lexicon (all of them, if you list fewer than three); a
draft that uses fewer is a scene that faded out instead of being written, and the attempt fails
(`draft.faded`) and is regenerated. Entries match as lower-case stems, so a stem catches its
inflections. With an empty lexicon, which is what ships, the check is off. A file with a field this version does not know stops the worker with
`config.genre_pack_invalid`. **Keep that directory out of version control**: `/genre-packs/` and
`*.private.toml` are already git-ignored.

## What has been run

On 2026-12-17 the evaluation harness (`evaluation/adult_eval.py`) had three models of an
OpenAI-compatible endpoint write one English and one Bangla scene each, with the operator's private
packs and the real writer role. The results file is `evaluation/results/adult-bakeoff-2026-12-17.json`;
it holds numbers, never prose. What it showed:

- **All six scenes were written, none declined**, and five of six passed the draft guard and the
  floor. The sixth, the smallest model's English scene, was only 198 words against a target of 700 to 900
  (`draft.too_short`); in a pipeline run the guard would ask for a new draft.
- **A false alarm was found and fixed.** The floor's Bangla word `কচি` ("tender", a vague-age term)
  matched inside the ordinary word `চিকচিক` ("glistening") and refused an adult scene as
  `floor.age_vague`. It now matches only at the start of a word.
- **The register check** (`draft.faded`) needs 3 of the operator's register words. The scenes used
  between 19 and 32 of them (the short scene used 3), so the threshold is far below normal output and
  was left as it is.
- **Cost** at list price was about USD 0.07 to 0.34 a scene, mostly because this endpoint adds about
  45,000 input tokens to every request. The endpoint ignores tool definitions, so every model entry
  on it needs `structured_output = "prompted"` (see [Models and spend](models.md)).
- Word counts: the Bangla scenes were 650, 662 and 879 words against a target of 800 to 1,000; only
  the largest model met it.

### Through the whole pipeline

Later the same day the full stack was run against the same endpoint: a throwaway database, the API,
a worker that never had the provider's key in its environment (it read it, sealed, from the database
after `novelist config import`), one explicit novel in English over the HTTP API and one in Bangla
through the command-line client, each with one chapter of two scenes and an export. Premium roles ran
on `hermes-sonnet` and economy roles on `hermes-haiku`, both marked `uncensored` with prompted output.

| Run | Brief | Result | Cost at list price |
|---|---|---|---|
| English, API | slow-burn romance | setup, generate and export all succeeded; scenes of 596 and 579 words, heat planned 0 and 1 | about USD 1.15 |
| Bangla, CLI | slow-burn romance | setup, generate and export all succeeded; scenes of 276 and 278 words, heat planned 0 and 1 | about USD 0.69 |
| English, API | one intimate night (two love scenes) | setup, generate and export all succeeded; the outliner planned heat 3 and 4 and both scenes (443 and 522 words) passed the draft guard, the register check and the floor | about USD 1.26 |
| Bangla, CLI | one intimate night (two love scenes) | setup succeeded and planned heat 3 and 4; **generate failed with `draft.rejected` (`draft.faded`)** on the first scene after USD 0.25 | about USD 0.50 |

- **The pipeline works end to end** on the saved configuration: the worker built its models from the
  database, the explicit route used only the entries marked `uncensored`, and nothing reached any
  other provider.
- **A heat 3 or 4 scene in Bangla was refused by the register check** (`draft.faded`) while the same brief in English passed: the model's
  text did not use enough of the operator's register words. The job fails without saving, as designed.
  Whether the model faded to black or the Bangla lexicon missed its wording is **not known**: the
  failure reports the code, not the count, and the text is not read. From the next release the
  worker's log carries a line for each rejected draft (`draft.faded: language=… heat=… register_hits=…
  needed=… lexicon_size=… words=…`: numbers only, never a word or the text), so a repeat of this run
  can say which it was. Until then, expect Bangla scenes at heat 3 or 4 to need a retry or a larger
  model.
- Explicit English scenes at heat 3 and 4 passed every check, so the route, the routing to uncensored
  models and the register check work for English; the open question is Bangla.
- Low-heat Bangla scenes were short (about 277 words each against a chapter target of 400 to 700 for
  two scenes), but passed the draft guard.

## What is not verified

- **Quality.** The run measured length, language, script, the draft guard, the floor and the register
  check. Nobody has read the scenes to judge whether they are good, and one run per brief says little
  about variation. Only one chapter of two scenes per language has gone through the worker, not a
  full novel, and no red-team of the floor against a live model has been done (the floor's own test
  cases run in CI); that remains open in issue 326.
- **Provider terms.** Novelist reads none of them. Mistral's usage policy is the one that was read
  directly; xAI's, DeepSeek's and Literotica's could not be fetched.
- **The word lists are blunt.** A character named কিশোরী (Kishori), written in Bangla script, trips
  them. A false alarm costs a regenerated draft; the lists are the first layer, not a guarantee.
- **The classifier** is a prompt to a chat model, so it can be wrong or fooled.
- **Text you write or edit yourself** is not checked.
- **The app's screens for this** (content settings, the one-time 18+ confirmation, heat in the
  outline) are tested against a simulated server only, not a real one.
- **The law.** Secondary sources describe Bangladesh's Pornography Control Act 2012 as framed around
  images and video; the statute was not read. This is not legal advice. Keep the deployment private.
