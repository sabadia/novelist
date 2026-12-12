from novelist.domain.diff import diff, paragraphs


def test_paragraphs_split_on_blank_lines_and_ignore_extra_whitespace() -> None:
    assert paragraphs("One.\nStill one.\n\n\n  \nTwo.\r\n\r\nThree.  ") == [
        "One.\nStill one.",
        "Two.",
        "Three.",
    ]
    assert paragraphs("") == [] and paragraphs("\n\n") == []


def test_identical_text_has_no_change_even_if_spacing_differs() -> None:
    result = diff("A b c.\n\nD e.", "A b c.\n\n\n\nD e.\n")
    assert result.identical and result.words_added == result.words_removed == 0


def test_a_one_word_edit_counts_one_word_each_way_not_a_paragraph() -> None:
    result = diff(
        "She crossed the river at dusk.\n\nHe waited.",
        "She crossed the river at dawn.\n\nHe waited.",
    )
    ops = [c.op for c in result.changes]
    assert ops == ["replace", "equal"] and result.words_added == 1 and result.words_removed == 1
    assert result.changes[0].before == ("She crossed the river at dusk.",)
    assert result.changes[0].after == ("She crossed the river at dawn.",)


def test_insertions_and_deletions_are_reported_with_their_text() -> None:
    result = diff("One.\n\nTwo.\n\nThree.", "One.\n\nThree.\n\nFour five.")
    assert [(c.op, c.before, c.after) for c in result.changes if c.op != "equal"] == [
        ("delete", ("Two.",), ()),
        ("insert", (), ("Four five.",)),
    ]
    assert result.words_added == 2 and result.words_removed == 1


def test_bangla_text_diffs_the_same_way() -> None:
    before = "কাশেম ঘাটে দাঁড়িয়ে ছিল।\n\nসে কিছু বলল না।"
    after = "কাশেম ঘাটে দাঁড়িয়ে ছিল।\n\nসে মাথা নাড়ল, কিছু বলল না।"
    result = diff(before, after)
    assert [c.op for c in result.changes] == ["equal", "replace"]
    assert result.words_added == 2 and result.words_removed == 0


def test_an_empty_side_is_all_insert_or_all_delete() -> None:
    assert [c.op for c in diff("", "New text.").changes] == ["insert"]
    assert [c.op for c in diff("Old text.", "").changes] == ["delete"]
    assert diff("", "").identical and diff("", "").changes == ()
