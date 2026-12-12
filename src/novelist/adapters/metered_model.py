"""Reserve spend before every provider attempt, then settle it from the usage the provider reports.

Each fallback candidate is wrapped separately, so a budget refusal on one candidate cannot be
"recovered" by trying the next. Only non-streaming requests are supported: batch, streaming,
compaction and remote token counting would reach the provider without a reservation, so they
are refused.
"""

import logging
from collections.abc import AsyncGenerator, Mapping, Sequence
from contextlib import asynccontextmanager
from typing import Any

from pydantic_ai import RunContext
from pydantic_ai.messages import ModelMessage, ModelResponse
from pydantic_ai.models import Model, ModelRequestContext, ModelRequestParameters, StreamedResponse
from pydantic_ai.models.batch import Batch, EncodedBatchRequest
from pydantic_ai.models.fallback import FallbackModel
from pydantic_ai.models.wrapper import WrapperModel
from pydantic_ai.settings import ModelSettings
from pydantic_ai.usage import RequestUsage

from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.model_registry import ModelRegistry, ModelSpec, retryable
from novelist.adapters.pricing import PriceBook
from novelist.application.routing import Role, Tier
from novelist.domain.manuscript import Language

_log = logging.getLogger(__name__)


class MeteredModel(WrapperModel):
    def __init__(
        self,
        model: Model,
        spec: ModelSpec,
        ledger: UsageLedger,
        novel_id: str,
        job_id: str,
        role: str,
        prices: PriceBook,
    ) -> None:
        super().__init__(model)
        self._ledger, self._novel_id, self._job_id = ledger, novel_id, job_id
        self._role, self._prices, self._spec = role, prices, spec

    async def request(
        self,
        messages: list[ModelMessage],
        model_settings: ModelSettings | None,
        model_request_parameters: ModelRequestParameters,
    ) -> ModelResponse:
        settings = ModelSettings(**(self.wrapped.settings or {}))
        settings.update(model_settings or {})
        # A hidden client retry would be a second billed attempt behind one reservation.
        settings["max_retries"] = 0
        attempt_id = await self._ledger.reserve(
            self._novel_id,
            self._job_id,
            role=self._role,
            model=self.model_name,
            upper_usd=self._prices.ceiling(
                self._spec, messages, settings, model_request_parameters
            ),
        )
        # Any failure after this point keeps the whole reservation: the provider may have billed.
        response = await self.wrapped.request(messages, settings, model_request_parameters)
        await self._settle(attempt_id, response.usage)
        return response

    async def _settle(self, attempt_id: str, usage: RequestUsage) -> None:
        cost = self._prices.cost(self._spec, usage)
        if cost is None:
            return  # unknown price: the reservation stays charged
        try:
            await self._ledger.settle(
                attempt_id,
                actual_usd=cost,
                input_tokens=usage.input_tokens,
                output_tokens=usage.output_tokens,
            )
        except Exception:
            # The paid response is worth more than the refund. Record the attempt ID only; the
            # unsettled reservation keeps counting at its ceiling, which is the safe direction.
            _log.warning("usage settlement failed", extra={"attempt_id": attempt_id})

    @property
    def batch_max_requests(self) -> None:
        return None

    async def batch_create(self, requests: Sequence[EncodedBatchRequest]) -> Batch:
        raise NotImplementedError("Paid batch submission is not metered.")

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


def metered_chain(
    registry: ModelRegistry,
    role: Role,
    language: Language,
    *,
    ledger: UsageLedger,
    novel_id: str,
    job_id: str,
    prices: PriceBook | None = None,
    overrides: Mapping[tuple[Role, Language], Tier] | None = None,
) -> Model:
    """The routed chain for a role, with every candidate reserving spend before dispatch."""
    book = prices or PriceBook()
    wrapped = [
        MeteredModel(registry.build(spec), spec, ledger, novel_id, job_id, role.value, book)
        for spec in registry.candidates(role, language, overrides=overrides)
    ]
    first, *rest = wrapped
    return FallbackModel(first, *rest, fallback_on=retryable) if rest else first
