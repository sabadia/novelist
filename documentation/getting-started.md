# Getting started

You need Python 3.12 or newer and [uv](https://docs.astral.sh/uv/).

```sh
git clone https://github.com/sabadia/novelist.git
cd novelist
uv sync
uv run novelist version
```

## Run the checks

These are the same commands CI runs.

```sh
uv run ruff format --check .
uv run ruff check .
uv run ty check
uv run lint-imports
uv run pytest
```

## Configuration

Settings come from `NOVELIST_*` environment variables or a `.env` file. See the
[configuration reference](reference/configuration.md).

Model chains are declared per tier in a TOML file named by `NOVELIST_MODELS_FILE`; start from
`models.example.toml` in the repository root and keep your copy as `models.toml`, which is
git-ignored. An entry never holds a key: it names the environment variable that does
(`api_key_env`), and loading fails, naming only the variable, if it is unset. See
[ADR 0009](adr/0009-llm-layer.md) for how tiers, fallback and spend limits behave.
