"""The shape of a pairing code: easy to read out, hard to guess, and tolerant of how it is typed."""

from novelist.domain import pairing


def test_a_code_is_two_groups_of_five_without_look_alike_characters() -> None:
    code, _ = pairing.new_code()
    assert len(code) == 11 and code[5] == "-"
    assert set(code.replace("-", "")) <= set(pairing.ALPHABET)
    assert not set(code) & set("01ILO")


def test_codes_do_not_repeat() -> None:
    assert len({pairing.new_code()[0] for _ in range(500)}) == 500


def test_how_a_code_is_typed_does_not_change_its_digest() -> None:
    code, digest = pairing.new_code()
    assert pairing.digest(code) == digest
    assert pairing.digest(code.lower()) == digest
    assert pairing.digest(code.replace("-", " ")) == digest
    assert pairing.digest(" " + code + "\n") == digest


def test_only_a_well_formed_code_is_looked_up() -> None:
    code, _ = pairing.new_code()
    assert pairing.looks_like_a_code(code) and pairing.looks_like_a_code(code.lower())
    for bad in ["", "abc", code + "X", code[:-1], "0" * 10, "IIIII-IIIII", "ABCDE-FGHJ!"]:
        assert not pairing.looks_like_a_code(bad), bad
