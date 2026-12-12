"""Keep provider payloads and diagnostic exceptions out of telemetry and public errors."""

from typing import Any

from opentelemetry.trace import TracerProvider
from pydantic_ai import RunContext
from pydantic_ai.capabilities import Hooks, Instrumentation, WrapModelRequestHandler
from pydantic_ai.messages import ModelResponse
from pydantic_ai.models import ModelRequestContext
from pydantic_ai.models.instrumented import InstrumentationSettings

from novelist.application.spend import BudgetExceededError


class ModelRunFailedError(RuntimeError):
    code = "llm.request_failed"

    def __init__(self) -> None:
        super().__init__("Model run failed.")


async def _private_errors(
    _context: RunContext[Any],
    *,
    request_context: ModelRequestContext,
    handler: WrapModelRequestHandler,
) -> ModelResponse:
    try:
        return await handler(request_context)
    except BudgetExceededError:
        raise
    except Exception:  # noqa: S110 - do not log a provider exception
        # Leave the handler before raising, so even __context__ cannot expose a provider body.
        pass
    raise ModelRunFailedError()


def private_instrumentation(tracer_provider: TracerProvider | None = None) -> Instrumentation:
    return Instrumentation(
        settings=InstrumentationSettings(
            tracer_provider=tracer_provider,
            include_content=False,
            include_binary_content=False,
            include_model_request_parameters=False,
            include_message_history=False,
        )
    )


def private_errors() -> Hooks:
    return Hooks(model_request=_private_errors)
