"""Prompt builders for the two arms and the impact check.

Both arms receive the same brief, canon and scene intent. The structured arm adds a plan, a
review and at most one targeted rewrite.
"""

from evaluation.fixtures import LANGUAGE_NAMES, Fixture


def _context(fixture: Fixture) -> str:
    language = LANGUAGE_NAMES[fixture.language]
    return (
        f"Write in {language}. {fixture.brief}\n"
        f"Canon and visibility constraints: {fixture.canon}\n"
        f"Earlier event: {fixture.past}\n"
        f"Scene intent: {fixture.scene}"
    )


def direct(fixture: Fixture) -> str:
    return f"{_context(fixture)}\nWrite a 500-800 word scene."


def plan(fixture: Fixture) -> str:
    return f"{_context(fixture)}\nPropose three scene beats and list the constraints to respect."


def draft(fixture: Fixture, scene_plan: str) -> str:
    return f"{_context(fixture)}\nPlan:\n{scene_plan}\nUse the plan to write a 500-800 word scene."


def review(fixture: Fixture, scene: str) -> str:
    return (
        f"Canon and visibility constraints: {fixture.canon}\n"
        f"Earlier event: {fixture.past}\nScene intent: {fixture.scene}\n"
        f"Draft:\n{scene}\n"
        "Review the draft. Cite concrete defects, or return none if there are none."
    )


def rewrite(fixture: Fixture, scene: str, defects: list[str]) -> str:
    listed = "\n".join(f"- {defect}" for defect in defects)
    return (
        f"{_context(fixture)}\nDraft:\n{scene}\n"
        f"Fix only these defects and keep the rest:\n{listed}\n"
        "Return only the full revised scene. No preamble, editor's notes, or change list. "
        "Keep its length close to the draft."
    )


def impact(fixture: Fixture, scene: str) -> str:
    return (
        f"Original event: {fixture.past}\nEdit: {fixture.revision}\n"
        f"Final scene:\n{scene}\n"
        "List the passages that depend on the original event, with a quote and the reason. "
        "Return an empty list when the edit has no effect."
    )
