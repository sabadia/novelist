from build_docs import configuration_reference

from novelist.config import Settings


def test_configuration_reference_lists_every_setting() -> None:
    page = configuration_reference()
    for name in Settings.model_fields:
        assert f"`NOVELIST_{name.upper()}`" in page


def test_configuration_reference_hides_secret_defaults() -> None:
    assert "novelist:novelist" not in configuration_reference()


# ---- the hand-written pages stay true -----------------------------------------------------------

import re  # noqa: E402
from pathlib import Path  # noqa: E402

import build_docs  # noqa: E402

ROOT = Path(__file__).resolve().parent.parent
SOURCE_TEXT = "\n".join(
    p.read_text(encoding="utf-8") for p in (ROOT / "src" / "novelist").rglob("*.py")
)


def test_every_error_code_the_docs_list_exists_in_the_source() -> None:
    page = (ROOT / "documentation" / "reference" / "errors.md").read_text(encoding="utf-8")
    codes = set(re.findall(r"`([a-z]+\.[a-z_]+)`", page)) - {
        "http.not_found",
        "http.method_not_allowed",
    }
    missing = sorted(c for c in codes if f'"{c}"' not in SOURCE_TEXT)
    assert missing == [], f"documented but not in the code: {missing}"


def test_every_stable_error_code_in_the_code_is_documented() -> None:
    page = (ROOT / "documentation" / "reference" / "errors.md").read_text(encoding="utf-8")
    in_code = set(re.findall(r'(?:code = |ApiError\(\s*\d+,\s*)"([a-z]+\.[a-z_]+)"', SOURCE_TEXT))
    in_code |= set(re.findall(r'\b[A-Z][A-Z_]+ = "([a-z]+\.[a-z_]+)"', SOURCE_TEXT))
    in_code = {
        c for c in in_code if not c.startswith(("continuity.", "gen_ai.", "scene.", "draft."))
    }
    undocumented = sorted(c for c in in_code if f"`{c}`" not in page)
    assert undocumented == [], f"in the code but not in the errors page: {undocumented}"


def test_the_generated_reference_covers_every_operation_and_command() -> None:
    cli, api = build_docs.cli_reference(), build_docs.api_reference()
    assert cli.count("API operation:") == api.count("| `novelist ") >= 59
    assert "`novelist novel setup`" in cli and "`GET /v1/jobs/{job_id}/events/stream`" in api
    assert "| `--json` |  | Machine-readable output. |" in cli or "Print JSON" in cli


def test_the_pages_the_site_lists_exist() -> None:
    nav = (ROOT / "zensical.toml").read_text(encoding="utf-8")
    generated = {
        "reference/cli.md",
        "reference/api.md",
        "reference/configuration.md",
        "reference/limits.md",
        *(
            f"project/{name}"
            for name in (
                "changelog.md",
                "contributing.md",
                "security.md",
                "support.md",
                "code-of-conduct.md",
            )
        ),
    }
    for page in re.findall(r'"([\w/.-]+\.md)"', nav):
        assert page in generated or (ROOT / "documentation" / page).exists(), page


def test_the_docs_do_not_claim_what_is_not_built() -> None:
    """A feature listed as missing must not be described as available elsewhere."""
    text = "\n".join(p.read_text(encoding="utf-8") for p in (ROOT / "documentation").rglob("*.md"))
    for stale in (
        "There is no REST API yet",
        "Nothing below is built yet",
        "Early development",
    ):
        assert stale not in text, stale
