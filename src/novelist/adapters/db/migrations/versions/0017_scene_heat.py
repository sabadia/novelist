"""How much of a scene is shown on the page: a planned heat level from 0 to 4, or none."""

import sqlalchemy as sa
from alembic import op

revision = "0017"
down_revision = "0016"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column("scenes", sa.Column("heat", sa.Integer(), nullable=True))
    op.create_check_constraint("scenes_heat", "scenes", "heat is null or heat between 0 and 4")


def downgrade() -> None:
    op.drop_constraint("scenes_heat", "scenes", type_="check")
    op.drop_column("scenes", "heat")
