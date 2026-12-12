"""Benchmark embedding models for recall in English and Bangla.

For each language it indexes a small parallel corpus in a real PostgreSQL (so the lexical channels
are the product's own), then ranks the same queries three ways: lexical only, vector only, and the
two fused by reciprocal rank fusion. The vector side needs ``sentence-transformers``, which is
deliberately not a project dependency; run it ad hoc:

    uv run --with sentence-transformers python -m evaluation.recall_bench eval-runs/recall \\
        --models Qwen/Qwen3-Embedding-0.6B BAAI/bge-m3

Use ``--lexical-only`` to run without any model. Model files are cached under
``<out>/hf-cache`` so nothing outside the project is touched.
"""

from __future__ import annotations

import argparse
import asyncio
import json
import os
import shutil
import subprocess
import time
from collections.abc import Sequence
from pathlib import Path
from typing import Any

from evaluation.recall_metrics import summarise
from novelist.adapters.db.engine import create_engine, session_factory
from novelist.adapters.db.migrate import upgrade
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.domain.ids import new_id
from novelist.domain.manuscript import Chapter, Language, Novel, Scene, SceneRevision
from novelist.memory.indexing import passages_for_revision
from novelist.memory.retrieval import query_terms, reciprocal_rank_fusion

CORPUS = Path(__file__).parent / "recall" / "corpus.json"
IMAGE = "docker.io/pgvector/pgvector:pg18"
LEXICAL_WEIGHTS = (1.0, 0.5)  # full-text, similar-word: as in the product's Retriever
POOL = 30


def load_corpus() -> dict[str, Any]:
    return json.loads(CORPUS.read_text(encoding="utf-8"))


def check_corpus(corpus: dict[str, Any]) -> None:
    """Fail loudly if the judgements point at passages that do not exist."""
    for lang in ("en", "bn"):
        ids = {p["id"] for p in corpus[lang]["passages"]}
        for q in corpus[lang]["queries"]:
            missing = set(q["relevant"]) - ids
            if missing or not q["relevant"]:
                raise ValueError(f"{q['id']} has bad judgements: {missing}")


async def lexical_rankings(
    url: str, lang: Language, data: dict[str, Any]
) -> dict[str, dict[str, list[str]]]:
    """Index the corpus into PostgreSQL and rank every query with the real lexical channels."""
    engine = create_engine(url=url)
    sessions = session_factory(engine)
    novel_id, chapter_id = new_id(), new_id()
    to_corpus: dict[str, str] = {}
    async with SqlUnitOfWork(sessions) as uow:
        branch = await uow.manuscript.create_novel(Novel(id=novel_id, title="bench", language=lang))
        await uow.manuscript.add_chapter(Chapter(id=chapter_id, novel_id=novel_id, ordinal=0))
        for ordinal, passage in enumerate(data["passages"]):
            scene = Scene(id=new_id(), novel_id=novel_id, chapter_id=chapter_id, ordinal=ordinal)
            await uow.manuscript.add_scene(scene)
            revision = SceneRevision(
                id=new_id(),
                scene_id=scene.id,
                branch_id=branch.id,
                text=passage["text"],
                language=lang,
            )
            await uow.manuscript.add_revision(revision)
            indexed = passages_for_revision(revision, novel_id=novel_id, scene_ordinal=ordinal)
            await uow.passages.index(indexed)
            for item in indexed:
                to_corpus[item.id] = passage["id"]
        await uow.commit()
    out: dict[str, dict[str, list[str]]] = {"fulltext": {}, "similar": {}}
    try:
        async with SqlUnitOfWork(sessions) as uow:
            for q in data["queries"]:
                terms = query_terms(q["text"])
                kw = {"before_ordinal": 10_000, "limit": POOL}
                full = await uow.passages.by_fulltext(novel_id, branch.id, terms, **kw)
                near = await uow.passages.by_similar_words(novel_id, branch.id, terms, **kw)
                out["fulltext"][q["id"]] = [to_corpus[p.id] for p in full]
                out["similar"][q["id"]] = [to_corpus[p.id] for p in near]
    finally:
        await engine.dispose()
    return out


def fuse_lexical(channels: dict[str, dict[str, list[str]]]) -> dict[str, list[str]]:
    return {
        q: [i for i, _ in reciprocal_rank_fusion(
            [channels["fulltext"][q], channels["similar"][q]], weights=LEXICAL_WEIGHTS)]
        for q in channels["fulltext"]
    }  # fmt: skip


def vector_rankings(model: Any, data: dict[str, Any]) -> dict[str, list[str]]:
    import numpy as np  # ty: ignore[import-not-found]

    ids = [p["id"] for p in data["passages"]]
    docs = model.encode_document([p["text"] for p in data["passages"]], normalize_embeddings=True)
    queries = model.encode_query([q["text"] for q in data["queries"]], normalize_embeddings=True)
    scores = np.asarray(queries) @ np.asarray(docs).T
    return {
        q["id"]: [ids[i] for i in np.argsort(-scores[row], kind="stable")[:POOL]]
        for row, q in enumerate(data["queries"])
    }


def api_vector_rankings(make_embedder: Any, data: dict[str, Any]) -> dict[str, list[str]]:
    """Rank with a hosted embedder. The client lives and dies inside one event loop."""
    ids = [p["id"] for p in data["passages"]]

    async def encode() -> tuple[list[list[float]], list[list[float]]]:
        embedder = make_embedder()
        try:
            docs = await embedder.embed_documents([p["text"] for p in data["passages"]])
            queries = [await embedder.embed_query(q["text"]) for q in data["queries"]]
        finally:
            await embedder.aclose()
        return docs, queries

    docs, queries = asyncio.run(encode())
    ranked = {}
    for q, vector in zip(data["queries"], queries, strict=True):
        scores = [sum(a * b for a, b in zip(vector, doc, strict=True)) for doc in docs]
        order = sorted(range(len(ids)), key=lambda i: -scores[i])[:POOL]  # stable on ties
        ranked[q["id"]] = [ids[i] for i in order]
    return ranked


def fuse(
    lexical: dict[str, list[str]], vector: dict[str, list[str]], vector_weight: float = 1.0
) -> dict[str, list[str]]:
    """Fuse the lexical and vector rankings; the lexical side has weight 1."""
    weights = (1.0, vector_weight)
    return {
        q: [i for i, _ in reciprocal_rank_fusion([lexical[q], vector[q]], weights=weights)]
        for q in lexical
    }


def judgements(data: dict[str, Any]) -> dict[str, set[str]]:
    return {q["id"]: set(q["relevant"]) for q in data["queries"]}


def start_postgres() -> tuple[str, str, str]:
    runtime = shutil.which("podman") or shutil.which("docker")
    if runtime is None:
        raise SystemExit("podman or docker is needed to run PostgreSQL for the lexical channels")
    password = "bench-" + new_id()[:8]
    command = [
        runtime, "run", "-d", "--rm", "-p", "127.0.0.1::5432",
        "-e", f"POSTGRES_PASSWORD={password}", "-e", "POSTGRES_DB=bench", IMAGE,
    ]  # fmt: skip
    cid = subprocess.run(command, check=True, capture_output=True, text=True).stdout.strip()  # noqa: S603
    port = (
        subprocess.run(  # noqa: S603
            [runtime, "port", cid, "5432/tcp"], check=True, capture_output=True, text=True
        )
        .stdout.split(":")[-1]
        .strip()
    )
    return runtime, cid, f"postgresql+asyncpg://postgres:{password}@127.0.0.1:{port}/bench"


async def wait_and_migrate(url: str) -> None:
    import asyncpg

    dsn = url.replace("postgresql+asyncpg://", "postgresql://")
    for _ in range(120):
        try:
            await (await asyncpg.connect(dsn, timeout=2)).close()
            break
        except (OSError, asyncpg.PostgresError):
            await asyncio.sleep(0.5)
    engine = create_engine(url=url)
    try:
        await upgrade(engine)
    finally:
        await engine.dispose()


def api_entry(
    name: str,
    corpus: dict[str, Any],
    lex: dict[str, dict[str, list[str]]],
    vector_weights: Sequence[float],
) -> dict[str, Any]:
    """Score one gateway model. A refusal is recorded so the table shows what failed."""
    from pydantic import SecretStr

    from novelist.adapters.embeddings.gateway import EmbeddingRequestError, GatewayEmbedder

    def make() -> GatewayEmbedder:
        return GatewayEmbedder(
            name,
            base_url=os.environ["OPENAI_BASE_URL"],
            api_key=SecretStr(os.environ["OPENAI_API_KEY"]),
        )

    entry: dict[str, Any] = {"dimension": make().dimension, "hosted": True}
    try:
        for lang in ("en", "bn"):
            started = time.monotonic()
            vec = api_vector_rankings(make, corpus[lang])
            entry[lang] = {
                "encode_seconds": round(time.monotonic() - started, 1),
                "vector": summarise(vec, judgements(corpus[lang])),
                "fused": summarise(fuse(lex[lang], vec), judgements(corpus[lang])),
                "fused_by_vector_weight": {
                    str(w): summarise(fuse(lex[lang], vec, w), judgements(corpus[lang]))
                    for w in vector_weights
                },
            }
    except EmbeddingRequestError as error:
        entry = {"hosted": True, "error": str(error)}
    return entry


def run(
    out: Path,
    models: Sequence[str],
    *,
    lexical_only: bool,
    vector_weights: Sequence[float] = (1.0,),
    api_models: Sequence[str] = (),
) -> dict[str, Any]:
    corpus = load_corpus()
    check_corpus(corpus)
    out.mkdir(parents=True, exist_ok=True)
    os.environ.setdefault("HF_HOME", str(out.resolve() / "hf-cache"))
    runtime, cid, url = start_postgres()
    results: dict[str, Any] = {"models": {}, "lexical": {}}
    try:
        asyncio.run(wait_and_migrate(url))
        lex: dict[str, dict[str, list[str]]] = {}
        for lang in ("en", "bn"):
            channels = asyncio.run(lexical_rankings(url, lang, corpus[lang]))  # type: ignore[arg-type]
            lex[lang] = fuse_lexical(channels)
            results["lexical"][lang] = summarise(lex[lang], judgements(corpus[lang]))
        for name in api_models:
            results["models"][name] = api_entry(name, corpus, lex, vector_weights)
        if models and not lexical_only:
            from sentence_transformers import SentenceTransformer  # ty: ignore[import-not-found]

            for name in models:
                started = time.monotonic()
                model = SentenceTransformer(name)
                loaded = time.monotonic() - started
                entry: dict[str, Any] = {"dimension": model.get_embedding_dimension(),
                                         "load_seconds": round(loaded, 1)}  # fmt: skip
                for lang in ("en", "bn"):
                    started = time.monotonic()
                    vec = vector_rankings(model, corpus[lang])
                    entry[lang] = {
                        "encode_seconds": round(time.monotonic() - started, 1),
                        "vector": summarise(vec, judgements(corpus[lang])),
                        "fused": summarise(fuse(lex[lang], vec), judgements(corpus[lang])),
                        "fused_by_vector_weight": {
                            str(w): summarise(fuse(lex[lang], vec, w), judgements(corpus[lang]))
                            for w in vector_weights
                        },
                    }
                results["models"][name] = entry
                del model
    finally:
        subprocess.run([runtime, "rm", "-f", cid], check=False, capture_output=True)  # noqa: S603
    (out / "results.json").write_text(json.dumps(results, indent=2) + "\n", encoding="utf-8")
    return results


def main(argv: Sequence[str] | None = None) -> None:
    parser = argparse.ArgumentParser(prog="python -m evaluation.recall_bench")
    parser.add_argument("out", type=Path)
    parser.add_argument("--models", nargs="*", default=[])
    parser.add_argument(
        "--api-models",
        nargs="*",
        default=[],
        help="Gateway models; reads OPENAI_BASE_URL and OPENAI_API_KEY from the environment.",
    )
    parser.add_argument("--lexical-only", action="store_true")
    parser.add_argument(
        "--vector-weights",
        nargs="*",
        type=float,
        default=[1.0],
        help="Also report fusion with the vector channel weighted this much (lexical is 1).",
    )
    args = parser.parse_args(argv)
    if not args.lexical_only and not args.models and not args.api_models:
        parser.error("give --models, --api-models, or --lexical-only")
    results = run(
        args.out,
        args.models,
        lexical_only=args.lexical_only,
        vector_weights=args.vector_weights,
        api_models=args.api_models,
    )
    print(json.dumps(results, indent=2))


if __name__ == "__main__":
    main()
