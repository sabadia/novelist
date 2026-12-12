"""Job leases and status check, the story bible columns, scene briefs and revision job ids."""

import sqlalchemy as sa
from alembic import op
from sqlalchemy.dialects import postgresql

revision = "0005"
down_revision = "0004"
branch_labels = None
depends_on = None

STATUSES = (
    "'queued', 'running', 'waiting_for_approval', 'paused_for_budget', "
    "'succeeded', 'failed', 'cancelled'"
)


def upgrade() -> None:
    op.add_column("jobs", sa.Column("workflow_id", sa.Text(), nullable=True))
    op.add_column("jobs", sa.Column("error_code", sa.Text(), nullable=True))
    op.add_column("jobs", sa.Column("lease_owner", sa.Text(), nullable=True))
    op.add_column(
        "jobs", sa.Column("lease_fence", sa.BigInteger(), server_default="0", nullable=False)
    )
    op.add_column("jobs", sa.Column("lease_expires_at", sa.DateTime(timezone=True), nullable=True))
    op.create_check_constraint("jobs_status", "jobs", f"status in ({STATUSES})")
    op.add_column("novels", sa.Column("style_guide", sa.Text(), server_default="", nullable=False))
    for column in ("world_rules", "arcs"):
        op.add_column(
            "novels",
            sa.Column(column, postgresql.ARRAY(sa.Text()), server_default="{}", nullable=False),
        )
    op.add_column("scenes", sa.Column("brief", sa.Text(), server_default="", nullable=False))
    op.add_column("scene_revisions", sa.Column("job_id", sa.Uuid(as_uuid=False), nullable=True))
    op.create_index(
        "revisions_one_per_job_scene",
        "scene_revisions",
        ["job_id", "scene_id", "branch_id"],
        unique=True,
        postgresql_where=sa.text("job_id is not null"),
    )


def downgrade() -> None:
    op.drop_index("revisions_one_per_job_scene", table_name="scene_revisions")
    op.drop_column("scene_revisions", "job_id")
    op.drop_column("scenes", "brief")
    for column in ("arcs", "world_rules", "style_guide"):
        op.drop_column("novels", column)
    op.drop_constraint("jobs_status", "jobs", type_="check")
    for column in ("lease_expires_at", "lease_fence", "lease_owner", "error_code", "workflow_id"):
        op.drop_column("jobs", column)
