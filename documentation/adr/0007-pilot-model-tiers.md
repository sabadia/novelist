# 0007. Provisional model tiers from the first bilingual pilot

**Status:** provisional. Three reviewers rated the same small sample. More reviewers do not add
more scenes. Round two (below) was rated by two reviewers on five or six scenes per arm, so it
changes direction only provisionally.

## Context
The plan routes work to a premium or an economy model and wraps drafting in a structured pipeline
(plan, draft, extract canon, check, rewrite). Before building that, a pilot compared two approaches
on two Anthropic models reached through an OpenAI-compatible gateway:

- **direct**: one prompt that writes the scene, then an impact check;
- **structured**: a plan, a draft, a continuity check and a rewrite, then an impact check.

The models were `claude-sonnet-5-5` (premium) and `claude-haiku-5-5` (economy). The pilot used six
fixtures per model (three English and three Bangla), so 12 scenes per model. Three reviewers scored
the same blinded pairs on separate pages per model, using six 1–5 rubric dimensions, a pairwise
preference and a free-text critical-defect field. Only the first reviewer supplied numeric impact
accuracy scores. The two additional reviews used existing outputs, not new model calls.

## What was measured
Mean across six dimensions, three scenes and three reviewers per cell. Preference counts are votes
across those same three reviewers (nine votes per row, no ties). Costs are estimated list prices per
1,000 words from reported token counts, not gateway receipts.

| Model | Language | Direct | Structured | Votes (direct / structured) | Cost per 1,000 words (direct / structured) |
|---|---|---|---|---|---|
| Haiku | English | 3.63 | 4.37 | 2 / 7 | USD 0.004 / 0.009 |
| Haiku | Bangla | 3.31 | 3.33 | 3 / 6 | USD 0.009 / 0.023 |
| Sonnet | English | 4.54 | 4.17 | 6 / 3 | USD 0.065 / 0.198 |
| Sonnet | Bangla | 4.04 | 4.30 | 2 / 7 | USD 0.129 / 0.429 |

- **Reported critical defects.** Reviewers flagged 5 of 12 distinct direct outputs and 3 of 12
  structured outputs. At least two reviewers flagged the same output in 3 direct outputs (all Bangla)
  and no structured outputs. These are reviewer flags, not adjudicated defects.
- **Rubric agreement.** Comparing each pair of reviewers on the same output and rubric dimension,
  265 of 432 scores matched exactly and 429 of 432 were within one point. This is raw agreement,
  not chance-adjusted.
- **Impact-check accuracy.** The first reviewer scored Sonnet 4.17 out of 5 on average (range 3 to 5)
  and Haiku 2.67. Four of the six Haiku English checks scored 1. The additional reviews did not
  supply comparable numeric impact scores.
- **Cost.** The structured approach cost 2.1 to 2.6 times as much as direct on Haiku and 3.0 to 3.3
  times as much on Sonnet.

## Decision
Until a larger test says otherwise:

1. **Draft Bangla with the premium tier.** Sonnet scored higher in both Bangla arms, with its
   structured arm preferred in 7 of 9 votes.
2. **Run the canon and impact check on the premium tier.** The first reviewer's impact scores support
   this provisional default. Re-test with a shared numeric rubric before routing checks to economy.
3. **Keep the structured approach, but do not assume it improves every draft.** Rubric scores moved
   in opposite directions for Sonnet in English and Bangla. Reviewers flagged fewer distinct outputs
   with the structured approach, but still found issues to investigate.
4. **Economy-tier English drafting is now a candidate, not a default.** Haiku structured English scored 4.37 and won 7 of 9
   within-model preference votes, at about one seventh of Sonnet direct English's estimated cost per
   1,000 words. Round two's two reviewers found a smaller version of the same pattern. M3 should keep English drafting
   configurable by tier (the per-language override exists) and re-test it in M6 with two independent
   reviewers; the code defaults still route the novelist role to the premium tier.

## Limits of this evidence
- Three reviewers rated the same three scenes per cell. Votes and scores on a shared scene do not
  increase the number of independent scenes.
- Each model was rated on its own page and in its own session, so scores are not calibrated across
  models. Comparing Haiku structured English with Sonnet direct English is suggestive only.
- Haiku's structured English scenes were about 200 words longer than its direct ones (757 against 555
  on average), though both stayed in the 500 to 800 word target. Length may favour the longer scenes.
- Fixtures are short synthetic scenes with a written canon. Long-range continuity over many chapters
  is not tested here.
- The price library quotes Haiku at different per-token rates depending on request size (issue #77).
  Haiku costs above may be up to five times too low, which would not change any ranking by cost.
- One Sonnet structured scene began with editor's notes before the story (issue #78), and a different
  Sonnet scene needed a retry after a gateway timeout. Review copies had titles and horizontal rules
  stripped so formatting did not reveal the approach; raw outputs were kept.

## Round two: generated, not yet rated
Round one left three open questions: economy-tier English drafting, the Gemini tier, and a larger
English sample. Six new English fixtures (`en-07` to `en-12`: historical, romance, horror, science
fiction, fantasy, literary) were added, each with the same kind of planted canon (an injury or limit,
a secret, a deadline). The review form also gained one shared 1 to 5 score for impact-check
accuracy, so every reviewer scores it, not only the first.

What was generated, and what it cost, with estimates at list price from reported tokens
(not receipts) and the cost guard's conservative request-size rates (issue #77):

| Run | Scenes generated | Estimated cost | Notes |
|---|---|---|---|
| Haiku, six new English fixtures | 6 direct, 6 structured | USD 0.33 | one batch hit its spend cap and was finished in a second run |
| Sonnet, six new English fixtures | 5 direct and 5 structured paired, plus 1 unpaired direct | USD 1.14 | the sixth fixture's structured arm hit the cap |
| Gemini 3.5 flash, all 18 fixtures | 16 direct, 1 structured | USD 0.96 | 19 of 36 cases failed or were cut off |

Measured without any human rating:

| Scenes | Mean words | Words in the 500 to 800 target | Estimated cost per 1,000 words |
|---|---|---|---|
| Haiku direct (6) | 656 | 6 of 6 | USD 0.017 |
| Haiku structured (6) | 785 (up to 1,161) | 5 of 6 | USD 0.044 |
| Sonnet direct (5) | 766 | 5 of 5 | USD 0.067 |
| Sonnet structured (5) | 758 | 4 of 5 | USD 0.192 |
| Gemini 3.5 flash direct (16) | 658 | 12 of 16 | USD 0.056 |

- **Gemini 3.5 flash is not a cheaper tier here.** Per 1,000 words it cost 3.3 times Haiku direct and
  about the same as Sonnet direct. Of its 36 cases, 4 failed with HTTP 503, 2 failed output
  validation after one retry, and 13 were refused by the spend cap. It stays in the economy tier's
  chain as a second candidate for transient failures; it is not a primary on this evidence, and its
  prose quality was not rated.
- **Haiku structured still writes longer** than Haiku direct (785 against 656 words), and one scene
  ran to 1,161 words. A preference for the structured arm may partly be a preference for length.
- **The cap was too tight, not the models too dear.** The guard prices every call at the dearest
  size tier, so a cap sized from round one's estimates ran out.

### Round two ratings
Two independent reviewers rated the Haiku set (six scenes per arm) and the Sonnet set (five per
arm) on the same form as round one plus a shared 1 to 5 impact-check score. Files labelled `p2`
were received first but are **not used**: for both sets they matched the first reviewer's file in
every score, impact score, defect note and preference and differed only in the reviewer's name. The
review page keeps progress in the browser, so a second person in the same browser profile starts from
the first person's answers; a second reviewer should use a private window. The two reviewers used
here agree exactly on 92 of 132 rubric scores (70%) and within one point on all 132, and on the
impact score for 13 of 22 scenes.

Mean of the six rubric dimensions and of the impact score, pooled over both reviewers, and each
reviewer's preference per pair (two votes per pair):

| Set | Arm | Rubric mean | Impact check | Votes | Scenes flagged with a critical defect |
|---|---|---|---|---|---|
| Haiku, English | direct | 3.90 | 3.0 | 4 of 12 | 1 |
| Haiku, English | structured | 4.24 | 3.5 | 8 of 12 | 1 |
| Sonnet, English | direct | 4.22 | 3.7 | 4 of 10 | 1 |
| Sonnet, English | structured | 4.45 | 4.0 | 6 of 10 | 0 |

- **The structured arm scored higher for both models, but by less than one reviewer alone suggested.**
  The first reviewer gave structured +0.48 (Haiku) and +0.40 (Sonnet); the second gave +0.20 and
  +0.06, and preferred direct in 3 of 6 Haiku pairs and 3 of 5 Sonnet pairs. The reviewers chose the
  same arm in 4 of 6 Haiku pairs and 3 of 5 Sonnet pairs. For Sonnet English this reverses round one
  (direct 4.54, structured 4.17), so there is still no stable winner and decision 3 stands.
- **Haiku structured matched Sonnet direct.** Pooled, 4.24 against 4.22 (Haiku structured scored
  4.37 in round one; Sonnet direct 4.54). The two were rated on separate pages, so this is
  suggestive only. Length does not explain it: Haiku structured averaged 785 words, Sonnet direct
  766. At the cost guard's rates Haiku structured was cheaper (about USD 0.044 against 0.067 per
  1,000 words), a smaller gap than round one's estimate.
- **Both reviewers independently flagged the same three scenes**, and nothing else: a Haiku
  structured scene in which a nurse who never enters Room 6 describes stripping its bed, a Haiku
  direct scene that changed a required water conflict, and a Sonnet direct scene in which a
  generator outlasts its two-hour limit. These are the planted traps working.
- **Impact checks stayed weaker on Haiku** (3.0 and 3.5) than on Sonnet (3.7 and 4.0), in line with
  round one and decision 2.

### Gemini follow-up: a paired run was not possible
A paired Gemini run (both arms, 12 fixtures) was tried on three routes of the maintainer's gateway
and none could complete it:
- **`gemini/*` routes sit on a free-tier Google key.** The gateway's 429 text names
  `generate_content_free_tier_requests` with a limit of 20 requests per day per model. A paired
  run needs about 80 requests per model, so the quota ran out after one complete pair. The error
  also showed that `gemini/gemini-3.5-flash` is served by upstream `gemini-3.6-flash`.
- **`ag/gemini-3.5-flash` answers every request with a notice** ("Gemini 3.5 Flash is no longer
  available. Please switch to Gemini 3.7 Flash") **as a normal successful completion.** A prose role
  would accept that as a scene; only the structured step rejected it. Of 24 cases, 24 failed.
- **`ag/gemini-3-flash` is an agent wrapper, not a plain model.** A one-word prompt reports about
  2,900 input tokens, it streams unless told not to, its tool arguments omitted required fields
  ("passage text unavailable in prompt"), and one scene began with a fenced note about not needing
  code. Its 17 completed scenes are not clean samples, so they were not rated.

Estimated spend on these attempts was about USD 1.4 (list prices; failed calls count in full).
The Gemini tier therefore stays unrated and is kept only as a fallback candidate. A real
comparison needs a paid Google key or a plain, non-agent route. Two harness changes came out of
this: `evaluation.arms` now allows three output-validation retries, because a model sometimes
answers a structured request in prose, and the review tooling is unchanged.

### Gemini retry: `ag/gemini-4-hydrogen`
After the gateway's `ag/` routes were reported fixed, three were retried. `ag/gemini-3.5-flash` still
answers with its retirement notice and `ag/gemini-3-flash` still fails (notice text inside scenes,
short Bangla scenes of about 270 words, a structured call that omits a required field).
`ag/gemini-4-hydrogen` completed all 12 fixtures (six English, six Bangla) in both arms with no failure
and no stray text, so it was rated by two independent reviewers (agreement: 86 of 144 rubric scores
exact, all 144 within one point, the same preferred arm in 10 of 12 pairs, the same impact score in
18 of 24 scenes).

| Language | Arm | Rubric mean | Impact check | Votes (two reviewers, 12 per language) |
|---|---|---|---|---|
| English | direct | 4.39 | 4.4 | 9 |
| English | structured | 4.14 | 4.4 | 3 |
| Bangla | direct | 4.07 | 4.6 | 7 |
| Bangla | structured | 3.93 | 4.3 | 5 |

- **Direct beat structured in both languages**, unlike Haiku and Sonnet, so the structured pipeline
  helps weaker drafters more than this one. Direct English (4.39) is above Sonnet direct (4.22) and
  Haiku structured (4.24) from the same round, and Bangla direct (4.07) is level with Sonnet's
  round-one Bangla (4.04 direct, 4.30 structured). Those sets were rated on separate pages by
  different reviewer groups, so this is suggestive only.
- **Impact checks scored highest of any model so far** (4.3 to 4.6, against 3.7 to 4.0 for Sonnet).
- **Both reviewers flagged the same two scenes**, `en-11` in both arms, which disclosed the planted
  secret (the traveler is the former ferryman). No other scene was flagged.
- **The price is unknown.** The model is not in the price catalogue, so the run was priced with
  `gemini-3.5-flash` rates as a stand-in (estimated USD 1.73; direct about USD 0.08 per 1,000
  words, which is not a measured cost).
- **Reasoning tokens are not in the usage count.** For one two-sentence request the gateway reported
  23 completion tokens and 465 reasoning tokens, so a ledger that settles from completion tokens
  would under-count a thinking model. Issue #119 tracks this.
- **The route is an agent wrapper**: every request carries about 3,000 hidden prompt tokens, and
  the default model is slow (about 15 seconds for two sentences) because it thinks first. The rated
  scenes were generated with thinking on. A variant id (`-low`, `-medium`, `-high`) changes that;
  `ag/gemini-4-hydrogen-low` answered the same request in about 3 seconds with 76 reasoning tokens.
  Scenes produced with thinking changed are not covered by these ratings and need their own run.

Nothing changes in the defaults: this is one small, two-reviewer sample on a route with unmeasured
pricing. The Gemini tier moves from "unrated" to "a candidate for the premium tier to re-test in M6".

## Economy candidates: `gemini-3.5-flash-lite` and `cx/gpt-6.2-sol` (2026-12-12)
The maintainer asked for `gemini-3.5-flash-lite` (a gateway "combo", priced as the Google AI Studio
model: USD 0.30 and 2.50 per million tokens), and for `cx/gpt-6.2-sol` in its place if it failed our
use case. The extractor is the economy role with the strictest schema and the largest share of spend
(41% of the English live run), so it was the test. Eight real scenes (six English, two Bangla) went
through the pipeline's own extractor prompt and agent, three trials each for the Gemini model and two
for the other, with client retries off:

| | `gemini-3.5-flash-lite` | `cx/gpt-6.2-sol` |
|---|---|---|
| Valid output | 9 of 24, each needing the one output retry | 16 of 16, no retry |
| Claims per scene (kept after locating the quote) | 2.0 (1.4) | 7.1 (6.2) |
| Seconds per call | 7.1 | 32.8 |
| Estimated cost per call (list price) | USD 0.0036 | USD 0.0195 |

- **`gemini-3.5-flash-lite` fails this use case.** It returned a string where the schema needs an
  object and added a field the schema forbids, then died in the live pipeline run the same way (the
  job failed as `internal.error`, now `llm.output_invalid`; issue #148). It cannot turn thinking off
  and the gateway reported 2,170 input tokens for a one-sentence prompt. Through the gateway a bare
  request is answered as a stream; the request the pipeline's client makes got an ordinary reply.
- **`cx/gpt-6.2-sol` replaces it** as the economy fallback after Haiku in the maintainer's local
  configuration. Its price is the catalogue's list price for `gpt-6.2-sol` (USD 2 and 10 per million,
  tiered above 272,000 tokens); what the gateway's own route bills is not known.
- **It is not cheaper than Haiku.** At list prices one extractor call costs more than the Haiku
  extractor call measured in the live run (about USD 0.013), and takes four times as long. Haiku has
  not been run on this exact harness, so the quality comparison is not like for like. Haiku stays the
  first economy model; whether `gpt-6.2-sol` should lead is not decided.
- The whole comparison cost about USD 0.35 at list prices.

## Alternatives considered
- **Adopt the structured approach everywhere.** Rejected: it roughly tripled Sonnet cost and did
  not improve rubric scores in both languages.
- **Use the economy tier for the checker.** Rejected for now on the first reviewer's impact scores.
- **Set permanent tiers per language from this pilot.** Rejected: the sample is too small.

## Revisit when
A second independent reviewer has rated round two, a jointly blinded model comparison is available, reviewers use a shared impact rubric,
or provider pricing changes.
