"""The command-line client of the REST API: credentials, requests, errors and output.

Every client command is one API operation, registered with ``@operation("tag.function")`` so a test
can prove none is missing. Credentials come from the environment or a private file, never from a
command-line argument, which a process list or shell history would expose.
"""

from __future__ import annotations

import json
import os
import re
import stat
import sys
import uuid
from collections.abc import Callable, Iterator
from pathlib import Path
from typing import Annotated, Any, NoReturn

import httpx2
import typer

from novelist.cli.common import CONFLICT, DENIED, FAILED, INVALID

DEFAULT_URL = "http://127.0.0.1:8000"
Json = Annotated[bool, typer.Option("--json", help="Machine-readable output.")]
OPERATIONS: dict[str, str] = {}  # operation id to the command that implements it
_FILE_MODE = 0o600


def operation[F: Callable[..., Any]](operation_id: str) -> Callable[[F], F]:
    """Say which API operation a command is, so the parity test can check coverage."""

    def register(command: F) -> F:
        OPERATIONS[operation_id] = f"{command.__module__}.{getattr(command, '__name__', '?')}"
        # Commands built in a loop share a function name, so the function carries its own operation.
        command.__dict__["operation_id"] = operation_id
        return command

    return register


# ---- credentials ---------------------------------------------------------------------------


def config_dir() -> Path:
    explicit = os.environ.get("NOVELIST_CONFIG_DIR")
    if explicit:
        return Path(explicit)
    base = os.environ.get("XDG_CONFIG_HOME")
    return (Path(base) if base else Path.home() / ".config") / "novelist"


def credentials_path() -> Path:
    return config_dir() / "credentials.json"


def save_credentials(url: str, token: str) -> Path:
    """Write the URL and token to a file only the user can read."""
    path = credentials_path()
    path.parent.mkdir(parents=True, exist_ok=True)
    descriptor = os.open(path, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, _FILE_MODE)
    with os.fdopen(descriptor, "w", encoding="utf-8") as handle:
        json.dump({"url": url, "token": token}, handle)
    path.chmod(_FILE_MODE)
    return path


def forget_credentials() -> bool:
    path = credentials_path()
    if path.exists():
        path.unlink()
        return True
    return False


def resolve_credentials() -> tuple[str, str | None]:
    """The API URL and token: environment first, then the file ``login`` wrote."""
    url, token = os.environ.get("NOVELIST_API_URL"), os.environ.get("NOVELIST_API_TOKEN")
    token_file = os.environ.get("NOVELIST_API_TOKEN_FILE")
    if token is None and token_file:
        try:
            token = Path(token_file).read_text(encoding="utf-8").strip()
        except OSError:
            fail("The file named by NOVELIST_API_TOKEN_FILE cannot be read.", DENIED)
    path = credentials_path()
    if (url is None or token is None) and path.exists():
        if path.stat().st_mode & (stat.S_IRWXG | stat.S_IRWXO):
            fail(f"{path} is readable by other users; run: chmod 600 {path}", DENIED)
        try:
            saved = json.loads(path.read_text(encoding="utf-8"))
        except (OSError, ValueError):
            fail(f"{path} is not valid; run: novelist login", DENIED)
        url = url or saved.get("url")
        token = token or saved.get("token")
    return (url or DEFAULT_URL).rstrip("/"), token or None


# ---- failures and output ---------------------------------------------------------------------


def fail(message: str, code: int) -> NoReturn:
    typer.echo(message, err=True)
    raise typer.Exit(code)


def exit_code_for(status: int) -> int:
    """HTTP status to the CLI's exit codes: 2 input, 3 access, 4 conflict, 1 anything else."""
    if status in {400, 422}:
        return INVALID
    if status in {401, 403}:
        return DENIED
    if status in {409, 412, 428}:
        return CONFLICT
    return FAILED


def problem_text(response: httpx2.Response) -> str:
    """What went wrong, from the problem: title, code and field paths, never a value."""
    try:
        body = response.json()
    except ValueError:
        return f"The server answered {response.status_code}."
    if not isinstance(body, dict):
        return f"The server answered {response.status_code}."
    lines = [
        f"error: {body.get('title', 'Request failed')} ({body.get('code', response.status_code)})"
    ]
    if body.get("detail"):
        lines.append(str(body["detail"]))
    for item in body.get("errors", []) or []:
        lines.append(f"  {'.'.join(str(p) for p in item.get('location', []))}: {item.get('type')}")
    if body.get("current_version") is not None:
        lines.append(f"current version: {body['current_version']}")
    if body.get("current_revision") is not None:
        lines.append(f"current revision: {body['current_revision']}")
    if body.get("request_id"):
        lines.append(f"request id: {body['request_id']}")
    return "\n".join(lines)


def emit(data: Any, *, as_json: bool, text: str | Callable[[Any], str] | None = None) -> None:
    if as_json:
        typer.echo(json.dumps(data, ensure_ascii=False, default=str))
        return
    if callable(text):
        typer.echo(text(data))
    elif text is not None:
        typer.echo(text)
    else:
        typer.echo(lines_of(data))


def lines_of(data: Any) -> str:
    """A readable default: ``key: value`` lines for an object, one line per item for a list."""
    if isinstance(data, dict):
        if isinstance(data.get("items"), list):
            rows = [one_line(item) for item in data["items"]]
            more = data.get("next_cursor") or data.get("next_after")
            if more is not None:
                rows.append(f"-- more: next cursor {more}")
            return "\n".join(rows)
        return "\n".join(f"{key}: {compact(value)}" for key, value in data.items())
    return compact(data)


def one_line(item: Any) -> str:
    if not isinstance(item, dict):
        return compact(item)
    first = [str(item[k]) for k in ("id", "status", "role", "kind", "ordinal") if k in item]
    named = [str(item[k]) for k in ("title", "name", "text", "predicate", "type") if item.get(k)]
    return "  ".join([*first, *named]) or compact(item)


def compact(value: Any) -> str:
    if isinstance(value, (dict, list)):
        return json.dumps(value, ensure_ascii=False, default=str)
    return "" if value is None else str(value)


def parse_id(value: str) -> str:
    try:
        return str(uuid.UUID(value))
    except ValueError:
        fail(f"{value!r} is not an id.", INVALID)


_ETAG = re.compile(r'^(?:W/)?"?([^"]+)"?$')


def bare(etag: str | None) -> str | None:
    match = _ETAG.match(etag.strip()) if etag else None
    return match.group(1) if match else None


# ---- requests --------------------------------------------------------------------------------


# The branch the whole command works on: --branch or NOVELIST_BRANCH. Main when unset.
SELECTED: dict[str, str | None] = {"branch": None}
# Everything under a novel is read or written on a branch, except the branches themselves.
_ON_A_BRANCH = re.compile(r"^/v1/novels/[^/]+/(?!branches(?:/|$))")


class Api:
    """A thin synchronous client. Any error response ends the command with the right exit code."""

    def __init__(self, *, authenticated: bool = True, url: str | None = None) -> None:
        saved_url, token = resolve_credentials()
        url = url or saved_url
        if authenticated and token is None:
            fail("No token. Run `novelist login`, or set NOVELIST_API_TOKEN.", DENIED)
        headers = {"Authorization": f"Bearer {token}"} if token and authenticated else {}
        self.url = url
        self._http = httpx2.Client(base_url=url, headers=headers, timeout=30)

    def request(
        self,
        method: str,
        path: str,
        *,
        body: Any = None,
        params: dict[str, Any] | None = None,
        headers: dict[str, str] | None = None,
        allow: tuple[int, ...] = (),
    ) -> httpx2.Response:
        send = {k: v for k, v in (params or {}).items() if v is not None}
        if SELECTED["branch"] and _ON_A_BRANCH.match(path):
            send.setdefault("branch", SELECTED["branch"])
        attempts = (
            2 if method in {"GET", "DELETE"} or (headers and "Idempotency-Key" in headers) else 1
        )
        for attempt in range(attempts):
            try:
                response = self._http.request(method, path, json=body, params=send, headers=headers)
                break
            except httpx2.TransportError:
                if attempt + 1 == attempts:
                    fail(f"Cannot reach the server at {self.url}.", FAILED)
        if response.status_code >= 400 and response.status_code not in allow:
            fail(problem_text(response), exit_code_for(response.status_code))
        return response

    def get(self, path: str, **kw: Any) -> Any:
        return self.request("GET", path, **kw).json()

    def write(
        self, method: str, path: str, body: Any = None, *, if_match: str | None = None
    ) -> Any:
        """A PATCH, PUT or DELETE with ``If-Match``: the one given, else the current tag."""
        tag = if_match or self.etag_of(path)
        response = self.request(method, path, body=body, headers={"If-Match": f'"{bare(tag)}"'})
        return response.json() if response.content else None

    def etag_of(self, path: str) -> str:
        """The object's current ETag. A scene with no prose yet has none, which means ``none``."""
        response = self.request("GET", path, allow=(404,))
        if response.status_code == 404:
            return "none"
        return bare(response.headers.get("etag")) or fail("The server sent no ETag.", FAILED)

    def lines(self, path: str, *, headers: dict[str, str], params: dict[str, Any]) -> Iterator[str]:
        """Lines of a streamed response, ending the command if the server refuses."""
        with self._http.stream(
            "GET", path, headers=headers, params=params, timeout=httpx2.Timeout(30, read=75)
        ) as response:
            if response.status_code >= 400:
                response.read()
                fail(problem_text(response), exit_code_for(response.status_code))
            yield from response.iter_lines()


def api() -> Api:
    return Api()


def read_text_arg(file: Path | None) -> str:
    """Text from a file, or from standard input for ``-``."""
    if file is None:
        fail("Give --file PATH, or --file - to read standard input.", INVALID)
    if str(file) == "-":
        return sys.stdin.read()
    try:
        return file.read_text(encoding="utf-8")
    except OSError:
        fail(f"Cannot read {file}.", INVALID)
