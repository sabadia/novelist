# Documentation sources

These Markdown files are the sources of the site at <https://novelist.slog.cloud/>, built with
[Zensical](https://zensical.org/) from `zensical.toml`.

| Folder or file | Holds |
|---|---|
| `index.md`, `getting-started.md`, `install.md`, `faq.md`, `releases.md`, `quality.md`, `roadmap.md`, `development.md`, `architecture.md`, `threat-model.md` | Top-level pages |
| `guides/` | Task guides: writing a novel, the app, tokens and pairing, the command line, the REST API, the cookbook, models and spend, adult fiction, running it, troubleshooting |
| `concepts/` | How it works, the data model, the glossary |
| `reference/` | Hand-written references (errors, events, roles, files). The command-line, REST, configuration and limits references are **generated** |
| `adr/` | Architecture decision records: the choices and their evidence |

The changelog, contributing, security, support and code-of-conduct pages come from the repository's root files.

## Build and preview

```sh
uv run python scripts/build_docs.py      # assembles the git-ignored docs/ and generates the reference pages
uv run zensical build --clean --strict   # builds site/; a broken link or anchor fails
uv run zensical serve                    # a live preview
```

## Rules

- **True of the code.** Take facts from the code, not memory. A registry entry or an ADR "planned" is not a
  shipped feature. Put real command output in examples; run the commands against a real server where no model is needed.
- **Never edit a generated page** (`reference/cli.md`, `api.md`, `configuration.md`, `limits.md`): change the code
  or `scripts/build_docs.py`.
- **Say what was not verified.** A known limit beats a false claim.
- **Check every anchor.** The strict build fails on a broken link or heading anchor.
- **Have it fact-checked.** After a large change, ask an independent reviewer to read the pages against the code
  and report only discrepancies.
- **Format code blocks.** CI runs `ruff format --check .`, which also formats Python blocks inside Markdown.

The site is published to GitHub Pages by `.github/workflows/docs.yml` on every push to `main`.
