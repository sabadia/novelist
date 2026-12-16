"""The size limits the API enforces, in one place, so a client can show them before a request fails.

The request models still declare their own constraints (they are what the OpenAPI document
describes); ``tests/test_server_info.py`` fails if one of them drifts from this table.
"""

from __future__ import annotations

LIMITS: dict[str, int] = {
    "title": 200,
    "premise": 20_000,
    "style_guide": 20_000,
    "chapter_outline": 20_000,
    "scene_brief": 20_000,
    "job_brief": 20_000,
    "rule": 2_000,
    "rules_per_novel": 200,
    "arcs_per_novel": 200,
    "entity_name": 200,
    "entity_description": 5_000,
    "aliases_per_entity": 50,
    "thread_text": 2_000,
    "foreshadowing_text": 2_000,
    "token_name": 80,
    "grants_per_token": 200,
    "prose": 200_000,
    "chapters_per_job": 1_000,
    "scenes_per_repair": 500,
}
"""Maximum lengths in characters, and maximum counts of items."""

MAX_JOB_USD = 10_000
MAX_NOVEL_USD = 1_000_000
