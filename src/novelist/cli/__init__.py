"""Command line. In this milestone it drives the pipeline directly against a local database and
worker; the REST client mode arrives with the API (ADR 0006). Exit codes follow that contract:
0 success or accepted, 1 execution failure, 2 input validation, 3 access failure, 4 conflict or
author action required.
"""

import typer

from novelist import __version__
from novelist.cli import job, novel, operator

app = typer.Typer(
    name="novelist",
    help="Write long novels with an AI novelist.",
    no_args_is_help=True,
    add_completion=False,
)
app.add_typer(novel.app, name="novel")
app.add_typer(job.app, name="job")
operator.register(app)


@app.callback()
def main() -> None:
    """Novelist command line."""


@app.command()
def version() -> None:
    """Print the installed version."""
    typer.echo(__version__)
