"""The outline (chapters and scenes) and the prose in each scene, with its revisions.

Chapters and scenes are only appended here: a scene's ordinal is its place in the whole novel and
is what canon is anchored to, so inserting or removing one in the middle belongs to revision (M5).
Prose edited here creates a new revision by the author; it does not yet re-check canon, which is the
impact analysis of M5.
"""

from __future__ import annotations

from typing import Annotated, Literal

from fastapi import APIRouter, Depends, Query, Response
from pydantic import BaseModel, Field

from novelist.api.deps import Uow, novel_role
from novelist.api.etags import etag, if_match, if_match_revision, revision_tag
from novelist.api.models import (
    UUID_PATTERN,
    BranchName,
    Cursor,
    IdPath,
    Page,
    PageSize,
    RequestModel,
    page_of,
)
from novelist.api.problems import ApiError, problem_responses
from novelist.api.routers.novels import branch_of, ensure_idle, load
from novelist.application.ports import StaleRevisionError
from novelist.domain.auth import Principal, Role
from novelist.domain.diff import diff as diff_text
from novelist.domain.ids import new_id
from novelist.domain.manuscript import Author, Chapter, Scene, SceneRevision
from novelist.memory.text import words

router = APIRouter(prefix="/v1/novels/{novel_id}", tags=["manuscript"])
_ERRORS = problem_responses(401, 403, 404, 412, 422, 428)
Viewer = Annotated[Principal, Depends(novel_role(Role.VIEWER))]
Editor = Annotated[Principal, Depends(novel_role(Role.EDITOR))]
MAX_PROSE = 200_000


class ChapterCreate(RequestModel):
    title: str = Field(default="", max_length=200)
    outline: str = Field(default="", max_length=20_000)


class ChapterPatch(RequestModel):
    title: str | None = Field(default=None, max_length=200)
    outline: str | None = Field(default=None, max_length=20_000)


Heat = Annotated[int, Field(ge=0, le=4)]
_HEAT = (
    "How much of the scene the page shows, from 0 (none) to 4 (the peak of the story); null for "
    "none planned. An explicit novel's writer is told it."
)


class SceneCreate(RequestModel):
    brief: str = Field(default="", max_length=20_000)
    heat: Heat | None = Field(default=None, description=_HEAT)


class ScenePatch(RequestModel):
    brief: str | None = Field(default=None, max_length=20_000)
    heat: Heat | None = Field(default=None, description=_HEAT + " Send null to clear it.")


class SceneSummary(BaseModel):
    id: str
    chapter_id: str
    ordinal: int
    brief: str
    heat: int | None = Field(description=_HEAT)
    version: int
    revision_id: str | None = Field(description="Head revision of the prose; null before any.")
    stale: bool = Field(
        default=False, description="An edit to an earlier scene may have left this one out of step."
    )


class ChapterView(BaseModel):
    id: str
    ordinal: int
    title: str
    outline: str
    summary: str
    summary_stale: bool = Field(
        default=False,
        description="The summary was written before an edit to a scene in this chapter or earlier "
        "that may change it.",
    )
    version: int
    scenes: list[SceneSummary]


class Outline(BaseModel):
    chapters: list[ChapterView]


class RevisionInfo(BaseModel):
    id: str
    scene_id: str
    parent_id: str | None
    author: Author
    job_id: str | None
    step: int
    words: int
    is_head: bool


class RevisionView(RevisionInfo):
    text: str
    language: str


class SceneView(SceneSummary):
    words: int
    author: Author | None


class ProseWrite(RequestModel):
    text: str = Field(min_length=1, max_length=MAX_PROSE)


class ChangeView(BaseModel):
    op: Literal["equal", "insert", "delete", "replace"]
    before: list[str]
    after: list[str]


class DiffView(BaseModel):
    before: str | None = Field(description="Revision the left side is; null for empty prose.")
    after: str
    # Not named `identical`: that collides with a Dart built-in in generated clients.
    unchanged: bool = Field(description="True when the two versions have the same paragraphs.")
    words_added: int
    words_removed: int
    changes: list[ChangeView]


def chapter_view(
    chapter: Chapter, scenes: list[SceneSummary], *, summary_stale: bool = False
) -> ChapterView:
    return ChapterView(
        summary_stale=summary_stale,
        id=chapter.id,
        ordinal=chapter.ordinal,
        title=chapter.title,
        outline=chapter.outline,
        summary=chapter.summary,
        version=chapter.version,
        scenes=scenes,
    )


def scene_summary(scene: Scene, head: str | None, *, stale: bool = False) -> SceneSummary:
    return SceneSummary(
        stale=stale,
        id=scene.id,
        chapter_id=scene.chapter_id,
        ordinal=scene.ordinal,
        brief=scene.brief,
        heat=scene.heat,
        version=scene.version,
        revision_id=head,
    )


def info(revision: SceneRevision, head_id: str | None) -> RevisionInfo:
    return RevisionInfo(
        id=revision.id,
        scene_id=revision.scene_id,
        parent_id=revision.parent_id,
        author=revision.author,
        job_id=revision.job_id,
        step=revision.step,
        words=len(words(revision.text)),
        is_head=revision.id == head_id,
    )


async def chapter_of(uow, novel_id: str, chapter_id: str) -> Chapter:
    chapter = await uow.manuscript.get_chapter(chapter_id)
    if chapter is None or chapter.novel_id != novel_id:
        raise ApiError(404, "storage.not_found", "Not found")
    return chapter


async def scene_of(uow, novel_id: str, scene_id: str) -> Scene:
    scene = await uow.manuscript.get_scene(scene_id)
    if scene is None or scene.novel_id != novel_id:
        raise ApiError(404, "storage.not_found", "Not found")
    return scene


async def branch_id_of(uow, novel_id: str, name: str | None) -> str:
    return (await branch_of(uow, novel_id, name)).id


@router.get("/outline", summary="Chapters and their scenes", responses=_ERRORS)
async def get_outline(
    novel_id: IdPath, _: Viewer, uow: Uow, branch_name: BranchName = None
) -> Outline:
    await load(uow, novel_id)
    branch_id = await branch_id_of(uow, novel_id, branch_name)
    heads = await uow.manuscript.heads(branch_id)
    stale = {m.scene_id for m in await uow.impact.open_marks(novel_id, branch_id)}
    by_chapter: dict[str, list[SceneSummary]] = {}
    for scene in await uow.manuscript.scenes(novel_id):
        by_chapter.setdefault(scene.chapter_id, []).append(
            scene_summary(scene, heads.get(scene.id), stale=scene.id in stale)
        )
    return Outline(
        chapters=[
            chapter_view(
                c,
                by_chapter.get(c.id, []),
                summary_stale=any(s.stale for s in by_chapter.get(c.id, [])),
            )
            for c in await uow.manuscript.chapters(novel_id)
        ]
    )


@router.post("/chapters", status_code=201, summary="Add a chapter at the end", responses=_ERRORS)
async def create_chapter(
    novel_id: IdPath, body: ChapterCreate, _: Editor, uow: Uow, response: Response
) -> ChapterView:
    await load(uow, novel_id)
    await ensure_idle(
        uow, novel_id, "Wait for the novel's jobs to finish before changing its outline"
    )
    existing = await uow.manuscript.chapters(novel_id)
    chapter = Chapter(
        id=new_id(),
        novel_id=novel_id,
        ordinal=(existing[-1].ordinal + 1) if existing else 1,
        title=body.title,
        outline=body.outline,
    )
    await uow.manuscript.add_chapter(chapter)
    await uow.commit()
    response.headers["Location"] = f"/v1/novels/{novel_id}/chapters/{chapter.id}"
    response.headers["ETag"] = etag(chapter.version)
    return chapter_view(chapter, [])


@router.get("/chapters/{chapter_id}", summary="Show a chapter and its scenes", responses=_ERRORS)
async def get_chapter(
    novel_id: IdPath,
    chapter_id: IdPath,
    _: Viewer,
    uow: Uow,
    response: Response,
    branch_name: BranchName = None,
) -> ChapterView:
    chapter = await chapter_of(uow, novel_id, chapter_id)
    heads = await uow.manuscript.heads(await branch_id_of(uow, novel_id, branch_name))
    scenes = [
        scene_summary(s, heads.get(s.id))
        for s in await uow.manuscript.scenes(novel_id)
        if s.chapter_id == chapter_id
    ]
    response.headers["ETag"] = etag(chapter.version)
    return chapter_view(chapter, scenes)


@router.patch(
    "/chapters/{chapter_id}", summary="Change a chapter's title or outline", responses=_ERRORS
)
async def patch_chapter(
    novel_id: IdPath,
    chapter_id: IdPath,
    body: ChapterPatch,
    _: Editor,
    uow: Uow,
    version: Annotated[int, Depends(if_match)],
    response: Response,
) -> ChapterView:
    await chapter_of(uow, novel_id, chapter_id)
    chapter = await uow.manuscript.update_chapter(
        chapter_id, expected_version=version, **body.model_dump(exclude_unset=True)
    )
    await uow.commit()
    response.headers["ETag"] = etag(chapter.version)
    return chapter_view(chapter, [])


@router.post(
    "/chapters/{chapter_id}/scenes",
    status_code=201,
    summary="Add a scene at the end of the last chapter",
    responses=problem_responses(401, 403, 404, 409, 422),
)
async def create_scene(
    novel_id: IdPath, chapter_id: IdPath, body: SceneCreate, _: Editor, uow: Uow, response: Response
) -> SceneSummary:
    await chapter_of(uow, novel_id, chapter_id)
    await ensure_idle(
        uow, novel_id, "Wait for the novel's jobs to finish before changing its outline"
    )
    chapters = await uow.manuscript.chapters(novel_id)
    if chapters[-1].id != chapter_id:
        # A scene's ordinal is its place in the novel; making room mid-novel is revision work (M5).
        raise ApiError(
            409,
            "outline.insert_unsupported",
            "A scene can only be added to the last chapter",
            detail="Inserting a scene earlier in the novel arrives with revision.",
        )
    scenes = await uow.manuscript.scenes(novel_id)
    scene = Scene(
        id=new_id(),
        novel_id=novel_id,
        chapter_id=chapter_id,
        ordinal=(scenes[-1].ordinal + 1) if scenes else 1,
        brief=body.brief,
        heat=body.heat,
    )
    await uow.manuscript.add_scene(scene)
    await uow.commit()
    response.headers["Location"] = f"/v1/novels/{novel_id}/scenes/{scene.id}"
    response.headers["ETag"] = etag(scene.version)
    return scene_summary(scene, None)


@router.get("/scenes/{scene_id}", summary="Show a scene", responses=_ERRORS)
async def get_scene(
    novel_id: IdPath,
    scene_id: IdPath,
    _: Viewer,
    uow: Uow,
    response: Response,
    branch_name: BranchName = None,
) -> SceneView:
    scene = await scene_of(uow, novel_id, scene_id)
    branch_id = await branch_id_of(uow, novel_id, branch_name)
    head = await uow.manuscript.head_revision(branch_id, scene_id)
    stale = any(m.scene_id == scene_id for m in await uow.impact.open_marks(novel_id, branch_id))
    response.headers["ETag"] = etag(scene.version)
    return SceneView(
        **scene_summary(scene, head.id if head else None, stale=stale).model_dump(),
        words=len(words(head.text)) if head else 0,
        author=head.author if head else None,
    )


@router.patch("/scenes/{scene_id}", summary="Change a scene's brief or heat", responses=_ERRORS)
async def patch_scene(
    novel_id: IdPath,
    scene_id: IdPath,
    body: ScenePatch,
    _: Editor,
    uow: Uow,
    version: Annotated[int, Depends(if_match)],
    response: Response,
    branch_name: BranchName = None,
) -> SceneSummary:
    await scene_of(uow, novel_id, scene_id)
    scene = await uow.manuscript.update_scene(
        scene_id, expected_version=version, **body.model_dump(exclude_unset=True)
    )
    head = await uow.manuscript.head_revision(
        await branch_id_of(uow, novel_id, branch_name), scene_id
    )
    await uow.commit()
    response.headers["ETag"] = etag(scene.version)
    return scene_summary(scene, head.id if head else None)


@router.get("/scenes/{scene_id}/text", summary="The scene's current prose", responses=_ERRORS)
async def get_text(
    novel_id: IdPath,
    scene_id: IdPath,
    _: Viewer,
    uow: Uow,
    response: Response,
    branch_name: BranchName = None,
) -> RevisionView:
    await scene_of(uow, novel_id, scene_id)
    head = await uow.manuscript.head_revision(
        await branch_id_of(uow, novel_id, branch_name), scene_id
    )
    if head is None:
        raise ApiError(404, "manuscript.no_prose", "This scene has no prose yet")
    response.headers["ETag"] = revision_tag(head.id)
    return RevisionView(**info(head, head.id).model_dump(), text=head.text, language=head.language)


@router.put(
    "/scenes/{scene_id}/text",
    summary="Write the scene's prose as a new revision",
    responses=_ERRORS,
)
async def put_text(
    novel_id: IdPath,
    scene_id: IdPath,
    body: ProseWrite,
    _: Editor,
    uow: Uow,
    base: Annotated[str | None, Depends(if_match_revision)],
    response: Response,
    branch_name: BranchName = None,
) -> RevisionView:
    novel = await load(uow, novel_id)
    await scene_of(uow, novel_id, scene_id)
    branch_id = await branch_id_of(uow, novel_id, branch_name)
    head = await uow.manuscript.head_revision(branch_id, scene_id)
    if (head.id if head else None) != base:
        raise _stale(head)
    revision = SceneRevision(
        id=new_id(),
        scene_id=scene_id,
        branch_id=branch_id,
        parent_id=base,
        text=body.text,
        language=novel.language,
        author=Author.HUMAN,
    )
    try:
        await uow.manuscript.add_revision(revision)
    except StaleRevisionError:  # another writer moved the head between the read and the write
        raise _stale(await uow.manuscript.head_revision(branch_id, scene_id)) from None
    await uow.commit()
    response.headers["ETag"] = revision_tag(revision.id)
    return RevisionView(
        **info(revision, revision.id).model_dump(), text=revision.text, language=revision.language
    )


def _stale(head: SceneRevision | None) -> ApiError:
    current = head.id if head else None
    return ApiError(
        412,
        "manuscript.stale_revision",
        "The scene's prose changed since it was read",
        headers={"ETag": revision_tag(current)},
        current_revision=current,
    )


@router.get(
    "/scenes/{scene_id}/revisions", summary="A scene's revisions, oldest first", responses=_ERRORS
)
async def list_revisions(
    novel_id: IdPath,
    scene_id: IdPath,
    _: Viewer,
    uow: Uow,
    cursor: Cursor = None,
    limit: PageSize = 50,
    branch_name: BranchName = None,
) -> Page[RevisionInfo]:
    await scene_of(uow, novel_id, scene_id)
    branch_id = await branch_id_of(uow, novel_id, branch_name)
    head = await uow.manuscript.head_revision(branch_id, scene_id)
    rows = await uow.manuscript.revisions(branch_id, scene_id, after=cursor, limit=limit + 1)
    return page_of([info(r, head.id if head else None) for r in rows], limit, lambda item: item.id)


async def _revision(uow, novel_id: str, scene_id: str, revision_id: str) -> SceneRevision:
    await scene_of(uow, novel_id, scene_id)
    revision = await uow.manuscript.revision(revision_id)
    if revision is None or revision.scene_id != scene_id:
        raise ApiError(404, "storage.not_found", "Not found")
    return revision


@router.get(
    "/scenes/{scene_id}/revisions/{revision_id}",
    summary="One revision with its prose",
    responses=_ERRORS,
)
async def get_revision(
    novel_id: IdPath,
    scene_id: IdPath,
    revision_id: IdPath,
    _: Viewer,
    uow: Uow,
    branch_name: BranchName = None,
) -> RevisionView:
    revision = await _revision(uow, novel_id, scene_id, revision_id)
    head = await uow.manuscript.head_revision(
        await branch_id_of(uow, novel_id, branch_name), scene_id
    )
    return RevisionView(
        **info(revision, head.id if head else None).model_dump(),
        text=revision.text,
        language=revision.language,
    )


@router.get(
    "/scenes/{scene_id}/revisions/{revision_id}/diff",
    summary="What changed in a revision, by paragraph",
    responses=_ERRORS,
)
async def get_diff(
    novel_id: IdPath,
    scene_id: IdPath,
    revision_id: IdPath,
    _: Viewer,
    uow: Uow,
    against: Annotated[
        str | None,
        Query(
            pattern=UUID_PATTERN,
            description="Another revision of the scene to compare with. Default: its parent.",
        ),
    ] = None,
) -> DiffView:
    revision = await _revision(uow, novel_id, scene_id, revision_id)
    base_id = against or revision.parent_id
    base = await _revision(uow, novel_id, scene_id, base_id) if base_id else None
    result = diff_text(base.text if base else "", revision.text)
    return DiffView(
        before=base.id if base else None,
        after=revision.id,
        unchanged=result.identical,
        words_added=result.words_added,
        words_removed=result.words_removed,
        changes=[
            ChangeView(op=c.op, before=list(c.before), after=list(c.after)) for c in result.changes
        ],
    )
