# 0007. Provisional model tiers from the first bilingual pilot

**Status:** provisional. One reviewer rated a small sample, so these are defaults to test again, not conclusions.

## Context
The plan routes work to a premium or an economy model and wraps drafting in a structured pipeline
(plan, draft, extract canon, check, rewrite). Before building that, a pilot compared two approaches
on two Anthropic models reached through an OpenAI-compatible gateway:

- **direct**: one prompt that writes the scene, then an impact check;
- **structured**: a plan, a draft, a continuity check and a rewrite, then an impact check.

The models were `claude-sonnet-5-5` (premium) and `claude-haiku-5-5` (economy). The pilot used six
fixtures per model (three English and three Bangla), so 12 scenes per model. The maintainer is fluent
in both languages and was the only reviewer. Scenes were blinded in pairs, one page per model, and
rated from 1 to 5 on six dimensions, with a free-text critical-defect field and a 1 to 5 rating of the
impact check's accuracy.

## What was measured
Mean of the six dimension scores, three scenes per cell. Cost is the estimated list price per 1,000
words, computed from reported token counts, not from gateway receipts.

| Model | Language | Direct | Structured | Cost per 1,000 words (direct / structured) |
|---|---|---|---|---|
| Haiku | English | 3.78 | 4.61 | USD 0.004 / 0.009 |
| Haiku | Bangla | 3.67 | 3.00 | USD 0.009 / 0.023 |
| Sonnet | English | 4.44 | 4.06 | USD 0.065 / 0.198 |
| Sonnet | Bangla | 4.06 | 4.00 | USD 0.129 / 0.429 |

- **Pairwise preference.** Haiku: structured won 3 of 3 in English and direct won 3 of 3 in Bangla.
  Sonnet: 3 of 6 pairs each way, with no pattern by language.
- **Critical defects.** Two of 12 direct scenes had one (a narrator or character stated something the
  canon said they could not know); both were Bangla. None of the 12 structured scenes had one.
- **Impact-check accuracy.** The reviewer scored the impact check 4.17 out of 5 on average for
  Sonnet (range 3 to 5) and 2.67 for Haiku. Four of the six Haiku English checks scored 1.
- **Cost.** The structured approach cost 2.1 to 2.6 times as much as direct on Haiku and 3.0 to 3.3
  times as much on Sonnet.

## Decision
Until a larger test says otherwise:

1. **Draft Bangla with the premium tier.** Haiku's structured Bangla scored lowest of any cell, and
   Haiku's direct Bangla trailed Sonnet's.
2. **Run the canon and impact check on the premium tier.** An economy model was unreliable at it in
   this pilot, which contradicts the planning assumption that the checker can be an economy
   model. Treat that assumption as unproven.
3. **Keep the structured approach, but for its checks and not as a quality claim.** It showed no
   prose advantage on Sonnet and cost about three times as much; its observed benefit was no
   critical canon defects. Whether that holds on a larger sample is the first thing to re-test.
4. **Test economy-tier English drafting next.** Haiku structured English scored highest of any cell
   (4.61, preferred 3 of 3) at about one seventh of Sonnet direct's cost per 1,000 words. That is
   promising but not established (see limits).

## Limits of this evidence
- One reviewer, so no measure of rater agreement. Three scenes per cell, so one scene moves a mean by
  a third of a point.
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
- **Adopt the structured approach everywhere.** Rejected: it tripled cost with no clear prose gain on
  the premium model.
- **Use the economy tier for the checker.** Rejected for now on the accuracy ratings above.
- **Pick tiers per language from this pilot alone.** Rejected: the sample is too small. The
  continuity-trap suites and a second reviewer in M6 are the planned confirmation.

## Revisit when
The M6 evaluation suites exist, a second reviewer rates the same scenes, or provider pricing changes.
