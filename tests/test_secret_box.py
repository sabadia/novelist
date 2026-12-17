"""Sealing provider keys: what is stored is not the key, belongs to one row, and fails closed."""

import base64

import pytest
from pydantic import SecretStr

from novelist.adapters.secret_box import AesGcmSecretBox, SecretKeyError, parse_secret_key
from novelist.application.ports import SecretStoreNotConfiguredError, SecretUnreadableError
from novelist.domain.admin import last_four

KEY = bytes(range(32))
OTHER = bytes(range(1, 33))
SECRET = "sk-live-0123456789abcdef"  # noqa: S105


def test_a_sealed_secret_opens_and_is_not_in_the_blob() -> None:
    box = AesGcmSecretBox(KEY)
    blob = box.seal(SECRET, "provider/1")
    assert SECRET.encode() not in blob and b"live" not in blob
    assert box.open(blob, "provider/1") == SECRET


def test_every_seal_uses_a_new_nonce() -> None:
    box = AesGcmSecretBox(KEY)
    assert box.seal(SECRET, "provider/1") != box.seal(SECRET, "provider/1")


def test_a_sealed_secret_opens_only_for_its_own_row() -> None:
    box = AesGcmSecretBox(KEY)
    blob = box.seal(SECRET, "provider/1")
    with pytest.raises(SecretUnreadableError):
        box.open(blob, "provider/2")


def test_another_key_or_a_changed_blob_does_not_open() -> None:
    blob = AesGcmSecretBox(KEY).seal(SECRET, "provider/1")
    with pytest.raises(SecretUnreadableError):
        AesGcmSecretBox(OTHER).open(blob, "provider/1")
    flipped = blob[:-1] + bytes([blob[-1] ^ 1])
    for bad in (flipped, blob[:5], b"", b"\x02" + blob[1:]):
        with pytest.raises(SecretUnreadableError):
            AesGcmSecretBox(KEY).open(bad, "provider/1")


def test_without_a_key_nothing_is_stored_and_nothing_opens() -> None:
    box = AesGcmSecretBox(None)
    assert not box.configured
    with pytest.raises(SecretStoreNotConfiguredError):
        box.seal(SECRET, "provider/1")
    with pytest.raises(SecretUnreadableError):
        box.open(AesGcmSecretBox(KEY).seal(SECRET, "provider/1"), "provider/1")


@pytest.mark.parametrize(
    "written",
    [
        base64.b64encode(KEY).decode(),
        base64.urlsafe_b64encode(KEY).decode().rstrip("="),
        KEY.hex(),
        f"  {KEY.hex().upper()}\n",
    ],
)
def test_a_key_can_be_written_as_base64_or_hex(written: str) -> None:
    assert parse_secret_key(written) == KEY
    assert AesGcmSecretBox.from_setting(SecretStr(written)).configured


@pytest.mark.parametrize(
    "written", ["short", base64.b64encode(b"x" * 31).decode(), "z" * 64, "%%%"]
)
def test_a_wrong_key_is_refused_without_echoing_it(written: str) -> None:
    with pytest.raises(SecretKeyError) as raised:
        parse_secret_key(written)
    assert written not in str(raised.value) and "32" in str(raised.value)


def test_an_empty_setting_means_no_key() -> None:
    assert not AesGcmSecretBox.from_setting(None).configured
    assert not AesGcmSecretBox.from_setting(SecretStr("  ")).configured


def test_a_short_key_shows_no_hint() -> None:
    assert last_four("sk-live-0123456789abcdef") == "cdef"
    assert last_four("short") is None and last_four("12345678901") is None


def test_a_secret_key_that_is_not_32_bytes_stops_the_app_without_echoing_it() -> None:
    from typing import cast

    from sqlalchemy.ext.asyncio import AsyncEngine

    from novelist.api.app import create_app
    from novelist.config import Settings

    bad = "not-a-key-0123456789"
    with pytest.raises(SecretKeyError) as raised:
        create_app(
            Settings(_env_file=None, secret_key=SecretStr(bad)),
            engine=cast("AsyncEngine", object()),
        )
    assert bad not in str(raised.value)


def test_the_api_kinds_are_the_models_file_kinds() -> None:
    from novelist.adapters.model_registry import Provider
    from novelist.api.routers.admin import ProviderKind

    assert {k.value for k in ProviderKind} == {p.value for p in Provider}
