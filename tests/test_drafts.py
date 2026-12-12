import pytest

from novelist.domain.drafts import DraftLimits, DraftProblem, check_draft

SCENE = " ".join(["The lamp swung over the quay and the clerk counted the ropes."] * 20)
BN_SCENE = " ".join(["মারা ঘণ্টাঘরের নিচে দাঁড়িয়ে নৌকার দড়ি গুনছিল।"] * 30)
LIMITS = DraftLimits(min_words=50, max_words=400)


def test_a_clean_scene_in_the_right_language_passes() -> None:
    assert check_draft(SCENE, "en", LIMITS) == ()
    assert check_draft(BN_SCENE, "bn", LIMITS) == ()


@pytest.mark.parametrize(
    ("text", "language", "problem"),
    [
        ("Short.", "en", DraftProblem.TOO_SHORT),
        (SCENE * 4, "en", DraftProblem.TOO_LONG),
        (BN_SCENE, "en", DraftProblem.WRONG_SCRIPT),
        (SCENE, "bn", DraftProblem.WRONG_SCRIPT),
        (
            "Gemini 3.5 Flash is no longer available. Please switch to Gemini 3.7 Flash.",
            "en",
            DraftProblem.NOTICE,
        ),
        (SCENE + "\nAs an AI language model I cannot continue.", "en", DraftProblem.NOTICE),
        ("```python\n# no code needed\n```\n" + SCENE, "en", DraftProblem.FORMATTING),
        ("Here is the scene you asked for:\n" + SCENE, "en", DraftProblem.FORMATTING),
    ],
)
def test_text_that_is_not_the_scene_is_named_by_a_stable_code(text, language, problem) -> None:
    assert problem in check_draft(text, language, LIMITS)


def test_dialogue_that_apologises_is_not_mistaken_for_a_refusal() -> None:
    speech = SCENE + ' "I\'m sorry, but I cannot lend you the ledger," the keeper said.'
    assert check_draft(speech, "en", LIMITS) == ()


def test_the_report_names_a_problem_and_never_quotes_the_text() -> None:
    text = "PRIVATE_PHRASE_5521 is no longer available"
    assert all("PRIVATE_PHRASE" not in str(p) for p in check_draft(text, "en", LIMITS))


def test_the_extractor_prompt_names_the_predicates_the_checks_understand() -> None:
    from novelist.workflows import prompts

    text = prompts.extract(
        "A scene.", revision_id="r", ordinal=1, entities={"e1": "Mara"}, canon_lines=[]
    )
    assert all(word in text for word in ("located_at", "status", "injury", "e1: Mara"))


def test_the_extractor_is_told_when_a_scene_moves_a_character_and_what_a_disclosure_is() -> None:
    from novelist.workflows import prompts

    text = prompts.extract("A scene.", revision_id="r", ordinal=2, entities={}, canon_lines=[])
    assert "set arrives" in text and "learned_here" in text
    assert "asking about it, guessing or suspecting it is not a disclosure" in text


def test_the_validator_is_asked_to_report_only_contradictions() -> None:
    from novelist.workflows import prompts

    text = prompts.validate("A scene.", ["Mara is alive"], "en", constraints=["Mara injury lost"])
    assert "report only a sentence that contradicts it" in text
    assert "agrees with a constraint is not a finding" in text
