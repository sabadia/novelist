# 0007. Provisional model tiers from the first bilingual pilot

**Status:** provisional. Three reviewers rated the same small sample. More reviewers do not add
more scenes.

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
4. **Test economy-tier English drafting next.** Haiku structured English scored 4.37 and won 7 of 9
   within-model preference votes, at about one seventh of Sonnet direct English's estimated cost per
   1,000 words. This was not a head-to-head preference test.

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

## Alternatives considered
- **Adopt the structured approach everywhere.** Rejected: it roughly tripled Sonnet cost and did
  not improve rubric scores in both languages.
- **Use the economy tier for the checker.** Rejected for now on the first reviewer's impact scores.
- **Set permanent tiers per language from this pilot.** Rejected: the sample is too small.

## Revisit when
A larger and jointly blinded model comparison is available, reviewers use a shared impact rubric,
or provider pricing changes.
