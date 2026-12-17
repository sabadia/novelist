import pytest
from pydantic import ValidationError

from novelist.domain.content import (
    ContentProfile,
    Dialect,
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


def test_the_rating_alone_decides_whether_a_novel_is_explicit() -> None:
    # The profile has no cross-field rules the API's schema could not state: safety follows the
    # rating, so any combination of the other fields is a valid profile.
    assert ContentProfile(rating=Rating.EXPLICIT).explicit
    assert not ContentProfile(genre=Genre.EROTICA, rating=Rating.MATURE).explicit
    assert not ContentProfile(lanes=frozenset({Lane.GROUP})).explicit


def test_every_lane_is_off_unless_chosen() -> None:
    assert EXPLICIT.lanes == frozenset()
    chosen = ContentProfile(
        genre=Genre.EROTICA, rating=Rating.EXPLICIT, lanes=frozenset(Lane), form=Form.SERIAL
    )
    assert chosen.lanes == frozenset(Lane)


def test_a_dialect_of_the_other_language_is_dropped_and_the_rest_kept() -> None:
    kept = ContentProfile(dialect=Dialect.BN_BD, form=Form.SERIAL, min_age=21)
    assert kept.fitted_to("bn") is kept
    fitted = kept.fitted_to("en")
    assert fitted.dialect is None and fitted.form is Form.SERIAL and fitted.min_age == 21
    assert ContentProfile(dialect=Dialect.EN).fitted_to("en").dialect is Dialect.EN
    assert ContentProfile(dialect=Dialect.EN).fitted_to("bn").dialect is None
    assert ContentProfile().fitted_to("bn") == ContentProfile()


def test_a_word_range_is_put_in_order_and_bounded() -> None:
    assert WordRange(low=2800, high=3200).high == 3200
    reversed_ = WordRange(low=3200, high=2800)
    assert (reversed_.low, reversed_.high) == (2800, 3200)
    for bad in ({"low": 0, "high": 5}, {"low": 1, "high": 100_001}):
        with pytest.raises(ValidationError):
            WordRange.model_validate(bad)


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


def test_a_repeated_lane_is_refused_not_tidied() -> None:
    assert ContentProfile.model_validate({"lanes": ["group", "swap"]}).lanes == {
        Lane.GROUP,
        Lane.SWAP,
    }
    with pytest.raises(ValidationError):
        ContentProfile.model_validate({"lanes": ["group", "group"]})


@pytest.mark.parametrize("bad", [[{}], [[]], [1], ["nonsense"], "group"])
def test_lanes_that_are_not_lanes_are_a_validation_error_never_a_crash(bad: object) -> None:
    with pytest.raises(ValidationError):
        ContentProfile.model_validate({"lanes": bad})
