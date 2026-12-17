"""Errors as RFC 9457 problem details, with a stable application code and the request id.

A problem never repeats what the caller sent or what a library said: a validation error names the
field and the kind of mistake, not the value; an unexpected error says only that it was unexpected.
The author's text and the database's messages (which repeat bound values) stay out of responses.
"""

from __future__ import annotations

import logging
from typing import Any

from fastapi import FastAPI, Request
from fastapi.exceptions import RequestValidationError
from fastapi.responses import JSONResponse
from pydantic import BaseModel, ConfigDict
from starlette.exceptions import HTTPException as StarletteHTTPException

from novelist.application.ports import (
    EntityInUseError,
    JobStateError,
    LeaseHeldError,
    LeaseLostError,
    NotFoundError,
    ProviderInUseError,
    ProviderNameTakenError,
    SecretStoreNotConfiguredError,
    StaleVersionError,
)
from novelist.domain.canon import CanonError

PROBLEM_JSON = "application/problem+json"
_log = logging.getLogger("novelist.api")


class Problem(BaseModel):
    """The body of every error response."""

    model_config = ConfigDict(extra="allow")

    type: str
    title: str
    status: int
    code: str
    detail: str | None = None
    instance: str | None = None
    request_id: str | None = None


class ApiError(Exception):
    """Raise this from a route to answer with a problem."""

    def __init__(
        self,
        status: int,
        code: str,
        title: str,
        *,
        detail: str | None = None,
        headers: dict[str, str] | None = None,
        **extra: Any,
    ) -> None:
        super().__init__(title)
        self.status, self.code, self.title = status, code, title
        self.detail, self.headers, self.extra = detail, headers or {}, extra


def problem_responses(*statuses: int) -> dict[int | str, dict[str, Any]]:
    """The error responses a route can give, for the OpenAPI document."""
    return {s: {"model": Problem, "description": _phrase(s)} for s in statuses}


def request_id_of(request: Request) -> str | None:
    return getattr(request.state, "request_id", None)


def respond(
    request: Request,
    status: int,
    code: str,
    title: str,
    *,
    detail: str | None = None,
    headers: dict[str, str] | None = None,
    **extra: Any,
) -> JSONResponse:
    body = {
        "type": f"urn:novelist:problem:{code}",
        "title": title,
        "status": status,
        "code": code,
        "instance": request.url.path,
        "request_id": request_id_of(request),
        **extra,
    }
    if detail:
        body["detail"] = detail
    return JSONResponse(body, status_code=status, media_type=PROBLEM_JSON, headers=headers)


# Domain errors a route may let through, with the status and title each means to a client.
_DOMAIN: dict[type[Exception], tuple[int, str]] = {
    NotFoundError: (404, "Not found"),
    ProviderNameTakenError: (409, "A connection with this name already exists"),
    ProviderInUseError: (409, "The model configuration still uses this connection"),
    SecretStoreNotConfiguredError: (409, "The server has no secret key to store keys with"),
    EntityInUseError: (409, "Canon still refers to this entity"),
    JobStateError: (409, "The job is not in a state that allows this"),
    LeaseHeldError: (409, "Another worker holds this job"),
    LeaseLostError: (409, "This job is no longer running"),
}


def describe_problems(app: FastAPI) -> None:
    """Make the OpenAPI document say what the server sends for an error.

    FastAPI documents an error body as ``application/json`` and adds its own 422 shape; both are
    wrong here, since every error is a problem document with the ``application/problem+json`` type.
    """
    build = app.openapi

    def openapi() -> dict[str, Any]:
        if app.openapi_schema is not None:
            return app.openapi_schema
        spec = build()
        problem = {"$ref": "#/components/schemas/Problem"}
        for operations in spec.get("paths", {}).values():
            for operation in operations.values():
                if "requestBody" in operation:
                    # A body that is not JSON at all is refused before it is validated.
                    operation["responses"].setdefault("400", {"description": _phrase(400)})
                if any(
                    p.get("name", "").lower() == "if-match" for p in operation.get("parameters", [])
                ):
                    # A conditional write can be refused for its header, or for being out of date.
                    for status in ("400", "412", "428"):
                        operation["responses"].setdefault(
                            status, {"description": _phrase(int(status))}
                        )
                for status, response in operation.get("responses", {}).items():
                    if not status.isdigit() or int(status) < 400:
                        continue
                    if status == "422":
                        response["description"] = "The request is not valid"
                    response["content"] = {PROBLEM_JSON: {"schema": problem}}
        for operations in spec.get("paths", {}).values():
            for operation in operations.values():
                for response in operation.get("responses", {}).values():
                    stream = response.get("content", {}).get("text/event-stream")
                    if stream is not None:
                        # `itemSchema` is OpenAPI 3.2; this document is 3.1, so generators balk.
                        stream.pop("itemSchema", None)
                        stream["schema"] = {"type": "string"}
                        response["description"] = (
                            "A server-sent event stream. Each event has an `id` (resume with "
                            "Last-Event-ID), an `event` name and JSON `data`; the last is `end`."
                        )
        schemas = spec.get("components", {}).get("schemas", {})
        schemas.setdefault(
            "Problem", Problem.model_json_schema(ref_template="#/components/schemas/{model}")
        )
        for unused in ("HTTPValidationError", "ValidationError"):
            schemas.pop(unused, None)
        return spec

    app.openapi = openapi  # type: ignore[method-assign]


def install(app: FastAPI) -> None:
    describe_problems(app)

    @app.exception_handler(ApiError)
    async def _api_error(request: Request, error: ApiError) -> JSONResponse:
        return respond(
            request,
            error.status,
            error.code,
            error.title,
            detail=error.detail,
            headers=error.headers,
            **error.extra,
        )

    @app.exception_handler(StaleVersionError)
    async def _stale(request: Request, error: StaleVersionError) -> JSONResponse:
        return respond(
            request,
            412,
            error.code,
            "The object changed since it was read",
            current_version=error.current,
            headers={"ETag": f'"{error.current}"'},
        )

    @app.exception_handler(CanonError)
    async def _canon(request: Request, error: CanonError) -> JSONResponse:
        return respond(request, 422, error.code.value, "Canon refused the change")

    for domain_type, (status, title) in _DOMAIN.items():

        def make(status: int = status, title: str = title):
            async def handler(request: Request, error: Exception) -> JSONResponse:
                return respond(request, status, getattr(error, "code", "request.refused"), title)

            return handler

        app.add_exception_handler(domain_type, make())

    @app.exception_handler(RequestValidationError)
    async def _invalid(request: Request, error: RequestValidationError) -> JSONResponse:
        found = error.errors()
        if found and all(_is_if_match(e["loc"]) for e in found):
            # The schema requires the header; HTTP has a better answer than 422 for it being absent.
            if any(e["type"] == "missing" for e in found):
                return respond(
                    request,
                    428,
                    "precondition.required",
                    "Send If-Match with the ETag you last read",
                )
            return respond(
                request, 400, "precondition.invalid", "If-Match must be an ETag you were given"
            )
        # Where and what kind of mistake, never the value: it may be the author's text.
        problems = [{"location": list(e["loc"]), "type": e["type"]} for e in found]
        return respond(
            request, 422, "request.invalid", "The request is not valid", errors=problems[:20]
        )

    @app.exception_handler(StarletteHTTPException)
    async def _http(request: Request, error: StarletteHTTPException) -> JSONResponse:
        names = {404: "not_found", 405: "method_not_allowed", 413: "too_large"}
        code = f"http.{names.get(error.status_code, str(error.status_code))}"
        headers = dict(error.headers) if error.headers else None
        return respond(
            request, error.status_code, code, _phrase(error.status_code), headers=headers
        )

    @app.exception_handler(Exception)
    async def _unexpected(request: Request, error: Exception) -> JSONResponse:
        _log.error("unhandled %s on %s", type(error).__name__, request.url.path)  # class only
        return respond(request, 500, "internal.error", "Something went wrong on the server")


def _is_if_match(location: tuple[Any, ...]) -> bool:
    return len(location) == 2 and location[0] == "header" and str(location[1]).lower() == "if-match"


def _phrase(status: int) -> str:
    import http

    try:
        return http.HTTPStatus(status).phrase
    except ValueError:
        return "Error"
