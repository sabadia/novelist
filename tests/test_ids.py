import threading
import uuid

from novelist.domain.ids import new_id


def test_ids_made_one_after_another_sort_in_that_order_even_within_a_millisecond() -> None:
    ids = [new_id() for _ in range(20_000)]  # far more than fit in one millisecond
    assert ids == sorted(ids) and len(set(ids)) == len(ids)


def test_an_id_is_a_version_7_uuid_with_the_standard_variant() -> None:
    value = uuid.UUID(new_id())
    assert value.version == 7 and value.variant == uuid.RFC_4122


def test_ids_from_many_threads_never_repeat() -> None:
    made: list[str] = []

    def work() -> None:
        made.extend(new_id() for _ in range(2_000))

    threads = [threading.Thread(target=work) for _ in range(8)]
    for thread in threads:
        thread.start()
    for thread in threads:
        thread.join()
    assert len(set(made)) == len(made) == 16_000
