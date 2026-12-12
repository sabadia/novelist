# ruff: noqa: RUF001 - these tests are about typographic quotes, so the ambiguous ones are the point
import pytest

from novelist.workflows.claims import locate

BN = "সুলতার “যাত্রী”-র ‘য’ গোল। পেটটা ভরা — ওপরের মুখ…  খোলা।"


def span(text: str, quote: str) -> str | None:
    found = locate(text, quote)
    return None if found is None else text[found[0] : found[1]]


def test_an_exact_quote_is_found_where_it_is() -> None:
    assert locate("She waited by the lamp.", "waited by") == (4, 13)


@pytest.mark.parametrize(
    ("quote", "expected"),
    [
        ('সুলতার "যাত্রী"-র', "সুলতার “যাত্রী”-র"),  # straight quotes for curly ones
        ("'য' গোল", "‘য’ গোল"),
        ("ভরা - ওপরের", "ভরা — ওপরের"),  # a hyphen for a dash
        ("মুখ... খোলা", "মুখ…  খোলা"),  # three dots for an ellipsis, and a run of spaces
    ],
)
def test_the_span_of_a_quote_that_drifted_is_the_original_texts_own(
    quote: str, expected: str
) -> None:
    assert span(BN, quote) == expected


def test_joiners_a_model_dropped_or_added_do_not_hide_a_quote() -> None:
    text = "ক্‍ষ তার নাম"  # with a zero width joiner
    assert span(text, "ক্ষ তার") == "ক্‍ষ তার"
    assert span("ক্ষ তার নাম", "ক্‍ষ তার") == "ক্ষ তার"


def test_a_quote_that_is_not_in_the_text_is_still_not_found() -> None:
    assert locate(BN, "সম্পূর্ণ অন্য একটি বাক্য") is None
    assert locate(BN, "") is None and locate(BN, "   ") is None


def test_the_span_never_spills_over_neighbouring_text() -> None:
    text = "He said “no”. She said “yes”."
    assert span(text, 'said "yes"') == "said “yes”"
