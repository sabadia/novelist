"""Measure what prompt caching saves on a real gateway, from the usage the provider reports.

    set -a; . ./.env; set +a
    uv run python -m evaluation.cache_savings models.toml eval-runs/cache-savings --calls 8

It sends ``--calls`` tiny requests that share one large synthetic prefix (unique per run, so no
earlier cache entry can help) to the first Anthropic-protocol model of the file's economy tier, and
prices what the provider reported. The no-cache cost is computed, not measured: a gateway may cache
on its own (the maintainer's did), so a request without our cache setting is not an uncached
baseline. The prefix is synthetic text; no novel content is sent.
"""

from __future__ import annotations

import argparse
import asyncio
import json
import os
import secrets
from decimal import Decimal
from pathlib import Path
from typing import Any

from pydantic_ai import Agent
from pydantic_ai.capabilities import Caching
from pydantic_ai.settings import ModelSettings
from pydantic_ai.usage import RequestUsage

from novelist.adapters.model_config import load_registry
from novelist.adapters.model_registry import Provider, build_model
from novelist.adapters.pricing import PriceBook
from novelist.application.routing import Role


def synthetic_prefix(salt: str, facts: int = 420) -> str:
    lines = [
        f"Fact {i}: the lighthouse keeper of harbour {i} keeps ledger {i * 7919 % 10007} "
        f"and never lies about tide {i % 13}."
        for i in range(facts)
    ]
    return f"STORY FOUNDATION {salt} (synthetic test text).\n" + "\n".join(lines)


async def measure(models_file: Path, calls: int, max_usd: Decimal) -> dict[str, Any]:
    registry = load_registry(models_file, os.environ)
    spec = next(
        s for s in registry.candidates(Role.SUMMARIZER, "en") if s.provider == Provider.ANTHROPIC
    )
    prices = PriceBook()
    prefix = synthetic_prefix(secrets.token_hex(4))
    agent = Agent(
        build_model(spec),
        instructions=prefix,
        capabilities=[Caching(messages=False)],
        model_settings=ModelSettings(max_tokens=40),
    )
    rows: list[dict[str, Any]] = []
    spent = Decimal(0)
    for i in range(calls):
        run_usage = (await agent.run(f"Reply with the single word OK {i}.")).usage
        usage = RequestUsage(
            input_tokens=run_usage.input_tokens,
            cache_write_tokens=run_usage.cache_write_tokens,
            cache_read_tokens=run_usage.cache_read_tokens,
            output_tokens=run_usage.output_tokens,
        )
        actual = prices.cost(spec, usage)
        plain = prices.cost(
            spec, RequestUsage(input_tokens=usage.input_tokens, output_tokens=usage.output_tokens)
        )
        if actual is None or plain is None:
            raise SystemExit("The model has no price entry, so savings cannot be computed.")
        spent += actual
        rows.append(
            {
                "call": i + 1,
                "input_tokens": usage.input_tokens,
                "cache_write_tokens": usage.cache_write_tokens,
                "cache_read_tokens": usage.cache_read_tokens,
                "output_tokens": usage.output_tokens,
                "usd_with_cache": str(actual),
                "usd_without_cache": str(plain),
            }
        )
        if spent > max_usd:
            raise SystemExit("Stopped: the run passed its spending cap.")
    with_cache = sum(Decimal(r["usd_with_cache"]) for r in rows)
    without = sum(Decimal(r["usd_without_cache"]) for r in rows)
    reads = [r for r in rows if r["cache_read_tokens"]]
    hit = (
        1 - Decimal(reads[0]["usd_with_cache"]) / Decimal(reads[0]["usd_without_cache"])
        if reads
        else None
    )
    return {
        "model": spec.model,
        "price_ref": spec.price_ref,
        "calls": rows,
        "usd_with_cache": str(with_cache),
        "usd_without_cache_computed": str(without),
        "saving_over_all_calls": f"{float(1 - with_cache / without):.1%}",
        "saving_on_a_cache_hit": f"{float(hit):.1%}" if hit is not None else None,
        "estimate_note": "List prices from genai-prices, not a gateway invoice.",
    }


def main() -> None:
    parser = argparse.ArgumentParser(prog="python -m evaluation.cache_savings")
    parser.add_argument("models_file", type=Path)
    parser.add_argument("out", type=Path)
    parser.add_argument("--calls", type=int, default=8)
    parser.add_argument("--max-usd", type=Decimal, default=Decimal("0.25"))
    args = parser.parse_args()
    result = asyncio.run(measure(args.models_file, args.calls, args.max_usd))
    args.out.mkdir(parents=True, exist_ok=True)
    (args.out / "savings.json").write_text(json.dumps(result, indent=2) + "\n", encoding="utf-8")
    print(json.dumps({k: v for k, v in result.items() if k != "calls"}, indent=2))
    for row in result["calls"]:
        print(row)


if __name__ == "__main__":
    main()
