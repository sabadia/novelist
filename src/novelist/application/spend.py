"""Money values match the ledger's PostgreSQL NUMERIC(12, 6) columns."""

from decimal import ROUND_CEILING, Decimal

_MAX = Decimal("999999.999999")
_MICRO = Decimal("0.000001")
PAUSED_FOR_BUDGET = "paused_for_budget"


class BudgetExceededError(RuntimeError):
    code = "llm.budget_exceeded"

    def __init__(self) -> None:
        super().__init__("Model request blocked by the job or novel budget.")


def usd(amount: Decimal) -> Decimal:
    if not amount.is_finite() or not 0 <= amount <= _MAX:
        raise ValueError("USD amount is outside the supported range.")
    return amount.quantize(_MICRO, rounding=ROUND_CEILING)
