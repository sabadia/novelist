"""Provider connections, the audit trail and the configuration version."""

from __future__ import annotations

from collections.abc import Sequence
from typing import Any

from sqlalchemy import delete, func, select, update
from sqlalchemy.dialects.postgresql import insert as pg_insert
from sqlalchemy.exc import IntegrityError
from sqlalchemy.ext.asyncio import AsyncSession

from novelist.adapters.db.models import (
    AdminAuditRow,
    ConfigDocumentRow,
    ConfigStateRow,
    ProviderConnectionRow,
)
from novelist.application.ports import (
    NotFoundError,
    ProviderNameTakenError,
    StaleVersionError,
)
from novelist.domain.admin import AuditEntry, ProviderRecord
from novelist.domain.ids import new_id


def _record(row: ProviderConnectionRow) -> ProviderRecord:
    return ProviderRecord(
        id=row.id,
        name=row.name,
        provider=row.provider,
        base_url=row.base_url,
        key_blob=row.key_blob,
        key_last4=row.key_last4,
        version=row.version,
        created_at=row.created_at,
        updated_at=row.updated_at,
    )


class SqlProviders:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def all(self) -> list[ProviderRecord]:
        rows = await self._s.scalars(
            select(ProviderConnectionRow).order_by(ProviderConnectionRow.id)
        )
        return [_record(r) for r in rows]

    async def get(self, provider_id: str) -> ProviderRecord | None:
        row = await self._s.get(ProviderConnectionRow, provider_id)
        return _record(row) if row is not None else None

    async def create(
        self,
        *,
        name: str,
        provider: str,
        base_url: str | None,
        key_blob: bytes | None,
        key_last4: str | None,
        created_by: str | None,
    ) -> ProviderRecord:
        row = ProviderConnectionRow(
            id=new_id(),
            name=name,
            provider=provider,
            base_url=base_url,
            key_blob=key_blob,
            key_last4=key_last4,
            created_by=created_by,
        )
        self._s.add(row)
        try:
            await self._s.flush()
        except IntegrityError:
            raise ProviderNameTakenError("A connection with this name already exists.") from None
        await self._s.refresh(row)
        return _record(row)

    async def update(
        self, provider_id: str, *, version: int, name: str | None, base_url: str | None
    ) -> ProviderRecord:
        values: dict[str, object] = {}
        if name is not None:
            values["name"] = name
        if base_url is not None:
            values["base_url"] = base_url
        try:
            row = (
                await self._s.execute(
                    update(ProviderConnectionRow)
                    .where(
                        ProviderConnectionRow.id == provider_id,
                        ProviderConnectionRow.version == version,
                    )
                    .values(
                        **values, version=ProviderConnectionRow.version + 1, updated_at=func.now()
                    )
                    .returning(ProviderConnectionRow)
                )
            ).scalar_one_or_none()
        except IntegrityError:
            raise ProviderNameTakenError("A connection with this name already exists.") from None
        if row is not None:
            return _record(row)
        current = await self._s.scalar(
            select(ProviderConnectionRow.version).where(ProviderConnectionRow.id == provider_id)
        )
        if current is None:
            raise NotFoundError(f"provider {provider_id} not found")
        raise StaleVersionError(current)

    async def set_key(
        self, provider_id: str, *, blob: bytes | None, last4: str | None
    ) -> ProviderRecord:
        row = (
            await self._s.execute(
                update(ProviderConnectionRow)
                .where(ProviderConnectionRow.id == provider_id)
                .values(
                    key_blob=blob,
                    key_last4=last4,
                    version=ProviderConnectionRow.version + 1,
                    updated_at=func.now(),
                )
                .returning(ProviderConnectionRow)
            )
        ).scalar_one_or_none()
        if row is None:
            raise NotFoundError(f"provider {provider_id} not found")
        return _record(row)

    async def delete(self, provider_id: str) -> None:
        gone = (
            await self._s.execute(
                delete(ProviderConnectionRow)
                .where(ProviderConnectionRow.id == provider_id)
                .returning(ProviderConnectionRow.id)
            )
        ).first()
        if gone is None:
            raise NotFoundError(f"provider {provider_id} not found")


class SqlAudit:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def record(
        self,
        *,
        token_id: str | None,
        token_name: str,
        action: str,
        target_kind: str,
        target_id: str | None,
        fields: Sequence[str] = (),
    ) -> None:
        self._s.add(
            AdminAuditRow(
                id=new_id(),
                token_id=token_id,
                token_name=token_name,
                action=action,
                target_kind=target_kind,
                target_id=target_id,
                fields=list(fields),
            )
        )
        await self._s.flush()

    async def page(self, *, before: str | None = None, limit: int = 50) -> list[AuditEntry]:
        query = select(AdminAuditRow).order_by(AdminAuditRow.id.desc()).limit(limit)
        if before is not None:
            query = query.where(AdminAuditRow.id < before)
        return [
            AuditEntry(
                id=r.id,
                at=r.at,
                token_id=r.token_id,
                token_name=r.token_name,
                action=r.action,
                target_kind=r.target_kind,
                target_id=r.target_id,
                fields=tuple(r.fields),
            )
            for r in await self._s.scalars(query)
        ]


class SqlConfigState:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def version(self) -> int:
        return (
            await self._s.scalar(select(ConfigStateRow.version).where(ConfigStateRow.id == 1)) or 1
        )

    async def bump(self) -> int:
        statement = pg_insert(ConfigStateRow).values(id=1, version=2)
        statement = statement.on_conflict_do_update(
            index_elements=[ConfigStateRow.id],
            set_={"version": ConfigStateRow.version + 1},
        ).returning(ConfigStateRow.version)
        return (await self._s.execute(statement)).scalar_one()


class SqlConfigDocuments:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def get(self, name: str) -> tuple[dict[str, Any], int] | None:
        row = await self._s.get(ConfigDocumentRow, name)
        return (row.body, row.version) if row is not None else None

    async def put(self, name: str, body: dict[str, Any], *, version: int) -> int:
        if version == 0:
            statement = pg_insert(ConfigDocumentRow).values(name=name, body=body, version=1)
            statement = statement.on_conflict_do_nothing(index_elements=[ConfigDocumentRow.name])
            inserted = (
                await self._s.execute(statement.returning(ConfigDocumentRow.version))
            ).scalar_one_or_none()
            if inserted is not None:
                return inserted
        else:
            updated = (
                await self._s.execute(
                    update(ConfigDocumentRow)
                    .where(ConfigDocumentRow.name == name, ConfigDocumentRow.version == version)
                    .values(body=body, version=ConfigDocumentRow.version + 1, updated_at=func.now())
                    .returning(ConfigDocumentRow.version)
                )
            ).scalar_one_or_none()
            if updated is not None:
                return updated
        current = await self._s.scalar(
            select(ConfigDocumentRow.version).where(ConfigDocumentRow.name == name)
        )
        raise StaleVersionError(current or 0)

    async def delete(self, name: str) -> bool:
        gone = (
            await self._s.execute(
                delete(ConfigDocumentRow)
                .where(ConfigDocumentRow.name == name)
                .returning(ConfigDocumentRow.name)
            )
        ).first()
        return gone is not None
