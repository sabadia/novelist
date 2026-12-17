"""When the owner let a token see and write explicit novels; a pairing code can carry it."""

import sqlalchemy as sa
from alembic import op

revision = "0018"
down_revision = "0017"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column(
        "api_tokens", sa.Column("adult_content_at", sa.DateTime(timezone=True), nullable=True)
    )
    op.add_column(
        "pairing_codes",
        sa.Column("adult_content", sa.Boolean(), server_default=sa.false(), nullable=False),
    )


def downgrade() -> None:
    op.drop_column("pairing_codes", "adult_content")
    op.drop_column("api_tokens", "adult_content_at")
