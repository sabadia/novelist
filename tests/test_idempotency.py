import re

from novelist.domain.idempotency import derived_id, request_hash


def test_the_same_request_hashes_the_same_whatever_the_key_order() -> None:
    a = request_hash("post", "/v1/novels/n/jobs", {"kind": "generate", "chapters": [1, 2]})
    b = request_hash("POST", "/v1/novels/n/jobs", {"chapters": [1, 2], "kind": "generate"})
    assert a == b


def test_a_different_method_path_or_body_hashes_differently() -> None:
    base = request_hash("POST", "/v1/novels/n/jobs", {"kind": "generate"})
    assert base != request_hash("POST", "/v1/novels/n/jobs", {"kind": "setup"})
    assert base != request_hash("POST", "/v1/novels/m/jobs", {"kind": "generate"})
    assert base != request_hash("PUT", "/v1/novels/n/jobs", {"kind": "generate"})


def test_a_key_always_derives_the_same_job_id_and_another_key_another() -> None:
    first = derived_id("token-1", "abc")
    assert first == derived_id("token-1", "abc")
    assert first != derived_id("token-1", "abd") != derived_id("token-2", "abc")
    assert re.fullmatch(r"[0-9a-f-]{36}", first)
