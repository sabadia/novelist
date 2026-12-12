"""Version counters on the objects a person can edit, so a stale write is refused (ETag, 412)."""

import sqlalchemy as sa
from alembic import op

revision = "0007"
down_revision = "0006"
branch_labels = None
depends_on = None

_TABLES = ("entities", "chapters", "scenes")


def upgrade() -> None:
    for table in _TABLES:
        op.add_column(table, sa.Column("version", sa.Integer(), server_default="1", nullable=False))


def downgrade() -> None:
    for table in reversed(_TABLES):
        op.drop_column(table, "version")
