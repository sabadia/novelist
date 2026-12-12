"""Runtime configuration from ``NOVELIST_*`` environment variables and an optional ``.env``."""

from pathlib import Path

from pydantic import SecretStr
from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    """Process-wide settings shared by the API, the worker and the operator CLI.

    Model-provider credentials are not read here. ``models_file`` names a TOML file of model
    chains whose entries name the environment variable that holds each key, so no key passes
    through this object or the file.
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
    models_file: Path | None = None
    # Where DBOS keeps workflow state. Defaults to the application database.
    dbos_database_url: SecretStr | None = None


def get_settings() -> Settings:
    """Build settings from the current environment."""
    return Settings()


def dbos_url(settings: Settings) -> str:
    """The synchronous URL DBOS connects with (it does not use the asyncpg driver)."""
    explicit = settings.dbos_database_url
    url = (explicit or settings.database_url).get_secret_value()
    return url.replace("postgresql+asyncpg://", "postgresql://", 1)
