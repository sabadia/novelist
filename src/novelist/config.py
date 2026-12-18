"""Runtime configuration from ``NOVELIST_*`` environment variables and an optional ``.env``."""

from pathlib import Path

from pydantic import Field, SecretStr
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

    database_url: SecretStr = Field(
        default=SecretStr("postgresql+asyncpg://novelist:novelist@localhost:5432/novelist"),
        description="The PostgreSQL database, as an asyncpg URL. Used by the API, the worker "
        "and the operator commands.",
    )
    # Loopback by default: exposing the API is an explicit operator decision.
    api_host: str = Field(
        default="127.0.0.1", description="The interface `novelist serve` listens on."
    )
    api_port: int = Field(default=8000, description="The port `novelist serve` listens on.")
    models_file: Path | None = Field(
        default=None,
        description="The TOML file of model tiers. The worker needs it; the API uses it only "
        "to check requested tiers.",
    )
    floor_names_file: Path | None = Field(
        default=None,
        description="A text file of real people's names, one per line, that the safety floor "
        "refuses in explicit novels. Lines starting with # are comments.",
    )
    adult_content: bool = Field(
        default=False,
        description="Whether this server lets people create explicit novels. Off by default. "
        "Even when on, a token needs the owner's consent to see or write one.",
    )
    genre_packs_dir: Path | None = Field(
        default=None,
        description="A directory of private genre packs (for example `erotica_bn.toml`) whose "
        "text is added after the packs shipped with the app. Keep it out of version control.",
    )
    public_url: str | None = Field(
        default=None,
        description="The address this server has on the internet, such as "
        "https://novelist.example.com (HTTPS, or http on this machine). It turns on the OAuth "
        "sign-in that the web connectors of claude.ai and ChatGPT need to reach /mcp. Without it "
        "no sign-in endpoint exists.",
    )
    secret_key: SecretStr | None = Field(
        default=None,
        description="The key that seals provider API keys kept in the database: 32 random bytes as "
        "base64 or 64 hex characters (`openssl rand -base64 32`). Without it no key can be stored "
        "through the admin API. Keep it out of the database and out of version control; if it is "
        "lost or changed the stored keys cannot be read and must be entered again.",
    )
    docs_js_url: str = Field(
        default="https://cdn.jsdelivr.net/npm/@scalar/api-reference@1.88.0",
        description="The script that draws the API reference at /docs: a pinned version from "
        "a CDN. Point it at a copy you serve yourself if the server or the reader's browser "
        "has no internet access.",
    )
    rate_limit_per_minute: int = Field(
        default=600,
        ge=0,
        description="Requests one caller (a token, or an address without one) may make per minute; "
        "0 turns the limit off. `/healthz` and `/readyz` are not counted.",
    )
    auth_failures_per_minute: int = Field(
        default=30,
        ge=0,
        description="Failed sign-ins (401) one client address may make per minute before all its "
        "requests are refused for the rest of that minute; 0 turns it off.",
    )
    app_dir: str | None = Field(
        default=None,
        description="A directory holding the built web app (with an `index.html`). When set and "
        "present, the API serves the app at `/`, with the API at `/v1`. The container image sets "
        "it to `/srv/app`; set it to an empty value to turn the app off.",
    )
    cors_origins: str = Field(
        default="",
        description="Browser origins allowed to call the API from another address, comma-separated "
        "(for example `https://app.example,http://localhost:5000`). Empty (the default) sends no "
        "CORS headers: a browser app served by the API itself needs none. `*` allows every origin; "
        "the API uses bearer tokens, not cookies, but prefer a list.",
    )
    dbos_database_url: SecretStr | None = Field(
        default=None,
        description="Where DBOS keeps workflow state, as a PostgreSQL URL. Default: the "
        "application database.",
    )


def cors_origin_list(settings: Settings) -> list[str]:
    """The origins in ``cors_origins``, trimmed, without empties or a trailing slash."""
    return [o.strip().rstrip("/") for o in settings.cors_origins.split(",") if o.strip()]


def get_settings() -> Settings:
    """Build settings from the current environment."""
    return Settings()


def dbos_url(settings: Settings) -> str:
    """The synchronous URL DBOS connects with (it does not use the asyncpg driver)."""
    explicit = settings.dbos_database_url
    url = (explicit or settings.database_url).get_secret_value()
    return url.replace("postgresql+asyncpg://", "postgresql://", 1)
