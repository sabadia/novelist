"""The pgvector column type, for table definitions only.

Values are written and read through SQL casts (``CAST(CAST(:v AS text) AS vector)``), so no
driver codec and no extra dependency is needed.
"""

from __future__ import annotations

from collections.abc import Sequence

from sqlalchemy.dialects.postgresql.base import ischema_names
from sqlalchemy.types import UserDefinedType


class Vector(UserDefinedType[list[float]]):
    cache_ok = True

    def __init__(self, dimensions: int) -> None:
        self.dimensions = dimensions

    def get_col_spec(self, **_kw: object) -> str:
        return f"vector({self.dimensions})"


# So reflecting a database (Alembic's drift check) recognises the column instead of warning.
ischema_names["vector"] = Vector  # ty: ignore[invalid-assignment]


def to_literal(vector: Sequence[float]) -> str:
    """pgvector's text form, ``[0.1,0.2]``. Rejects values it would refuse or misread."""
    for x in vector:
        if x != x or x in (float("inf"), float("-inf")):
            raise ValueError("an embedding must hold finite numbers")
    return "[" + ",".join(repr(float(x)) for x in vector) + "]"
