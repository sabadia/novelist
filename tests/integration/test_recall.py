"""Recall against a real PostgreSQL: English and Bangla, current revisions only, no future."""

from __future__ import annotations

import pytest
from sqlalchemy import text
from sqlalchemy.ext.asyncio import AsyncEngine, AsyncSession, async_sessionmaker

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.domain.ids import new_id
from novelist.domain.manuscript import Chapter, Language, Novel, Scene, SceneRevision
from novelist.memory.indexing import passages_for_revision
from novelist.memory.retrieval import RecallRequest, Retriever, query_terms

pytestmark = pytest.mark.integration


class World:
    def __init__(self, sessions: async_sessionmaker[AsyncSession], language: Language) -> None:
        self.sessions, self.language = sessions, language
        self.novel_id = new_id()
        self.branch_id = ""
        self.chapter_id = new_id()
        self.scenes: dict[int, str] = {}

    async def create(self) -> None:
        async with SqlUnitOfWork(self.sessions) as uow:
            branch = await uow.manuscript.create_novel(
                Novel(id=self.novel_id, title="T", language=self.language)
            )
            self.branch_id = branch.id
            await uow.manuscript.add_chapter(
                Chapter(id=self.chapter_id, novel_id=self.novel_id, ordinal=0)
            )
            await uow.commit()

    async def write(self, ordinal: int, body: str, parent: str | None = None) -> str:
        """Write (or revise) a scene and index it. Returns the revision id."""
        async with SqlUnitOfWork(self.sessions) as uow:
            if ordinal not in self.scenes:
                scene = Scene(
                    id=new_id(), novel_id=self.novel_id, chapter_id=self.chapter_id, ordinal=ordinal
                )
                await uow.manuscript.add_scene(scene)
                self.scenes[ordinal] = scene.id
            revision = SceneRevision(
                id=new_id(), scene_id=self.scenes[ordinal], branch_id=self.branch_id,
                parent_id=parent, text=body, language=self.language,
            )  # fmt: skip
            await uow.manuscript.add_revision(revision)
            await uow.passages.index(
                passages_for_revision(revision, novel_id=self.novel_id, scene_ordinal=ordinal)
            )
            await uow.commit()
        return revision.id

    async def search(self, channel: str, terms: list[str], before: int = 99) -> list[str]:
        async with SqlUnitOfWork(self.sessions) as uow:
            store = uow.passages
            fn = {
                "entities": store.by_entity_names,
                "fulltext": store.by_fulltext,
                "similar": store.by_similar_words,
            }[channel]
            found = await fn(self.novel_id, self.branch_id, terms, before_ordinal=before, limit=10)
        return [p.text for p in found]


async def english(sessions: async_sessionmaker[AsyncSession]) -> World:
    world = World(sessions, "en")
    await world.create()
    await world.write(0, "The signal bell hung over the harbour, green with salt.")
    await world.write(1, "Mara counted the strokes of the bell at dusk and said nothing.")
    await world.write(2, "Pell mended nets all afternoon; the tide came in slowly.")
    await world.write(5, "Years later the bell cracked in the winter frost.")
    return world


async def bangla(sessions: async_sessionmaker[AsyncSession]) -> World:
    world = World(sessions, "bn")
    await world.create()
    await world.write(0, "বন্দরের ওপরে ঘণ্টাঘরটা নোনা হাওয়ায় সবুজ হয়ে গিয়েছিল।")
    await world.write(1, "মারা সন্ধ্যায় ঘণ্টাঘরে উঠে প্রতিটি ঘণ্টা গুনল, কিছু বলল না।")
    await world.write(2, "পেল সারা বিকেল জাল সেলাই করল; জোয়ার ধীরে ধীরে এল।")
    return world


async def test_there_is_still_no_bengali_search_configuration(engine: AsyncEngine) -> None:
    """If PostgreSQL ever ships one, revisit ADR 0004 (``simple`` plus trigrams)."""
    async with engine.connect() as conn:
        names = (await conn.execute(text("select cfgname from pg_ts_config"))).scalars().all()
    assert "simple" in names
    assert not any("beng" in n or n == "bn" for n in names)


async def test_english_fulltext_finds_shared_words(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    world = await english(sessions)
    found = await world.search("fulltext", query_terms("the bell at dusk"))
    assert found[0].startswith("Mara counted the strokes"), "most matching terms rank first"
    assert not any("nets" in f for f in found), "the stop word 'the' does not drag in noise"


async def test_recall_never_shows_scenes_at_or_after_the_one_being_written(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    world = await english(sessions)
    assert any("cracked" in f for f in await world.search("fulltext", ["bell"], before=99))
    before_scene_5 = await world.search("fulltext", ["bell"], before=5)
    assert before_scene_5 and not any("cracked" in f for f in before_scene_5)
    assert await world.search("fulltext", ["bell"], before=0) == []


async def test_only_the_current_revision_of_a_scene_is_searchable(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    world = await english(sessions)
    first = (await world.search("fulltext", ["lighthouse"])) == []
    assert first
    old = await world.write(3, "The lighthouse keeper slept badly.")
    assert await world.search("fulltext", ["lighthouse"])
    await world.write(3, "The keeper slept badly in the end.", parent=old)
    assert await world.search("fulltext", ["lighthouse"]) == []
    assert await world.search("fulltext", ["keeper"])


async def test_entity_mentions_rank_by_how_many_names_appear(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    world = await english(sessions)
    await world.write(3, "Mara and Pell argued about the bell until night.")
    found = await world.search("entities", ["Mara", "Pell"])
    assert found[0].startswith("Mara and Pell"), "two names beat one"
    assert len(found) == 3
    assert await world.search("entities", ["nobody"]) == []


async def test_entity_names_with_wildcards_are_matched_literally(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    world = await english(sessions)
    assert await world.search("entities", ["%"]) == []
    assert await world.search("entities", ["_ell"]) == []


async def test_bangla_inflection_is_missed_by_fulltext_but_found_by_similar_words(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    world = await bangla(sessions)
    assert await world.search("fulltext", ["ঘণ্টাঘর"]) == [], "no stemmer for Bangla"
    near = await world.search("similar", ["ঘণ্টাঘর"])
    assert len(near) == 2 and all("ঘণ্টাঘর" in n for n in near)
    exact = await world.search("fulltext", ["ঘণ্টাঘরে"])
    assert len(exact) == 1 and exact[0].startswith("মারা")


async def test_bangla_entity_names_are_found(sessions: async_sessionmaker[AsyncSession]) -> None:
    world = await bangla(sessions)
    assert [t.split()[0] for t in await world.search("entities", ["মারা"])] == ["মারা"]


async def test_unrelated_words_are_not_similar(sessions: async_sessionmaker[AsyncSession]) -> None:
    world = await bangla(sessions)
    assert await world.search("similar", ["সমুদ্রসৈকত"]) == []


async def test_the_retriever_recalls_across_channels_in_both_languages(
    sessions: async_sessionmaker[AsyncSession],
) -> None:
    for build, plan, names, expect in (
        (english, "Mara waits for the bell at dusk", ["Mara"], "Mara counted"),
        (bangla, "মারা ঘণ্টাঘর", ["মারা"], "মারা সন্ধ্যায়"),
    ):
        world = await build(sessions)
        async with SqlUnitOfWork(sessions) as uow:
            found = await Retriever(uow.passages).recall(
                RecallRequest(
                    world.novel_id, world.branch_id, plan, before_ordinal=3, entity_names=names
                )
            )
        assert found[0].passage.text.startswith(expect)
        assert found[0].channels, "every result says which channels found it"
        assert all(r.passage.scene_ordinal < 3 for r in found)
        assert found[0].passage.revision_id, "each result links back to its revision"
