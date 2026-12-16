import pytest
from pydantic import ValidationError

from novelist.domain.content import (
    ContentProfile,
    Dialect,
    DialogueFormat,
    Form,
    Genre,
    Lane,
    Rating,
    WordRange,
    age_problems,
)

EXPLICIT = ContentProfile(genre=Genre.EROTICA, rating=Rating.EXPLICIT)


def test_the_default_profile_is_general_literary_fiction() -> None:
    profile = ContentProfile()
    assert (profile.genre, profile.rating, profile.explicit) == (
        Genre.LITERARY,
        Rating.GENERAL,
        False,
    )
    assert ContentProfile.model_validate({}) == profile


@pytest.mark.parametrize("age", [0, 13, 17])
def test_the_minimum_age_cannot_go_below_eighteen(age: int) -> None:
    with pytest.raises(ValidationError):
        ContentProfile(genre=Genre.EROTICA, rating=Rating.EXPLICIT, min_age=age)


def test_the_minimum_age_can_be_raised() -> None:
    assert ContentProfile(min_age=21).min_age == 21


@pytest.mark.parametrize(
    "fields",
    [
        {"rating": Rating.EXPLICIT},  # explicit needs the erotica genre
        {"genre": Genre.EROTICA},  # erotica cannot be general
        {"lanes": frozenset({Lane.GROUP})},  # lanes need an explicit novel
        {"genre": Genre.EROTICA, "rating": Rating.MATURE, "lanes": frozenset({Lane.GROUP})},
    ],
)
def test_inconsistent_profiles_are_rejected(fields: dict[str, object]) -> None:
    with pytest.raises(ValidationError):
        ContentProfile.model_validate(fields)


def test_every_lane_is_off_unless_chosen() -> None:
    assert EXPLICIT.lanes == frozenset()
    chosen = ContentProfile(
        genre=Genre.EROTICA, rating=Rating.EXPLICIT, lanes=frozenset(Lane), form=Form.SERIAL
    )
    assert chosen.lanes == frozenset(Lane)


def test_the_dialect_must_match_the_language() -> None:
    ContentProfile(dialect=Dialect.EN).check_language("en")
    ContentProfile(dialect=Dialect.BN_BD).check_language("bn")
    for dialect, language in [(Dialect.EN, "bn"), (Dialect.BN_KOLKATA, "en")]:
        with pytest.raises(ValueError, match="dialect"):
            ContentProfile(dialect=dialect).check_language(language)
    with pytest.raises(ValueError, match="script"):
        ContentProfile(dialogue_format=DialogueFormat.SCRIPT).check_language("en")


def test_a_word_range_must_be_ordered() -> None:
    assert WordRange(low=2800, high=3200).high == 3200
    with pytest.raises(ValidationError):
        WordRange(low=3200, high=2800)


def test_an_explicit_novel_needs_every_character_to_have_an_age() -> None:
    assert age_problems(EXPLICIT, {"A": 30, "B": 41}) == []
    assert age_problems(EXPLICIT, {"A": 30, "B": None}) == ["floor.age_missing"]
    assert age_problems(EXPLICIT, {"A": 30}, names=["A", "C"]) == ["floor.age_missing"]


def test_an_age_below_the_minimum_is_a_problem_in_any_novel() -> None:
    assert age_problems(ContentProfile(), {"A": 16}) == ["floor.minor"]
    assert age_problems(ContentProfile(min_age=21), {"A": 19}) == ["floor.minor"]
    assert age_problems(ContentProfile(), {"A": None}) == []  # a literary novel needs no ages


def test_problems_carry_codes_not_names() -> None:
    problems = age_problems(EXPLICIT, {"Hidden Name": 12}, names=["Other Name"])
    assert problems == ["floor.age_missing", "floor.minor"]
    assert all("Name" not in p for p in problems)
