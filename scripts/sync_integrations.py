"""Keep the Claude Code plugin's copy of the novelist skill equal to the canonical one.

    uv run python scripts/sync_integrations.py          # copy it
    uv run python scripts/sync_integrations.py --check  # fail if the copy differs

The skill is written once, in ``integrations/skills/novelist``. The plugin has to carry its own copy
(a plugin is installed as a directory), and a test fails when the two differ.
"""

from __future__ import annotations

import filecmp
import shutil
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "integrations" / "skills" / "novelist"
COPY = ROOT / "integrations" / "claude-code" / "skills" / "novelist"


def differs(left: Path, right: Path) -> bool:
    if not right.exists():
        return True
    result = filecmp.dircmp(left, right)
    if result.left_only or result.right_only or result.diff_files or result.funny_files:
        return True
    return any(differs(left / sub, right / sub) for sub in result.common_dirs)


def main() -> int:
    if "--check" in sys.argv:
        if differs(SOURCE, COPY):
            print("The plugin's copy of the skill is out of date: run scripts/sync_integrations.py")
            return 1
        print("The plugin's copy of the skill is up to date")
        return 0
    if COPY.exists():
        shutil.rmtree(COPY)
    shutil.copytree(SOURCE, COPY)
    print(f"copied {SOURCE.relative_to(ROOT)} to {COPY.relative_to(ROOT)}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
