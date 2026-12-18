"""Commands for whoever runs the system: serve the API, run the worker, migrate, manage tokens."""

from __future__ import annotations

import datetime as dt
import json
from typing import Annotated

import typer

from novelist.adapters.db.engine import create_engine, session_factory
from novelist.adapters.db.migrate import upgrade
from novelist.adapters.db.repositories import SqlUnitOfWork
from novelist.adapters.durable.runtime import run_worker
from novelist.application.ports import NotFoundError
from novelist.cli.common import INVALID, fail, parse_id, run
from novelist.config import get_settings
from novelist.domain.auth import Role, TokenRecord, new_token
from novelist.domain.ids import new_id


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
        """Run the worker that executes queued jobs.

        It uses the model configuration saved on the server, or NOVELIST_MODELS_FILE if none is.
        """
        run_worker(get_settings())

    @app.command()
    def serve(
        host: Annotated[str | None, typer.Option(help="Interface to listen on.")] = None,
        port: Annotated[int | None, typer.Option(help="Port to listen on.")] = None,
    ) -> None:
        """Run the REST API. It listens on loopback unless you say otherwise."""
        import uvicorn

        settings = get_settings()
        uvicorn.run(
            "novelist.api.app:create_app",
            factory=True,
            host=host or settings.api_host,
            port=port or settings.api_port,
            log_level="info",
        )

    admin = typer.Typer(
        help="Operator commands that work on the database directly.", no_args_is_help=True
    )
    tokens = typer.Typer(
        help="Make the first token, or recover when none works.", no_args_is_help=True
    )

    def parse_grant(value: str) -> tuple[str, Role]:
        novel, _, role = value.partition(":")
        try:
            return parse_id(novel), Role(role or Role.EDITOR.value)
        except ValueError:
            fail(f"{value!r} is not NOVEL_ID or NOVEL_ID:viewer|editor|owner.", INVALID)

    @tokens.command("create")
    def token_create(
        name: Annotated[str, typer.Argument(help="What the token is for, e.g. 'flutter app'.")],
        role: Annotated[Role, typer.Option(help="The most the token can do.")] = Role.EDITOR,
        novel: Annotated[
            list[str] | None,
            typer.Option(help="A novel it may reach: NOVEL_ID or NOVEL_ID:role. Repeatable."),
        ] = None,
        expires_in_days: Annotated[
            int | None,
            typer.Option(
                min=1,
                max=3650,
                help="Days until the token stops working. Default: it does not expire.",
            ),
        ] = None,
        adult_content: Annotated[
            bool,
            typer.Option("--adult-content", help="Let the token see and write explicit novels."),
        ] = False,
        agent: Annotated[
            bool,
            typer.Option(
                "--agent", help="For an outside LLM agent; it cannot start Novelist's own agents."
            ),
        ] = False,
        as_json: Annotated[bool, typer.Option("--json", help="Print JSON.")] = False,
    ) -> None:
        """Make a token and print it once. Only its digest is kept, so it cannot be shown again."""
        grants = dict(parse_grant(v) for v in novel or [])

        async def go() -> tuple[str, str]:
            secret, digest = new_token()
            record = TokenRecord(
                id=new_id(),
                name=name,
                role=role,
                expires_at=None
                if expires_in_days is None
                else dt.datetime.now(dt.UTC) + dt.timedelta(days=expires_in_days),
                grants=grants,
                adult_content_at=dt.datetime.now(dt.UTC) if adult_content else None,
                agent=agent,
            )
            engine = create_engine(get_settings())
            try:
                async with SqlUnitOfWork(session_factory(engine)) as uow:
                    for novel_id in grants:
                        if await uow.manuscript.get_novel(novel_id) is None:
                            raise NotFoundError(f"novel {novel_id} not found")
                    await uow.tokens.create(record, digest)
                    await uow.commit()
            finally:
                await engine.dispose()
            return record.id, secret

        token_id, secret = run(go)
        typer.echo(json.dumps({"id": token_id, "token": secret}) if as_json else secret)

    @tokens.command("list")
    def token_list(
        as_json: Annotated[bool, typer.Option("--json", help="Print JSON.")] = False,
    ) -> None:
        """List tokens (never their secrets)."""

        async def go() -> list[TokenRecord]:
            engine = create_engine(get_settings())
            try:
                async with SqlUnitOfWork(session_factory(engine)) as uow:
                    return await uow.tokens.page(limit=200)
            finally:
                await engine.dispose()

        records = run(go)
        if as_json:
            typer.echo(
                json.dumps(
                    [
                        {
                            "id": r.id,
                            "name": r.name,
                            "role": r.role.value,
                            "revoked": r.revoked,
                            "expires_at": r.expires_at and r.expires_at.isoformat(),
                            "grants": {k: v.value for k, v in r.grants.items()},
                        }
                        for r in records
                    ]
                )
            )
            return
        for r in records:
            state = "revoked" if r.revoked else "active"
            typer.echo(f"{r.id}  {r.role.value:<7} {state:<8} {r.name}")

    @tokens.command("revoke")
    def token_revoke(token_id: Annotated[str, typer.Argument()]) -> None:
        """Stop a token working, at once."""
        token_id = parse_id(token_id)

        async def go() -> None:
            engine = create_engine(get_settings())
            try:
                async with SqlUnitOfWork(session_factory(engine)) as uow:
                    await uow.tokens.revoke(token_id)
                    await uow.commit()
            finally:
                await engine.dispose()

        run(go)
        typer.echo("revoked")

    admin.add_typer(tokens, name="token")
    app.add_typer(admin, name="admin")
