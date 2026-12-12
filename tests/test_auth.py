import datetime as dt

import pytest

from novelist.domain.auth import (
    Principal,
    Role,
    TokenRecord,
    allows,
    digest,
    looks_like_a_token,
    lower,
    new_token,
)

NOW = dt.datetime(2026, 12, 12, 12, tzinfo=dt.UTC)


def test_a_new_token_is_unique_and_only_its_digest_identifies_it() -> None:
    first, first_digest = new_token()
    second, _ = new_token()
    assert first != second and first.startswith("nvl_") and looks_like_a_token(first)
    assert digest(first) == first_digest and first not in first_digest.hex()
    assert len(first_digest) == 32


@pytest.mark.parametrize("value", ["", "nvl_", "abc", "nvl_" + "x" * 200, "nvl_ü" + "x" * 30])
def test_a_malformed_token_is_refused_by_shape(value: str) -> None:
    assert not looks_like_a_token(value)


def test_roles_are_ordered_viewer_editor_owner() -> None:
    assert allows(Role.OWNER, Role.EDITOR) and allows(Role.EDITOR, Role.EDITOR)
    assert not allows(Role.VIEWER, Role.EDITOR) and not allows(Role.EDITOR, Role.OWNER)
    assert lower(Role.OWNER, Role.VIEWER) is Role.VIEWER


def test_an_owner_reaches_every_novel_as_owner() -> None:
    owner = Principal("t", "root", Role.OWNER)
    assert owner.role_on("any-novel") is Role.OWNER and owner.can(Role.OWNER, "any-novel")


def test_an_editor_reaches_only_granted_novels_and_never_above_its_own_role() -> None:
    editor = Principal("t", "e", Role.EDITOR, {"n1": Role.OWNER, "n2": Role.VIEWER})
    assert editor.role_on("n1") is Role.EDITOR  # a grant cannot lift a token above its role
    assert editor.role_on("n2") is Role.VIEWER  # and a lower grant lowers it
    assert editor.role_on("n3") is None  # an ungranted novel is not visible at all
    assert editor.can(Role.EDITOR, "n1") and not editor.can(Role.EDITOR, "n2")
    assert not editor.can(Role.VIEWER, "n3")


def test_a_viewer_token_can_read_a_granted_novel_but_never_write_it() -> None:
    viewer = Principal("t", "v", Role.VIEWER, {"n1": Role.OWNER})
    assert viewer.can(Role.VIEWER, "n1") and not viewer.can(Role.EDITOR, "n1")


@pytest.mark.parametrize(
    ("revoked", "expires", "usable"),
    [
        (False, None, True),
        (True, None, False),
        (False, NOW + dt.timedelta(days=1), True),
        (False, NOW - dt.timedelta(seconds=1), False),
        (False, NOW, False),  # the expiry moment itself is already too late
        (True, NOW + dt.timedelta(days=1), False),
    ],
)
def test_a_token_is_usable_until_revoked_or_expired(
    revoked: bool, expires: dt.datetime | None, usable: bool
) -> None:
    record = TokenRecord("t", "n", Role.EDITOR, revoked=revoked, expires_at=expires)
    assert record.usable(NOW) is usable
