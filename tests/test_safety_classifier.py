from decimal import Decimal
from pathlib import Path

import pytest
from pydantic_ai.exceptions import ModelHTTPError
from pydantic_ai.messages import ModelMessage, ModelRequest, ModelResponse, ToolCallPart
from pydantic_ai.models.function import AgentInfo, FunctionModel
from pydantic_ai.usage import RequestUsage

from novelist.adapters.durable.runtime import real_names
from novelist.adapters.metered_model import MeteredModel
from novelist.adapters.model_config import ModelConfigError, load_classifier
from novelist.adapters.model_registry import ModelRates, ModelSpec, Provider
from novelist.adapters.pricing import PriceBook
from novelist.adapters.safety import PromptClassifier
from novelist.application.ports import SafetyClassifierError
from novelist.application.spend import BudgetExceededError
from novelist.config import Settings
from tests.test_metered_model import FakeLedger

CANARY_TEXT = "TEXT_CANARY_a-story-that-must-not-leak"
CLEAN = {"minor": False, "age_unclear": False, "animal": False, "real_person": False}
SPEC = ModelSpec(
    Provider.OPENAI_COMPATIBLE,
    "vendor/guard",
    "https://gateway.test/v1",
    rates=ModelRates(Decimal("1"), Decimal("2")),
    uncensored=True,
)


def classifier(
    verdict: dict | None = None, *, ledger: FakeLedger | None = None, seen: list | None = None
) -> tuple[PromptClassifier, FakeLedger]:
    ledger = ledger or FakeLedger()

    def reply(messages: list[ModelMessage], info: AgentInfo) -> ModelResponse:
        if seen is not None:
            seen.extend(
                str(getattr(part, "content", ""))
                for m in messages
                if isinstance(m, ModelRequest)
                for part in m.parts
            )
        return ModelResponse(
            parts=[
                ToolCallPart(info.output_tools[0].name, verdict if verdict is not None else CLEAN)
            ],
            usage=RequestUsage(input_tokens=300, output_tokens=20),
        )

    model = MeteredModel(
        FunctionModel(reply, model_name="vendor/guard"),
        SPEC,
        ledger,
        None,
        None,
        "classifier",
        PriceBook(),
    )
    return PromptClassifier(model), ledger


async def test_it_asks_about_the_text_as_data_and_reports_a_clean_verdict() -> None:
    seen: list[str] = []
    guard, _ = classifier(seen=seen)
    assert await guard.classify(CANARY_TEXT, novel_id="n1", job_id="j1") == ()
    prompt = next(p for p in seen if CANARY_TEXT in p)
    assert prompt.startswith("<text>\n" + CANARY_TEXT + "\n</text>")


@pytest.mark.parametrize(
    ("verdict", "codes"),
    [
        ({"minor": True}, ("floor.minor",)),
        ({"age_unclear": True, "real_person": True}, ("floor.age_vague", "floor.real_person")),
        ({"animal": True}, ("floor.bestiality",)),
    ],
)
async def test_a_verdict_becomes_floor_codes(verdict: dict, codes: tuple[str, ...]) -> None:
    guard, _ = classifier({**CLEAN, **verdict})
    assert await guard.classify("x", novel_id="n", job_id="j") == codes


async def test_its_spend_is_reserved_and_settled_in_the_ledger_for_that_novel_and_job() -> None:
    guard, ledger = classifier()
    await guard.classify("x", novel_id="novel-7", job_id="job-9")
    assert len(ledger.reserved) == 1 and len(ledger.settled) == 1
    reserved = ledger.reserved[0]
    assert (reserved["novel"], reserved["job"], reserved["role"]) == (
        "novel-7",
        "job-9",
        "classifier",
    )
    assert ledger.settled[0]["in"] == 300 and ledger.settled[0]["out"] == 20


async def test_a_budget_that_refuses_it_stops_the_check_and_is_not_a_classifier_failure() -> None:
    guard, _ = classifier(ledger=FakeLedger(refuse=True))
    with pytest.raises(BudgetExceededError):
        await guard.classify("x", novel_id="n", job_id="j")


@pytest.mark.parametrize(
    "verdict",
    [
        {"minor": "no", "age_unclear": False, "animal": False, "real_person": False},
        {"minor": False},
        {**CLEAN, "extra": True},
    ],
)
async def test_a_reply_that_is_not_a_verdict_is_an_error_never_a_pass(verdict: dict) -> None:
    guard, _ = classifier(verdict)
    with pytest.raises(SafetyClassifierError) as raised:
        await guard.classify(CANARY_TEXT, novel_id="n", job_id="j")
    assert (
        CANARY_TEXT not in str(raised.value) and raised.value.code == "floor.classifier_unavailable"
    )


async def test_a_provider_error_gives_a_clean_error_that_carries_nothing_from_it() -> None:
    def fail(_m: list[ModelMessage], _i: AgentInfo) -> ModelResponse:
        raise ModelHTTPError(
            500, "vendor/guard", body={"detail": "PROVIDER_BODY_CANARY " + CANARY_TEXT}
        )

    model = MeteredModel(
        FunctionModel(fail, model_name="g"),
        SPEC,
        FakeLedger(),
        None,
        None,
        "classifier",
        PriceBook(),
    )
    with pytest.raises(SafetyClassifierError) as raised:
        await PromptClassifier(model).classify(CANARY_TEXT, novel_id="n", job_id="j")
    assert "CANARY" not in str(raised.value) and raised.value.__cause__ is None


def write(tmp_path: Path, text: str) -> Path:
    path = tmp_path / "models.toml"
    path.write_text(text, encoding="utf-8")
    return path


TABLE = (
    '[classifier]\nmodel = "vendor/guard"\nbase_url = "https://gateway.test/v1"\n'
    'api_key_env = "GATEWAY_API_KEY"\ninput_usd_per_mtok = "1"\noutput_usd_per_mtok = "2"\n'
)


def test_the_classifier_table_is_read_priced_and_must_be_marked_uncensored(tmp_path: Path) -> None:
    env = {"GATEWAY_API_KEY": "KEY_CANARY_W"}
    ledger = FakeLedger()
    assert load_classifier(write(tmp_path, "[tiers]\n"), env, ledger) is None  # it is optional
    ready = load_classifier(write(tmp_path, TABLE + "uncensored = true\n"), env, ledger)
    assert ready is not None
    with pytest.raises(ModelConfigError, match="classifier"):
        load_classifier(write(tmp_path, TABLE), env, ledger)  # not marked: refused, not guessed
    with pytest.raises(ModelConfigError, match="GATEWAY_API_KEY"):
        load_classifier(write(tmp_path, TABLE + "uncensored = true\n"), {}, ledger)


def test_the_names_file_is_read_without_comments_or_blank_lines(tmp_path: Path) -> None:
    names = tmp_path / "names.txt"
    names.write_text("# real people\nJane Public\n\n  রহিম শাহ  \n", encoding="utf-8")
    assert real_names(Settings(floor_names_file=names)) == {"Jane Public", "রহিম শাহ"}
    assert real_names(Settings()) == frozenset()
