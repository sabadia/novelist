"""Repair proposals for stale scenes, held until a person approves them."""

import sqlalchemy as sa
from alembic import op

revision = "0011"
down_revision = "0010"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.create_table(
        "repair_proposals",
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
        sa.Column("base_revision_id", sa.Uuid(), nullable=False),
        sa.Column("text", sa.Text(), nullable=False),
        sa.Column("unresolved", sa.Integer(), server_default="0", nullable=False),
        sa.Column("status", sa.Text(), server_default="proposed", nullable=False),
        sa.Column("job_id", sa.Uuid(), nullable=True),
        sa.Column("published_revision_id", sa.Uuid(), nullable=True),
        sa.Column(
            "created_at", sa.DateTime(timezone=True), server_default=sa.func.now(), nullable=False
        ),
        sa.Column("decided_at", sa.DateTime(timezone=True), nullable=True),
        sa.CheckConstraint(
            "status in ('proposed', 'approved', 'rejected', 'superseded')", name="repairs_status"
        ),
    )
    op.create_index("repairs_novel_scene", "repair_proposals", ["novel_id", "scene_id", "status"])
    op.create_index(
        "repairs_one_open",
        "repair_proposals",
        ["branch_id", "scene_id", "base_revision_id"],
        unique=True,
        postgresql_where=sa.text("status = 'proposed'"),
    )


def downgrade() -> None:
    op.drop_index("repairs_one_open", table_name="repair_proposals")
    op.drop_index("repairs_novel_scene", table_name="repair_proposals")
    op.drop_table("repair_proposals")
