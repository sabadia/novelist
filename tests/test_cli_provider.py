"""Where the command line may take a provider key from: never an argument."""

import pytest
import typer

from novelist.cli.provider import _read_key


def test_a_key_comes_from_the_named_variable(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("MY_KEY", "sk-0123456789abcdef")
    assert _read_key("MY_KEY", False, required=True) == "sk-0123456789abcdef"


def test_a_key_comes_from_standard_input(monkeypatch: pytest.MonkeyPatch) -> None:
    import io

    monkeypatch.setattr("sys.stdin", io.StringIO("sk-0123456789abcdef\n"))
    assert _read_key(None, True, required=True) == "sk-0123456789abcdef"


def test_no_source_and_not_required_means_no_key() -> None:
    assert _read_key(None, False, required=False) is None


@pytest.mark.parametrize("from_env, stdin", [("UNSET_VARIABLE_FOR_TEST", False), ("A", True)])
def test_an_unset_variable_or_two_sources_are_refused(
    from_env: str, stdin: bool, monkeypatch: pytest.MonkeyPatch
) -> None:
    monkeypatch.delenv("UNSET_VARIABLE_FOR_TEST", raising=False)
    monkeypatch.setenv("A", "x")
    with pytest.raises(typer.Exit):
        _read_key(from_env, stdin, required=True)


def test_empty_standard_input_is_refused(monkeypatch: pytest.MonkeyPatch) -> None:
    import io

    monkeypatch.setattr("sys.stdin", io.StringIO("  \n"))
    with pytest.raises(typer.Exit):
        _read_key(None, True, required=True)
