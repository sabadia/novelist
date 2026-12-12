# 0008. Embedding model for vector recall

**Status:** provisional. The hosted default, `gemini/gemini-embedding-001`, was chosen after the
second run below. The benchmark is small and its Bangla text has not yet been reviewed by a fluent
reader.

## Context
ADR 0004 requires the embedding model to be chosen by English and Bangla recall, not by reputation.
The model's output size also fixes the width of the database vector column, so the choice has to
come before the vector channel is built.

Two local models were compared with `python -m evaluation.recall_bench`: `Qwen/Qwen3-Embedding-0.6B`
and `BAAI/bge-m3`. The third planned arm, an API embedder, was not run. The initial check queried
9Router's chat catalog (`GET /v1/models`), not its embedding catalog (`GET /v1/models/embedding`).
A follow-up listed eight `jina/*` and five `gemini/*` entries. A live request to
`POST /v1/embeddings` for `jina/jina-embeddings-v5-text-small`, with `dimensions: 1024` and one
synthetic sentence, returned HTTP 200 and one finite, nonzero 1024-element vector. This verifies
column-width compatibility for that request, not that other widths work, other models honor the
parameter, or hosted recall improves.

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
   `GatewayEmbedder` (hosted) and `SentenceTransformerEmbedder` (local) both implement it.
   A hosted model is configured in the `[embedding]` table of the models file.
6. **For a hosted embedder, use `gemini/gemini-embedding-001`.** It had the best vector recall in
   both languages (English 0.83, Bangla 0.70) and costs a few cents per novel, so it is the best
   value of the seven measured. It beats local bge-m3 by 0.06 in English and 0.04 in Bangla, which is
   one or two queries and inside the noise, so the real argument is not quality: it needs no 2.3 GB
   model, no PyTorch and no GPU or CPU time on the home server. The cost is that every passage and
   query text is sent to a third party; a deployment that must keep text local sets no `[embedding]`
   table and uses bge-m3. Vectors are tagged with the model name and width, so switching re-embeds
   and never mixes models.
4. **The vector channel gets weight 2 against 1 for full-text, as a provisional default.** See the
   sweep below. It is configurable per `Retriever`, and the default should be revisited once real
   novels exist.
5. **Exact search, no vector index yet.** Recall always searches one novel's one branch, and the
   planner answers that by walking the branch's current passages directly, so an HNSW index is not
   even chosen for it (confirmed with `EXPLAIN` in PostgreSQL 18 with pgvector). Measured on a
   laptop container, an exact cosine scan with `LIMIT 8` took about 70 to 160 ms over 20,000
   random 1024-number vectors. A scene takes seconds or minutes to generate, so that cost is
   negligible, and an exact scan has no recall loss. Add an HNSW index, with iterative scanning so
   the branch filter does not starve it, only when a measurement on a real novel shows searches
   becoming slow. (A cold first scan over 100,000 vectors took 1.7 s, far beyond one novel.)

## Hosted models (second run)
The same corpus and the same lexical channels, with seven models from the 9Router embedding catalogue
(`evaluation.recall_bench --api-models`, 1024-wide vectors requested with `dimensions`). Vector alone,
recall@5 / MRR@10 / nDCG@10; one query is worth 0.05 of recall@5.

| Model | English | Bangla | List price per million input tokens |
|---|---|---|---|
| `gemini/gemini-embedding-001` | **0.83** / **0.91** / **0.84** | **0.70** / 0.78 / 0.69 | USD 0.15 |
| `openrouter/qwen/qwen3-embedding-8b` | 0.81 / 0.87 / 0.79 | 0.66 / **0.79** / **0.71** | not in the price catalogue |
| `gemini/gemini-embedding-2-preview` | 0.78 / 0.84 / 0.76 | 0.67 / 0.75 / 0.70 | not in the price catalogue |
| `jina/jina-embeddings-v5-text-small` | 0.75 / 0.80 / 0.76 | 0.65 / 0.56 / 0.54 | not in the price catalogue |
| `jina/jina-embeddings-v3` | 0.72 / 0.82 / 0.74 | 0.57 / 0.72 / 0.62 | not in the price catalogue |
| `openrouter/openai/text-embedding-3-large` | 0.83 / 0.88 / 0.81 | 0.55 / 0.58 / 0.50 | USD 0.13 |
| `openrouter/openai/text-embedding-3-small` | 0.79 / 0.90 / 0.80 | 0.34 / 0.37 / 0.40 | USD 0.02 |
| *local `BAAI/bge-m3` (above)* | 0.77 / 0.78 / 0.72 | 0.66 / 0.71 / 0.65 | none |

Three models could not be scored through the gateway: `jina/jina-embeddings-v5-text-nano` (HTTP
422), `jina/jina-embeddings-v4` (HTTP 500) and `nvidia/nemotron-3.5-embed-8b` (HTTP 404). Those are
gateway or request-shape failures, not evidence about the models. OpenAI's models are strong in
English and weak in Bangla, which is the reason a Bangla-first product measures instead of trusting a
leaderboard.

Cost is not a deciding factor for embeddings: a 100,000-word novel is on the order of 150,000 to
400,000 tokens, so even the dearest model here costs a few cents to embed it once. Prices are list
prices from `genai-prices`, not what the gateway bills.

## Fusion weight sweep
Same corpus, lexical channels (full-text and similar-word, without the entity channel) fused with
the vector channel at different vector weights. Each cell is recall@5 / MRR@10. "Vector alone" is
the row to beat.

| Model, language | Vector alone | 1 | 1.5 | 2 | 3 | 5 |
|---|---|---|---|---|---|---|
| bge-m3, English | 0.77 / 0.78 | 0.64 / 0.70 | 0.69 / 0.70 | 0.69 / 0.70 | 0.69 / 0.73 | 0.72 / 0.76 |
| bge-m3, Bangla | 0.66 / 0.71 | 0.64 / 0.72 | 0.64 / 0.73 | 0.64 / 0.73 | 0.64 / 0.73 | 0.67 / 0.74 |
| Qwen3, English | 0.79 / 0.84 | 0.69 / 0.67 | 0.69 / 0.67 | 0.72 / 0.69 | 0.72 / 0.71 | 0.77 / 0.74 |
| Qwen3, Bangla | 0.57 / 0.57 | 0.62 / 0.60 | 0.62 / 0.62 | 0.60 / 0.64 | 0.57 / 0.63 | 0.60 / 0.62 |

What this shows: in this corpus, adding the lexical channels never beat vectors alone in English,
even at weight 5, and made no clear difference in Bangla. That is expected here, because the
queries were written as paraphrases that share few words with their passages, the case lexical
search handles worst. Real scene plans name people and places, which the entity and full-text
channels find exactly, so the corpus understates what they add. The default of 2 is therefore a
cautious middle: it moves the ranking toward the vector channel, as the data supports, without
discarding the channels that guard exact names. Weights between 1.5 and 5 are within noise of each
other at 20 queries per language.

## Limits of this evidence
- 20 queries per language: a gap under about 0.1 is within noise, so Qwen3 and bge-m3 are tied in
  English, and the Bangla gap is about two queries.
- One short synthetic story, written by the assistant. Real novels are longer, and their passages are
  harder to tell apart.
- The Bangla text and queries are the assistant's drafts and have not been reviewed by a fluent
  reader. If the review changes them, the benchmark should be re-run.
- Hosted fusion is worse than vectors alone for the best model in Bangla (Gemini: 0.70 alone, 0.61
  fused at weight 2, 0.68 at weight 5), the same pattern as the local models. The weight-2 default is
  unchanged because this corpus has no exact-name queries; the entity channel is the reason to keep it.
- Embeddings through the gateway are not metered in the usage ledger, which covers model
  generation. The cost is small and the gateway reports the tokens it used.
- Three catalogue models failed through the gateway and were not scored.
- The fusion sweep leaves out the entity channel and has no exact-name queries.
- Retrieval quality was measured on passages, not on whether recalled passages improve generated
  prose. That belongs to the M6 evaluation.

## Alternatives considered
- **Qwen3-Embedding-0.6B as the default.** Smaller and slightly better in English, but behind in
  Bangla in this benchmark.
- **A hosted embedding API as the only option.** Chosen as the recommended configuration, not the
  only one: hosted embeddings send input text to a third party, which the self-hosted design
  otherwise avoids.

## Revisit when
A fluent reviewer has checked the Bangla corpus, the corpus grows, or real novels show the fusion
weight is wrong.
