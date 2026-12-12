# Evaluation harness

Compares two ways of writing a scene, in English and Bangla, and prepares a blinded human review.
Nothing here needs a network connection or a paid model to verify its mechanics.

- **direct**: one request for the scene.
- **structured**: plan, draft, review, at most one targeted rewrite when the review cites defects.

Both arms then answer the same impact question about an edited earlier event, *after* the scene is
final, so the edit cannot leak into the prose.

```sh
uv run python -m evaluation run runs/pilot --model test          # mechanics only, no cost
#   add --fixtures en-01,bn-01 to run a subset; blind and score then cover just those
uv run python -m evaluation blind runs/pilot --seed 19           # after real outputs exist
uv run python -m evaluation page runs/pilot                      # builds review.html to rate in a browser
uv run python -m evaluation score runs/pilot --reviewers 2       # use --reviewers 1 for a single reviewer
```

## What is checked by code

The Pydantic Evals dataset (`evaluation/evals.py`) has the twelve fixtures in
`evaluation/fixtures.json` (six per language) and two deterministic checks: the scene is written in the
requested script, and it is 500-800 words. Whether the draft respects canon, keeps a secret or
reverses an injury is semantic; it is judged by blinded human reviewers.

## Blinded human review

`blind` writes `review.json` (anonymous sample pairs), `ratings-template.json`, and `private-key.json`
(which sample is which arm). The reviewer gets only `review.json`, or the `review.html` page built
from it by `page`: a single offline file that never contains the key, saves progress in the browser,
and downloads `ratings.json` (scores, critical defects, and a preferred scene per pair). The protocol
asks for two fluent reviewers per language. With one reviewer, pass `--reviewers 1`: `summary.json` is
then marked `single_reviewer` because there is no inter-rater agreement, so read its medians as
weaker evidence.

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

`run` accepts any Pydantic AI model id. For any model other than `test` it requires a run-level cap
and a price reference:

```sh
uv run python -m evaluation run runs/pilot-sonnet \
  --model openai-chat:cc/claude-sonnet-5-5 --max-usd 2.40 --price-ref anthropic:claude-sonnet-5-5
```

Before each call the guard reserves a worst-case cost (a deliberately high input estimate plus the
call's output-token ceiling) and refuses the call if it would pass the cap. After the call it uses the
tokens the provider reported. A call that fails ambiguously keeps its reservation as spent. Prices
are list prices from `genai-prices`; a gateway can bill differently, so figures are **estimates, not
receipts**, and `settled_usd` stays `null` until a provider receipt settles the charge. A run that
hits the cap writes its partial `outputs.json` and `usage.json` and then fails.

## Status

Fixtures: the original twelve (six English, six Bangla) plus six English ones (`en-07` to `en-12`)
added for round two. Review ratings may include a shared `impact_score` (1 to 5) per scene.

The harness is verified offline with a synthetic model. The first paid pilot (two Anthropic models,
six fixtures, three reviewers) is recorded in [ADR 0007](../documentation/adr/0007-pilot-model-tiers.md).
Run output stays in the git-ignored `eval-runs/` directory.

## Embedding recall benchmark

`recall_bench` chooses the embedding model for the vector recall channel by English and Bangla
recall, as ADR 0004 requires. It indexes a small parallel corpus (30 passages and 20 queries per
language, in `recall/corpus.json`) into a real PostgreSQL, then ranks every query three ways:
**lexical** (the product's own full-text and similar-word channels), **vector** (cosine similarity of
normalised embeddings) and **fused** (reciprocal rank fusion of the two).

```sh
# Lexical baseline only: needs podman or docker, downloads no model.
uv run python -m evaluation.recall_bench eval-runs/recall --lexical-only

# Models. sentence-transformers is deliberately not a project dependency, so it is added ad hoc.
uv run --with sentence-transformers python -m evaluation.recall_bench eval-runs/recall \
    --models Qwen/Qwen3-Embedding-0.6B BAAI/bge-m3 --vector-weights 1 2 5
```

Hosted models from the gateway are scored with `--api-models gemini/gemini-embedding-001 ...`, which
reads `OPENAI_BASE_URL` and `OPENAI_API_KEY` from the environment and sends the corpus text (synthetic)
to that endpoint; a model the gateway refuses is recorded as an error in `results.json`.

`--vector-weights` also reports fusion with the vector channel weighted that much (lexical is 1).
Model files are cached in `eval-runs/recall/hf-cache` (git-ignored), not in your home folder; deleting
that folder removes them. `sentence-transformers` and PyTorch themselves go into uv's cache.

The corpus is synthetic and small, so differences of a few points between models are noise; it is
meant to expose large gaps, especially for Bangla. Its Bangla text was drafted by the assistant and
needs a fluent reader's review before the result is relied on.
