"""Reserve spend before every provider attempt, then settle it from the usage the provider reports.

Each fallback candidate is wrapped separately, so a budget refusal on one candidate cannot be
"recovered" by trying the next. Plain and batch requests are metered. Streaming, compaction and
remote token counting would reach the provider without a reservation, so they are refused.

A batch request reserves when it is encoded, at the undiscounted ceiling, and settles from its
decoded usage when results are read, at the undiscounted price. The ledger therefore never
under-counts a batch, and over-counts it by the provider's batch discount. The bookkeeping lives in
the model instance: if the process stops first, the reservations stay at their ceiling.
"""

import logging
from collections import defaultdict, deque
from collections.abc import AsyncGenerator, Mapping, Sequence
from contextlib import asynccontextmanager
from typing import Any

from pydantic_ai import RunContext
from pydantic_ai.messages import ModelMessage, ModelResponse
from pydantic_ai.models import Model, ModelRequestContext, ModelRequestParameters, StreamedResponse
from pydantic_ai.models.batch import Batch, BatchRequest, BatchResult, EncodedBatchRequest
from pydantic_ai.models.fallback import FallbackModel
from pydantic_ai.models.wrapper import WrapperModel
from pydantic_ai.settings import ModelSettings
from pydantic_ai.usage import RequestUsage

from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.model_registry import ModelRegistry, ModelSpec, retryable
from novelist.adapters.pricing import PriceBook, billable_output
from novelist.application.routing import Role, Tier
from novelist.application.spend import current_spend_scope
from novelist.domain.manuscript import Language

_log = logging.getLogger(__name__)


class MeteredModel(WrapperModel):
    def __init__(
        self,
        model: Model,
        spec: ModelSpec,
        ledger: UsageLedger,
        novel_id: str | None,
        job_id: str | None,
        role: str,
        prices: PriceBook,
    ) -> None:
        """Without a novel and job the model charges the active ``spend_scope()`` per request."""
        super().__init__(model)
        self._ledger, self._novel_id, self._job_id = ledger, novel_id, job_id
        self._role, self._prices, self._spec = role, prices, spec
        # Reservations wait here by request body, because the batch driver renames custom IDs.
        self._encoded: defaultdict[str, deque[tuple[str, BatchRequest]]] = defaultdict(deque)
        self._submitted: dict[tuple[str, str], tuple[str, BatchRequest]] = {}

    def _merged(self, requested: ModelSettings | None) -> ModelSettings:
        settings = ModelSettings(**(self.wrapped.settings or {}))
        settings.update(requested or {})
        # A hidden client retry would be a second billed attempt behind one reservation.
        settings["max_retries"] = 0
        return settings

    async def _reserve(
        self,
        messages: list[ModelMessage],
        settings: ModelSettings,
        params: ModelRequestParameters,
    ) -> str:
        novel_id, job_id = self._novel_id, self._job_id
        if novel_id is None or job_id is None:
            scope = current_spend_scope()
            novel_id, job_id = scope.novel_id, scope.job_id
        return await self._ledger.reserve(
            novel_id,
            job_id,
            role=self._role,
            model=self.model_name,
            upper_usd=self._prices.ceiling(self._spec, messages, settings, params),
        )

    async def request(
        self,
        messages: list[ModelMessage],
        model_settings: ModelSettings | None,
        model_request_parameters: ModelRequestParameters,
    ) -> ModelResponse:
        settings = self._merged(model_settings)
        attempt_id = await self._reserve(messages, settings, model_request_parameters)
        # Any failure after this point keeps the whole reservation: the provider may have billed.
        response = await self.wrapped.request(messages, settings, model_request_parameters)
        await self._settle(attempt_id, response.usage)
        return response

    async def _settle(self, attempt_id: str, usage: RequestUsage, *, batch: bool = False) -> None:
        cost = self._prices.cost(self._spec, usage, batch=batch)
        if cost is None:
            return  # unknown price: the reservation stays charged
        try:
            await self._ledger.settle(
                attempt_id,
                actual_usd=cost,
                input_tokens=usage.input_tokens,
                output_tokens=billable_output(self._spec, usage),
            )
        except Exception:
            # The paid response is worth more than the refund. Record the attempt ID only; the
            # unsettled reservation keeps counting at its ceiling, which is the safe direction.
            _log.warning("usage settlement failed", extra={"attempt_id": attempt_id})

    async def batch_encode(self, request: BatchRequest) -> EncodedBatchRequest:
        settings = self._merged(request.model_settings)
        merged = BatchRequest(
            custom_id=request.custom_id,
            messages=request.messages,
            model_settings=settings,
            model_request_parameters=request.model_request_parameters,
        )
        encoded = await self.wrapped.batch_encode(merged)
        attempt_id = await self._reserve(merged.messages, settings, merged.model_request_parameters)
        self._encoded[encoded.body].append((attempt_id, merged))
        return encoded

    async def batch_create(self, requests: Sequence[EncodedBatchRequest]) -> Batch:
        # Refuse a request this model never reserved for, before anything is submitted.
        needed: dict[str, int] = {}
        for item in requests:
            needed[item.body] = needed.get(item.body, 0) + 1
        if any(len(self._encoded.get(body, ())) < count for body, count in needed.items()):
            raise ValueError("Batch contains a request that has no spend reservation.")
        claimed = [(item, self._encoded[item.body].popleft()) for item in requests]
        # A failed submission keeps every reservation: the provider may have created the job.
        batch = await self.wrapped.batch_create(requests)
        for item, reservation in claimed:
            self._submitted[(batch.id, item.custom_id)] = reservation
        return batch

    async def batch_results(self, batch: Batch) -> list[BatchResult]:
        results = await self.wrapped.batch_results(batch)
        for result in results:
            reservation = self._submitted.pop((batch.id, result.custom_id), None)
            if reservation is None or result.status != "succeeded":
                continue  # an unsettled or unsuccessful request keeps its full reservation
            attempt_id, original = reservation
            try:
                usage = self.wrapped.batch_decode(result, original).usage
            except Exception:
                _log.warning("batch usage unreadable", extra={"attempt_id": attempt_id})
                continue
            await self._settle(attempt_id, usage, batch=True)
        return results

    @asynccontextmanager
    async def request_stream(
        self,
        messages: list[ModelMessage],
        model_settings: ModelSettings | None,
        model_request_parameters: ModelRequestParameters,
        run_context: RunContext[Any] | None = None,
    ) -> AsyncGenerator[StreamedResponse]:
        # WrapperModel would forward streaming and skip the reservation.
        raise NotImplementedError("Paid streaming is not metered.")
        yield  # pragma: no cover - required to make this an async context manager

    async def compact_messages(
        self, request_context: ModelRequestContext, *, instructions: str | None = None
    ) -> ModelResponse:
        raise NotImplementedError("Paid compaction is not metered.")

    async def count_tokens(
        self,
        messages: list[ModelMessage],
        model_settings: ModelSettings | None,
        model_request_parameters: ModelRequestParameters,
    ) -> RequestUsage:
        raise NotImplementedError("Remote token counting is not metered.")


def metered_candidates(
    registry: ModelRegistry,
    role: Role,
    language: Language,
    *,
    ledger: UsageLedger,
    novel_id: str | None = None,
    job_id: str | None = None,
    prices: PriceBook | None = None,
    overrides: Mapping[tuple[Role, Language], Tier] | None = None,
    uncensored_only: bool = False,
) -> list[MeteredModel]:
    """Each model of the role's chain, wrapped so it reserves spend before dispatch."""
    book = prices or PriceBook()
    return [
        MeteredModel(registry.build(spec), spec, ledger, novel_id, job_id, role.value, book)
        for spec in registry.candidates(
            role, language, overrides=overrides, uncensored_only=uncensored_only
        )
    ]


def metered_chain(
    registry: ModelRegistry,
    role: Role,
    language: Language,
    *,
    ledger: UsageLedger,
    novel_id: str | None = None,
    job_id: str | None = None,
    prices: PriceBook | None = None,
    overrides: Mapping[tuple[Role, Language], Tier] | None = None,
    uncensored_only: bool = False,
) -> Model:
    """The routed chain for a role, with every candidate reserving spend before dispatch."""
    first, *rest = metered_candidates(
        registry,
        role,
        language,
        ledger=ledger,
        novel_id=novel_id,
        job_id=job_id,
        prices=prices,
        overrides=overrides,
        uncensored_only=uncensored_only,
    )
    return FallbackModel(first, *rest, fallback_on=retryable) if rest else first
