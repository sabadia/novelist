"""A local embedding model through sentence-transformers.

The library is large (it brings PyTorch), so it is not a dependency of the package: it is imported
the first time a vector is needed, and a missing install produces an instruction, not a traceback.
The model loads once, on first use, and runs in a worker thread so the event loop is not blocked.
"""

from __future__ import annotations

import asyncio
import threading
from collections.abc import Sequence
from typing import Any

DEFAULT_MODEL = "BAAI/bge-m3"  # ADR 0008


class SentenceTransformerEmbedder:
    def __init__(self, name: str = DEFAULT_MODEL, *, dimension: int = 1024) -> None:
        self.name = name
        self.dimension = dimension
        self._model: Any = None
        self._lock = threading.Lock()

    def _load(self) -> Any:
        with self._lock:
            if self._model is None:
                try:
                    from sentence_transformers import SentenceTransformer  # ty: ignore[import-not-found]
                except ImportError as exc:
                    raise RuntimeError(
                        "local embeddings need sentence-transformers: "
                        "pip install sentence-transformers"
                    ) from exc
                model = SentenceTransformer(self.name)
                found = model.get_embedding_dimension()
                if found != self.dimension:
                    raise ValueError(
                        f"{self.name} makes {found}-number vectors, not {self.dimension}"
                    )
                self._model = model
            return self._model

    def _documents(self, texts: list[str]) -> list[list[float]]:
        return self._load().encode_document(texts, normalize_embeddings=True).tolist()

    def _query(self, text: str) -> list[float]:
        return self._load().encode_query(text, normalize_embeddings=True).tolist()

    async def embed_documents(self, texts: Sequence[str]) -> list[list[float]]:
        return await asyncio.to_thread(self._documents, list(texts))

    async def embed_query(self, text: str) -> list[float]:
        return await asyncio.to_thread(self._query, text)
