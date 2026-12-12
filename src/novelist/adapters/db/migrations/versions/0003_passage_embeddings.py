"""passage embeddings

Revision ID: 0003
Revises: 0002
"""

from collections.abc import Sequence

import sqlalchemy as sa
from alembic import op

from novelist.adapters.db.vector import Vector

revision: str = "0003"
down_revision: str | None = "0002"
branch_labels: str | Sequence[str] | None = None
depends_on: str | Sequence[str] | None = None

DIMENSIONS = 1024  # frozen here: a migration must not change if the app's constant does


def upgrade() -> None:
    op.add_column("passages", sa.Column("embedding", Vector(DIMENSIONS), nullable=True))
    op.add_column("passages", sa.Column("embedding_model", sa.Text(), nullable=True))
    op.create_check_constraint(
        "passages_embedding_model",
        "passages",
        "(embedding IS NULL) = (embedding_model IS NULL)",
    )


def downgrade() -> None:
    op.drop_constraint("passages_embedding_model", "passages", type_="check")
    op.drop_column("passages", "embedding_model")
    op.drop_column("passages", "embedding")
