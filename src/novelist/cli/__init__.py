"""Command-line interface: an HTTP client of the REST API plus operator commands."""

import typer

from novelist import __version__

app = typer.Typer(
    name="novelist",
    help="Write long novels with an AI novelist.",
    no_args_is_help=True,
    add_completion=False,
)


@app.callback()
def main() -> None:
    """Novelist command line."""


@app.command()
def version() -> None:
    """Print the installed version."""
    typer.echo(__version__)
