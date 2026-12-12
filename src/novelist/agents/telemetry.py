"""Keep provider payloads and diagnostic exceptions out of telemetry and public errors."""

from typing import Any

from opentelemetry.trace import TracerProvider
from pydantic_ai import RunContext
from pydantic_ai.capabilities import Hooks, Instrumentation, WrapModelRequestHandler
from pydantic_ai.exceptions import (
    ModelAPIError,
    ModelConnectionError,
    ModelHTTPError,
    ModelQuotaExceededError,
    ModelRateLimitError,
    ModelRequestTimeout,
    ModelServerError,
    ModelUnavailableError,
)
from pydantic_ai.messages import ModelResponse
from pydantic_ai.models import ModelRequestContext
from pydantic_ai.models.instrumented import InstrumentationSettings

from novelist.application.spend import BudgetExceededError


def is_transient(error: BaseException) -> bool:
    """Whether another attempt, possibly on another model, could succeed.

    A bare ``ModelAPIError`` is how a batch result that expired or was canceled before the model ran
    it is reported, so it counts. A 400 or 401 never does.
    """
    if isinstance(error, ModelHTTPError):
        return error.status_code in {408, 429} or 500 <= error.status_code < 600
    return type(error) is ModelAPIError or isinstance(
        error,
        (
            ModelConnectionError,
            ModelRequestTimeout,
            ModelQuotaExceededError,
            ModelRateLimitError,
            ModelServerError,
            ModelUnavailableError,
        ),
    )


class ModelRunFailedError(RuntimeError):
    code = "llm.request_failed"

    def __init__(self, *, transient: bool = False) -> None:
        super().__init__("Model run failed.")
        # One bit about the failure, so a caller can retry without seeing the provider's error.
        self.transient = transient

    def __reduce__(self) -> tuple[object, ...]:
        return (type(self), (), {"transient": self.transient})


class RoleTierUnavailableError(RuntimeError):
    """A novel asks for a model tier the operator has not configured."""

    code = "models.tier_unconfigured"

    def __init__(self, role: str = "", tier: str = "") -> None:
        super().__init__(f"The {tier} model tier, chosen for the {role} role, is not configured.")
        self.role, self.tier = role, tier

    def __reduce__(self) -> tuple[object, ...]:
        return (type(self), (self.role, self.tier))


class ModelOutputInvalidError(RuntimeError):
    """The model kept answering in a shape the role's schema rejects."""

    code = "llm.output_invalid"

    def __init__(self) -> None:
        super().__init__("The model's output did not match the role's schema after every retry.")

    def __reduce__(self) -> tuple[object, ...]:
        return (type(self), ())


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
    except Exception as error:
        # Leave the handler before raising, so even __context__ cannot expose a provider body.
        transient = is_transient(error)
    raise ModelRunFailedError(transient=transient)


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
