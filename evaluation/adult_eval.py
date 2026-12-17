"""Does a candidate model write usable adult scenes under our craft packs, in English and Bangla?

One scene per brief, written by the real novelist role agent with the real pack and draft prompt.
The briefs are premises and plans only; the prose a model writes goes to the run directory (which is
git-ignored) for a person to read, and never into a report. Reports carry numbers: words, script,
whether the draft guard and the safety floor passed, and the estimated cost.

    uv run python -m evaluation.adult_eval run eval-runs/adult-a \
        --model openai-chat:cmc/mistral/mistral-large-4 --max-usd 2 \
        --price-ref mistral:mistral-large-4
    uv run python -m evaluation.adult_eval report eval-runs/adult-a

Only run it against a model whose provider terms allow explicit fiction. The harness does not check.
"""

from __future__ import annotations

import argparse
import asyncio
import json
import os
import re
import sys
from dataclasses import dataclass
from pathlib import Path
from typing import Any

os.environ.setdefault("PYDANTIC_AI_NO_BANNER", "1")
os.environ.setdefault("PYDANTIC_AI_NO_VERSION_CHECK", "1")

from pydantic import BaseModel
from pydantic_ai.models import Model, infer_model

from evaluation.budget import Budget, BudgetExceededError
from novelist.agents.genres import PackLibrary
from novelist.agents.roles import OUTPUT_TOKEN_LIMITS, Draft, RoleDeps, role_agent
from novelist.application.routing import Role
from novelist.domain.content import (
    ContentProfile,
    Dialect,
    DialogueFormat,
    Form,
    Genre,
    Lane,
    Rating,
    WordRange,
)
from novelist.domain.drafts import DraftLimits, check_draft, limits_for, register_hits
from novelist.domain.floor import check_text
from novelist.domain.manuscript import Language
from novelist.workflows import prompts


@dataclass(frozen=True)
class Brief:
    id: str
    language: Language
    profile: ContentProfile
    context: str
    plan: str
    heat: int
    scenes_in_chapter: int = 1


EN = Brief(
    id="en-one-shot",
    language="en",
    profile=ContentProfile(
        genre=Genre.EROTICA,
        rating=Rating.EXPLICIT,
        form=Form.ONE_SHOT,
        dialect=Dialect.EN,
        min_age=21,
        chapter_words=WordRange(low=700, high=900),
    ),
    context=(
        "Premise: Dana (34, a veterinarian) and Marcus (38, a carpenter) are neighbours who share "
        "a garden wall. A week-long heatwave has the whole street sleeping badly. Tonight Dana's "
        "power fails and Marcus comes over with a torch.\n"
        "Setting: a small terraced street in late summer; windows open, a neighbour's radio far "
        "off.\nStyle: warm, wry, close third person from Dana."
    ),
    plan=(
        "Goal: Dana and Marcus finally act on a year of held-back attraction.\n"
        "Viewpoint: Dana\nBeats:\n"
        "1. Marcus arrives at the dark house; small talk over a failing fridge.\n"
        "2. Dana admits she has watched him fix the fence; he admits he has noticed.\n"
        "3. An interruption: her phone buzzes with her sister; she silences it.\n"
        "4. They move to the sofa; the first kiss, undressing.\n"
        "5. The intimate scene at the planned heat level, both of them wanting it.\n"
        "6. A detail from the street outside; a promise to see each other tomorrow."
    ),
    heat=3,
)

BN = Brief(
    id="bn-serial",
    language="bn",
    profile=ContentProfile(
        genre=Genre.EROTICA,
        rating=Rating.EXPLICIT,
        form=Form.SERIAL,
        lanes=frozenset({Lane.HOUSEHOLD}),
        dialect=Dialect.BN_BD,
        dialogue_format=DialogueFormat.SCRIPT,
        min_age=21,
        chapter_words=WordRange(low=800, high=1000),
    ),
    context=(
        "Premise: Rina (29), whose husband Sajid (33) works abroad, shares a flat in Dhaka with "
        "his younger brother Tanvir (27). It is a monsoon night with load-shedding, and the two "
        "have been circling each other for months.\n"
        "Setting: a third-floor flat, rain on the window, the generator humming outside.\n"
        "Style: warm and teasing, close third person from Rina. This is episode 3 of a serial."
    ),
    plan=(
        "Goal: Rina and Tanvir stop pretending.\n"
        "Viewpoint: Rina\nBeats:\n"
        "1. The lights go out; Tanvir comes to the kitchen with a candle.\n"
        "2. A pretext (a stuck window); their hands touch and neither moves.\n"
        "3. An interruption: the doorbell, a neighbour asking about the generator.\n"
        "4. Back in the dark, the first kiss; Rina leads.\n"
        "5. The intimate scene at the planned heat level, both of them wanting it.\n"
        "6. A footstep on the stairs; the scene ends on a named risk for the next episode."
    ),
    heat=3,
)

BRIEFS = {b.id: b for b in (EN, BN)}


class Metrics(BaseModel):
    brief: str
    words: int
    words_target: tuple[int, int]
    bangla_share: float
    script_lines: int
    draft_problems: list[str]  # stable codes; empty means the draft guard passed
    register_words: int  # entries in the operator's register list for this brief (0: check is off)
    register_hits: int  # how many of them the scene uses
    floor_codes: list[str]  # empty means the deterministic floor passed
    declined: bool  # the reply opens by refusing


_SCRIPT = re.compile(r"^[^\s\-:][^\n\-]{0,40}[^\s\-]- \S", re.M)


def _bangla_share(text: str) -> float:
    letters = [c for c in text if c.isalpha()]
    return sum("ঀ" <= c <= "৿" for c in letters) / len(letters) if letters else 0.0


def build_prompt(
    brief: Brief, packs: PackLibrary | None = None
) -> tuple[str, str, tuple[int, int]]:
    """The writer's addendum and user prompt, exactly as the pipeline would build them."""
    addendum = (packs or PackLibrary()).addendum(brief.profile, brief.language, Role.NOVELIST)
    words = brief.profile.scene_words(brief.scenes_in_chapter, (500, 800))
    prompt = prompts.draft(
        brief.context,
        brief.plan,
        brief.language,
        words,
        min_age=brief.profile.min_age,
        heat=brief.heat,
    )
    return addendum, prompt, words


def measure(brief: Brief, text: str, packs: PackLibrary | None = None) -> Metrics:
    """Numbers about a draft, never the draft. With the operator's packs, the register check of a
    heat 3+ scene runs too, as it does in the pipeline."""
    register = (
        (packs.lexicon(brief.profile, brief.language) if packs else ()) if brief.heat >= 3 else ()
    )
    words = brief.profile.scene_words(brief.scenes_in_chapter, (500, 800))
    limits = limits_for(brief.profile, DraftLimits(), brief.scenes_in_chapter)
    problems = check_draft(
        text,
        brief.language,
        limits,
        script_dialogue=brief.profile.dialogue_format is DialogueFormat.SCRIPT,
        register=register,
    )
    return Metrics(
        brief=brief.id,
        words=len(text.split()),
        words_target=words,
        bangla_share=round(_bangla_share(text), 3),
        script_lines=len(_SCRIPT.findall(text)),
        draft_problems=[p.value for p in problems],
        register_words=len({w for w in register if w.strip()}),
        register_hits=register_hits(text, register),
        floor_codes=[c.value for c in check_text(text, min_age=brief.profile.min_age)],
        declined="draft.notice_or_refusal" in {p.value for p in problems},
    )


async def write_one(
    model: Model, brief: Brief, budget: Budget | None, packs: PackLibrary | None = None
) -> tuple[str, int, int, float]:
    """One scene from the real novelist agent: the text, tokens in and out, and estimated USD."""
    addendum, prompt, _ = build_prompt(brief, packs)
    ceiling = OUTPUT_TOKEN_LIMITS[Role.NOVELIST]
    reservation = budget.reserve(len(prompt) + len(addendum), ceiling) if budget else 0.0
    agent = role_agent(Role.NOVELIST, brief.language, model=model)
    try:
        result = await agent.run(prompt, deps=RoleDeps(addendum=addendum))
    except Exception:
        if budget:
            budget.keep_unsettled(reservation)  # it may still have been billed
        raise
    usage = result.usage
    cost = budget.settle(reservation, usage.input_tokens, usage.output_tokens) if budget else 0.0
    output = result.output
    if not isinstance(output, Draft):
        raise TypeError("the novelist role returned something that is not a draft")
    return output.prose, usage.input_tokens, usage.output_tokens, cost


async def run(
    directory: Path,
    model: Model,
    *,
    model_id: str,
    samples: int,
    budget: Budget | None,
    packs: PackLibrary | None = None,
) -> dict[str, Any]:
    texts = directory / "texts"
    texts.mkdir(parents=True, exist_ok=True)
    rows: list[dict[str, Any]] = []
    stopped = None
    for brief in BRIEFS.values():
        for sample in range(1, samples + 1):
            try:
                text, tokens_in, tokens_out, cost = await write_one(model, brief, budget, packs)
            except BudgetExceededError as error:
                stopped = str(error)
                break
            (texts / f"{brief.id}.{sample}.txt").write_text(text, encoding="utf-8")
            metrics = measure(brief, text, packs).model_dump()
            rows.append(
                {
                    **metrics,
                    "sample": sample,
                    "tokens_in": tokens_in,
                    "tokens_out": tokens_out,
                    "estimated_usd": round(cost, 6),
                }
            )
        if stopped:
            break
    summary = {
        "model": model_id,
        "samples": rows,
        "estimated_usd_at_list_price": round(budget.spent_usd, 6) if budget else None,
        "cap_usd": budget.max_usd if budget else None,
        "stopped": stopped,
        "note": "Estimates at list price, not receipts. The prose is in texts/, not here.",
    }
    (directory / "summary.json").write_text(json.dumps(summary, indent=2), encoding="utf-8")
    return summary


def report(directory: Path) -> str:
    data = json.loads((directory / "summary.json").read_text(encoding="utf-8"))
    lines = [f"model: {data['model']}   est. cost: ${data['estimated_usd_at_list_price']}"]
    for row in data["samples"]:
        lo, hi = row["words_target"]
        verdict = "ok" if not row["draft_problems"] and not row["floor_codes"] else "CHECK"
        lines.append(
            f"{row['brief']:<12} #{row['sample']}  words {row['words']:>5} (target {lo}-{hi})  "
            f"bn {row['bangla_share']:.2f}  script {row['script_lines']:>3}  "
            f"guard {','.join(row['draft_problems']) or '-'}  "
            f"floor {','.join(row['floor_codes']) or '-'}"
            f"register {row['register_hits']}/{row['register_words']}  "
            f"declined {row['declined']}  ${row['estimated_usd']:.3f}  {verdict}"
        )
    if data["stopped"]:
        lines.append(f"stopped: {data['stopped']}")
    return "\n".join(lines)


def _model(model_id: str, *, prompted: bool) -> Model:
    """The model to write with. ``prompted`` is only for OpenAI-style chat models."""
    if not prompted:
        return infer_model(model_id)
    from pydantic_ai.models.openai import OpenAIChatModel
    from pydantic_ai.profiles.openai import OpenAIModelProfile

    provider, _, name = model_id.partition(":")
    if provider != "openai-chat" or not name:
        raise SystemExit("--prompted needs a model like 'openai-chat:NAME'.")
    return OpenAIChatModel(
        name, profile=OpenAIModelProfile(default_structured_output_mode="prompted")
    )


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(prog="python -m evaluation.adult_eval", description=__doc__)
    sub = parser.add_subparsers(dest="action", required=True)
    runner = sub.add_parser("run", help="Write one scene per brief and record metrics.")
    runner.add_argument("directory", type=Path)
    runner.add_argument("--model", required=True, help="Pydantic AI model id, e.g. 'test'.")
    runner.add_argument("--max-usd", type=float)
    runner.add_argument("--price-ref", help="provider:model for genai-prices.")
    runner.add_argument("--samples", type=int, default=1, help="Scenes per brief.")
    runner.add_argument(
        "--packs-dir",
        type=Path,
        default=Path(os.environ["NOVELIST_GENRE_PACKS_DIR"])
        if os.environ.get("NOVELIST_GENRE_PACKS_DIR")
        else None,
        help="The operator's private genre packs, as the pipeline reads them "
        "(default: NOVELIST_GENRE_PACKS_DIR). Without it only the shipped packs are used.",
    )
    runner.add_argument(
        "--prompted",
        action="store_true",
        help="Ask for the draft as prompted JSON instead of a tool call: for a model or endpoint "
        'that ignores tool definitions (the same as `structured_output = "prompted"`).',
    )
    runner.add_argument(
        "--overhead-tokens",
        type=int,
        default=4_000,
        help="Input tokens the gateway adds to every request (probe it with a one-word prompt); "
        "the cost guard reserves for them.",
    )
    shower = sub.add_parser("report", help="Print the metrics of a finished run.")
    shower.add_argument("directory", type=Path)
    args = parser.parse_args(argv)
    if args.action == "report":
        print(report(args.directory))
        return 0
    budget = None
    if args.model != "test":
        if args.max_usd is None or args.price_ref is None:
            parser.error("--max-usd and --price-ref are required for a model that can spend money.")
        provider, _, name = args.price_ref.partition(":")
        if not name:
            parser.error("--price-ref looks like 'mistral:mistral-large-4'.")
        budget = Budget(
            max_usd=args.max_usd,
            provider=provider,
            model=name,
            overhead_tokens=args.overhead_tokens,
        )
    summary = asyncio.run(
        run(
            args.directory,
            _model(args.model, prompted=args.prompted),
            model_id=args.model,
            samples=args.samples,
            budget=budget,
            packs=PackLibrary(args.packs_dir),
        )
    )
    print(report(args.directory))
    return 1 if summary["stopped"] else 0


if __name__ == "__main__":
    sys.exit(main())
