import pickle

import pytest

from novelist.adapters.embeddings.gateway import EmbeddingRequestError
from novelist.adapters.pricing import UnpricedModelError
from novelist.agents.telemetry import ModelOutputInvalidError, ModelRunFailedError
from novelist.application.ports import JobStateError, LeaseHeldError, LeaseLostError, NotFoundError
from novelist.application.spend import BudgetExceededError
from novelist.workflows.scene import DraftRejectedError
from novelist.workflows.setup import SetupRejectedError


@pytest.mark.parametrize(
    "error",
    [
        BudgetExceededError(),
        ModelRunFailedError(transient=True),
        ModelOutputInvalidError(),
        DraftRejectedError(["draft.too_short", "draft.notice_or_refusal"]),
        UnpricedModelError(),
        EmbeddingRequestError("HTTP 503"),
        SetupRejectedError("bible"),
        NotFoundError("x"),
        JobStateError("x"),
        LeaseHeldError("x"),
        LeaseLostError("x"),
    ],
)
def test_errors_survive_pickling_because_a_durable_runtime_stores_them(error: Exception) -> None:
    again = pickle.loads(pickle.dumps(error))  # noqa: S301 - round trip of our own object
    assert type(again) is type(error) and str(again) == str(error)
    assert getattr(again, "code", None) == getattr(error, "code", None)
    assert getattr(again, "transient", None) == getattr(error, "transient", None)
