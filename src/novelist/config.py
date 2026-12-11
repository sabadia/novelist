"""Runtime configuration from ``NOVELIST_*`` environment variables and an optional ``.env``."""

from pathlib import Path

from pydantic import SecretStr
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Process-wide settings shared by the API, the worker and the operator CLI.

    Model-provider credentials are not read here: each provider SDK reads its own
    standard environment variables, so keys never pass through this object.
    """

    model_config = SettingsConfigDict(
        env_prefix="NOVELIST_",
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    database_url: SecretStr = SecretStr(
        "postgresql+asyncpg://novelist:novelist@localhost:5432/novelist"
    )
    # Loopback by default: exposing the API is an explicit operator decision.
    api_host: str = "127.0.0.1"
    api_port: int = 8000
    data_dir: Path = Path("data")


def get_settings() -> Settings:
    """Build settings from the current environment."""
    return Settings()
