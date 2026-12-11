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
[configuration reference](reference/configuration.md). Model-provider keys are read by each provider's
own SDK from its standard environment variables, not through Novelist settings.
