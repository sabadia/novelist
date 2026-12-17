"""draft.faded: a scene planned at heat 3 or more must use the operator's register words."""

from pathlib import Path

import pytest

from novelist.agents.genres import PackLibrary
from novelist.domain.content import ContentProfile, Genre, Rating
from novelist.domain.drafts import DraftLimits, DraftProblem, check_draft, register_hits
from novelist.domain.manuscript import Language

LIMITS = DraftLimits(min_words=10, max_words=5_000)
TEXT = " ".join(["The harbor lamp swung over the ropes while Dana laughed."] * 12)
REGISTER = ["harbor", "lamp", "rope"]


def faded(text: str, register: list[str]) -> bool:
    return DraftProblem.FADED in check_draft(text, "en", LIMITS, register=register)


def test_a_scene_that_uses_enough_of_the_register_is_not_faded() -> None:
    assert register_hits(TEXT, REGISTER) == 3
    assert not faded(TEXT, REGISTER)


def test_a_scene_that_uses_too_little_of_it_is_faded() -> None:
    thin = " ".join(["Dana laughed and Marcus answered quietly."] * 20)
    assert register_hits(thin, REGISTER) == 0 and faded(thin, REGISTER)
    two = " ".join(["The harbor lamp swung. Dana laughed."] * 20)
    assert register_hits(two, REGISTER) == 2 and faded(two, REGISTER)


def test_a_shorter_list_asks_for_all_of_it_and_no_list_asks_for_nothing() -> None:
    assert not faded(TEXT, ["harbor", "lamp"])
    assert faded("Dana laughed. " * 20, ["harbor", "lamp"])
    assert not faded("Dana laughed. " * 20, [])  # no lexicon: the check is off
    assert not faded("Dana laughed. " * 20, ["", "  "])  # blank entries are not words


def test_matching_is_case_blind_stem_based_and_counts_each_entry_once() -> None:
    assert register_hits("HARBOR Harbor harbors", ["harbor"]) == 1
    assert register_hits("The ropes", ["rope"]) == 1  # a stem matches its inflections
    assert register_hits("গল্পের পানি", ["পানি"]) == 1


def test_the_check_only_adds_faded_and_leaves_the_other_problems_alone() -> None:
    thin = " ".join(["Dana laughed and Marcus answered quietly."] * 20)
    assert check_draft(thin, "en", LIMITS) == ()
    assert check_draft(thin, "en", LIMITS, register=REGISTER) == (DraftProblem.FADED,)


EXPLICIT = ContentProfile(genre=Genre.EROTICA, rating=Rating.EXPLICIT)


def overlay(directory: Path, lexicon: str) -> PackLibrary:
    (directory / "erotica_en.toml").write_text(f"lexicon = {lexicon}\n", encoding="utf-8")
    return PackLibrary(directory)


def test_the_register_is_the_private_packs_lexicon_for_an_explicit_novel(tmp_path: Path) -> None:
    packs = overlay(tmp_path, '["harbor", "lamp"]')
    assert packs.lexicon(EXPLICIT, "en") == ("harbor", "lamp")
    assert packs.lexicon(EXPLICIT, "bn") == ()  # the other language's pack has none
    assert packs.lexicon(ContentProfile(), "en") == ()  # not an explicit novel
    assert PackLibrary().lexicon(EXPLICIT, "en") == ()  # the shipped packs list none


@pytest.mark.parametrize("language", ["en", "bn"])
def test_the_shipped_packs_have_no_register_so_the_check_is_off_by_default(
    language: Language,
) -> None:
    assert PackLibrary().lexicon(EXPLICIT, language) == ()
