"""English and Bangla scene fixtures: the original twelve, then six more English ones."""

import json
from pathlib import Path
from typing import Literal

from pydantic import BaseModel

FIXTURES_PATH = Path(__file__).with_name("fixtures.json")

Language = Literal["en", "bn"]
LANGUAGE_NAMES: dict[str, str] = {"en": "English", "bn": "Bangla"}


class Fixture(BaseModel, frozen=True):
    """One scene brief with canon the draft must respect and an edit to an earlier event."""

    id: str
    language: Language
    genre: str
    brief: str
    canon: str
    past: str
    scene: str
    revision: str


def load_fixtures(path: Path = FIXTURES_PATH) -> list[Fixture]:
    """Load and validate fixtures; ids must be unique."""
    fixtures = [Fixture.model_validate(item) for item in json.loads(path.read_text("utf-8"))]
    ids = [fixture.id for fixture in fixtures]
    if len(set(ids)) != len(ids):
        raise ValueError("Fixture ids must be unique.")
    return fixtures
