"""The request limiter: budgets per caller, a lock-out for failed sign-ins, no secrets kept."""

import httpx2
import pytest
from starlette.applications import Starlette
from starlette.requests import Request
from starlette.responses import JSONResponse, PlainTextResponse
from starlette.routing import Route

from novelist.api.ratelimit import RateLimitMiddleware


class Clock:
    def __init__(self) -> None:
        self.now = 1000.0

    def __call__(self) -> float:
        return self.now


def build(clock: Clock, *, per_minute=3, failures=2):
    async def ok(request: Request):
        return PlainTextResponse("ok")

    async def secret(request: Request):
        if request.headers.get("authorization") != "Bearer good":
            return JSONResponse({"error": "no"}, status_code=401)
        return PlainTextResponse("in")

    app = Starlette(
        routes=[
            Route("/v1/ok", ok),
            Route("/v1/secret", secret),
            Route("/healthz", ok),
            Route("/readyz", ok),
        ]
    )
    app.add_middleware(
        RateLimitMiddleware, per_minute=per_minute, failures_per_minute=failures, clock=clock
    )
    transport = httpx2.ASGITransport(app=app, client=("203.0.113.9", 4000))
    return httpx2.AsyncClient(transport=transport, base_url="http://t"), app


async def test_a_caller_over_budget_is_refused_with_retry_after_and_recovers() -> None:
    clock = Clock()
    client, _ = build(clock, failures=0)
    async with client:
        assert [(await client.get("/v1/ok")).status_code for _ in range(3)] == [200] * 3
        refused = await client.get("/v1/ok")
        assert refused.status_code == 429
        assert refused.headers["content-type"].startswith("application/problem+json")
        body = refused.json()
        assert body["code"] == "rate.limited" and body["status"] == 429
        assert refused.headers["retry-after"] == str(body["retry_after_seconds"])
        assert 1 <= int(refused.headers["retry-after"]) <= 61
        clock.now += 61
        assert (await client.get("/v1/ok")).status_code == 200


async def test_each_token_has_its_own_budget_and_health_checks_are_free() -> None:
    clock = Clock()
    client, _ = build(clock, per_minute=2, failures=0)
    async with client:
        for token in ("a", "b"):
            headers = {"Authorization": f"Bearer {token}"}
            assert [
                (await client.get("/v1/ok", headers=headers)).status_code for _ in range(2)
            ] == [
                200,
                200,
            ]
        assert (
            await client.get("/v1/ok", headers={"Authorization": "Bearer a"})
        ).status_code == 429
        for _ in range(10):
            assert (await client.get("/healthz")).status_code == 200
            assert (await client.get("/readyz")).status_code == 200


async def test_repeated_failed_sign_ins_lock_the_address_out_for_the_window() -> None:
    clock = Clock()
    client, _ = build(clock, per_minute=100, failures=2)
    async with client:
        bad = {"Authorization": "Bearer wrong"}
        assert (await client.get("/v1/secret", headers=bad)).status_code == 401
        assert (await client.get("/v1/secret", headers=bad)).status_code == 401
        locked = await client.get("/v1/secret", headers={"Authorization": "Bearer good"})
        assert locked.status_code == 429 and locked.json()["code"] == "rate.too_many_failures"
        clock.now += 61
        assert (
            await client.get("/v1/secret", headers={"Authorization": "Bearer good"})
        ).status_code == 200


async def test_successful_requests_do_not_count_as_failures() -> None:
    clock = Clock()
    client, _ = build(clock, per_minute=100, failures=2)
    async with client:
        for _ in range(10):
            assert (
                await client.get("/v1/secret", headers={"Authorization": "Bearer good"})
            ).status_code == 200


async def test_zero_turns_each_limit_off() -> None:
    clock = Clock()
    client, _ = build(clock, per_minute=0, failures=0)
    async with client:
        for _ in range(20):
            assert (
                await client.get("/v1/secret", headers={"Authorization": "Bearer x"})
            ).status_code == 401


async def test_the_token_itself_is_never_kept() -> None:
    clock = Clock()
    client, app = build(clock, per_minute=5, failures=5)
    async with client:
        await client.get("/v1/ok", headers={"Authorization": "Bearer nvl_supersecretvalue"})
    middleware = app.middleware_stack
    seen = []
    while middleware is not None:
        if isinstance(middleware, RateLimitMiddleware):
            seen = list(middleware._requests._seen) + list(middleware._failures._seen)
            break
        middleware = getattr(middleware, "app", None)
    assert seen and all("supersecretvalue" not in key for key in seen)


@pytest.mark.parametrize("header", [b"Basic abc", b"bearer", b""])
async def test_other_authorization_headers_count_against_the_address(header) -> None:
    clock = Clock()
    client, _ = build(clock, per_minute=1, failures=0)
    async with client:
        h = {"Authorization": header.decode()} if header else {}
        assert (await client.get("/v1/ok", headers=h)).status_code == 200
        assert (await client.get("/v1/ok", headers=h)).status_code == 429


async def test_the_real_app_is_limited_by_its_settings() -> None:
    from novelist.api.app import create_app
    from novelist.config import Settings

    app = create_app(
        settings=Settings(rate_limit_per_minute=2, auth_failures_per_minute=0),
        sessions=None,
        engine=None,
    )
    transport = httpx2.ASGITransport(app=app)
    async with httpx2.AsyncClient(transport=transport, base_url="http://t") as client:
        codes = [(await client.get("/v1/novels")).status_code for _ in range(4)]
        assert codes[:2] != [429, 429] and codes[2:] == [429, 429]
        assert (await client.get("/healthz")).status_code == 200
