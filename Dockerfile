# syntax=docker/dockerfile:1
# One image runs the API, the worker and the operator commands: `novelist serve`, `worker`, `db migrate`.

ARG PYTHON=3.12

# ---- build: the locked dependencies, then the project, into a virtual environment -------------
FROM python:${PYTHON}-slim AS build
COPY --from=ghcr.io/astral-sh/uv:0.12.16 /uv /usr/local/bin/uv
ENV UV_COMPILE_BYTECODE=1 UV_LINK_MODE=copy UV_PYTHON_DOWNLOADS=never UV_PROJECT_ENVIRONMENT=/opt/venv
WORKDIR /src
COPY pyproject.toml uv.lock README.md LICENSE ./
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked --no-dev --no-install-project
COPY src ./src
RUN --mount=type=cache,target=/root/.cache/uv \
    uv sync --locked --no-dev --no-editable

# ---- web: the built web app, passed in as a build context (`--build-context web=app/build/web`);
# empty when none is given, and the API then runs without the app ---------------------------------
FROM scratch AS web

# ---- runtime: no compiler, no uv, no source, not root ------------------------------------------
FROM python:${PYTHON}-slim AS runtime
RUN useradd --system --uid 10001 --home-dir /nonexistent --shell /usr/sbin/nologin novelist
COPY --from=build /opt/venv /opt/venv
COPY --from=web / /srv/app
ENV PATH=/opt/venv/bin:$PATH \
    PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PYDANTIC_AI_NO_BANNER=1 \
    NOVELIST_CONFIG_DIR=/tmp/novelist \
    NOVELIST_APP_DIR=/srv/app
USER novelist
WORKDIR /tmp
# The API listens on every interface *inside* the container; the Compose file publishes it on the
# host's loopback only. Without Compose, publish it yourself with -p 127.0.0.1:8000:8000.
EXPOSE 8000
HEALTHCHECK --interval=15s --timeout=5s --start-period=20s --retries=4 \
    CMD ["python", "-c", "import urllib.request, sys; sys.exit(0 if urllib.request.urlopen('http://127.0.0.1:8000/healthz', timeout=4).status == 200 else 1)"]
ENTRYPOINT ["novelist"]
CMD ["serve", "--host", "0.0.0.0"]
