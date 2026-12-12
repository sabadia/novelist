import pytest

from novelist.config import Settings


def test_defaults_bind_to_loopback() -> None:
    settings = Settings(_env_file=None)
    assert settings.api_host == "127.0.0.1"
    assert settings.api_port == 8000
    assert not hasattr(settings, "data_dir")  # a setting nothing read was removed


def test_environment_overrides_use_prefix(monkeypatch: pytest.MonkeyPatch) -> None:
    monkeypatch.setenv("NOVELIST_API_PORT", "9100")
    monkeypatch.setenv("NOVELIST_DATABASE_URL", "postgresql+asyncpg://u:secret@db/n")
    settings = Settings(_env_file=None)
    assert settings.api_port == 9100
    assert settings.database_url.get_secret_value().endswith("@db/n")


def test_database_url_is_not_printed() -> None:
    settings = Settings(_env_file=None)
    assert "novelist:novelist" not in repr(settings)
    assert "novelist:novelist" not in str(settings)
