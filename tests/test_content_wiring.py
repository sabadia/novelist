"""The content profile in prompts, the draft guard, the outline and exported documents."""

import io
import zipfile

import pytest
from pydantic import ValidationError

from novelist.agents.roles import ChapterOutline
from novelist.domain.content import (
    ContentProfile,
    Form,
    Genre,
    Lane,
    Rating,
    WordRange,
    export_notes,
)
from novelist.domain.documents import (
    ChapterText,
    ExportFormat,
    Manuscript,
    chapter_heading,
    render,
)
from novelist.domain.drafts import DraftLimits, DraftProblem, check_draft, limits_for
from novelist.domain.manuscript import Chapter, Language, Novel, Scene
from novelist.workflows import prompts

BASE = DraftLimits(min_words=150, max_words=2500)
SERIAL = ContentProfile(
    genre=Genre.EROTICA,
    rating=Rating.EXPLICIT,
    form=Form.SERIAL,
    lanes=frozenset({Lane.HOUSEHOLD, Lane.SWAP}),
    chapter_words=WordRange(low=2800, high=3200),
)


def test_a_chapter_target_is_shared_among_its_scenes() -> None:
    assert SERIAL.scene_words(4, (500, 800)) == (700, 800)
    assert SERIAL.scene_words(0, (500, 800)) == (2800, 3200)
    assert ContentProfile().scene_words(4, (500, 800)) == (500, 800)


def test_a_chapter_target_raises_the_minimum_and_widens_the_maximum() -> None:
    limits = limits_for(SERIAL, BASE, 4)
    assert limits.min_words == 420 and limits.max_words == 2500
    assert limits_for(SERIAL, BASE, 1).max_words == 4800
    assert limits_for(ContentProfile(), BASE, 4) == BASE
    assert limits_for(SERIAL, DraftLimits(min_words=900, max_words=9000), 4) == DraftLimits(
        min_words=900, max_words=9000
    )


def test_a_draft_far_short_of_the_target_is_refused() -> None:
    text = " ".join(["The lamp swung over the quay."] * 40)  # 200 words
    assert check_draft(text, "en", limits_for(SERIAL, BASE, 4)) == (DraftProblem.TOO_SHORT,)
    assert check_draft(text, "en", BASE) == ()


TALK = "\n".join(["Mara- Who left the lamp lit?", "Keeper- I did, and I would again."])
PLAIN = " ".join(["The lamp swung over the quay and the clerk counted the ropes."] * 25)
BN_TALK = "\n".join(["মারা- বাতিটা কে জ্বালিয়ে রেখেছে?", "রক্ষী- আমি রেখেছি।"])
BN_PLAIN = " ".join(["মারা বন্দরের দিকে হেঁটে গেল এবং বাতির আলোয় দড়ি গুনল।"] * 25)


CASES: list[tuple[Language, str, str]] = [("en", PLAIN, TALK), ("bn", BN_PLAIN, BN_TALK)]


@pytest.mark.parametrize(("language", "plain", "talk"), CASES)
def test_script_dialogue_is_required_in_a_long_enough_draft(
    language: Language, plain: str, talk: str
) -> None:
    assert check_draft(plain + "\n" + talk, language, script_dialogue=True) == ()
    problems = check_draft(plain, language, script_dialogue=True)
    assert problems == (DraftProblem.NO_SCRIPT_DIALOGUE,)
    assert check_draft(plain, language) == ()  # not asked for
    short = DraftLimits(min_words=1, max_words=99)
    assert check_draft("Short.\n" + talk, language, short, script_dialogue=True) == ()


def test_a_spaced_dash_in_narration_is_not_a_speaker_line() -> None:
    narration = PLAIN + "\nMara looked up - the lamp had gone out - and waited."
    assert check_draft(narration, "en", script_dialogue=True) == (DraftProblem.NO_SCRIPT_DIALOGUE,)


def test_a_stage_direction_inside_a_speaker_line_is_not_plain_prose() -> None:
    text = PLAIN + "\nMara- (turning away) Who left the lamp lit?\nKeeper- I did."
    assert DraftProblem.FORMATTING in check_draft(text, "en", script_dialogue=True)
    assert check_draft(text, "en") == ()  # only a novel that asks for script dialogue is held to it


def test_the_outline_needs_one_heat_level_per_scene() -> None:
    ok = ChapterOutline(title="t", summary="s", scenes=["a", "b"], scene_heat=[1, 3])
    assert ok.scene_heat == [1, 3]
    assert ChapterOutline(title="t", summary="s", scenes=["a"]).scene_heat is None
    for bad in ([1], [1, 2, 3], [1, 5], [-1, 2]):
        with pytest.raises(ValidationError):
            ChapterOutline(title="t", summary="s", scenes=["a", "b"], scene_heat=bad)


NOVEL = Novel(id="n", title="T", language="en", premise="p", content=SERIAL)
CHAPTER = Chapter(id="c", novel_id="n", ordinal=1, title="One")
SCENE = Scene(id="s", novel_id="n", chapter_id="c", ordinal=1, brief="A brief.", heat=3)


def plan_prompt(heat: int | None = None) -> str:
    return prompts.plan(
        NOVEL,
        CHAPTER,
        SCENE,
        language="en",
        previous_summaries=[],
        previous_tail="",
        heat=heat,
    )


def test_prompts_name_the_heat_only_when_it_is_planned() -> None:
    asked = prompts.outline(NOVEL, "en", 2, 2, explicit=True)
    assert "scene_heat" in asked and "scene_heat" not in prompts.outline(NOVEL, "en", 2, 2)
    assert "Planned heat level for this scene: 3" in plan_prompt(3)
    assert "heat level" not in plan_prompt()
    drafted = prompts.draft("ctx", "plan", "en", (700, 800), heat=3)
    assert "heat level 3, in full" in drafted and "700 to 800 words" in drafted
    assert "heat level" not in prompts.draft("ctx", "plan", "en", (700, 800))


def extract_prompt(*, genre: bool) -> str:
    return prompts.extract(
        "text",
        revision_id="r",
        ordinal=1,
        entities={},
        canon_lines=[],
        genre_predicates=genre,
    )


def test_the_extractor_prefers_the_genre_predicates_only_for_that_genre() -> None:
    assert "relationship_stage" in extract_prompt(genre=True)
    assert "relationship_stage" not in extract_prompt(genre=False)


def test_export_notes_name_the_rating_and_the_lanes_only_for_an_explicit_novel() -> None:
    assert export_notes(ContentProfile()) == ()
    assert export_notes(SERIAL) == ("Rating: Explicit (adults only)", "Content: household, swap")
    plain = SERIAL.model_copy(update={"lanes": frozenset()})
    assert export_notes(plain) == ("Rating: Explicit (adults only)",)


MANUSCRIPT = Manuscript(
    novel_id="n",
    title="T",
    language="bn",
    chapters=(ChapterText(ordinal=2, title="Ghat", scenes=("A scene.",)),),
    notes=("Rating: Explicit (adults only)", "Content: swap"),
    part_label="\u09aa\u09b0\u09cd\u09ac",
)


def test_a_serial_chapter_is_headed_with_its_part_number() -> None:
    chapter = ChapterText(ordinal=2, title="Ghat", scenes=())
    assert chapter_heading(chapter, "Part") == "Ghat \u2013 Part 2"
    assert chapter_heading(ChapterText(ordinal=2, title="", scenes=()), "Part") == "Part 2"
    assert chapter_heading(chapter) == "2. Ghat"


def test_every_format_carries_the_notes_and_the_part_heading() -> None:
    markdown = render(MANUSCRIPT, ExportFormat.MARKDOWN).decode()
    assert "*Rating: Explicit (adults only)*" in markdown and "## Ghat \u2013 পর্ব 2" in markdown
    epub = zipfile.ZipFile(io.BytesIO(render(MANUSCRIPT, ExportFormat.EPUB)))
    assert "Rating: Explicit" in epub.read("OEBPS/title.xhtml").decode()
    assert "<dc:subject>Content: swap</dc:subject>" in epub.read("OEBPS/content.opf").decode()
    assert "Ghat \u2013 পর্ব 2" in epub.read("OEBPS/chapter-2.xhtml").decode()
    docx = zipfile.ZipFile(io.BytesIO(render(MANUSCRIPT, ExportFormat.DOCX)))
    assert "Rating: Explicit" in docx.read("word/document.xml").decode()


def test_a_manuscript_without_notes_renders_as_before() -> None:
    plain = Manuscript(
        novel_id="n",
        title="T",
        language="en",
        chapters=(ChapterText(ordinal=1, title="One", scenes=("A scene.",)),),
    )
    assert render(plain, ExportFormat.MARKDOWN).decode() == "# T\n\n## 1. One\n\nA scene.\n"
