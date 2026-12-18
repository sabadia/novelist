"""The skill, the plugin and the AGENTS.md snippet say only what is true of the code."""

import asyncio
import json
import re
import sys
from pathlib import Path
from typing import cast

import click
import typer.main

from novelist.cli import app
from novelist.mcp.bench import Workbench
from novelist.mcp.server import build_server

ROOT = Path(__file__).resolve().parent.parent
INTEGRATIONS = ROOT / "integrations"
SKILL = INTEGRATIONS / "skills" / "novelist"
sys.path.insert(0, str(ROOT / "scripts"))
import sync_integrations  # noqa: E402

TEXTS = [
    *SKILL.rglob("*.md"),
    INTEGRATIONS / "AGENTS.md",
]


def tools() -> set[str]:
    def no_bench() -> Workbench:
        raise AssertionError("listing the tools calls nothing")

    server = build_server(no_bench)
    return {t.name for t in asyncio.run(server.list_tools())}


def agent_commands() -> set[str]:
    root = cast("click.Group", typer.main.get_command(app))
    return set(cast("click.Group", root.commands["agent"]).commands)


def test_the_skill_has_the_frontmatter_an_agent_needs() -> None:
    text = (SKILL / "SKILL.md").read_text(encoding="utf-8")
    match = re.match(r"^---\nname: (\S+)\ndescription: (.+)\n---\n", text)
    assert match is not None
    name, description = match.groups()
    assert name == "novelist" == SKILL.name and len(description) < 1024


def test_every_tool_the_texts_name_exists() -> None:
    real = tools()
    named = {
        name
        for path in TEXTS
        for name in re.findall(r"\bnovelist_[a-z_]+\b", path.read_text(encoding="utf-8"))
    }
    assert named, "the texts name no tool"
    assert named - real == set(), f"named but not offered: {sorted(named - real)}"


def test_every_command_the_texts_name_exists() -> None:
    real = agent_commands()
    named: set[str] = set()
    for path in TEXTS:
        for match in re.findall(r"novelist agent ([a-z\-|]+)", path.read_text(encoding="utf-8")):
            named |= set(match.split("|"))
    assert named and named <= real, f"named but not a command: {sorted(named - real)}"


def test_every_error_code_in_the_skill_is_a_code_the_server_gives() -> None:
    source = "\n".join(p.read_text(encoding="utf-8") for p in (ROOT / "src").rglob("*.py"))
    codes = set(
        re.findall(
            r"`((?:agent|auth|floor|manuscript|novel|storage|request)\.[a-z_]+)`",
            (SKILL / "references" / "errors.md").read_text(encoding="utf-8"),
        )
    )
    missing = sorted(c for c in codes if f'"{c}"' not in source)
    assert codes and missing == [], f"not in the code: {missing}"


def test_the_plugin_is_valid_and_carries_the_same_skill() -> None:
    plugin = INTEGRATIONS / "claude-code"
    manifest = json.loads((plugin / ".claude-plugin" / "plugin.json").read_text())
    assert re.fullmatch(r"[a-z][a-z0-9-]*", manifest["name"])
    servers = json.loads((plugin / ".mcp.json").read_text())["mcpServers"]
    assert servers["novelist"] == {"command": "novelist", "args": ["mcp"]}
    market = json.loads((ROOT / ".claude-plugin" / "marketplace.json").read_text())
    entry = market["plugins"][0]
    assert (ROOT / entry["source"]).resolve() == plugin.resolve()
    assert not sync_integrations.differs(sync_integrations.SOURCE, sync_integrations.COPY)
