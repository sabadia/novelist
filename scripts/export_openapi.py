"""Write the API's OpenAPI document to ``openapi/openapi.json``, or check that it is up to date.

    uv run python scripts/export_openapi.py          # rewrite the file
    uv run python scripts/export_openapi.py --check  # fail if the file is stale

The committed file is the contract: a change to the API shows up as a change to it, and CI compares
it with the one on the base branch to find breaking changes (scripts/openapi_compat.py). The
version is left out, because the release tooling bumps it and that is not a change to the API.
"""

from __future__ import annotations

import json
import sys
from pathlib import Path
from typing import Any, cast

from sqlalchemy.ext.asyncio import AsyncEngine

from novelist.api.app import create_app

TARGET = Path(__file__).resolve().parent.parent / "openapi" / "openapi.json"


def contract() -> dict[str, Any]:
    """The document as the app produces it, with the release version replaced by a constant."""
    spec = create_app(engine=cast("AsyncEngine", object())).openapi()
    document: dict[str, Any] = json.loads(json.dumps(spec))  # a detached copy
    document["info"]["version"] = "contract"
    return document


def render(document: dict[str, Any]) -> str:
    return json.dumps(document, indent=2, sort_keys=True, ensure_ascii=False) + "\n"


def main(argv: list[str]) -> int:
    text = render(contract())
    if "--check" in argv:
        current = TARGET.read_text(encoding="utf-8") if TARGET.exists() else ""
        if current != text:
            print(
                "openapi/openapi.json is out of date. Run: uv run python scripts/export_openapi.py",
                file=sys.stderr,
            )
            return 1
        print("openapi/openapi.json is up to date")
        return 0
    TARGET.parent.mkdir(parents=True, exist_ok=True)
    TARGET.write_text(text, encoding="utf-8")
    print(
        f"wrote {TARGET.relative_to(Path.cwd()) if TARGET.is_relative_to(Path.cwd()) else TARGET}"
    )
    return 0


if __name__ == "__main__":
    raise SystemExit(main(sys.argv[1:]))
