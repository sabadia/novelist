"""Idempotency keys, and an index to list a novel's jobs newest first."""

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision = "0008"
down_revision = "0007"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "idempotency_keys",
        sa.Column("principal", sa.Text(), nullable=False),
        sa.Column("key", sa.Text(), nullable=False),
        sa.Column("request_hash", sa.LargeBinary(), nullable=False),
        sa.Column("status_code", sa.Integer(), nullable=True),
        sa.Column("response", postgresql.JSONB(), nullable=True),
        sa.Column(
            "created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False
        ),
        sa.PrimaryKeyConstraint("principal", "key"),
    )
    op.create_index("idempotency_created", "idempotency_keys", ["created_at"])
    op.create_index("jobs_novel_id", "jobs", ["novel_id", sa.text("id DESC")])


def downgrade() -> None:
    op.drop_index("jobs_novel_id", table_name="jobs")
    op.drop_index("idempotency_created", table_name="idempotency_keys")
    op.drop_table("idempotency_keys")
