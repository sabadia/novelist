"""Branches share revisions until they diverge: per-branch passages and chapter summaries."""

import sqlalchemy as sa
from alembic import op

revision = "0012"
down_revision = "0011"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("branches", sa.Column("forked_at", sa.Integer(), nullable=True))
    # A revision shared by two branches is indexed once per branch.
    op.drop_constraint("passages_span", "passages", type_="unique")
    op.create_unique_constraint(
        "passages_span", "passages", ["branch_id", "revision_id", "start_offset", "end_offset"]
    )
    op.create_table(
        "branch_summaries",
        sa.Column(
            "branch_id",
            sa.Uuid(),
            sa.ForeignKey("branches.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column(
            "chapter_id",
            sa.Uuid(),
            sa.ForeignKey("chapters.id", ondelete="CASCADE"),
            nullable=False,
        ),
        sa.Column("summary", sa.Text(), nullable=False),
        sa.PrimaryKeyConstraint("branch_id", "chapter_id"),
    )


def downgrade() -> None:
    op.drop_table("branch_summaries")
    op.drop_constraint("passages_span", "passages", type_="unique")
    op.create_unique_constraint(
        "passages_span", "passages", ["revision_id", "start_offset", "end_offset"]
    )
    op.drop_column("branches", "forked_at")
