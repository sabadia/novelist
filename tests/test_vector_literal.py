import pytest

from novelist.adapters.db.vector import to_literal


def test_the_literal_is_pgvectors_text_form() -> None:
    assert to_literal([1, 0.5, -2.25]) == "[1.0,0.5,-2.25]"
    assert to_literal([]) == "[]"


@pytest.mark.parametrize("bad", [float("nan"), float("inf"), float("-inf")])
def test_values_pgvector_would_refuse_are_rejected_before_the_database(bad: float) -> None:
    with pytest.raises(ValueError, match="finite"):
        to_literal([0.1, bad])
