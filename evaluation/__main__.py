"""Command line: ``python -m evaluation run|blind|page|score``."""

import argparse
import os
import sys
from decimal import Decimal
from pathlib import Path

# Keep the harness quiet and offline-friendly: no startup banner, no daily update check.
os.environ.setdefault("PYDANTIC_AI_NO_BANNER", "1")
os.environ.setdefault("PYDANTIC_AI_NO_VERSION_CHECK", "1")

from pydantic_ai.models import infer_model
from pydantic_ai.usage import UsageLimits

from evaluation.budget import Budget
from evaluation.evals import run_comparison_sync
from evaluation.fixtures import Fixture, load_fixtures
from evaluation.review import blind, score
from evaluation.review_page import build_review_page


def _budget(args: argparse.Namespace, parser: argparse.ArgumentParser) -> Budget | None:
    if args.model == "test":
        return None
    if args.max_usd is None or args.price_ref is None:
        parser.error("--max-usd and --price-ref are required for a model that can spend money.")
    provider, _, model = args.price_ref.partition(":")
    if not model:
        parser.error("--price-ref must look like 'anthropic:claude-sonnet-5-5'.")
    return Budget(max_usd=args.max_usd, provider=provider, model=model)


def _fixtures(selected: str | None, parser: argparse.ArgumentParser) -> list[Fixture] | None:
    if selected is None:
        return None
    known = {fixture.id: fixture for fixture in load_fixtures()}
    ids = [item.strip() for item in selected.split(",") if item.strip()]
    unknown = [item for item in ids if item not in known]
    if unknown or not ids or len(set(ids)) != len(ids):
        parser.error(f"--fixtures needs distinct known ids; got {selected!r}.")
    return [known[item] for item in ids]


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="python -m evaluation", description=__doc__)
    sub = parser.add_subparsers(dest="action", required=True)
    run = sub.add_parser("run", help="Run both arms on every fixture and record outputs.json.")
    run.add_argument("directory", type=Path)
    run.add_argument("--model", required=True, help="Pydantic AI model id, e.g. 'test'.")
    run.add_argument("--max-usd", type=float, help="Run-level spending cap at list price.")
    run.add_argument(
        "--price-ref",
        help="Price lookup as provider:model for genai-prices, e.g. anthropic:claude-sonnet-5-5.",
    )
    run.add_argument("--max-total-tokens", type=int, help="Optional per-fixture token ceiling.")
    run.add_argument("--max-concurrency", type=int, default=2)
    run.add_argument("--fixtures", help="Comma-separated fixture ids to run (default: all).")
    blind_cmd = sub.add_parser("blind", help="Pair the arms anonymously for review.")
    blind_cmd.add_argument("directory", type=Path)
    blind_cmd.add_argument("--seed", type=int, default=0)
    page = sub.add_parser("page", help="Build review.html for rating the blinded pairs.")
    page.add_argument("directory", type=Path)
    score_cmd = sub.add_parser("score", help="Validate ratings.json and write summary.json.")
    score_cmd.add_argument("directory", type=Path)
    score_cmd.add_argument("--reviewers", type=int, default=2, help="Reviews required per sample.")
    sub.add_parser(
        "impact",
        help="Score impact analysis on the hand-labelled chronologies (no model, no cost).",
    )
    cont = sub.add_parser(
        "continuity",
        help="Run the continuity traps through the pipeline with a real model (spends money).",
    )
    cont.add_argument("--models-file", type=Path, required=True, help="The operator's models.toml.")
    cont.add_argument(
        "--database-url", required=True, help="An EMPTY, disposable postgresql+asyncpg:// database."
    )
    cont.add_argument("--max-usd", type=Decimal, required=True, help="Hard cap for the whole run.")
    cont.add_argument("--fixtures", help="Comma-separated fixture ids (default: all sixteen).")
    cont.add_argument("--detect-only", action="store_true", help="Skip the generation half.")
    cont.add_argument("--out", type=Path, help="Write the results as JSON here.")
    judge = sub.add_parser(
        "judge", help="Score the human-rated samples with a model and compare (spends money)."
    )
    judge.add_argument("runs", type=Path, nargs="+", help="Run directories with review+ratings.")
    judge.add_argument("--models-file", type=Path, required=True)
    judge.add_argument("--database-url", required=True, help="An empty, disposable database.")
    judge.add_argument("--max-usd", type=float, required=True, help="Hard cap for the whole run.")
    judge.add_argument("--out", type=Path, help="Write the scores and the report as JSON here.")
    ed = sub.add_parser(
        "editor",
        help="Polish human-rated samples with the editor role and re-judge (spends money).",
    )
    ed.add_argument("runs", type=Path, nargs="+")
    ed.add_argument("--baseline", type=Path, required=True, help="A saved judge run (JSON).")
    ed.add_argument("--models-file", type=Path, required=True)
    ed.add_argument("--database-url", required=True, help="An empty, disposable database.")
    ed.add_argument("--max-usd", type=float, required=True)
    ed.add_argument("--limit", type=int, help="Polish at most this many scenes.")
    ed.add_argument("--out", type=Path)
    args = parser.parse_args(argv)
    try:
        if args.action == "impact":
            from evaluation.impact_eval import evaluate, render

            print(render(evaluate()))
        elif args.action == "continuity":
            import asyncio

            from evaluation import continuity_eval

            chosen = [i.strip() for i in args.fixtures.split(",")] if args.fixtures else None
            results = asyncio.run(
                continuity_eval.run(
                    continuity_eval.load(chosen),
                    models_file=args.models_file,
                    environ=dict(os.environ),
                    database_url=args.database_url,
                    max_usd=args.max_usd,
                    generate=not args.detect_only,
                )
            )
            print(continuity_eval.render(results))
            if args.out:
                continuity_eval.save(results, args.out)
        elif args.action == "judge":
            import asyncio
            import json as _json

            from evaluation import judge_eval

            items = judge_eval.load_rated(args.runs)
            scored, spent = asyncio.run(
                judge_eval.run_judge(
                    items,
                    models_file=args.models_file,
                    environ=dict(os.environ),
                    database_url=args.database_url,
                    max_usd=args.max_usd,
                )
            )
            print(_json.dumps(judge_eval.by_language(scored), ensure_ascii=False, indent=1))
            print(f"spent USD {spent:.4f} on {len(scored)} of {len(items)} samples")
            if args.out:
                judge_eval.save(scored, spent, args.out)
        elif args.action == "editor":
            import asyncio
            import json as _json

            from evaluation import editor_eval

            base = editor_eval.load_baseline(args.baseline, args.runs)[: args.limit]
            pairs, spent = asyncio.run(
                editor_eval.run_polish(
                    base,
                    models_file=args.models_file,
                    environ=dict(os.environ),
                    database_url=args.database_url,
                    max_usd=args.max_usd,
                )
            )
            report = {"spent_usd": round(spent, 4), "summary": editor_eval.summarize(pairs)}
            print(_json.dumps(report, ensure_ascii=False, indent=1))
            if args.out:
                rows = [
                    {
                        "run": p.item.run,
                        "sample": p.item.sample,
                        "language": p.item.language,
                        "before": p.before,
                        "after": p.after,
                        "words": [p.words_before, p.words_after],
                    }
                    for p in pairs
                ]
                text = _json.dumps({**report, "pairs": rows}, ensure_ascii=False, indent=1)
                args.out.write_text(text + "\n", encoding="utf-8")
        elif args.action == "run":
            budget = _budget(args, parser)
            fixtures = _fixtures(args.fixtures, parser)
            limits = UsageLimits(total_tokens_limit=args.max_total_tokens)
            run_comparison_sync(
                infer_model(args.model),
                args.directory,
                fixtures=fixtures,
                limits=limits,
                budget=budget,
                max_concurrency=args.max_concurrency,
            )
            if budget:
                spent, cap = budget.spent_usd, budget.max_usd
                print(f"Estimated spend at list price: ${spent:.4f} of ${cap:.2f}")
        elif args.action == "blind":
            blind(args.directory, args.seed)
        elif args.action == "page":
            print(build_review_page(args.directory))
        else:
            score(args.directory, args.reviewers)
    except (OSError, ValueError, KeyError, RuntimeError) as error:
        print(f"Evaluation error: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
