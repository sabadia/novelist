"""Commands for whoever runs the system: migrate the database, run the worker."""

from __future__ import annotations

import typer

from novelist.adapters.db.engine import create_engine
from novelist.adapters.db.migrate import upgrade
from novelist.adapters.durable.runtime import run_worker
from novelist.cli.common import run
from novelist.config import get_settings


def register(app: typer.Typer) -> None:
    db = typer.Typer(help="Database operations.", no_args_is_help=True)

    @db.command("migrate")
    def migrate() -> None:
        """Bring the database schema up to date."""

        async def go() -> None:
            engine = create_engine(get_settings())
            try:
                await upgrade(engine)
            finally:
                await engine.dispose()

        run(go)
        typer.echo("database is up to date")

    app.add_typer(db, name="db")

    @app.command()
    def worker() -> None:
        """Run the worker that executes queued jobs. It needs NOVELIST_MODELS_FILE."""
        run_worker(get_settings())
