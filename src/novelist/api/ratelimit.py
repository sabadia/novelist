"""Request limits: a budget per caller, and a stop on a client that keeps failing to sign in.

A pure ASGI middleware (so event streams are not buffered), with fixed one-minute windows held in
this process's memory. That is enough for the one API process this system runs; with several
processes each would count on its own, and a proxy in front should be the first line of defence for
a deployment that faces the internet. Caller identity is a digest of the bearer token, never the
token, or the client address when there is none. ``/healthz`` and ``/readyz`` are not counted.
"""

from __future__ import annotations

import hashlib
import json
import time
from dataclasses import dataclass

from starlette.types import ASGIApp, Message, Receive, Scope, Send

from novelist.api.problems import PROBLEM_JSON

_WINDOW = 60.0
_EXEMPT = {"/healthz", "/readyz"}
_PRUNE_AT = 10_000


class _Counter:
    def __init__(self, clock=time.monotonic) -> None:
        self._clock = clock
        self._seen: dict[str, tuple[float, int]] = {}

    def hit(self, key: str) -> tuple[int, float]:
        """Count one event for ``key``. Returns how many this window and the seconds left in it."""
        now = self._clock()
        if len(self._seen) > _PRUNE_AT:
            self._seen = {k: v for k, v in self._seen.items() if now - v[0] < _WINDOW}
        start, count = self._seen.get(key, (now, 0))
        if now - start >= _WINDOW:
            start, count = now, 0
        self._seen[key] = (start, count + 1)
        return count + 1, max(0.0, _WINDOW - (now - start))

    def peek(self, key: str) -> tuple[int, float]:
        now = self._clock()
        start, count = self._seen.get(key, (now, 0))
        if now - start >= _WINDOW:
            return 0, 0.0
        return count, _WINDOW - (now - start)


def _caller(scope: Scope) -> tuple[str, str]:
    """(who to count requests against, the client address)."""
    address = (scope.get("client") or ("unknown", 0))[0]
    for name, value in scope["headers"]:
        if name == b"authorization" and value[:7].lower() == b"bearer ":
            return "t:" + hashlib.sha256(value[7:]).hexdigest()[:16], address
    return "a:" + address, address


@dataclass
class RateLimits:
    """The two limits, in one object the middleware and the settings route share, so a change the
    owner saves applies to the next request."""

    per_minute: int
    failures_per_minute: int


class RateLimitMiddleware:
    def __init__(
        self,
        app: ASGIApp,
        *,
        per_minute: int = 0,
        failures_per_minute: int = 0,
        limits: RateLimits | None = None,
        clock=time.monotonic,
    ) -> None:
        self.app = app
        self.limits = limits or RateLimits(per_minute, failures_per_minute)
        self._requests, self._failures = _Counter(clock), _Counter(clock)

    async def __call__(self, scope: Scope, receive: Receive, send: Send) -> None:
        if scope["type"] != "http" or scope["path"] in _EXEMPT:
            await self.app(scope, receive, send)
            return
        caller, address = _caller(scope)
        if self.limits.failures_per_minute:
            failed, left = self._failures.peek(address)
            if failed >= self.limits.failures_per_minute:
                await self._refuse(
                    scope, send, left, "rate.too_many_failures", "Too many failed sign-ins"
                )
                return
        if self.limits.per_minute:
            used, left = self._requests.hit(caller)
            if used > self.limits.per_minute:
                await self._refuse(scope, send, left, "rate.limited", "Too many requests")
                return

        async def watch(message: Message) -> None:
            failed_sign_in = message["type"] == "http.response.start" and message["status"] == 401
            if failed_sign_in and self.limits.failures_per_minute:
                self._failures.hit(address)
            await send(message)

        await self.app(scope, receive, watch)

    @staticmethod
    async def _refuse(scope: Scope, send: Send, left: float, code: str, title: str) -> None:
        wait = max(1, int(left) + 1)
        body = {
            "type": f"urn:novelist:problem:{code}",
            "title": title,
            "status": 429,
            "code": code,
            "instance": scope["path"],
            "request_id": scope.get("state", {}).get("request_id"),
            "retry_after_seconds": wait,
        }
        payload = json.dumps(body).encode()
        await send(
            {
                "type": "http.response.start",
                "status": 429,
                "headers": [
                    (b"content-type", PROBLEM_JSON.encode()),
                    (b"content-length", str(len(payload)).encode()),
                    (b"retry-after", str(wait).encode()),
                ],
            }
        )
        await send({"type": "http.response.body", "body": payload})
