"""Assemble the docs site sources into the git-ignored ``docs/`` directory.

Hand-written pages live in ``documentation/``. Reference pages are generated from the code so they
cannot drift from it. Run this before ``zensical build --strict``.
"""

import shutil
from pathlib import Path

from novelist.config import Settings

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "documentation"
OUTPUT = ROOT / "docs"


def configuration_reference() -> str:
    """Render the settings table from the ``Settings`` model."""
    prefix = Settings.model_config.get("env_prefix", "")
    lines = [
        "# Configuration reference",
        "",
        "Generated from `novelist.config.Settings`. Set values as environment variables or in",
        "`.env`.",
        "",
        "| Variable | Type | Default |",
        "|---|---|---|",
    ]
    for name, field in Settings.model_fields.items():
        annotation = getattr(field.annotation, "__name__", str(field.annotation))
        default = "*(secret)*" if annotation == "SecretStr" else f"`{field.default}`"
        variable = (prefix + name).upper()
        lines.append(f"| `{variable}` | `{annotation}` | {default} |")
    return "\n".join(lines) + "\n"


def build() -> None:
    if OUTPUT.exists():
        shutil.rmtree(OUTPUT)
    shutil.copytree(SOURCE, OUTPUT)
    reference = OUTPUT / "reference"
    reference.mkdir()
    (reference / "configuration.md").write_text(configuration_reference(), encoding="utf-8")


if __name__ == "__main__":
    build()
    print(f"Wrote {OUTPUT.relative_to(ROOT)}/")
