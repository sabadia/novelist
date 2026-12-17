"""Price one model attempt: a worst-case ceiling before dispatch, a cost from reported usage after.

Catalogue prices come from ``genai-prices`` and are list prices, not receipts. A model the
catalogue cannot price needs operator-declared ``ModelRates``; with neither, the request is
refused rather than sent unmetered.
"""

from decimal import Decimal

from genai_prices import Usage, calc_price
from pydantic_ai.messages import ModelMessage, ModelMessagesTypeAdapter
from pydantic_ai.models import ModelRequestParameters
from pydantic_ai.settings import ModelSettings
from pydantic_ai.usage import RequestUsage
from pydantic_core import to_json

from novelist.adapters.model_registry import ModelRates, ModelSpec, Provider

_CATALOGUE_IDS = {Provider.ANTHROPIC: "anthropic", Provider.GEMINI: "google"}
_MILLION = Decimal(1_000_000)
# Gateways add hidden input tokens: about 3,000 were measured on a one-word prompt in the pilot.
_OVERHEAD_TOKENS = 4_000


class UnpricedModelError(ValueError):
    code = "llm.model_unpriced"

    def __init__(self) -> None:
        super().__init__("The model has no price entry or declared rates, so it cannot be metered.")

    def __reduce__(self) -> tuple[object, ...]:
        return (type(self), ())


def billable_output(spec: ModelSpec, usage: RequestUsage) -> int:
    """Output tokens to bill: the reported count, plus thinking tokens it does not include.

    A thinking model can report a short answer and a long reasoning count separately (23 and 465
    were measured on one gateway response). Pricing only the first settles far below the bill.
    """
    reasoning = getattr(usage, "output_reasoning_tokens", 0) or usage.details.get(
        "reasoning_tokens", 0
    )
    if not reasoning or spec.reasoning_in_output:
        return usage.output_tokens
    return usage.output_tokens + reasoning


def _catalogue(spec: ModelSpec, usage: Usage, *, batch: bool = False) -> Decimal:
    if spec.price_ref is not None:
        provider, _, model = spec.price_ref.partition(":")
    else:
        provider, model = _CATALOGUE_IDS.get(spec.provider), spec.model
    if provider is None:
        raise UnpricedModelError
    try:
        context = {"processing": "batch"} if batch else None
        return calc_price(usage, model, provider_id=provider, price_context=context).total_price
    except LookupError:
        raise UnpricedModelError from None


def _declared(rates: ModelRates, input_tokens: int, output_tokens: int) -> Decimal:
    return (
        rates.input_usd_per_mtok * input_tokens + rates.output_usd_per_mtok * output_tokens
    ) / _MILLION


def _rates_cost(spec: ModelSpec, input_tokens: int, output_tokens: int) -> Decimal | None:
    if spec.rates is not None:
        return _declared(spec.rates, input_tokens, output_tokens)
    if spec.provider == Provider.OLLAMA:
        return Decimal(0)  # a local model has no per-token bill
    return None


class PriceBook:
    def can_price(self, spec: ModelSpec) -> bool:
        """Whether a request to this model can be metered: it has declared rates, is a local model,
        or the catalogue knows it. Anything else is refused rather than sent unmetered."""
        if _rates_cost(spec, 1, 1) is not None:
            return True
        try:
            _catalogue(spec, Usage(input_tokens=1, output_tokens=1))
        except UnpricedModelError:
            return False
        return True

    def ceiling(
        self,
        spec: ModelSpec,
        messages: list[ModelMessage],
        settings: ModelSettings,
        params: ModelRequestParameters,
    ) -> Decimal:
        """Over-estimate one attempt: a byte of request is a token, and every output token is spent.

        Catalogue prices may tier by request size, so take the dearer of the request's own price,
        a million-token tier, and an all-cache-write price.
        """
        max_output = settings.get("max_tokens", 0)
        if max_output <= 0:
            raise ValueError("Metered requests require an explicit output token limit.")
        if spec.reasoning_in_output is False:
            # Thinking is counted apart from the answer, so the limit may not bound it: reserve for
            # a second limit's worth of thinking tokens.
            max_output *= 2
        request_bytes = len(ModelMessagesTypeAdapter.dump_json(messages))
        tools = len(to_json([*params.function_tools, *params.output_tools], fallback=repr))
        tokens = _OVERHEAD_TOKENS + request_bytes + tools
        if (declared := _rates_cost(spec, tokens, max_output)) is not None:
            return declared
        candidates = [
            Usage(input_tokens=tokens, output_tokens=max_output),
            Usage(input_tokens=tokens, cache_write_tokens=tokens, output_tokens=max_output),
        ]
        prices = [_catalogue(spec, usage) for usage in candidates]
        large = _catalogue(spec, Usage(input_tokens=1_000_000, output_tokens=1_000_000))
        # Large-tier rates per token, applied to this request, bound a tier the request misses.
        input_rate = _catalogue(spec, Usage(input_tokens=1_000_000)) / _MILLION
        output_rate = (large - _catalogue(spec, Usage(input_tokens=1_000_000))) / _MILLION
        prices.append(input_rate * tokens + output_rate * max_output)
        return max(prices)

    def cost(self, spec: ModelSpec, usage: RequestUsage, *, batch: bool = False) -> Decimal | None:
        """Cost of the usage the provider reported; ``None`` keeps the full reservation charged."""
        output = billable_output(spec, usage)
        if (declared := _rates_cost(spec, usage.input_tokens, output)) is not None:
            return declared * (spec.batch_cost_factor if batch else 1)
        try:
            return _catalogue(
                spec,
                Usage(
                    input_tokens=usage.input_tokens,
                    cache_read_tokens=usage.cache_read_tokens,
                    cache_write_tokens=usage.cache_write_tokens,
                    output_tokens=output,
                ),
                batch=batch,
            )
        except (UnpricedModelError, ValueError):
            return None
