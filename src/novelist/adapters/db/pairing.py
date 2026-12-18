"""Pairing codes: stored by digest, redeemed once and only while fresh."""

from __future__ import annotations

import datetime as dt

from sqlalchemy import delete, update
from sqlalchemy.ext.asyncio import AsyncSession

from novelist.adapters.db.models import PairingCodeRow
from novelist.domain.auth import Role
from novelist.domain.ids import new_id
from novelist.domain.pairing import PairingSpec


class SqlPairing:
    def __init__(self, session: AsyncSession) -> None:
        self._s = session

    async def create(
        self,
        digest: bytes,
        spec: PairingSpec,
        *,
        created_by: str,
        expires_at: dt.datetime,
        now: dt.datetime,
    ) -> str:
        """Store a code and forget the ones that expired more than a day ago."""
        await self._s.execute(
            delete(PairingCodeRow).where(PairingCodeRow.expires_at < now - dt.timedelta(days=1))
        )
        code_id = new_id()
        self._s.add(
            PairingCodeRow(
                id=code_id,
                digest=digest,
                name=spec.name,
                role=spec.role.value,
                token_days=spec.expires_in_days,
                grants={n: r.value for n, r in spec.grants.items()},
                adult_content=spec.adult_content,
                agent=spec.agent,
                created_by=created_by,
                expires_at=expires_at,
            )
        )
        await self._s.flush()
        return code_id

    async def redeem(self, digest: bytes, *, now: dt.datetime) -> PairingSpec | None:
        """Mark a fresh, unused code used and return what it stands for; ``None`` for any other.

        One statement does the check and the marking, so two requests with the same code cannot
        both succeed.
        """
        row = (
            await self._s.execute(
                update(PairingCodeRow)
                .where(
                    PairingCodeRow.digest == digest,
                    PairingCodeRow.used_at.is_(None),
                    PairingCodeRow.expires_at > now,
                )
                .values(used_at=now)
                .returning(
                    PairingCodeRow.name,
                    PairingCodeRow.role,
                    PairingCodeRow.token_days,
                    PairingCodeRow.grants,
                    PairingCodeRow.adult_content,
                    PairingCodeRow.agent,
                )
            )
        ).first()
        if row is None:
            return None
        name, role, days, grants, adult, agent = row
        return PairingSpec(
            name=name,
            role=Role(role),
            expires_in_days=days,
            grants={n: Role(r) for n, r in grants.items()},
            adult_content=adult,
            agent=agent,
        )
