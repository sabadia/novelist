"""The REST API. One app per process; `create_app` takes storage so tests can supply their own."""

from __future__ import annotations

from collections.abc import AsyncGenerator
from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.routing import APIRoute
from sqlalchemy.ext.asyncio import AsyncEngine, async_sessionmaker

from novelist import __version__
from novelist.adapters.db.engine import create_engine, session_factory
from novelist.adapters.secret_box import AesGcmSecretBox
from novelist.api import docs, problems, webapp
from novelist.api.ratelimit import RateLimitMiddleware, RateLimits
from novelist.api.requests import RequestIdMiddleware
from novelist.api.routers import (
    admin,
    admin_models,
    agent,
    bible,
    branches,
    canon,
    exports,
    health,
    impact,
    manuscript,
    novels,
    repairs,
    server,
    story,
    tokens,
    usage,
)
from novelist.api.routers import jobs as jobs_router
from novelist.application.ports import JobControl
from novelist.config import Settings, cors_origin_list, get_settings
from novelist.mcp import oauth
from novelist.mcp import remote as mcp_remote


def operation_id(route: APIRoute) -> str:
    """``tag.function``: stable, readable, and the key the CLI parity test matches on."""
    return f"{route.tags[0]}.{route.name}" if route.tags else route.name


def create_app(
    settings: Settings | None = None,
    *,
    engine: AsyncEngine | None = None,
    sessions: async_sessionmaker | None = None,
    jobs: JobControl | None = None,
) -> FastAPI:
    own_engine = engine is None and sessions is None

    @asynccontextmanager
    async def lifespan(app: FastAPI) -> AsyncGenerator[None]:
        if own_engine:
            app.state.engine = create_engine(settings or get_settings())
            app.state.sessions = session_factory(app.state.engine)
        await admin_models.apply_saved_limits(app)
        yield
        await app.state.mcp.aclose()
        if own_engine:
            await app.state.engine.dispose()

    app = FastAPI(
        title="Novelist",
        version=__version__,
        summary="Write long novels in English and Bangla.",
        lifespan=lifespan,
        generate_unique_id_function=operation_id,
        docs_url=None,  # the reference is Scalar's, at the same address (api/docs.py)
        redoc_url=None,
    )
    docs.install(app, script_url=(settings or get_settings()).docs_js_url)
    if engine is not None:
        app.state.engine = engine
        app.state.sessions = sessions or session_factory(engine)
    elif sessions is not None:
        app.state.sessions = sessions
        app.state.engine = sessions.kw["bind"]
    app.state.jobs = jobs
    app.state.models_file = lambda: (settings or get_settings()).models_file
    app.state.secret_box = AesGcmSecretBox.from_setting((settings or get_settings()).secret_key)
    app.state.adult_content = lambda: (settings or get_settings()).adult_content
    app.state.jobs_factory = lambda: _durable_jobs(app, settings)
    app.state.agent_live = None  # the services of an outside agent's requests, built when needed
    app.state.agent_live_factory = lambda: _agent_live(app, settings)
    active = settings or get_settings()
    app.state.rate_limits = RateLimits(
        active.rate_limit_per_minute, active.auth_failures_per_minute
    )
    app.add_middleware(RateLimitMiddleware, limits=app.state.rate_limits)
    app.add_middleware(RequestIdMiddleware)  # the limiter's refusals carry the id
    origins = cors_origin_list(active)
    if origins:  # outermost, so every refusal below it (401, 429, 5xx) is readable by the page
        app.add_middleware(
            CORSMiddleware,
            allow_origins=origins,
            allow_methods=["GET", "POST", "PUT", "PATCH", "DELETE"],
            allow_headers=[
                "Authorization",
                "Content-Type",
                "If-Match",
                "If-None-Match",
                "Idempotency-Key",
                "Last-Event-ID",
            ],
            expose_headers=[
                "ETag",
                "Location",
                "Retry-After",
                "Idempotency-Replayed",
                "X-Request-ID",
            ],
            max_age=600,
        )
    problems.install(app)
    app.include_router(health.router)
    app.include_router(server.router)
    app.include_router(tokens.router)
    app.include_router(admin.router)
    app.include_router(admin_models.router)
    app.include_router(novels.router)
    app.include_router(bible.router)
    app.include_router(story.router)
    app.include_router(manuscript.router)
    app.include_router(jobs_router.router)
    app.include_router(usage.router)
    app.include_router(canon.router)
    app.include_router(impact.router)
    app.include_router(repairs.router)
    app.include_router(branches.router)
    app.include_router(exports.router)
    app.include_router(agent.router)
    metadata = oauth.install(app, active.public_url) if active.public_url else None
    app.state.mcp = mcp_remote.install(app, metadata)
    webapp.install(app, webapp.app_root(active.app_dir))
    return app


def _durable_jobs(app: FastAPI, settings: Settings | None) -> JobControl:
    from novelist.adapters.durable.client import JobClient
    from novelist.config import dbos_url

    return JobClient(app.state.sessions, dbos_url(settings or get_settings()))


def _agent_live(app: FastAPI, settings: Settings | None):
    import os

    from novelist.adapters.durable.runtime import LiveServices

    return LiveServices(
        settings or get_settings(), app.state.sessions, None, os.environ, app.state.secret_box
    )
