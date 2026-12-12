"""Run-level spending guard for paid evaluation runs.

Before every model call the guard reserves a worst-case cost: a conservative input estimate plus
the call's output-token ceiling, both at list price. If the reservation would push the run past
its cap, the call is not made. After a call the reservation is replaced by the cost of the tokens
the provider reported. A call that fails ambiguously keeps its reservation as spent, because the
provider may still have billed it.

Prices come from ``genai-prices`` list prices. A gateway can bill differently, so every figure here
is an estimate at list price, never a receipt.
"""

from dataclasses import dataclass, field

from genai_prices import Usage, calc_price


class BudgetExceededError(RuntimeError):
    """Raised before a call that could take the run past its cap."""


@dataclass
class Budget:
    max_usd: float
    provider: str
    model: str
    # The gateway added about 3,000 input tokens to even a one-word prompt when probed, so reserve
    # generously. One token per character is a deliberate over-estimate for English and Bangla.
    overhead_tokens: int = 4_000
    spent_usd: float = 0.0
    reserved_usd: float = 0.0
    _input_rate: float = field(init=False, repr=False)
    _output_rate: float = field(init=False, repr=False)

    def __post_init__(self) -> None:
        # Large-input contexts may change both the input and output rates.
        large = self._price(1_000_000, 1_000_000)
        self._input_rate = float(large.input_price) / 1_000_000
        self._output_rate = float(large.output_price) / 1_000_000

    def _price(self, input_tokens: int, output_tokens: int):  # type comes from genai-prices
        return calc_price(
            Usage(input_tokens=input_tokens, output_tokens=output_tokens),
            model_ref=self.model,
            provider_id=self.provider,
        )

    def price(self, input_tokens: int, output_tokens: int) -> float:
        request = self._price(input_tokens, output_tokens)
        return max(
            float(request.total_price),
            input_tokens * self._input_rate + output_tokens * self._output_rate,
        )

    def reserve(self, prompt_chars: int, max_output_tokens: int) -> float:
        worst = self.price(self.overhead_tokens + prompt_chars, max_output_tokens)
        if self.spent_usd + self.reserved_usd + worst > self.max_usd:
            raise BudgetExceededError(
                f"Next call could cost up to ${worst:.4f}; ${self.spent_usd:.4f} spent and "
                f"${self.reserved_usd:.4f} reserved of a ${self.max_usd:.2f} cap."
            )
        self.reserved_usd += worst
        return worst

    def settle(self, reservation: float, input_tokens: int, output_tokens: int) -> float:
        """Replace a reservation with the cost of the tokens the provider reported."""
        self.reserved_usd -= reservation
        cost = self.price(input_tokens, output_tokens)
        self.spent_usd += cost
        return cost

    def keep_unsettled(self, reservation: float) -> None:
        """After an ambiguous failure, count the whole reservation as spent."""
        self.reserved_usd -= reservation
        self.spent_usd += reservation
