# English and Bangla

Novelist writes novels in **English** (`en`) and **Bangla** (`bn`). A novel's language is chosen when it is created
and **cannot be changed**: it selects the prompts, the script check on drafts, the export language tag and the
dialect options. The app's own interface has the same two languages, set separately (**Settings → Language**).

## What differs per language

| Part | English | Bangla |
|---|---|---|
| **Role instructions** | English instructions for each role | Bangla instructions for each role; the model is told to write in Bangla |
| **Draft guard** | A draft with more than 5% of its letters in Bangla script is rejected as the wrong script | A draft with fewer than 60% of its letters in Bangla script is rejected as the wrong script |
| **Text search** | The plain `simple` configuration (words are split, not stemmed) plus trigram matching for similar words | The same. PostgreSQL ships no Bengali configuration, so one inflected form is found from another by the trigram match ([ADR 0004](../adr/0004-postgres-storage.md)) |
| **Vector recall** | Optional, with an embedding model | Optional, with an embedding model that handles Bangla ([ADR 0008](../adr/0008-embedding-model.md)) |
| **Exports** | EPUB is tagged `en` and DOCX `en-US` | EPUB is tagged `bn` and DOCX `bn-BD`. Neither embeds fonts, so the reading machine needs a Bangla font |
| **App text** | English | Bangla, set in fonts bundled with the app (Noto Sans Bengali and Noto Serif Bengali) |
| **Content dialect** (explicit fiction only) | `en` | `bn_bd` (Bangladeshi spoken Bangla) or `bn_kolkata`; a dialect of the other language is dropped |

The deterministic continuity checks (a dead character, a secret, a conflicting fact) work on entities and facts, so
they behave the same in both languages. Two pieces read the text itself: the injury scan knows English and Bangla
body-part words, and stale-scene detection matches Bangla names together with their common case endings.

## Writing in Bangla

- Write the **brief**, the **premise** and the scene briefs in Bangla for a Bangla novel; the models answer in the
  novel's language.
- Names can be written in Bangla script; aliases (for example a nickname) help the matcher find a character.
- A Bangla scene with under 60% of its letters in Bangla script (an answer in English, or a quota notice) is drafted
  again once; if the second draft fails the check too, the job fails with `draft.rejected` and nothing is saved.
- Quality in Bangla has been measured on small hand-rated sets and is lower and costlier than in English in the
  recorded runs: see [Quality and cost](../quality.md) and [ADR 0007](../adr/0007-pilot-model-tiers.md). Choose
  models that handle Bangla well and check the first chapter before running the whole novel.
- Bangla text works in the app on macOS in the Flutter text engine (conjuncts are drawn as single glyphs, which a
  test checks). Typing with each platform's Bangla keyboard, selection across conjuncts and line breaking on every
  platform have **not** been checked by a person: [ADR 0011](../adr/0011-flutter-app.md).

## Mixed text

A Bangla novel may contain English words and names; the script check is a share, not a ban. An English novel may
quote a little Bangla (up to the 5% share). Neither is a mixed-language novel mode.

## Other languages

Not supported. Each language needs its own instructions and script check, and its search behaviour has to be verified; adding one means code,
tests and an evaluation, not just a setting. If you want one, open an issue describing the language's script and
search needs.
