"""Command line. Most commands are a client of the REST API (ADR 0006): each is one API operation,
and a test fails if an operation has none. A few are for whoever runs the system and work directly
on the database: `serve`, `worker`, `db migrate` and `admin token`. Exit codes: 0 success or
accepted, 1 execution failure, 2 input validation, 3 access failure, 4 conflict or author action
required.
"""

from typing import Annotated

import typer

from novelist import __version__
from novelist.cli import (
    agent,
    bible,
    branch,
    canon,
    config,
    export,
    impact,
    job,
    manuscript,
    mcp,
    novel,
    operator,
    provider,
    repair,
    story,
    system,
    tokens,
)
from novelist.cli.client import SELECTED

app = typer.Typer(
    name="novelist",
    help="Write long novels with an AI novelist.",
    no_args_is_help=True,
    add_completion=False,
)
app.add_typer(novel.app, name="novel")
app.add_typer(agent.app, name="agent")
app.add_typer(job.app, name="job")
app.add_typer(bible.entity, name="entity")
app.add_typer(bible.rules, name="rules")
app.add_typer(bible.arcs, name="arcs")
app.add_typer(story.thread, name="thread")
app.add_typer(story.foreshadow, name="foreshadow")
app.add_typer(manuscript.chapter, name="chapter")
app.add_typer(manuscript.scene, name="scene")
app.add_typer(manuscript.text, name="text")
app.add_typer(manuscript.revision, name="revision")
app.add_typer(branch.app, name="branch")
app.add_typer(canon.app, name="canon")
app.add_typer(export.app, name="export")
app.add_typer(impact.app, name="impact")
app.add_typer(repair.app, name="repair")
app.add_typer(tokens.app, name="token")
app.add_typer(provider.app, name="provider")
app.add_typer(config.app, name="config")
app.add_typer(config.limits, name="limits")
app.command("secret-store")(provider.secret_store)
app.command("audit")(provider.audit)
system.register(app)
operator.register(app)
mcp.register(app)


@app.callback()
def main(
    branch: Annotated[
        str | None,
        typer.Option(
            "--branch",
            envvar="NOVELIST_BRANCH",
            help="Read and change this branch of the novel instead of main.",
        ),
    ] = None,
) -> None:
    """Novelist command line."""
    SELECTED["branch"] = branch


@app.command()
def version() -> None:
    """Print the installed version."""
    typer.echo(__version__)
