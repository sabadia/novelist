"""Searching canon: filters, the as-of rule, literal wildcards, Bangla text and paging."""

import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.domain.canon import Asserted, AssertionKind, AssertionStatus, Origin
from tests.integration.test_database import assertion, seed

pytestmark = pytest.mark.integration


async def store(sessions, items):
    novel_id, branch_id, _ = await seed(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.canon.append(novel_id, branch_id, [Asserted(assertion=i) for i in items])
        await uow.commit()
    return novel_id, branch_id


async def find(sessions, ids, **kw):
    novel_id, branch_id = ids
    async with SqlUnitOfWork(sessions) as uow:
        return await uow.canon.search(novel_id, branch_id, **kw)


async def test_text_matches_the_predicate_or_the_value_case_insensitively(sessions) -> None:
    ids = await store(
        sessions,
        [
            assertion(predicate="injury", object_value="right_hand:lost"),
            assertion(predicate="located_at", object_value="the Lighthouse"),
            assertion(predicate="knows", object_value="who wrote it"),
        ],
    )
    assert [a.predicate for a in await find(sessions, ids, text="LIGHT")] == ["located_at"]
    assert [a.predicate for a in await find(sessions, ids, text="injur")] == ["injury"]
    assert await find(sessions, ids, text="nothing like this") == []


async def test_wildcard_characters_in_the_text_are_literal(sessions) -> None:
    ids = await store(
        sessions,
        [
            assertion(predicate="a", object_value="100% certain"),
            assertion(predicate="b", object_value="1000 certain"),
            assertion(predicate="c", object_value="snake_case"),
            assertion(predicate="d", object_value="snakeXcase"),
        ],
    )
    assert [a.predicate for a in await find(sessions, ids, text="100%")] == ["a"]
    assert [a.predicate for a in await find(sessions, ids, text="snake_")] == ["c"]


async def test_bangla_text_is_found(sessions) -> None:
    ids = await store(
        sessions,
        [
            assertion(predicate="injury", object_value="ডান হাত হারানো"),
            assertion(predicate="knows", object_value="other"),
        ],
    )
    assert [a.predicate for a in await find(sessions, ids, text="ডান হাত")] == ["injury"]


async def test_filters_combine_and_each_narrows(sessions) -> None:
    mara = "11111111-1111-1111-1111-111111111111"
    ids = await store(
        sessions,
        [
            assertion(subject=mara, predicate="injury", kind=AssertionKind.RULE),
            assertion(subject=mara, predicate="knows", kind=AssertionKind.FACT),
            assertion(predicate="injury", kind=AssertionKind.RULE),
            assertion(subject=mara, predicate="plant", kind=AssertionKind.FORESHADOW),
        ],
    )
    assert len(await find(sessions, ids, subject=mara)) == 3
    assert len(await find(sessions, ids, predicate="injury")) == 2
    assert len(await find(sessions, ids, kind=AssertionKind.FORESHADOW)) == 1
    both = await find(sessions, ids, subject=mara, kind=AssertionKind.RULE)
    assert [a.predicate for a in both] == ["injury"]
    assert len(await find(sessions, ids, status=AssertionStatus.ACTIVE)) == 4
    assert await find(sessions, ids, status=AssertionStatus.STALE) == []
    assert (
        len(await find(sessions, ids, origin=Origin.AUTHOR))
        + len(await find(sessions, ids, origin=Origin.EXTRACTED))
        == 4
    )


async def test_as_of_keeps_only_what_holds_at_that_scene(sessions) -> None:
    ids = await store(
        sessions,
        [
            assertion(predicate="early", valid_from=0, valid_to=3),
            assertion(predicate="open", valid_from=2, valid_to=None),
            assertion(predicate="late", valid_from=5),
        ],
    )
    assert [a.predicate for a in await find(sessions, ids, as_of=1)] == ["early"]
    assert [a.predicate for a in await find(sessions, ids, as_of=2)] == ["early", "open"]
    assert [a.predicate for a in await find(sessions, ids, as_of=3)] == ["open"]  # valid_to is open
    assert [a.predicate for a in await find(sessions, ids, as_of=9)] == ["open", "late"]


async def test_results_page_by_log_position(sessions) -> None:
    ids = await store(sessions, [assertion(predicate=f"p{n}") for n in range(5)])
    first = await find(sessions, ids, limit=2)
    second = await find(sessions, ids, after_seq=first[-1].seq, limit=2)
    third = await find(sessions, ids, after_seq=second[-1].seq, limit=2)
    assert [a.predicate for a in first + second + third] == ["p0", "p1", "p2", "p3", "p4"]
    assert len(third) == 1


async def test_another_novel_or_branch_is_never_searched(sessions) -> None:
    ids = await store(sessions, [assertion(predicate="mine")])
    other = await store(sessions, [assertion(predicate="theirs")])
    assert [a.predicate for a in await find(sessions, ids)] == ["mine"]
    assert [a.predicate for a in await find(sessions, other)] == ["theirs"]
    assert await find(sessions, (ids[0], other[1])) == []
