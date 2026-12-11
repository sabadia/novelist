"""Command line: ``python -m evaluation run|blind|score``."""

import argparse
import os
import sys
from pathlib import Path

# Keep the harness quiet and offline-friendly: no startup banner, no daily update check.
os.environ.setdefault("PYDANTIC_AI_NO_BANNER", "1")
os.environ.setdefault("PYDANTIC_AI_NO_VERSION_CHECK", "1")

from pydantic_ai.models import infer_model
from pydantic_ai.usage import UsageLimits

from evaluation.evals import run_comparison_sync
from evaluation.review import blind, score


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="python -m evaluation", description=__doc__)
    sub = parser.add_subparsers(dest="action", required=True)
    run = sub.add_parser("run", help="Run both arms on every fixture and record outputs.json.")
    run.add_argument("directory", type=Path)
    run.add_argument("--model", required=True, help="Pydantic AI model id, e.g. 'test'.")
    run.add_argument(
        "--max-total-tokens",
        type=int,
        help="Per-fixture token ceiling. Required for every model except 'test'.",
    )
    for name in ("blind", "score"):
        step = sub.add_parser(name)
        step.add_argument("directory", type=Path)
        if name == "blind":
            step.add_argument("--seed", type=int, default=0)
    args = parser.parse_args(argv)
    try:
        if args.action == "run":
            if args.model != "test" and args.max_total_tokens is None:
                parser.error("--max-total-tokens is required for a model that can spend money.")
            limits = UsageLimits(total_tokens_limit=args.max_total_tokens)
            run_comparison_sync(infer_model(args.model), args.directory, limits=limits)
        elif args.action == "blind":
            blind(args.directory, args.seed)
        else:
            score(args.directory)
    except (OSError, ValueError, KeyError) as error:
        print(f"Evaluation error: {error}", file=sys.stderr)
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
