"""The exporters: each file is well formed, keeps the text, escapes markup and tags the language."""

# ruff: noqa: S314 (it parses the exporters' own output, not input from anywhere else)

import io
import zipfile
from xml.etree import ElementTree as ET

import pytest

from novelist.domain.documents import (
    ChapterText,
    ExportFormat,
    Manuscript,
    filename,
    paragraphs,
    render,
)

BN = "মারা বন্দরের দিকে হেঁটে গেল।\n\nসে বাতির আলোয় দড়ি গুনল।"
EN = 'Mara walked <fast> & counted the "ropes".\n\nThe keeper said nothing.'


def manuscript(language="en", text=EN) -> Manuscript:
    return Manuscript(
        novel_id="6f3b1f0e-0000-7000-8000-000000000001",
        title="Tide & Salt",
        language=language,
        chapters=(
            ChapterText(ordinal=1, title="Arrival", scenes=(text, "A second scene.")),
            ChapterText(ordinal=2, title="", scenes=("Last scene.",)),
        ),
    )


def test_paragraphs_split_on_blank_lines_and_fold_line_breaks() -> None:
    assert paragraphs("a\nb\n\n\n c \n") == ["a b", "c"]
    assert paragraphs("   ") == []


def test_markdown_has_headings_scene_breaks_and_the_text() -> None:
    text = render(manuscript(), ExportFormat.MARKDOWN).decode("utf-8")
    assert text.startswith("# Tide & Salt\n") and "## 1. Arrival" in text and "## 2" in text
    assert "\n* * *\n" in text and "Mara walked <fast> &" in text


def test_epub_is_a_well_formed_package() -> None:
    data = render(manuscript(), ExportFormat.EPUB)
    z = zipfile.ZipFile(io.BytesIO(data))
    first = z.infolist()[0]
    assert first.filename == "mimetype" and first.compress_type == zipfile.ZIP_STORED
    assert z.read("mimetype") == b"application/epub+zip"
    for name in z.namelist():
        if name.endswith((".xml", ".opf", ".xhtml")):
            ET.fromstring(z.read(name))  # raises if not well formed
    package = z.read("OEBPS/content.opf").decode()
    assert "<dc:language>en</dc:language>" in package and 'properties="nav"' in package
    chapter = z.read("OEBPS/chapter-1.xhtml").decode()
    assert "&lt;fast&gt; &amp;" in chapter and "<fast>" not in chapter  # escaped
    assert "scene-break" in chapter and 'lang="en"' in chapter
    spine = ET.fromstring(package).find("{http://www.idpf.org/2007/opf}spine")
    assert spine is not None and len(list(spine)) == 3  # title page and two chapters


def test_docx_is_a_well_formed_package_with_text_and_language() -> None:
    data = render(manuscript(), ExportFormat.DOCX)
    z = zipfile.ZipFile(io.BytesIO(data))
    assert {"[Content_Types].xml", "_rels/.rels", "word/document.xml", "word/styles.xml"} <= set(
        z.namelist()
    )
    for name in z.namelist():
        ET.fromstring(z.read(name))
    ns = {"w": "http://schemas.openxmlformats.org/wordprocessingml/2006/main"}
    root = ET.fromstring(z.read("word/document.xml"))
    texts = [
        "".join(t.text or "" for t in p.iterfind(".//w:t", ns)) for p in root.iterfind(".//w:p", ns)
    ]
    assert texts[0] == "Tide & Salt" and "1. Arrival" in texts
    assert 'Mara walked <fast> & counted the "ropes".' in texts and "* * *" in texts
    assert 'w:val="en-US"' in z.read("word/styles.xml").decode()


@pytest.mark.parametrize("fmt", list(ExportFormat))
def test_bangla_survives_every_format(fmt) -> None:
    data = render(manuscript("bn", BN), fmt)
    if fmt is ExportFormat.MARKDOWN:
        assert "মারা বন্দরের দিকে হেঁটে গেল।" in data.decode("utf-8")
        return
    z = zipfile.ZipFile(io.BytesIO(data))
    blob = b"".join(z.read(n) for n in z.namelist()).decode("utf-8", "ignore")
    assert "মারা বন্দরের দিকে হেঁটে গেল।" in blob and "bn" in blob


def test_filenames_are_safe_and_never_empty() -> None:
    assert filename(manuscript(), ExportFormat.EPUB) == "tide-salt.epub"
    bangla = manuscript("bn").model_copy(update={"title": "জোয়ার"})
    assert filename(bangla, ExportFormat.DOCX) == "novel.docx"
    nasty = manuscript().model_copy(update={"title": '../../etc/passwd"; x=y'})
    assert "/" not in filename(nasty, ExportFormat.MARKDOWN)


def test_a_novel_with_no_prose_still_exports() -> None:
    empty = Manuscript(novel_id="x", title="T", language="en", chapters=())
    for fmt in ExportFormat:
        assert render(empty, fmt)
