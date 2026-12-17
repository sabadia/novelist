"""Assemble the docs site sources into the git-ignored ``docs/`` directory.

Hand-written pages live in ``documentation/``. Four reference pages are generated from the code, so
they cannot drift from it: the settings (from ``Settings``), the command line (from the Typer
application), the REST operations (from the OpenAPI document) and the size limits (from
``novelist.api.limits``). The project's own Markdown files (changelog, contributing, security, support)
are copied into ``project/`` so the site and the repository say one thing. Run this before
``zensical build --strict``.
"""

from __future__ import annotations

import re
import shutil
from pathlib import Path
from typing import Any

import typer.main

from novelist.api.limits import LIMITS, MAX_JOB_USD, MAX_NOVEL_USD
from novelist.cli import app as cli_app
from novelist.config import Settings

ROOT = Path(__file__).resolve().parent.parent
SOURCE = ROOT / "documentation"
OUTPUT = ROOT / "docs"


def configuration_reference() -> str:
    """Render the settings table from the ``Settings`` model."""
    prefix = Settings.model_config.get("env_prefix", "")
    lines = [
        "# Configuration reference",
        "",
        "Generated from `novelist.config.Settings`. Set values as environment variables or in a",
        "`.env` file in the working directory. The command-line client also reads three variables that are",
        "not settings of the server: see the [command-line reference](cli.md#credentials).",
        "",
        "| Variable | Type | Default | Meaning |",
        "|---|---|---|---|",
    ]
    for name, field in Settings.model_fields.items():
        annotation = re.sub(
            r"\b(?:[a-z_]+\.)+", "", str(field.annotation).replace("<class '", "").replace("'>", "")
        )
        annotation = annotation.replace("|", "\\|")
        is_secret = "SecretStr" in str(field.annotation) and field.default is not None
        default = "*(secret)*" if is_secret else f"`{field.default}`"
        variable = (prefix + name).upper()
        meaning = (field.description or "").replace("|", "\\|")
        lines.append(f"| `{variable}` | `{annotation}` | {default} | {meaning} |")
    return "\n".join(lines) + "\n"


# ---- command line ---------------------------------------------------------------------------


def _walk(group: Any, prefix: tuple[str, ...]) -> list[tuple[tuple[str, ...], Any]]:
    found: list[tuple[tuple[str, ...], Any]] = []
    for name, child in sorted(getattr(group, "commands", {}).items()):
        if hasattr(child, "commands"):
            found += _walk(child, (*prefix, name))
        else:
            found.append(((*prefix, name), child))
    return found


def _kind(param: Any) -> str:
    return "argument" if getattr(param, "param_type_name", "") == "argument" else "option"


def _param_row(param: Any) -> str:
    if _kind(param) == "argument":
        name, default = f"`{(param.name or '').upper()}`", "required" if param.required else ""
        if not getattr(param, "help", None) and (param.name or "").endswith("_id"):
            return f"| {name} | {default} | The {(param.name or '')[:-3].replace('_', ' ')}'s id. |"
    else:
        name = ", ".join(f"`{o}`" for o in param.opts)
        default = "" if param.default in (None, "", False, ()) else f"`{param.default}`"
        if param.required:
            default = "required"
    help_text = (getattr(param, "help", None) or "").replace("|", "\\|").replace("\n", " ")
    return f"| {name} | {default} | {help_text} |"


def cli_reference() -> str:
    """Every command, with its arguments and options, read from the Typer application."""
    root = typer.main.get_command(cli_app)
    lines = [
        "# Command-line reference",
        "",
        "Generated from the `novelist` command. Run `novelist COMMAND --help` for the same text.",
        "",
        "Most commands are a **client of the REST API**: each calls one API operation, listed beside it,",
        "and a test fails if an operation has no command. A few **operator commands** (`serve`,",
        "`worker`, `db migrate`, `admin token ...`) work on the database or run a process directly.",
        "",
        "## Credentials",
        "",
        "Client commands read the API address and a token from the environment, or from the file",
        "`novelist login` writes (`~/.config/novelist/credentials.json`, readable only by you). No",
        "command takes a token as an argument.",
        "",
        "| Variable | Meaning |",
        "|---|---|",
        "| `NOVELIST_API_URL` | The API's address. Default `http://127.0.0.1:8000`. |",
        "| `NOVELIST_API_TOKEN` | A token. Wins over the saved file. |",
        "| `NOVELIST_API_TOKEN_FILE` | A file holding a token. Used when `NOVELIST_API_TOKEN` is not set. |",
        "| `NOVELIST_CONFIG_DIR` | Where the saved credentials live. Default `$XDG_CONFIG_HOME/novelist`, or `~/.config/novelist` when that is unset. |",
        "| `NOVELIST_BRANCH` | The branch every command reads and changes instead of `main` (the same as `--branch`). |",
        "",
        "## Exit codes",
        "",
        "| Code | Meaning |",
        "|---|---|",
        "| 0 | Success, or the request was accepted. |",
        "| 1 | Failure: not found, a server error, or the server cannot be reached. |",
        "| 2 | Invalid input. |",
        "| 3 | Not allowed: no token, an invalid token, or a role that is too low. |",
        "| 4 | Conflict (a stale edit, a busy novel), or a job that needs a person: `job watch` and "
        "`job stream` end with 4 when a job is cancelled, waiting for approval or paused for budget. |",
        "",
        "## Commands",
        "",
    ]
    for path, command in _walk(root, ()):
        operation = getattr(command.callback, "operation_id", None)
        lines.append(f"### `novelist {' '.join(path)}`")
        lines.append("")
        summary = (command.help or "").strip().split("\n\n")[0].replace("\n", " ")
        lines.append(summary)
        lines.append("")
        if operation:
            lines.append(f"API operation: `{operation}`")
            lines.append("")
        params = [p for p in command.params if p.name not in {"help"}]
        if params:
            lines += ["| Name | Default | Meaning |", "|---|---|---|"]
            lines += [_param_row(p) for p in params]
            lines.append("")
    return "\n".join(lines).rstrip() + "\n"


# ---- REST operations -------------------------------------------------------------------------


def api_reference() -> str:
    """Every operation of the OpenAPI document, grouped by area, with the matching command."""
    import export_openapi

    document = export_openapi.contract()
    root = typer.main.get_command(cli_app)
    command_of: dict[str, str] = {}
    for path, command in _walk(root, ()):
        op = getattr(command.callback, "operation_id", None)
        if op:
            command_of[op] = "novelist " + " ".join(path)
    areas: dict[str, list[tuple[str, str, dict[str, Any]]]] = {}
    for path, item in document["paths"].items():
        for method, operation in item.items():
            tag = (operation.get("tags") or ["other"])[0]
            areas.setdefault(tag, []).append((method.upper(), path, operation))
    lines = [
        "# REST API reference",
        "",
        "Generated from the OpenAPI document (`openapi/openapi.json`). A running server serves the same",
        "document at `/openapi.json` and an interactive reference at `/docs`. Every operation except",
        "the health checks, `/docs`, `/openapi.json`, `GET /v1/info` and `POST /v1/pair/redeem` needs a bearer token; see [Using the REST API](../guides/api.md) for roles,",
        "conventions and examples.",
        "",
    ]
    for tag in sorted(areas):
        lines += [
            f"## {tag}",
            "",
            "| Method and path | What it does | Success | Command |",
            "|---|---|---|---|",
        ]
        for method, path, operation in sorted(areas[tag], key=lambda r: (r[1], r[0])):
            success = ", ".join(s for s in operation["responses"] if s.startswith("2"))
            command = command_of.get(operation["operationId"], "")
            lines.append(
                f"| `{method} {path}` | {operation.get('summary', '')} | {success} | "
                f"{f'`{command}`' if command else ''} |"
            )
        lines.append("")
    return "\n".join(lines).rstrip() + "\n"


_LIMIT_MEANING = {
    "title": "A novel's title",
    "premise": "A novel's premise",
    "style_guide": "A novel's style guide",
    "chapter_outline": "A chapter's outline",
    "scene_brief": "A scene's brief",
    "job_brief": "The brief of a setup job",
    "rule": "One world rule",
    "rules_per_novel": "World rules in one novel",
    "arcs_per_novel": "Arcs in one novel",
    "entity_name": "An entity's name",
    "entity_description": "An entity's description",
    "aliases_per_entity": "Aliases of one entity",
    "thread_text": "A plot thread's text",
    "foreshadowing_text": "A foreshadowing item's text",
    "token_name": "A token's name",
    "grants_per_token": "Novels one token may be granted",
    "prose": "One scene's prose",
    "chapters_per_job": "Chapters one generate job may name",
    "scenes_per_repair": "Scenes one repair job may cover",
}


def limits_reference() -> str:
    lines = [
        "# Limits",
        "",
        "Generated from `novelist.api.limits`. These are the sizes the API enforces, as the numbers a server",
        "reports in `GET /v1/info` (`limits`) so a client can show them before a request fails. Lengths are in",
        "characters. A request over a limit is answered `422` (`request.invalid`) naming the field, never the",
        "value.",
        "",
        "| Limit | Maximum | What it limits |",
        "|---|---|---|",
    ]
    for name, value in LIMITS.items():
        lines.append(
            f"| `{name}` | {value:,} | {_LIMIT_MEANING.get(name, name.replace('_', ' '))} |"
        )
    lines += [
        "",
        "## Money",
        "",
        f"A USD budget is at most **{MAX_JOB_USD:,}** for a job and **{MAX_NOVEL_USD:,}** for a novel, with up",
        'to six decimals, sent as a string (`"2.50"`). They are also reported by `/v1/info` as',
        "`max_job_usd` and `max_novel_usd`.",
        "",
        "## Other numbers worth knowing",
        "",
        "| What | Value |",
        "|---|---|",
        "| Chapters setup may outline | 1 to 40 |",
        "| Scenes per chapter setup may outline | 1 to 12 |",
        "| Repairs the editor tries on one scene before committing it with its unresolved problems | 2 |",
        "| How long an approval gate waits | 24 hours |",
        "| How long an export can be downloaded | 24 hours |",
        "| How long a pairing code works | 10 minutes, once |",
        "| Requests per minute per caller (default, settable) | 600 |",
        "| Failed sign-ins per minute per address (default, settable) | 30 |",
        "| Page size of a list | 1 to 200, default 50 |",
        "| Events per poll | up to 500, default 200 |",
        "| Context budget for one scene's prompt | 12,000 tokens by default |",
        "| Embedding dimension | 1024 (fixed by the database column) |",
        "",
    ]
    return "\n".join(lines)


# Project files that the site shows as pages: (source in the repository, page under project/, title).
_PROJECT_PAGES = {
    "CHANGELOG.md": "changelog.md",
    "CONTRIBUTING.md": "contributing.md",
    "SECURITY.md": "security.md",
    "SUPPORT.md": "support.md",
    "CODE_OF_CONDUCT.md": "code-of-conduct.md",
}
# Links in those files that point at repository files, rewritten to the site's own pages.
_PROJECT_LINKS = {
    "](SECURITY.md)": "](security.md)",
    "](CONTRIBUTING.md)": "](contributing.md)",
    "](SUPPORT.md)": "](support.md)",
    "](CODE_OF_CONDUCT.md)": "](code-of-conduct.md)",
    "](CHANGELOG.md)": "](changelog.md)",
    "](LICENSE)": "](https://github.com/sabadia/novelist/blob/main/LICENSE)",
    "](README.md)": "](https://github.com/sabadia/novelist#readme)",
    "https://novelist.slog.cloud/roadmap/": "../roadmap.md",
    "https://novelist.slog.cloud/development/": "../development.md",
    "https://novelist.slog.cloud/threat-model/": "../threat-model.md",
}


def project_pages() -> dict[str, str]:
    pages: dict[str, str] = {}
    for source, target in _PROJECT_PAGES.items():
        path = ROOT / source
        if not path.exists():
            continue
        text = path.read_text(encoding="utf-8")
        for old, new in _PROJECT_LINKS.items():
            text = text.replace(old, new)
        pages[target] = text
    return pages


def build() -> None:
    if OUTPUT.exists():
        shutil.rmtree(OUTPUT)
    shutil.copytree(SOURCE, OUTPUT)
    reference = OUTPUT / "reference"
    reference.mkdir(exist_ok=True)
    (reference / "configuration.md").write_text(configuration_reference(), encoding="utf-8")
    (reference / "cli.md").write_text(cli_reference(), encoding="utf-8")
    (reference / "api.md").write_text(api_reference(), encoding="utf-8")
    (reference / "limits.md").write_text(limits_reference(), encoding="utf-8")
    project = OUTPUT / "project"
    project.mkdir(exist_ok=True)
    for name, text in project_pages().items():
        (project / name).write_text(text, encoding="utf-8")


if __name__ == "__main__":
    build()
    print(f"Wrote {OUTPUT.relative_to(ROOT)}/")
