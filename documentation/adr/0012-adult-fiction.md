# 0012. Adult fiction: a content profile, a floor, allowed models and consent

**Status:** accepted. The backend is implemented and tested against scripted models and a real
database. It has **not** been run against a live model, and the app screens are not built (see
"What is not done").

## Context
Novelist wrote general novels in English and Bangla. The maintainer asked for a second category:
adult erotic fiction, in Bangla (choti golpo, serials, upannyas) and in English. The pipeline
(bible, outline, plan, draft, extract, validate, repair, commit) and the canon engine already suit
it. What was missing was any notion of genre, a safety floor, a way to send such a novel only to
models whose providers allow it, and craft guidance.

Two facts shaped the design. Several providers prohibit sexually explicit output in their terms
(Anthropic and Google do; Mistral's usage policy, read directly, bans child sexual abuse material,
non-consensual intimate images and exploitation, and does not ban fictional adult text). And the
repository is public, so explicit vocabulary should not live in it.

## Decision
**A content profile on every novel** (`novelist.domain.content`): genre, rating, form, the lanes the
author allows, dialect, dialogue format, a minimum age and a chapter word target. A novel is
**explicit** when its rating is `explicit`, and only then do the rest of this record's rules apply.
The profile has no cross-field rules that a JSON Schema could not state, because the schema fuzz
test showed such rules make the published contract answer 422 to data it allows. Instead a dialect
of the other language is dropped, a reversed word range is put in order, and a repeated lane is
refused.

**A floor that no setting turns off.** Three things are never written for an explicit novel: a
character under the minimum age (never below 18) or with a vague age, a real and identifiable
person, and sex with an animal. Deterministic English and Bangla checks run first and return stable
codes that never carry the text; an optional classifier model is the second layer. The floor
runs on the brief, the bible, the outline, every draft and every repair, including repair
proposals. The classifier is optional because the provider usually checks requests itself and a
classifier sends every text to a model a second time; without one the word checks are the floor. A
classifier that is configured and cannot answer **fails closed**: nothing is committed.

**A refusal moves on.** A model that answers by declining is skipped for the next allowed model in
its chain, and the declined attempt is still billed; if the last one declines, its reply goes to the
draft guard.

**Allowed models only.** A `models.toml` entry, the embedding entry and the classifier can say
`uncensored = true`, the operator's statement that the provider allows explicit fiction. The
application does not check provider terms. An explicit novel uses only marked models, for every
role, and never falls back to an unmarked one. When the API process can read the models file, a job
that could not be served is refused with 409 before it starts; otherwise the worker fails it with
the same code. The job is marked adult when it is created, so a replay cannot pick other agents.

**Consent in two places.** A server switch (`NOVELIST_ADULT_CONTENT`, off by default) and, per
token, the owner's consent. A token without consent gets 404 for every explicit novel and for every
job on one, whatever it was granted: the principal carries the set of explicit novel ids, so every
route that asks `Principal.role_on` is covered at once.

**Craft guidance split in two.** Packs in the repository are written in plain, clinical language
(structure, pacing, escalation, heat levels, serial form, dialogue format, dialect). Explicit
vocabulary and style samples belong to an optional private directory that is added after the public
text and kept out of version control. A test keeps explicit words out of the public packs, using
hashes so the test lists none.

**Pipeline.** A scene has a planned heat level (0 to 4). A chapter word target is shared among its
scenes. A novel that asks for script dialogue (`name- line`) has long drafts without it refused.
Exports carry the rating and the chosen lanes, and a serial's chapters are headed "Part N".

## What is not done
- No live model has run any of this. The first paid run (issue 326) failed before any token was
  billed, because the gateway's upstream credential for the chosen model had expired (recorded in the
  pull request that added the harness).
- The floor's word lists are blunt on purpose and are the first layer, not a guarantee. The
  classifier is a prompt to a chat model, so it can be wrong or fooled, and its spend is not yet in
  the usage ledger (issue 331).
- Text a person writes or edits is not checked by the floor.
- The Flutter app has no screens for any of this (issue 328).

## Consequences
An operator must mark models before an explicit novel can run (a classifier is optional), and must
choose those models by reading their providers' terms. Rejected: a lookup of the requested novel's
rating on every request (the principal carries the set of explicit ids instead, one query per request); cross-field profile rules (above); putting
explicit craft text in the public repository.

## Revisit when
A live run shows the packs do not produce usable Bangla or English; a provider changes its terms;
the classifier proves too weak or too strict; or the app needs the profile in a form this API does
not give.
