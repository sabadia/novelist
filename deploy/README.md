# Deploy, backup and restore

Scripts for running Novelist with Compose on **the machine they run on**. They work with Docker and with Podman
(`COMPOSE="podman compose" RUNTIME=podman`). The full procedure, with what each one does and does not do, is in
[Running Novelist](https://novelist.slog.cloud/guides/operating/).

| Script | What it does |
|---|---|
| `deploy.sh [VERSION]` | Checks `.env` and `models.toml` exist, **takes a backup** if a database is already running, builds the image from this checkout (or, with a version such as `1.3.0`, pulls `ghcr.io/sabadia/novelist:1.3.0`), applies migrations, restarts, runs `smoke.sh`, and **puts the previous image back** if the smoke test fails. Migrations are not undone by a rollback |
| `backup.sh [DIR]` | One PostgreSQL custom-format dump of the whole database (`DIR/novelist-YYYYmmdd-HHMMSSZ.dump`, mode 600 in a mode 700 directory) taken by the database container's own `pg_dump`; `KEEP=14` prunes older ones. Provider keys saved in the database are in it only sealed (unusable without `NOVELIST_SECRET_KEY`); it does **not** contain `.env`, `models.toml`, keys that live only there, or `NOVELIST_SECRET_KEY` |
| `restore.sh FILE` | Restores a dump into an **empty** database (it refuses otherwise and never deletes anything), starts the stack and tells you to run the smoke test |
| `smoke.sh` | Checks the running stack is ready, authenticates, can write, and is not exposed beyond loopback. It leaves an owner token named `smoke-test` and a novel titled "Smoke" behind: revoke and delete them on a stack you keep |
| `test-restore.sh` | Writes a novel, backs it up, restores it into a throwaway database and checks the novel, the schema revision and both extensions came back. CI runs it |
| `logfire/` | A Logfire dashboard definition and alert queries for the worker's traces: see its [README](logfire/README.md) |

```sh
cp .env.example .env && chmod 600 .env          # set POSTGRES_PASSWORD
cp models.example.toml models.toml              # or set models up in the app
deploy/deploy.sh                                # build from this checkout, or: deploy/deploy.sh 1.3.0
deploy/backup.sh
```

Backups are plain dumps and hold private manuscripts: keep copies somewhere you trust, **encrypted**, and never in
the repository. Deleting a novel does not remove it from backups already taken.
