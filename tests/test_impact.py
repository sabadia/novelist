"""Impact analysis on a hand-labelled story: which later scenes does an edit really affect?

The labels were written from the story, not from the algorithm's output. The fixture is small and
synthetic, so its precision and recall describe the rules, not real novels.
"""

import pytest

from novelist.domain.canon import Assertion, EvidenceSpan
from novelist.domain.impact import (
    ReasonKind,
    SceneText,
    effective_changes,
    find_dependents,
)

KEEPER, MARA, HARBOR, LAMP = "e-keeper", "e-mara", "e-harbor", "e-lamp"
NAMES = {
    KEEPER: ["Keeper", "the old man"],
    MARA: ["Mara"],
    HARBOR: ["Harbor"],
    LAMP: ["lamp", "lantern"],
}


def fact(id_, subject, predicate, value=None, *, obj=None, start=0, end=None, rev=None):
    return Assertion(
        id=id_,
        subject=subject,
        predicate=predicate,
        object_entity=obj,
        object_value=value,
        valid_from=start,
        valid_to=end,
        evidence=[EvidenceSpan(revision_id=rev, start=0, end=5)] if rev else [],
        origin="extracted" if rev else "author",
    )


# Scene 2 is edited: the Keeper no longer has lost his right hand.
OLD_INJURY = fact("a-injury", KEEPER, "injury", "right_hand:lost", start=2, rev="r2-old")
CHANGES = [OLD_INJURY]
LATER = [
    # label: depends on the edit?
    (SceneText(scene_id="s3", ordinal=3, revision_id="r3", text="The Keeper lit the lamp."), True),
    (SceneText(scene_id="s4", ordinal=4, revision_id="r4", text="Mara counted ropes."), False),
    (SceneText(scene_id="s5", ordinal=5, revision_id="r5", text="The old man waved."), True),
    (SceneText(scene_id="s6", ordinal=6, revision_id="r6", text="He gripped the rail."), True),
    (SceneText(scene_id="s7", ordinal=7, revision_id="r7", text="The lamp flickered."), False),
    (SceneText(scene_id="s8", ordinal=8, revision_id="r8", text="Keepers of old tales."), False),
]
CANON = [
    OLD_INJURY,
    fact("a-6", KEEPER, "injury", "right_hand:healed", start=6, rev="r6"),  # written against it
    fact("a-4", MARA, "located_at", obj=HARBOR, start=4, rev="r4"),
    fact("a-7", LAMP, "state", "lit", start=7, rev="r7"),
]
NAMES_FOR_LATER = {k: v for k, v in NAMES.items()}


def analyse(changes=CHANGES, later=None, canon=CANON):
    return find_dependents(
        cause_ordinal=2,
        changes=changes,
        canon=canon,
        later=later if later is not None else [s for s, _ in LATER],
        names=NAMES_FOR_LATER,
    )


def test_precision_and_recall_on_the_labelled_story() -> None:
    found = {d.scene_id for d in analyse()}
    expected = {s.scene_id for s, depends in LATER if depends}
    precision = len(found & expected) / len(found)
    recall = len(found & expected) / len(expected)
    assert (precision, recall) == (1.0, 1.0), f"found {sorted(found)} expected {sorted(expected)}"


def test_each_dependent_says_why() -> None:
    by_scene = {d.scene_id: d for d in analyse()}
    assert {r.kind for r in by_scene["s3"].reasons} == {ReasonKind.MENTIONS_ENTITY}
    assert {r.kind for r in by_scene["s5"].reasons} == {ReasonKind.MENTIONS_ENTITY}  # by alias
    assert by_scene["s6"].reasons[0].kind is ReasonKind.CHANGED_FACT  # no name, but its fact moved
    assert by_scene["s6"].reasons[0].predicate == "injury"


def test_only_scenes_after_the_edit_and_in_story_order() -> None:
    earlier = SceneText(scene_id="s1", ordinal=1, revision_id="r1", text="The Keeper slept.")
    found = analyse(later=[earlier, *[s for s, _ in LATER]])
    assert [d.ordinal for d in found] == sorted(d.ordinal for d in found)
    assert "s1" not in {d.scene_id for d in found}


def test_a_change_that_stopped_holding_does_not_reach_later_scenes() -> None:
    closed = fact("a-short", KEEPER, "injury", "right_hand:lost", start=2, end=4, rev="r2-old")
    found = {d.scene_id for d in analyse(changes=[closed], canon=[closed])}
    assert found == {"s3"}  # scene 5 mentions him but the fact had ended at scene 4


def test_an_edit_that_keeps_every_fact_marks_nothing() -> None:
    again = fact("a-new", KEEPER, "injury", "right_hand:lost", start=2, rev="r2-new")
    assert effective_changes([OLD_INJURY], [again]) == ()
    assert analyse(changes=effective_changes([OLD_INJURY], [again])) == ()


def test_a_replaced_value_counts_both_sides() -> None:
    healed = fact("a-new", KEEPER, "injury", "left_hand:lost", start=2, rev="r2-new")
    changes = effective_changes([OLD_INJURY], [healed])
    assert {a.id for a in changes} == {"a-injury", "a-new"}


def test_names_match_whole_words_only() -> None:
    assert "s8" not in {d.scene_id for d in analyse()}  # "Keepers" is not "Keeper"


@pytest.mark.parametrize("changes", [[], ()])
def test_no_change_no_dependents(changes) -> None:
    assert analyse(changes=changes) == ()
