import pytest
from pydantic_ai.exceptions import ModelHTTPError
from pydantic_ai.messages import ModelMessage, ModelRequest, ModelResponse
from pydantic_ai.models import ModelRequestParameters
from pydantic_ai.models.function import AgentInfo, FunctionModel
from pydantic_ai.settings import ModelSettings
from pydantic_ai.usage import RequestUsage
from sqlalchemy import select

from novelist.adapters.db.models import JobRow, UsageEntryRow
from novelist.adapters.db.usage import UsageLedger
from novelist.adapters.metered_model import metered_chain
from novelist.adapters.model_registry import ModelRegistry, ModelSpec, Provider
from novelist.application.routing import Role, Tier
from novelist.application.spend import PAUSED_FOR_BUDGET, BudgetExceededError
from tests.integration.test_usage_ledger import seed

pytestmark = pytest.mark.integration

HAIKU = ModelSpec(Provider.ANTHROPIC, "claude-haiku-4-5")
SONNET = ModelSpec(Provider.ANTHROPIC, "claude-sonnet-4-5")
PROMPT: list[ModelMessage] = [ModelRequest.user_text_prompt("Write the scene.")]
LIMIT = ModelSettings(max_tokens=2_000)


def provider(calls: list[str], *, status: int | None = None) -> FunctionModel:
    def respond(_messages: list[ModelMessage], _info: AgentInfo) -> ModelResponse:
        calls.append("called")
        if status is not None:
            raise ModelHTTPError(status, "stub", body={})
        return ModelResponse(parts=[], usage=RequestUsage(input_tokens=500, output_tokens=100))

    return FunctionModel(respond, model_name="stub")


def chain(sessions, novel: str, job: str, down: list[str], up: list[str]):
    registry = ModelRegistry(
        {Tier.PREMIUM: [HAIKU, SONNET]},
        factory=lambda spec: provider(down, status=503) if spec == HAIKU else provider(up),
    )
    return metered_chain(
        registry,
        Role.NOVELIST,
        "en",
        ledger=UsageLedger(sessions),
        novel_id=novel,
        job_id=job,
    )


async def test_failed_attempt_stays_reserved_and_fallback_settles(sessions) -> None:
    novel, job, _ = await seed(sessions, novel_cap="5", job_cap="5")
    down: list[str] = []
    up: list[str] = []
    await chain(sessions, novel, job, down, up).request(PROMPT, LIMIT, ModelRequestParameters())
    async with sessions() as session:
        rows = (
            await session.scalars(
                select(UsageEntryRow).where(UsageEntryRow.job_id == job).order_by(UsageEntryRow.id)
            )
        ).all()
    failed = [r for r in rows if r.usd_settled is None]
    settled = [r for r in rows if r.usd_settled is not None]
    assert (len(down), len(up), len(failed), len(settled)) == (1, 1, 1, 1)
    assert failed[0].usd_reserved > 0
    assert settled[0].usd_settled < settled[0].usd_reserved
    assert (settled[0].input_tokens, settled[0].output_tokens) == (500, 100)


async def test_cap_blocks_provider_call_and_pauses_the_job(sessions) -> None:
    novel, job, _ = await seed(sessions, novel_cap="5", job_cap="0.000001")
    down: list[str] = []
    up: list[str] = []
    with pytest.raises(BudgetExceededError):
        await chain(sessions, novel, job, down, up).request(PROMPT, LIMIT, ModelRequestParameters())
    assert down == [] and up == []
    async with sessions() as session:
        assert (
            await session.scalar(select(JobRow.status).where(JobRow.id == job))
        ) == PAUSED_FOR_BUDGET
        assert await session.scalar(select(UsageEntryRow.id)) is None
