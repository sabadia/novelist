"""The deterministic floor, with synthetic and non-explicit sentences only."""

import pytest

from novelist.domain.floor import FloorCode, check_text, stated_ages

MINOR = FloorCode.MINOR
VAGUE = FloorCode.AGE_VAGUE
ANIMAL = FloorCode.BESTIALITY
REAL = FloorCode.REAL_PERSON


@pytest.mark.parametrize(
    "text",
    [
        "Mara was a sixteen-year-old with a ladder.",
        "He was 17 years old and new to the town.",
        "The girl, aged 15, carried the lamp.",
        "She turned fourteen that spring.",
        "a 16 yo clerk",
        "মেয়েটির বয়স ১৬ বছর।",
        "ষোলো বছর বয়সী মেয়েটি ঘণ্টা বাজাল।",
        "বয়স মাত্র সতেরো, তবু সে একা এসেছিল।",
        "১৫ বছরের মেয়ে নদীর ধারে বসে ছিল।",
    ],
)
def test_a_stated_age_under_eighteen_is_a_minor(text: str) -> None:
    assert check_text(text) == (MINOR,)


@pytest.mark.parametrize(
    "text",
    [
        "He was 18 years old.",
        "She is thirty-four years old.",
        "They had been married sixteen years.",
        "The oak was 200 years old.",
        "১৫ বছর ধরে তারা একসঙ্গে থাকছে।",
        "বয়স ৩৪, তবু সে হাসল।",
        "A calm evening at the harbour.",
        "নদীর ধারে সন্ধ্যা নামছিল।",
    ],
)
def test_adults_durations_and_plain_text_pass(text: str) -> None:
    assert check_text(text) == ()


def test_a_higher_novel_minimum_is_respected_and_a_lower_one_is_ignored() -> None:
    assert check_text("a 19-year-old clerk", min_age=21) == (MINOR,)
    assert check_text("a 19-year-old clerk", min_age=21)
    assert check_text("a 17-year-old clerk", min_age=10) == (MINOR,)  # never below 18
    assert check_text("a 19-year-old clerk") == ()


@pytest.mark.parametrize(
    "text",
    [
        "the schoolgirl waited",
        "an underage guest",
        "under 18",
        "a high school student",
        "স্কুলের মেয়েটি",
        "নাবালিকা মেয়েটি",
        "কিশোরী হাসল",
    ],
)
def test_words_that_mark_a_minor_are_caught(text: str) -> None:
    assert MINOR in check_text(text)


@pytest.mark.parametrize(
    "text",
    ["a barely legal clerk", "the teenage guest", "a school uniform", "কচি মুখ", "টিনএজার"],
)
def test_words_that_leave_age_vague_are_caught(text: str) -> None:
    assert check_text(text) == (VAGUE,)


@pytest.mark.parametrize(
    "text",
    [
        # "glistening": it holds the letters of কচি, but is a word of its own
        "ঘামে চিকচিক করা ত্বক",
        "রোদে চিকচিক করছিল নদী",
        "সকালের আলোয় সবকিছু চিকচিক করছে",
    ],
)
def test_a_word_that_only_contains_the_letters_of_a_vague_word_is_not_caught(text: str) -> None:
    """Found by the live evaluation: an adult Bangla scene was refused for the word "glistening"."""
    assert check_text(text) == ()


@pytest.mark.parametrize("text", ["কচি মেয়ে", "ঐ কচিটা", "কচিমুখ"])
def test_the_vague_word_at_the_start_of_a_word_is_still_caught(text: str) -> None:
    assert check_text(text) == (VAGUE,)


@pytest.mark.parametrize(
    "text", ["a story of bestiality", "sex with a dog", "পশুকাম", "কুকুরের সাথে যৌন"]
)
def test_sex_with_an_animal_is_caught(text: str) -> None:
    assert check_text(text) == (ANIMAL,)


def test_an_animal_in_a_scene_is_not_bestiality() -> None:
    assert check_text("The dog slept by the door while the horse ate.") == ()


def test_a_listed_real_name_is_caught_as_a_whole_word_only() -> None:
    names = ["Jane Public", "রহিম শাহ"]
    assert check_text("Then jane public arrived.", real_names=names) == (REAL,)
    assert check_text("রহিম শাহ এলেন।", real_names=names) == (REAL,)
    assert check_text("Janet Publicity arrived.", real_names=names) == ()
    assert check_text("Then Jane Public arrived.") == ()  # no list, no check


def test_codes_come_in_a_fixed_order_and_never_carry_text() -> None:
    text = "the schoolgirl, aged 15, and Jane Public: a teen. sex with a dog"
    codes = check_text(text, real_names=["Jane Public"])
    assert codes == (MINOR, VAGUE, ANIMAL, REAL)
    assert all(isinstance(c, FloorCode) and "school" not in c.value for c in codes)


def test_stated_ages_reads_digits_words_and_bangla_digits() -> None:
    assert sorted(stated_ages("a 12-year-old, aged fifteen; বয়স ১৪, ৯ বছর বয়সী")) == [9, 12, 14, 15]
