"""Let a job commit more than one revision of a scene, one per step."""

import sqlalchemy as sa
from alembic import op

revision = "0006"
down_revision = "0005"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column(
        "scene_revisions", sa.Column("step", sa.Integer(), server_default="0", nullable=False)
    )
    op.drop_index("revisions_one_per_job_scene", table_name="scene_revisions")
    op.create_index(
        "revisions_one_per_job_scene",
        "scene_revisions",
        ["job_id", "scene_id", "branch_id", "step"],
        unique=True,
        postgresql_where=sa.text("job_id is not null"),
    )


def downgrade() -> None:
    op.drop_index("revisions_one_per_job_scene", table_name="scene_revisions")
    op.create_index(
        "revisions_one_per_job_scene",
        "scene_revisions",
        ["job_id", "scene_id", "branch_id"],
        unique=True,
        postgresql_where=sa.text("job_id is not null"),
    )
    op.drop_column("scene_revisions", "step")
