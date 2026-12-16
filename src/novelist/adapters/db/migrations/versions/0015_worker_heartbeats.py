"""Worker heartbeats: how an API process can tell that a worker is running."""

import sqlalchemy as sa
from alembic import op

revision = "0015"
down_revision = "0014"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "worker_heartbeats",
        sa.Column("id", sa.Text(), primary_key=True),
        sa.Column("version", sa.Text(), nullable=False),
        sa.Column(
            "started_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False
        ),
        sa.Column("beat_at", sa.DateTime(timezone=True), nullable=False),
    )
    op.create_index("worker_heartbeats_beat", "worker_heartbeats", ["beat_at"])


def downgrade() -> None:
    op.drop_index("worker_heartbeats_beat", table_name="worker_heartbeats")
    op.drop_table("worker_heartbeats")
