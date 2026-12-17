"""Seal secrets with AES-256-GCM so they can be kept in the database.

The key is the operator's ``NOVELIST_SECRET_KEY`` (32 random bytes, as base64 or 64 hex characters).
Each value gets its own random nonce, and the context it belongs to is authenticated with it, so a
sealed key copied onto another row no longer opens. Without the key nothing can be stored, and a
key that changed makes the old values unreadable; neither crashes the server.
"""

from __future__ import annotations

import base64
import binascii
import os
import re

from cryptography.exceptions import InvalidTag
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from pydantic import SecretStr

from novelist.application.ports import SecretStoreNotConfiguredError, SecretUnreadableError

_VERSION = b"\x01"  # the format, so a later change can read what this one wrote
_NONCE_BYTES = 12
_KEY_BYTES = 32
_HEX = re.compile(r"^[0-9a-fA-F]{64}$")


class SecretKeyError(ValueError):
    """``NOVELIST_SECRET_KEY`` is set but is not a usable key. The message never echoes it."""


def parse_secret_key(raw: str) -> bytes:
    """32 bytes from a hex or base64 string."""
    text = raw.strip()
    try:
        key = (
            bytes.fromhex(text)
            if _HEX.match(text)
            else base64.b64decode(text + "=" * (-len(text) % 4), altchars=b"-_", validate=True)
        )
    except (binascii.Error, ValueError):
        key = b""
    if len(key) != _KEY_BYTES:
        raise SecretKeyError(
            "NOVELIST_SECRET_KEY must be 32 random bytes, written as base64 or 64 hex characters "
            "(for example the output of `openssl rand -base64 32`)."
        )
    return key


def provider_context(provider_id: str) -> str:
    """What a provider connection's sealed key is bound to: it opens only for this connection."""
    return f"provider/{provider_id}"


def _aad(context: str) -> bytes:
    return b"novelist/secret/v1/" + context.encode()


class AesGcmSecretBox:
    def __init__(self, key: bytes | None) -> None:
        if key is not None and len(key) != _KEY_BYTES:
            raise SecretKeyError("A secret key is 32 bytes.")
        self._aes = AESGCM(key) if key is not None else None

    @classmethod
    def from_setting(cls, value: SecretStr | None) -> AesGcmSecretBox:
        """A box for ``NOVELIST_SECRET_KEY``, or an unconfigured one if it is not set."""
        raw = value.get_secret_value() if value is not None else ""
        return cls(parse_secret_key(raw) if raw.strip() else None)

    @property
    def configured(self) -> bool:
        return self._aes is not None

    def seal(self, plaintext: str, context: str) -> bytes:
        if self._aes is None:
            raise SecretStoreNotConfiguredError("No NOVELIST_SECRET_KEY is set.")
        nonce = os.urandom(_NONCE_BYTES)
        return _VERSION + nonce + self._aes.encrypt(nonce, plaintext.encode(), _aad(context))

    def open(self, blob: bytes, context: str) -> str:
        if self._aes is None or blob[:1] != _VERSION or len(blob) <= 1 + _NONCE_BYTES:
            raise SecretUnreadableError("The stored secret cannot be opened.")
        nonce, sealed = blob[1 : 1 + _NONCE_BYTES], blob[1 + _NONCE_BYTES :]
        try:
            return self._aes.decrypt(nonce, sealed, _aad(context)).decode()
        except (InvalidTag, UnicodeDecodeError):
            raise SecretUnreadableError("The stored secret cannot be opened.") from None
