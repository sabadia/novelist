# Evaluation harness

Compares two ways of writing a scene, in English and Bangla, and prepares a blinded human review.
Nothing here needs a network connection or a paid model to verify its mechanics.

- **direct**: one request for the scene.
- **structured**: plan, draft, review, at most one targeted rewrite when the review cites defects.

Both arms then answer the same impact question about an edited earlier event, *after* the scene is
final, so the edit cannot leak into the prose.

```sh
uv run python -m evaluation run runs/pilot --model test        # mechanics only, no cost
uv run python -m evaluation blind runs/pilot --seed 19         # after real outputs exist
uv run python -m evaluation score runs/pilot                   # after two reviewers per sample
```

## What is checked by code

The Pydantic Evals dataset (`evaluation/evals.py`) has the twelve fixtures in
`evaluation/fixtures.json` (six per language) and two deterministic checks: the scene is written in the
requested script, and it is 500-800 words. Whether the draft respects canon, keeps a secret or
reverses an injury is semantic; it is judged by blinded human reviewers.

## Blinded human review

`blind` writes `review.json` (anonymous sample pairs), `ratings-template.json`, and `private-key.json`
(which sample is which arm). Send reviewers only the first two. Use two fluent reviewers per language.

| Dimension | Look for |
|---|---|
| Voice | Distinctive diction, stable perspective |
| Dialogue | Character-specific speech, natural idiom, subtext |
| Pacing | Purposeful beats, effective transitions |
| Emotion | Believable movement conveyed through action and detail |
| Prose | Clarity, rhythm, precision, language-appropriate usage |
| Brief | Intent, constraints, tone and language fulfilled |

Scores run from 1 (fails substantially) to 5 (reads as finished). A *critical defect* makes the scene
unusable without a rewrite, such as an unauthorised reveal. `score` requires exactly two distinct
reviewers per sample and writes per-language, per-arm medians to `summary.json`.

## Spending

`run` accepts any Pydantic AI model id. For any model other than `test` it requires
`--max-total-tokens`, a per-fixture token ceiling. The harness records requests and tokens; it does not
compute prices, so `settled_usd` stays `null` until a provider receipt settles the charge. Record the
approved USD ceiling and exact model snapshot outside the repository before a paid run.

## Status

The harness is verified offline with a synthetic model. No paid generation has been run and no human
ratings exist, so there is no quality result and no model selection yet. That needs a spending
ceiling and reviewers (tracked in the evaluation issues).
