# 0008. Embedding model for vector recall

**Status:** provisional. The benchmark is small and its Bangla text has not yet been reviewed by a
fluent reader.

## Context
ADR 0004 requires the embedding model to be chosen by English and Bangla recall, not by reputation.
The model's output size also fixes the width of the database vector column, so the choice has to
come before the vector channel is built.

Two local models were compared with `python -m evaluation.recall_bench`: `Qwen/Qwen3-Embedding-0.6B`
and `BAAI/bge-m3`. The third planned arm, an API embedder, was not run: the maintainer's model
gateway exposes no embedding models, and no other embedding API key was available.

The corpus is a synthetic parallel story, 30 passages and 20 queries in each language, with the same
relevance judgements in both. Many queries are paraphrases that share few words with the passage
they should find, because lexical search already handles the easy cases. The lexical baseline is the
product's own full-text and similar-word channels, run in a real PostgreSQL 18.

## Results
Mean over 20 queries per language. One query is worth 0.05 of recall@5.

| Language | Method | Recall@5 | MRR@10 | nDCG@10 |
|---|---|---|---|---|
| English | lexical only | 0.55 | 0.53 | 0.52 |
| English | Qwen3 vector | **0.79** | **0.84** | **0.81** |
| English | Qwen3 fused with lexical | 0.69 | 0.67 | 0.69 |
| English | bge-m3 vector | 0.77 | 0.78 | 0.72 |
| English | bge-m3 fused with lexical | 0.64 | 0.70 | 0.68 |
| Bangla | lexical only | 0.51 | 0.42 | 0.41 |
| Bangla | Qwen3 vector | 0.57 | 0.57 | 0.54 |
| Bangla | Qwen3 fused with lexical | 0.62 | 0.60 | 0.56 |
| Bangla | bge-m3 vector | **0.66** | 0.71 | 0.65 |
| Bangla | bge-m3 fused with lexical | 0.64 | **0.72** | **0.66** |

Both models produce 1024-dimension vectors. Encoding the 30 passages and 20 queries took one to
three seconds per language on the maintainer's laptop. On disk the weights are 1.2 GB for Qwen3 and 2.3 GB for
bge-m3 (the download fetched bge-m3 in two formats, 4.5 GB, of which one is enough).

## Decision
1. **Default to `BAAI/bge-m3`.** It was best in Bangla (recall@5 0.64 to 0.66 against 0.57 to 0.62
   for Qwen3, and MRR 0.71 to 0.72 against 0.57 to 0.60) and close in English (0.77 against 0.79
   recall@5, though Qwen3's English nDCG was higher at 0.81 against 0.72). Bangla is a first-class
   language, so the model that is safer there wins a near tie in English.
2. **The vector column is 1024 wide**, which both models share, so switching models later means
   re-embedding but not changing the schema.
3. **The model stays configurable**, as a port, so the choice is not wired into the code.
4. **Fusion weights are not settled.** An equal-weight fusion of lexical and vector results was
   *worse* than vectors alone in English (0.64 to 0.69 against 0.77 to 0.79 recall@5) and about equal
   in Bangla. Lexical search helps where vectors are weak and drags where they are strong. The vector
   channel's weight should be tuned on a larger set before it is fixed; it is not tuned here, because
   20 queries would only overfit.

## Limits of this evidence
- 20 queries per language: a gap under about 0.1 is within noise, so Qwen3 and bge-m3 are tied in
  English, and the Bangla gap is about two queries.
- One short synthetic story, written by the assistant. Real novels are longer, and their passages are
  harder to tell apart.
- The Bangla text and queries are the assistant's drafts and have not been reviewed by a fluent
  reader. If the review changes them, the benchmark should be re-run.
- No API embedder was tested, so this says nothing about hosted models.
- Retrieval quality was measured on passages, not on whether recalled passages improve generated
  prose. That belongs to the M6 evaluation.

## Alternatives considered
- **Qwen3-Embedding-0.6B as the default.** Smaller and slightly better in English, but behind in
  Bangla in this benchmark.
- **A hosted embedding API.** Not tested; it also sends manuscript text to a third party, which the
  self-hosted design avoids by default.

## Revisit when
A fluent reviewer has checked the Bangla corpus, the corpus grows, or an API embedder can be tested.
