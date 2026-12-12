import datetime as dt

import pytest

from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.application.ports import NotFoundError
from novelist.domain.auth import Role, TokenRecord, digest, new_token
from novelist.domain.ids import new_id
from tests.integration.test_database import seed

pytestmark = pytest.mark.integration


async def store(sessions, **kw) -> tuple[str, str]:
    token, token_digest = new_token()
    record = TokenRecord(
        id=new_id(), name=kw.pop("name", "t"), role=kw.pop("role", Role.EDITOR), **kw
    )
    async with SqlUnitOfWork(sessions) as uow:
        await uow.tokens.create(record, token_digest)
        await uow.commit()
    return token, record.id


async def test_a_token_is_found_by_its_digest_and_never_by_the_token_itself(sessions) -> None:
    token, token_id = await store(sessions, name="flutter app")
    async with SqlUnitOfWork(sessions) as uow:
        found = await uow.tokens.find(digest(token))
        assert found is not None and found.id == token_id and found.name == "flutter app"
        assert await uow.tokens.find(digest(token + "x")) is None
    async with sessions() as session:
        from sqlalchemy import text

        stored = (await session.execute(text("select digest from api_tokens"))).scalars().all()
    assert token.encode() not in stored and all(len(d) == 32 for d in stored)


async def test_grants_are_stored_changed_and_removed(sessions) -> None:
    novel_id, _, _ = await seed(sessions)
    token, token_id = await store(sessions, grants={novel_id: Role.VIEWER})
    async with SqlUnitOfWork(sessions) as uow:
        got = await uow.tokens.get(token_id)
        assert got is not None and got.grants == {novel_id: Role.VIEWER}
        await uow.tokens.grant(token_id, novel_id, Role.EDITOR)  # a second grant replaces
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        found = await uow.tokens.find(digest(token))
        assert found is not None and found.grants == {novel_id: Role.EDITOR}
        await uow.tokens.ungrant(token_id, novel_id)
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        got = await uow.tokens.get(token_id)
        assert got is not None and got.grants == {}


async def test_revoking_marks_the_token_and_keeps_its_record(sessions) -> None:
    token, token_id = await store(sessions)
    async with SqlUnitOfWork(sessions) as uow:
        await uow.tokens.revoke(token_id)
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        found = await uow.tokens.find(digest(token))
        assert found is not None and found.revoked and not found.usable(dt.datetime.now(dt.UTC))
        with pytest.raises(NotFoundError):
            await uow.tokens.revoke(new_id())


async def test_tokens_page_by_id_and_carry_their_expiry(sessions) -> None:
    soon = dt.datetime.now(dt.UTC) + dt.timedelta(days=1)
    ids = [(await store(sessions, name=f"t{n}", expires_at=soon))[1] for n in range(5)]
    async with SqlUnitOfWork(sessions) as uow:
        first = await uow.tokens.page(limit=3)
        rest = await uow.tokens.page(after=first[-1].id, limit=3)
    assert [t.id for t in first + rest] == sorted(ids) and len(rest) == 2
    assert all(t.expires_at is not None and t.expires_at > dt.datetime.now(dt.UTC) for t in first)


async def test_deleting_a_novel_removes_the_grants_to_it(sessions) -> None:
    novel_id, _, _ = await seed(sessions)
    _, token_id = await store(sessions, grants={novel_id: Role.EDITOR})
    async with SqlUnitOfWork(sessions) as uow:
        await uow.manuscript.delete_novel(novel_id)
        await uow.commit()
    async with SqlUnitOfWork(sessions) as uow:
        got = await uow.tokens.get(token_id)
        assert got is not None and got.grants == {}
