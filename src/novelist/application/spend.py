"""Money values match the ledger's PostgreSQL NUMERIC(12, 6) columns."""

from collections.abc import Generator
from contextlib import contextmanager
from contextvars import ContextVar
from dataclasses import dataclass
from decimal import ROUND_CEILING, Decimal

_MAX = Decimal("999999.999999")
_MICRO = Decimal("0.000001")
PAUSED_FOR_BUDGET = "paused_for_budget"


class BudgetExceededError(RuntimeError):
    code = "llm.budget_exceeded"

    def __init__(self) -> None:
        super().__init__("Model request blocked by the job or novel budget.")

    def __reduce__(self) -> tuple[object, ...]:
        return (type(self), ())  # a durable runtime stores errors by pickling them


def usd(amount: Decimal) -> Decimal:
    if not amount.is_finite() or not 0 <= amount <= _MAX:
        raise ValueError("USD amount is outside the supported range.")
    return amount.quantize(_MICRO, rounding=ROUND_CEILING)


@dataclass(frozen=True)
class SpendScope:
    """Whose budget a model request is charged to."""

    novel_id: str
    job_id: str | None  # None: an outside agent's call, charged to the novel alone


_SCOPE: ContextVar[SpendScope | None] = ContextVar("novelist_spend_scope", default=None)


@contextmanager
def spend_scope(novel_id: str, job_id: str | None) -> Generator[SpendScope]:
    """Charge model requests made inside the block to this novel and job.

    A durable workflow registers its models before it starts, so a model cannot carry a job in its
    constructor. The workflow sets the scope around each step instead.
    """
    scope = SpendScope(novel_id, job_id)
    token = _SCOPE.set(scope)
    try:
        yield scope
    finally:
        _SCOPE.reset(token)


def current_spend_scope() -> SpendScope:
    scope = _SCOPE.get()
    if scope is None:
        raise RuntimeError("Model requests must run inside a spend_scope().")
    return scope
