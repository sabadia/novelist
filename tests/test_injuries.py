import pytest

from novelist.domain.injuries import injury_mentions, part_phrases


@pytest.mark.parametrize(
    ("part", "expected"),
    [
        ("right_hand", {"right hand", "ডান হাত"}),
        ("left_eye", {"left eye", "বাম চোখ"}),
        ("ডান_হাত", {"ডান হাত"}),
        ("tongue", {"tongue"}),
    ],
)
def test_a_canon_part_is_named_in_both_languages(part: str, expected: set[str]) -> None:
    assert set(part_phrases(part)) == expected


INJURIES = [("margaret", "right_hand", "lost")]


def test_the_sentence_from_the_review_is_found_and_the_sleeve_is_not() -> None:
    text = (
        "Margaret's right sleeve ended in a knot. Her right hand rested in her lap. "
        "She poured the tea with her left."
    )
    found = injury_mentions(text, INJURIES)
    assert [m.sentence for m in found] == ["Her right hand rested in her lap."]
    assert (found[0].character, found[0].part, found[0].condition) == (
        "margaret",
        "right_hand",
        "lost",
    )


def test_a_bangla_sentence_is_found_with_its_danda_boundary() -> None:
    text = "বাতিঘরের রক্ষী চা ঢাললেন। তাঁর ডান হাতটি কোলে পড়ে ছিল। তিনি চুপ করে রইলেন।"
    found = injury_mentions(text, INJURIES)
    assert [m.sentence for m in found] == ["তাঁর ডান হাতটি কোলে পড়ে ছিল।"]


def test_each_injury_and_each_sentence_is_reported_in_order() -> None:
    injuries = [("a", "right_hand", "lost"), ("b", "left_eye", "blind")]
    text = "His left eye stayed shut. Her right hand shook."
    assert [(m.character, m.sentence) for m in injury_mentions(text, injuries)] == [
        ("b", "His left eye stayed shut."),
        ("a", "Her right hand shook."),
    ]


def test_nothing_is_reported_without_a_mention_or_an_injury() -> None:
    assert injury_mentions("She counted the ropes.", INJURIES) == []
    assert injury_mentions("Her right hand shook.", []) == []
