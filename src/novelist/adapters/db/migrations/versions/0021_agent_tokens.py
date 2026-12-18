"""A token can belong to an outside LLM agent, which may not use the internal agents."""

import sqlalchemy as sa
from alembic import op

revision = "0021"
down_revision = "0020"
branch_labels = None
depends_on = None


def upgrade() -> None:
    op.add_column(
        "api_tokens", sa.Column("agent", sa.Boolean(), server_default=sa.false(), nullable=False)
    )
    op.add_column(
        "pairing_codes",
        sa.Column("agent", sa.Boolean(), server_default=sa.false(), nullable=False),
    )


def downgrade() -> None:
    op.drop_column("pairing_codes", "agent")
    op.drop_column("api_tokens", "agent")
