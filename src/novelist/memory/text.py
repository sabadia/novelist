"""Text helpers that are safe for Bangla.

Python's ``\\w`` and ``str.isalnum`` treat Bengali vowel signs and the virama (hasanta) as
punctuation, which cuts words like ``ঘণ্টাঘরে`` into pieces. These helpers use Unicode categories
(letters, marks, numbers) instead, and offsets are always Unicode code points.
"""

from __future__ import annotations

import unicodedata

SENTENCE_END = frozenset(".!?।…")  # includes the Bengali danda

# Starter lists of function words that match nearly every passage and so only add noise to a
# recall query. They are short on purpose and should be tuned against the recall evaluation (M6).
STOPWORDS = frozenset(
    {
        # English
        "the", "and", "for", "with", "that", "this", "was", "were", "had", "has", "have", "but",
        "not", "from", "into", "his", "her", "she", "him", "they", "them", "their", "its", "you",
        "your", "are", "been", "than", "then", "when", "what", "who", "which", "would", "could",
        "there", "about", "over", "out", "all", "one", "just", "very",
        # Bangla
        "এবং", "এই", "সে", "যে", "কি", "কী", "না", "তার", "তাকে", "তাদের", "একটি", "একটা", "ছিল",
        "থেকে", "করে", "হয়", "হল", "হয়ে", "জন্য", "সঙ্গে", "আর", "ও", "তো", "যা", "তা", "এক",
    }
)  # fmt: skip


def _is_word_char(ch: str) -> bool:
    return unicodedata.category(ch)[0] in "LMN"


def words(text: str) -> list[str]:
    """Words in order, lower-cased, with letters, marks and digits kept together."""
    found: list[str] = []
    start: int | None = None
    for index, ch in enumerate(text):
        if _is_word_char(ch):
            if start is None:
                start = index
        elif start is not None:
            found.append(text[start:index].lower())
            start = None
    if start is not None:
        found.append(text[start:].lower())
    return found


def split_passages(text: str, *, target: int = 600, longest: int = 1200) -> list[tuple[int, int]]:
    """Split prose into passages as ``(start, end)`` code-point offsets.

    Paragraphs are kept whole where they are short. Short neighbours are merged up to ``target``
    characters and over-long paragraphs are cut at sentence ends (including ``।``), so a passage
    is a coherent stretch to quote as evidence. The offsets cover the text without overlap, and
    ``text[start:end]`` is always non-blank.
    """
    paragraphs: list[tuple[int, int]] = []
    pos = 0
    for block in text.split("\n\n"):
        start, end = pos, pos + len(block)
        pos = end + 2
        stripped = block.strip()
        if stripped:
            lead = len(block) - len(block.lstrip())
            paragraphs.append((start + lead, start + lead + len(stripped)))
    pieces: list[tuple[int, int]] = []
    for start, end in paragraphs:
        pieces.extend(_cut_long(text, start, end, longest))
    merged: list[tuple[int, int]] = []
    for start, end in pieces:
        if merged and (end - merged[-1][0]) <= target and (start - merged[-1][1]) <= 2:
            merged[-1] = (merged[-1][0], end)
        else:
            merged.append((start, end))
    return merged


def _cut_long(text: str, start: int, end: int, longest: int) -> list[tuple[int, int]]:
    if end - start <= longest:
        return [(start, end)]
    cuts: list[tuple[int, int]] = []
    piece_start = start
    last_break = None
    for index in range(start, end):
        if text[index] in SENTENCE_END:
            last_break = index + 1
        if (
            index + 1 - piece_start >= longest
            and last_break is not None
            and last_break > piece_start
        ):
            cuts.append((piece_start, last_break))
            piece_start = last_break
            while piece_start < end and text[piece_start].isspace():
                piece_start += 1
            last_break = None
    if piece_start < end:
        cuts.append((piece_start, end))
    return [(a, b) for a, b in cuts if text[a:b].strip()]
