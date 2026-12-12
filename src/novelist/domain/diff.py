"""What changed between two versions of a scene's prose, by paragraph.

Paragraphs are the unit because prose is revised by the paragraph and because splitting a Bangla or
English text into paragraphs needs no language rules. Words are counted by whitespace, which is
exact enough for a "how much changed" figure in both scripts.
"""

from __future__ import annotations

import difflib
from dataclasses import dataclass
from typing import Literal

Op = Literal["equal", "insert", "delete", "replace"]


@dataclass(frozen=True)
class Change:
    op: Op
    before: tuple[str, ...]
    after: tuple[str, ...]


@dataclass(frozen=True)
class Diff:
    changes: tuple[Change, ...]
    words_added: int
    words_removed: int

    @property
    def identical(self) -> bool:
        return all(change.op == "equal" for change in self.changes)


def paragraphs(text: str) -> list[str]:
    """Blocks separated by blank lines, with surrounding whitespace dropped."""
    blocks: list[str] = []
    current: list[str] = []
    for line in text.replace("\r\n", "\n").split("\n"):
        if line.strip():
            current.append(line.rstrip())
        elif current:
            blocks.append("\n".join(current).strip())
            current = []
    if current:
        blocks.append("\n".join(current).strip())
    return blocks


def diff(before: str, after: str) -> Diff:
    a, b = paragraphs(before), paragraphs(after)
    changes: list[Change] = []
    added = removed = 0
    for tag, i1, i2, j1, j2 in difflib.SequenceMatcher(None, a, b, autojunk=False).get_opcodes():
        changes.append(Change(tag, tuple(a[i1:i2]), tuple(b[j1:j2])))
        if tag == "equal":
            continue
        # Within a changed block, count words, so a one-word edit is not a whole paragraph.
        old_words = " ".join(a[i1:i2]).split()
        new_words = " ".join(b[j1:j2]).split()
        for word_tag, w1, w2, v1, v2 in difflib.SequenceMatcher(
            None, old_words, new_words, autojunk=False
        ).get_opcodes():
            if word_tag != "equal":
                removed += w2 - w1
                added += v2 - v1
    return Diff(tuple(changes), added, removed)
