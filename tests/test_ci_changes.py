"""Which halves of CI a change runs (``scripts/ci_changes.sh``)."""

import subprocess
from pathlib import Path

import pytest

SCRIPT = Path(__file__).resolve().parent.parent / "scripts" / "ci_changes.sh"


def halves(*files: str) -> tuple[bool, bool]:
    """``(backend, app)`` for a change to these files."""
    done = subprocess.run(  # noqa: S603 - the repository's own script, with fixed arguments
        ["bash", str(SCRIPT)],  # noqa: S607 - bash from PATH, as CI runs it
        input="".join(f"{name}\n" for name in files),
        capture_output=True,
        text=True,
        check=True,
    )
    out = dict(line.split("=") for line in done.stdout.split())
    return out["backend"] == "true", out["app"] == "true"


@pytest.mark.parametrize(
    "path",
    [
        "app/lib/main.dart",
        "app/pubspec.yaml",
        "app/packages/novelist_client/lib/novelist_client.dart",
        "clients/dart/openapitools.json",
        "scripts/generate_app_client.sh",
        ".github/actions/setup-flutter/action.yml",
    ],
)
def test_an_app_file_runs_only_the_app(path: str) -> None:
    assert halves(path) == (False, True)


@pytest.mark.parametrize(
    "path",
    [
        "src/novelist/api/app.py",
        "tests/test_cors.py",
        "pyproject.toml",
        "uv.lock",
        "Dockerfile",
        "compose.yaml",
        "deploy/smoke.sh",
        "documentation/quality.md",
        "evaluation/dataset.jsonl",
        "models.example.toml",
        "README.md",
        ".github/workflows/release.yml",
        "something/nobody/has/thought/of",
        "src/novelist/app/notes.py",  # "app" deeper in a path is not the app
    ],
)
def test_anything_else_runs_only_the_backend(path: str) -> None:
    assert halves(path) == (True, False)


@pytest.mark.parametrize(
    "path",
    ["openapi/openapi.json", ".github/workflows/ci.yml", "scripts/ci_changes.sh"],
)
def test_a_shared_file_runs_both(path: str) -> None:
    assert halves(path) == (True, True)


def test_a_change_to_both_sides_runs_both() -> None:
    assert halves("app/lib/main.dart", "src/novelist/api/app.py") == (True, True)


def test_nothing_to_go_by_runs_both() -> None:
    assert halves() == (True, True)
    assert halves("") == (True, True)


def test_a_provenance_record_does_not_pull_in_the_other_side() -> None:
    record = ".intentline/records/01a2.yml"
    assert halves("app/lib/main.dart", record) == (False, True)
    assert halves("src/novelist/api/app.py", record) == (True, False)
    assert halves(record) == (False, False)
