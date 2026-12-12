"""Index usage for novel and job budget checks."""

import sqlalchemy as sa
from alembic import op

revision = "0004"
down_revision = "0003"
branch_labels = None
depends_on = None


def upgrade() -> None:
    for table in ("novels", "jobs"):
        op.add_column(table, sa.Column("usd_budget", sa.Numeric(12, 6), nullable=True))
    op.create_index("usage_entries_novel_job", "usage_entries", ["novel_id", "job_id"])


def downgrade() -> None:
    op.drop_index("usage_entries_novel_job", table_name="usage_entries")
    for table in ("jobs", "novels"):
        op.drop_column(table, "usd_budget")
