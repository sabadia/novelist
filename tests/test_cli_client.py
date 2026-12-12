"""The command-line client's own rules: credentials, exit codes, and what it prints on failure."""

import json
import os
import stat

import httpx2
import pytest
from typer.testing import CliRunner

from novelist.cli import app
from novelist.cli.client import (
    credentials_path,
    exit_code_for,
    problem_text,
    resolve_credentials,
    save_credentials,
)

runner = CliRunner()
SECRET = "nvl_" + "s" * 40


@pytest.fixture(autouse=True)
def home(tmp_path, monkeypatch):
    monkeypatch.setenv("NOVELIST_CONFIG_DIR", str(tmp_path / "cfg"))
    for name in ("NOVELIST_API_URL", "NOVELIST_API_TOKEN", "NOVELIST_API_TOKEN_FILE"):
        monkeypatch.delenv(name, raising=False)
    return tmp_path


@pytest.mark.parametrize(
    ("status", "code"),
    [
        (400, 2),
        (422, 2),
        (401, 3),
        (403, 3),
        (404, 1),
        (409, 4),
        (412, 4),
        (428, 4),
        (500, 1),
        (503, 1),
    ],
)
def test_http_statuses_map_to_the_documented_exit_codes(status: int, code: int) -> None:
    assert exit_code_for(status) == code


def test_a_problem_prints_its_title_code_and_field_paths_but_never_a_value() -> None:
    body = {
        "title": "The request is not valid",
        "code": "request.invalid",
        "request_id": "req-1234567",
        "errors": [{"location": ["body", "premise"], "type": "string_too_long"}],
    }
    text = problem_text(httpx2.Response(422, json=body))
    assert "request.invalid" in text and "body.premise: string_too_long" in text
    assert "req-1234567" in text
    assert "<html>" not in problem_text(httpx2.Response(502, text="<html>bad gateway</html>"))


def test_login_reads_the_token_from_standard_input_and_keeps_it_private() -> None:
    result = runner.invoke(app, ["login", "--url", "http://api.test:9000/"], input=SECRET + "\n")
    assert result.exit_code == 0 and SECRET not in result.output
    path = credentials_path()
    assert stat.S_IMODE(path.stat().st_mode) == 0o600
    assert json.loads(path.read_text()) == {"url": "http://api.test:9000", "token": SECRET}
    assert resolve_credentials() == ("http://api.test:9000", SECRET)


def test_an_empty_token_is_refused() -> None:
    result = runner.invoke(app, ["login"], input="\n")
    assert result.exit_code == 2 and not credentials_path().exists()


def test_the_environment_beats_the_saved_file(monkeypatch) -> None:
    save_credentials("http://saved", "nvl_saved" + "x" * 20)
    monkeypatch.setenv("NOVELIST_API_URL", "http://from-env/")
    monkeypatch.setenv("NOVELIST_API_TOKEN", "nvl_env" + "x" * 20)
    assert resolve_credentials() == ("http://from-env", "nvl_env" + "x" * 20)


def test_a_token_file_named_in_the_environment_is_read(home, monkeypatch) -> None:
    file = home / "token"
    file.write_text(SECRET + "\n")
    monkeypatch.setenv("NOVELIST_API_TOKEN_FILE", str(file))
    assert resolve_credentials()[1] == SECRET


def test_a_saved_file_other_users_can_read_is_refused() -> None:
    path = save_credentials("http://x", SECRET)
    os.chmod(path, 0o644)
    result = runner.invoke(app, ["whoami"])
    assert result.exit_code == 3 and "chmod 600" in result.output and SECRET not in result.output


def test_without_a_token_a_command_says_how_to_get_one_and_exits_3() -> None:
    result = runner.invoke(app, ["novel", "list"])
    assert result.exit_code == 3 and "novelist login" in result.output


def test_logout_forgets_the_token() -> None:
    save_credentials("http://x", SECRET)
    assert runner.invoke(app, ["logout"]).output.strip() == "signed out"
    assert not credentials_path().exists()
    assert runner.invoke(app, ["logout"]).output.strip() == "nothing was saved"


def test_a_malformed_id_is_refused_before_any_request_is_made(monkeypatch) -> None:
    monkeypatch.setenv("NOVELIST_API_TOKEN", SECRET)
    monkeypatch.setenv(
        "NOVELIST_API_URL", "http://127.0.0.1:1"
    )  # nothing listens: a request would fail
    result = runner.invoke(app, ["novel", "show", "not-an-id"])
    assert result.exit_code == 2 and "not an id" in result.output


def test_an_unreachable_server_is_an_execution_failure_that_names_the_address(monkeypatch) -> None:
    monkeypatch.setenv("NOVELIST_API_TOKEN", SECRET)
    monkeypatch.setenv("NOVELIST_API_URL", "http://127.0.0.1:1")
    result = runner.invoke(app, ["novel", "list"])
    assert result.exit_code == 1 and "http://127.0.0.1:1" in result.output
    assert SECRET not in result.output
