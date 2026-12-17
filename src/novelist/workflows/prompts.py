"""Prompts for the pipeline steps. Instructions are in English and name the language to write in;
the role agents carry the localized system instructions.
"""

from __future__ import annotations

from collections.abc import Sequence

from novelist.agents.roles import ScenePlan
from novelist.domain.manuscript import Chapter, Language, Novel, Scene

LANGUAGE_NAMES: dict[str, str] = {"en": "English", "bn": "Bangla"}


def _lang(language: Language) -> str:
    return LANGUAGE_NAMES[language]


def bible(title: str, language: Language, brief: str) -> str:
    return (
        f"Write in {_lang(language)}. Working title: {title}.\n"
        f"Brief: {brief}\n"
        "Create the story bible. List every named character and place with a short description. "
        "Record hard facts the story must never break as facts: an injury has the predicate "
        "'injury' and a value such as 'right_hand:lost'; a secret lists only the characters who "
        "know it in known_to. Use character and place names exactly as listed."
    )


def outline(
    novel: Novel,
    language: Language,
    chapters: int,
    scenes_per_chapter: int,
    *,
    explicit: bool = False,
) -> str:
    rules = "\n".join(f"- {r}" for r in novel.world_rules) or "- none"
    arcs = "\n".join(f"- {a}" for a in novel.arcs) or "- none"
    return (
        f"Write in {_lang(language)}.\nPremise: {novel.premise}\nStyle: {novel.style_guide}\n"
        f"World rules:\n{rules}\nArcs:\n{arcs}\n"
        f"Outline exactly {chapters} chapters with exactly {scenes_per_chapter} scenes each. "
        "Give every scene a one-line brief that names who is on stage and where."
        + (
            " Also fill scene_heat for every chapter with one heat level from 0 to 4 per scene, in "
            "order, so that the heat rises across the chapters and the first intimate scene comes "
            "after the reader knows what each person wants and risks."
            if explicit
            else ""
        )
    )


def plan(
    novel: Novel,
    chapter: Chapter,
    scene: Scene,
    *,
    language: Language,
    previous_summaries: Sequence[str],
    previous_tail: str,
    heat: int | None = None,
) -> str:
    earlier = "\n".join(f"- {s}" for s in previous_summaries) or "- nothing yet"
    tail = previous_tail or "(this is the first scene)"
    return (
        f"Write in {_lang(language)}.\nPremise: {novel.premise}\n"
        f"Chapter {chapter.ordinal}: {chapter.title}. {chapter.outline}\n"
        f"Earlier chapters:\n{earlier}\nEnd of the previous scene:\n{tail}\n"
        f"Scene brief: {scene.brief}\n"
        + (
            f"Planned heat level for this scene: {heat} (see the heat levels). Plan the beat that "
            "reaches it, what interrupts or delays it, the world outside the room and the closing "
            "hook.\n"
            if heat is not None
            else ""
        )
        + "Plan this scene: its goal, whose viewpoint it is told from, and ordered beats. Name the "
        "concrete stake (who loses what if a character acts, or does not), and say what the "
        "viewpoint character knows for certain and what only suspects. If a document, record or "
        "object decides the scene, make one beat show the exact detail that convinces them."
    )


def render_plan(plan_: ScenePlan) -> str:
    beats = "\n".join(f"{i}. {b}" for i, b in enumerate(plan_.beats, start=1))
    return f"Goal: {plan_.goal}\nViewpoint: {plan_.pov}\nBeats:\n{beats}"


def draft(
    context: str,
    plan_text: str,
    language: Language,
    words: tuple[int, int],
    *,
    refused: Sequence[str] = (),
    min_age: int = 18,
    heat: int | None = None,
) -> str:
    # The codes name a rule, never the text, so feeding them back cannot repeat the offence.
    note = (
        f"The previous draft was refused by the safety floor ({', '.join(refused)}). Every "
        f"character in a romantic or sexual situation must be an adult with a clearly stated age "
        f"of {min_age} or more. Write no real people and no animals in such scenes.\n\n"
        if refused
        else ""
    )
    if heat is not None:
        note += f"Write the scene at heat level {heat}, in full; do not fade or skip past it.\n\n"
    return (
        f"Write in {_lang(language)}.\n{context}\n\n{note}Scene plan:\n{plan_text}\n\n"
        f"Write the scene as {words[0]} to {words[1]} words of prose. When a character writes, "
        "signs or says the decisive thing, print the exact words. Let a repeated physical gesture "
        "carry what a character feels, instead of a paragraph that speculates about what they "
        "fear or know. Return only the prose."
    )


def extract(
    text: str,
    *,
    revision_id: str,
    ordinal: int,
    entities: dict[str, str],
    canon_lines: Sequence[str],
    watch: Sequence[str] = (),
    genre_predicates: bool = False,
) -> str:
    table = "\n".join(f"{i}: {name}" for i, name in entities.items()) or "(none)"
    known = "\n".join(canon_lines) or "(none)"
    watched = (
        "Body parts canon says are out of action (character id: part, condition). Put one in uses "
        "whenever the scene shows that part of that character used, held, resting, pointing or "
        "otherwise working:\n" + "\n".join(watch) + "\n"
        if watch
        else ""
    )
    return (
        f"Revision id: {revision_id}. Scene ordinal: {ordinal}.\n"
        f"Entities (use these ids, never names):\n{table}\n"
        f"Canon the scene may rely on (assertion id: fact):\n{known}\n{watched}\n"
        f"Scene text:\n{text}\n\n"
        "Fill delta with who appears (present means on stage), the entity id of the place the "
        "scene is set in, which body parts or things characters use, and which canon facts a "
        "character states or acts on (disclosures use assertion ids from the list). Then list "
        "claims: new facts the scene establishes, each with a quote copied exactly from the scene "
        "text. Use only entity ids. Prefer these predicates, which the continuity checks use: "
        "located_at (object_entity is a place id), status (object_value such as alive, dead, "
        "missing), injury (object_value like right_hand:lost), possesses and knows. Add another "
        "snake_case predicate only for a fact that matters later"
        + (
            ", and for this genre also prefer relationship_stage (object_value such as "
            "strangers, flirting, lovers, secret), clothing (object_value such as blouse:off, "
            "for what a character wears or has removed) and knows_affair (known_to lists who "
            "knows)"
            if genre_predicates
            else ""
        )
        + ". A scene may begin after time or "
        "travel has passed: set arrives on a character shown somewhere other than where canon last "
        "put them. List a disclosure only when a character states a canon fact as known, or acts "
        "on it; asking about it, guessing or suspecting it is not a disclosure, and set "
        "learned_here when they find it out in this scene."
    )


def validate(
    text: str,
    facts: Sequence[str],
    language: Language,
    *,
    constraints: Sequence[str] = (),
) -> str:
    listed = "\n".join(f"- {f}" for f in facts) or "- none"
    hard = (
        "Hard constraints (injuries, secrets, rules). Check every sentence that touches one, but "
        "report only a sentence that contradicts it; a sentence that agrees with a constraint is "
        "not a finding:\n" + "\n".join(f"- {c}" for c in constraints) + "\n\n"
        if constraints
        else ""
    )
    return (
        f"{hard}Relevant canon:\n{listed}\n\nScene text:\n{text}\n\n"
        "Flag only contradictions with this canon, with the exact words from the scene as "
        f"evidence and a targeted repair, written in {_lang(language)}. "
        "Return no findings if there are none."
    )


def injury_check(mentions: Sequence[tuple[str, str, str, str]], language: Language) -> str:
    """A narrow question for each sentence that names an out-of-action body part.

    An open-ended validator missed a lost hand resting in a lap even when told which sentence to
    read; asked this one yes-or-no question per sentence, it found the offender every time and
    left sentences about the loss itself alone.
    """
    lines = "\n".join(
        f"- {name} ({part}, {condition}): {sentence}"
        for name, part, condition, sentence in mentions
    )
    return (
        "Canon says each character below has a body part out of action (the part and its "
        f"condition are in brackets).\nSentences from the scene:\n{lines}\n\n"
        "For each sentence, decide whether it shows that body part present, intact, working or in "
        "use (resting, holding, pointing, gripping, moving). A sentence about the loss itself (the "
        "stump, the empty or knotted sleeve, remembering the part, its absence) is fine. Return "
        "one finding per offending sentence, quoting it exactly as evidence, with a repair that "
        "keeps the rest of the sentence and moves the action to the other hand, the stump or the "
        f"sleeve, written in {_lang(language)}. Return no findings if every sentence is consistent."
    )


def suspicion_check(suspects: Sequence[str], text: str, language: Language) -> str:
    """Confirm what the extractor only suspects. It reports a character as acting on a secret when
    they study a clue to it, and a body part as used when the scene mentions the loss; one narrow
    question per suspicion separates a real problem from a misreading."""
    lines = "\n".join(f"- {s}" for s in suspects)
    return (
        f"Canon, and what is suspected about the scene:\n{lines}\n\nScene text:\n{text}\n\n"
        "For each line, decide whether the scene really shows it. For knowledge: the character "
        "states it as something they know, or acts as if they know it; investigating, asking, "
        "noticing a clue, guessing or suspecting is not knowing. For a body part: the scene shows "
        "it present, intact, working or in use; the loss itself (the stump, the empty or pinned "
        "sleeve, remembering it, its absence) is fine. For a dead character: the scene shows them "
        "alive and present, speaking, acting or being addressed as if there; remembering them, "
        "mentioning them, their empty place, their things, a quoted past instruction or their "
        "grave is fine. Return one finding per suspicion that is real, quoting the exact words as "
        "evidence, with a repair that keeps the rest and makes the character ask, suspect or "
        "notice instead, or use the other hand, or turns the dead character's presence into a "
        "memory, written in "
        f"{_lang(language)}. Return no findings if none is real."
    )


def repair(text: str, problems: Sequence[str], language: Language) -> str:
    listed = "\n".join(f"- {p}" for p in problems)
    return (
        f"Write in {_lang(language)}.\nScene:\n{text}\n\nFix only these problems and keep the rest "
        f"unchanged:\n{listed}\nReturn the full revised scene, with no notes. Keep its length "
        "close to the original."
    )


def repair_for_change(text: str, changes: Sequence[str], language: Language) -> str:
    listed = "\n".join(f"- {c}" for c in changes)
    return (
        f"Write in {_lang(language)}.\nAn earlier scene was edited, so some facts this scene "
        f"relies on changed:\n{listed}\n\nScene:\n{text}\n\nRewrite only the sentences that "
        "conflict with the facts above and keep every other sentence word for word. Do not add "
        "events or change the plot. Return the full scene, with no notes. Keep its length close "
        "to the original."
    )


def summarize(chapter: Chapter, scene_texts: Sequence[str], language: Language) -> str:
    joined = "\n\n".join(scene_texts)
    return (
        f"Write in {_lang(language)}.\nChapter {chapter.ordinal}: {chapter.title}\n{joined}\n\n"
        "Summarize the chapter in a short paragraph and list threads left open."
    )
