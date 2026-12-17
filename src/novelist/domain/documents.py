"""The manuscript as a document: Markdown, EPUB 3 and DOCX, built from the standard library.

Nothing here reads a database. Given a title, a language and chapters of scene texts, each renderer
returns the file's bytes. A scene is a run of paragraphs; scenes in a chapter are separated by a
break, chapters start on a new page (Word) or file (EPUB). Text is escaped, so prose with ``<`` or
``&`` in it is safe, and Bangla is written as UTF-8 and tagged with its language.
"""

from __future__ import annotations

import datetime as dt
import io
import re
import zipfile
from collections.abc import Sequence
from enum import StrEnum
from xml.sax.saxutils import escape

from pydantic import BaseModel, ConfigDict


class ExportFormat(StrEnum):
    MARKDOWN = "markdown"
    EPUB = "epub"
    DOCX = "docx"


MEDIA_TYPES = {
    ExportFormat.MARKDOWN: "text/markdown; charset=utf-8",
    ExportFormat.EPUB: "application/epub+zip",
    ExportFormat.DOCX: "application/vnd.openxmlformats-officedocument.wordprocessingml.document",
}
EXTENSIONS = {ExportFormat.MARKDOWN: "md", ExportFormat.EPUB: "epub", ExportFormat.DOCX: "docx"}
_BCP47 = {"en": "en", "bn": "bn"}
_WORD_LANG = {"en": "en-US", "bn": "bn-BD"}


class ChapterText(BaseModel):
    model_config = ConfigDict(frozen=True)

    ordinal: int
    title: str
    scenes: tuple[str, ...]  # the prose of each scene that has any


class Manuscript(BaseModel):
    model_config = ConfigDict(frozen=True)

    novel_id: str
    title: str
    language: str
    chapters: tuple[ChapterText, ...]
    notes: tuple[str, ...] = ()  # lines about the content, shown under the title
    part_label: str | None = None  # "Part": a serial's chapters are headed "Title - Part N"

    @property
    def words(self) -> int:
        return sum(len(s.split()) for c in self.chapters for s in c.scenes)


def paragraphs(text: str) -> list[str]:
    """Paragraphs of a scene: blank-line separated, inner line breaks folded to spaces."""
    found = [" ".join(p.split()) for p in re.split(r"\n\s*\n", text.strip())]
    return [p for p in found if p]


def chapter_heading(chapter: ChapterText, part_label: str | None = None) -> str:
    if part_label:
        return f"{chapter.title} \u2013 {part_label} {chapter.ordinal}".strip(" \u2013")
    return f"{chapter.ordinal}. {chapter.title}".strip() if chapter.title else str(chapter.ordinal)


def filename(manuscript: Manuscript, fmt: ExportFormat) -> str:
    slug = re.sub(r"[^A-Za-z0-9]+", "-", manuscript.title).strip("-").lower()[:60]
    return f"{slug or 'novel'}.{EXTENSIONS[fmt]}"


def render(manuscript: Manuscript, fmt: ExportFormat) -> bytes:
    if fmt is ExportFormat.MARKDOWN:
        return render_markdown(manuscript)
    if fmt is ExportFormat.EPUB:
        return render_epub(manuscript)
    return render_docx(manuscript)


# ---- Markdown --------------------------------------------------------------------------------


def render_markdown(m: Manuscript) -> bytes:
    out = [f"# {m.title}\n"]
    out.extend(f"\n*{note}*\n" for note in m.notes)
    for chapter in m.chapters:
        out.append(f"\n## {chapter_heading(chapter, m.part_label)}\n")
        for i, scene in enumerate(chapter.scenes):
            if i:
                out.append("\n* * *\n")
            out.append("\n" + "\n\n".join(paragraphs(scene)) + "\n")
    return "".join(out).encode("utf-8")


# ---- EPUB 3 ----------------------------------------------------------------------------------

_XHTML = (
    '<?xml version="1.0" encoding="utf-8"?>\n<!DOCTYPE html>\n'
    '<html xmlns="http://www.w3.org/1999/xhtml" xmlns:epub="http://www.idpf.org/2007/ops" '
    'lang="{lang}" xml:lang="{lang}">\n<head><meta charset="utf-8"/><title>{title}</title>'
    '<link rel="stylesheet" type="text/css" href="style.css"/></head>\n<body>\n{body}\n</body>\n'
    "</html>\n"
)
_CSS = (
    "body { font-family: serif; line-height: 1.5; }\n"
    "h1, h2 { text-align: center; }\n"
    "p { margin: 0 0 0.8em 0; text-indent: 1.2em; }\n"
    "hr { border: 0; text-align: center; margin: 1.2em 0; }\n"
    'hr:after { content: "* * *"; }\n'
)
_CONTAINER = (
    '<?xml version="1.0" encoding="UTF-8"?>\n'
    '<container version="1.0" xmlns="urn:oasis:names:tc:opendocument:xmlns:container">'
    '<rootfiles><rootfile full-path="OEBPS/content.opf" '
    'media-type="application/oebps-package+xml"/></rootfiles></container>\n'
)


def _page(lang: str, title: str, body: str) -> str:
    return _XHTML.format(lang=lang, title=escape(title), body=body)


def render_epub(m: Manuscript, *, modified: str = "2000-01-01T00:00:00Z") -> bytes:
    lang = _BCP47.get(m.language, m.language)
    notes = "".join(f'<p class="notes"><em>{escape(n)}</em></p>' for n in m.notes)
    title_page = _page(
        lang,
        m.title,
        f'<section epub:type="titlepage"><h1>{escape(m.title)}</h1>{notes}</section>',
    )
    chapters = []
    for chapter in m.chapters:
        scenes = ['<hr class="scene-break"/>'.join(_scene_xhtml(s) for s in chapter.scenes)]
        heading = escape(chapter_heading(chapter, m.part_label))
        body = f'<section epub:type="chapter"><h2>{heading}</h2>\n{scenes[0]}\n</section>'
        chapters.append((chapter, _page(lang, chapter_heading(chapter, m.part_label), body)))
    items = "".join(
        f'<li><a href="chapter-{c.ordinal}.xhtml">'
        f"{escape(chapter_heading(c, m.part_label))}</a></li>"
        for c, _ in chapters
    )
    nav = _page(
        lang,
        m.title,
        f'<nav epub:type="toc" id="toc"><h1>{escape(m.title)}</h1><ol>{items}</ol></nav>',
    )
    manifest = [
        '<item id="nav" href="nav.xhtml" media-type="application/xhtml+xml" properties="nav"/>',
        '<item id="css" href="style.css" media-type="text/css"/>',
        '<item id="title" href="title.xhtml" media-type="application/xhtml+xml"/>',
        *(
            f'<item id="c{c.ordinal}" href="chapter-{c.ordinal}.xhtml" '
            'media-type="application/xhtml+xml"/>'
            for c, _ in chapters
        ),
    ]
    spine = ['<itemref idref="title"/>', *(f'<itemref idref="c{c.ordinal}"/>' for c, _ in chapters)]
    package = (
        '<?xml version="1.0" encoding="UTF-8"?>\n'
        '<package xmlns="http://www.idpf.org/2007/opf" version="3.0" unique-identifier="uid">'
        '<metadata xmlns:dc="http://purl.org/dc/elements/1.1/">'
        f'<dc:identifier id="uid">urn:uuid:{escape(m.novel_id)}</dc:identifier>'
        f"<dc:title>{escape(m.title)}</dc:title><dc:language>{lang}</dc:language>"
        f"{''.join(f'<dc:subject>{escape(n)}</dc:subject>' for n in m.notes)}"
        f'<meta property="dcterms:modified">{modified}</meta></metadata>'
        f"<manifest>{''.join(manifest)}</manifest><spine>{''.join(spine)}</spine></package>\n"
    )
    buffer = io.BytesIO()
    with zipfile.ZipFile(buffer, "w") as z:
        # The mimetype entry comes first and is stored, not compressed: readers sniff it.
        z.writestr(zipfile.ZipInfo("mimetype"), "application/epub+zip", zipfile.ZIP_STORED)
        z.writestr("META-INF/container.xml", _CONTAINER, zipfile.ZIP_DEFLATED)
        z.writestr("OEBPS/content.opf", package, zipfile.ZIP_DEFLATED)
        z.writestr("OEBPS/nav.xhtml", nav, zipfile.ZIP_DEFLATED)
        z.writestr("OEBPS/style.css", _CSS, zipfile.ZIP_DEFLATED)
        z.writestr("OEBPS/title.xhtml", title_page, zipfile.ZIP_DEFLATED)
        for chapter, xhtml in chapters:
            z.writestr(f"OEBPS/chapter-{chapter.ordinal}.xhtml", xhtml, zipfile.ZIP_DEFLATED)
    return buffer.getvalue()


def _scene_xhtml(text: str) -> str:
    return "\n".join(f"<p>{escape(p)}</p>" for p in paragraphs(text))


# ---- DOCX ------------------------------------------------------------------------------------

_W = "http://schemas.openxmlformats.org/wordprocessingml/2006/main"
_R = "http://schemas.openxmlformats.org/officeDocument/2006/relationships"
_CONTENT_TYPES = (
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
    '<Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types">'
    '<Default Extension="rels" '
    'ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
    '<Default Extension="xml" ContentType="application/xml"/>'
    '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-'
    'officedocument.wordprocessingml.document.main+xml"/>'
    '<Override PartName="/word/styles.xml" ContentType="application/vnd.openxmlformats-'
    'officedocument.wordprocessingml.styles+xml"/>'
    '<Override PartName="/docProps/core.xml" ContentType="application/vnd.openxmlformats-'
    'package.core-properties+xml"/></Types>\n'
)
_ROOT_RELS = (
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
    '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
    f'<Relationship Id="rId1" Type="{_R}/officeDocument" Target="word/document.xml"/>'
    '<Relationship Id="rId2" Type="http://schemas.openxmlformats.org/package/2006/'
    'relationships/metadata/core-properties" Target="docProps/core.xml"/></Relationships>\n'
)
_DOC_RELS = (
    '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
    '<Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships">'
    f'<Relationship Id="rId1" Type="{_R}/styles" Target="styles.xml"/></Relationships>\n'
)


def _styles(lang: str) -> str:
    return (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
        f'<w:styles xmlns:w="{_W}"><w:docDefaults><w:rPrDefault><w:rPr>'
        f'<w:lang w:val="{lang}" w:bidi="{lang}"/></w:rPr></w:rPrDefault>'
        '<w:pPrDefault><w:pPr><w:spacing w:after="160" w:line="360" w:lineRule="auto"/></w:pPr>'
        "</w:pPrDefault></w:docDefaults>"
        '<w:style w:type="paragraph" w:default="1" w:styleId="Normal"><w:name w:val="Normal"/>'
        "<w:qFormat/></w:style>"
        '<w:style w:type="paragraph" w:styleId="Title"><w:name w:val="Title"/>'
        '<w:basedOn w:val="Normal"/><w:qFormat/><w:pPr><w:jc w:val="center"/></w:pPr>'
        '<w:rPr><w:b/><w:sz w:val="56"/></w:rPr></w:style>'
        '<w:style w:type="paragraph" w:styleId="Heading1"><w:name w:val="heading 1"/>'
        '<w:basedOn w:val="Normal"/><w:qFormat/><w:pPr><w:keepNext/><w:pageBreakBefore/>'
        '<w:jc w:val="center"/><w:outlineLvl w:val="0"/></w:pPr>'
        '<w:rPr><w:b/><w:sz w:val="36"/></w:rPr></w:style>'
        '<w:style w:type="paragraph" w:styleId="SceneBreak"><w:name w:val="Scene break"/>'
        '<w:basedOn w:val="Normal"/><w:pPr><w:jc w:val="center"/></w:pPr></w:style>'
        "</w:styles>\n"
    )


def _p(text: str, style: str | None = None) -> str:
    props = f'<w:pPr><w:pStyle w:val="{style}"/></w:pPr>' if style else ""
    return f'<w:p>{props}<w:r><w:t xml:space="preserve">{escape(text)}</w:t></w:r></w:p>'


def render_docx(m: Manuscript) -> bytes:
    lang = _WORD_LANG.get(m.language, m.language)
    body = [_p(m.title, "Title"), *(_p(n) for n in m.notes)]
    for chapter in m.chapters:
        body.append(_p(chapter_heading(chapter, m.part_label), "Heading1"))
        for i, scene in enumerate(chapter.scenes):
            if i:
                body.append(_p("* * *", "SceneBreak"))
            body.extend(_p(p) for p in paragraphs(scene))
    document = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
        f'<w:document xmlns:w="{_W}" xmlns:r="{_R}"><w:body>{"".join(body)}'
        '<w:sectPr><w:pgSz w:w="11906" w:h="16838"/>'
        '<w:pgMar w:top="1440" w:right="1440" w:bottom="1440" w:left="1440" w:header="708" '
        'w:footer="708" w:gutter="0"/></w:sectPr></w:body></w:document>\n'
    )
    core = (
        '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>\n'
        '<cp:coreProperties xmlns:cp="http://schemas.openxmlformats.org/package/2006/'
        'metadata/core-properties" xmlns:dc="http://purl.org/dc/elements/1.1/">'
        f"<dc:title>{escape(m.title)}</dc:title><dc:language>{lang}</dc:language>"
        "</cp:coreProperties>\n"
    )
    buffer = io.BytesIO()
    with zipfile.ZipFile(buffer, "w", zipfile.ZIP_DEFLATED) as z:
        z.writestr("[Content_Types].xml", _CONTENT_TYPES)
        z.writestr("_rels/.rels", _ROOT_RELS)
        z.writestr("word/document.xml", document)
        z.writestr("word/_rels/document.xml.rels", _DOC_RELS)
        z.writestr("word/styles.xml", _styles(lang))
        z.writestr("docProps/core.xml", core)
    return buffer.getvalue()


def chapters_from(rows: Sequence[tuple[int, str, Sequence[str]]]) -> tuple[ChapterText, ...]:
    return tuple(
        ChapterText(ordinal=o, title=t, scenes=tuple(s for s in scenes if s.strip()))
        for o, t, scenes in rows
    )


class ExportFile(BaseModel):
    """What is known about a stored export; the bytes are fetched separately."""

    model_config = ConfigDict(frozen=True)

    id: str
    novel_id: str
    branch_id: str
    format: ExportFormat
    filename: str
    words: int
    size_bytes: int
    job_id: str | None = None
    created_at: dt.datetime | None = None
    expires_at: dt.datetime | None = None
