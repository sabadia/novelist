"""Marks on scenes whose earlier context was changed by an edit."""

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision = "0010"
down_revision = "0009"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "stale_marks",
        sa.Column("id", sa.Uuid(), primary_key=True),
        sa.Column(
            "novel_id", sa.Uuid(), sa.ForeignKey("novels.id", ondelete="CASCADE"), nullable=False
        ),
        sa.Column(
            "branch_id",
            sa.Uuid(),
            sa.ForeignKey("branches.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "scene_id", sa.Uuid(), sa.ForeignKey("scenes.id", ondelete="CASCADE"), nullable=False
        ),
        sa.Column("cause_scene_id", sa.Uuid(), nullable=False),
        sa.Column("cause_revision_id", sa.Uuid(), nullable=False),
        sa.Column("reasons", postgresql.JSONB(), nullable=False),
        sa.Column(
            "created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False
        ),
        sa.Column("cleared_at", sa.DateTime(timezone=True), nullable=True),
        sa.UniqueConstraint("branch_id", "scene_id", "cause_revision_id", name="stale_marks_cause"),
    )
    op.create_index(
        "stale_marks_open",
        "stale_marks",
        ["novel_id", "branch_id", "scene_id"],
        postgresql_where=sa.text("cleared_at is null"),
    )


def downgrade() -> None:
    op.drop_index("stale_marks_open", table_name="stale_marks")
    op.drop_table("stale_marks")
