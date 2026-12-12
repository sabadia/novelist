# 0007. Provisional model tiers from the first bilingual pilot

**Status:** provisional. Three reviewers rated the same small sample. More reviewers do not add
more scenes. Round two (below) was rated by **one** reviewer, so it is weak evidence and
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
   1,000 words. Round two's single reviewer found the same pattern. M3 should keep English drafting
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
One reviewer rated the Haiku set (six scenes per arm) and the Sonnet set (five per arm), on the same
form as round one plus a shared 1 to 5 impact-check score. A second reviewer's files were received
but are **not used**: for both sets they match the first reviewer's file in every score, impact
score, defect note and preference, and differ only in the reviewer's name, and were saved about one to two
minutes later. Independent raters do not agree on all 132 rubric scores and all 22 impact scores. The review page keeps progress in
the browser, so a second person who opens it in the same browser profile starts from the first
person's answers. Ask a second reviewer to use a private window or another profile, or clear the
site's stored data first. Scores below are therefore single-reviewer and single-sample.

Mean of the six rubric dimensions, impact-check accuracy (1 to 5), and the reviewer's preference per
scene pair:

| Set | Arm | Rubric mean | Impact check | Preferred | Scenes with a critical defect |
|---|---|---|---|---|---|
| Haiku, English | direct | 3.94 | 3.00 | 1 of 6 | 1 |
| Haiku, English | structured | 4.42 | 3.50 | 5 of 6 | 1 |
| Sonnet, English | direct | 4.17 | 3.60 | 1 of 5 | 1 |
| Sonnet, English | structured | 4.57 | 4.00 | 4 of 5 | 0 |

- **The structured arm scored higher for both models in this round.** For Sonnet English that
  reverses round one (direct 4.54, structured 4.17, three scenes, three reviewers). Across the two
  rounds there is no stable winner for Sonnet in English, so decision 3 stands: do not assume the
  structured pipeline always helps.
- **Haiku structured matched Sonnet direct.** Haiku structured scored 4.42 here and 4.37 in round
  one; Sonnet direct scored 4.17 here and 4.54 in round one. The two were rated on separate pages, so
  this is suggestive only. Length does not explain it: Haiku structured averaged 785 words and Sonnet
  direct 766. At the cost guard's rates the Haiku structured scene was cheaper than Sonnet direct
  (about USD 0.044 against 0.067 per 1,000 words), a smaller gap than round one's estimate.
- **The one critical defect on a Haiku structured scene was a canon slip**: a nurse who never enters
  Room 6 describes stripping its bed. The one on Haiku direct changed a required conflict, and the one
  on Sonnet direct let a generator outlast its two-hour limit. These are the planted traps working.
- **Impact checks stayed weaker on Haiku** (3.0 and 3.5) than on Sonnet (3.6 and 4.0), in line with
  round one and decision 2.

The Gemini set was not rated: it is unpaired, so the current pairing tool cannot present it.

## Alternatives considered
- **Adopt the structured approach everywhere.** Rejected: it roughly tripled Sonnet cost and did
  not improve rubric scores in both languages.
- **Use the economy tier for the checker.** Rejected for now on the first reviewer's impact scores.
- **Set permanent tiers per language from this pilot.** Rejected: the sample is too small.

## Revisit when
A second independent reviewer has rated round two, a jointly blinded model comparison is available, reviewers use a shared impact rubric,
or provider pricing changes.
