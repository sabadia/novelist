"""Embeddings from an OpenAI-compatible ``/embeddings`` endpoint, such as a model gateway.

Vectors are requested at a fixed width (the database column is 1024 wide, ADR 0008) and checked:
a response with the wrong count, the wrong width, or a non-finite or zero vector is an error,
never stored. Errors carry a status code and nothing from the response body, which can echo input.
"""

from __future__ import annotations

import asyncio
import math
from collections.abc import Sequence

import httpx2
from pydantic import SecretStr

from novelist.adapters.endpoint import check_endpoint
from novelist.adapters.telemetry import instrument_http_client

_RETRY_STATUS = {408, 429, 500, 502, 503, 504}


class EmbeddingRequestError(RuntimeError):
    code = "embedding.request_failed"

    def __init__(self, reason: str) -> None:
        super().__init__(f"Embedding request failed: {reason}.")
        self.reason = reason

    def __reduce__(self) -> tuple[object, ...]:
        return (type(self), (self.reason,))


class GatewayEmbedder:
    def __init__(
        self,
        model: str,
        *,
        base_url: str,
        api_key: SecretStr,
        dimension: int = 1024,
        batch_size: int = 64,
        uncensored: bool = False,
        attempts: int = 3,
        timeout: float = 60.0,
        transport: httpx2.AsyncBaseTransport | None = None,
    ) -> None:
        if not model or any(c.isspace() for c in model):
            raise ValueError("A model ID is required and cannot contain whitespace.")
        if dimension < 1 or batch_size < 1 or attempts < 1:
            raise ValueError("dimension, batch_size and attempts must be positive.")
        check_endpoint(base_url)
        self.name = f"{model}@{dimension}"
        self.dimension = dimension
        self.uncensored = uncensored  # the operator allows it to read an explicit novel
        self._model, self._url = model, base_url.rstrip("/") + "/embeddings"
        self._key, self._batch, self._attempts = api_key, batch_size, attempts
        self._client = httpx2.AsyncClient(timeout=timeout, transport=transport)
        instrument_http_client(self._client)

    async def aclose(self) -> None:
        await self._client.aclose()

    async def _post(self, texts: list[str]) -> list[list[float]]:
        body = {"model": self._model, "input": texts, "dimensions": self.dimension}
        headers = {"Authorization": f"Bearer {self._key.get_secret_value()}"}
        for attempt in range(1, self._attempts + 1):
            try:
                response = await self._client.post(self._url, json=body, headers=headers)
            except httpx2.TransportError:
                if attempt == self._attempts:
                    raise EmbeddingRequestError("the endpoint could not be reached") from None
                await asyncio.sleep(0.5 * attempt)
                continue
            if response.status_code in _RETRY_STATUS and attempt < self._attempts:
                await asyncio.sleep(0.5 * attempt)
                continue
            if response.status_code != 200:
                raise EmbeddingRequestError(f"HTTP {response.status_code}")
            return self._vectors(response, len(texts))
        raise AssertionError("unreachable")  # pragma: no cover

    def _vectors(self, response: httpx2.Response, expected: int) -> list[list[float]]:
        try:
            rows = sorted(response.json()["data"], key=lambda row: row["index"])
            vectors = [[float(x) for x in row["embedding"]] for row in rows]
        except (ValueError, KeyError, TypeError):
            raise EmbeddingRequestError("the response is not an embeddings list") from None
        if len(vectors) != expected or any(len(v) != self.dimension for v in vectors):
            raise EmbeddingRequestError("the response has the wrong number or width of vectors")
        out = []
        for vector in vectors:
            norm = math.sqrt(sum(x * x for x in vector))
            if not math.isfinite(norm) or norm == 0:
                raise EmbeddingRequestError("the response has a zero or non-finite vector")
            out.append([x / norm for x in vector])
        return out

    async def embed_documents(self, texts: Sequence[str]) -> list[list[float]]:
        items = list(texts)
        vectors: list[list[float]] = []
        for start in range(0, len(items), self._batch):
            vectors.extend(await self._post(items[start : start + self._batch]))
        return vectors

    async def embed_query(self, text: str) -> list[float]:
        return (await self._post([text]))[0]
