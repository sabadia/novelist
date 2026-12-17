"""Bring a ``models.toml`` file into the database: one provider connection for each endpoint the
file uses, with its key taken from the environment variable the file names, and the model
configuration pointing at those connections.

Only names of environment variables ever appear in what this reports, never their values.
"""

from __future__ import annotations

import re
from collections.abc import Mapping
from dataclasses import dataclass, field
from pathlib import Path
from urllib.parse import urlsplit

from novelist.adapters.model_config import ModelsFile, read_models_file
from novelist.adapters.secret_box import provider_context
from novelist.application.ports import SecretBox, UnitOfWork
from novelist.domain.admin import ProviderRecord, last_four
from novelist.domain.modelconfig import EmbeddingEntry, ModelEntry, ModelsConfig


@dataclass
class ImportSummary:
    connections_created: int = 0
    connections_reused: int = 0
    keys_stored: int = 0
    notes: list[str] = field(default_factory=list)


def _name(provider: str, base_url: str | None, taken: set[str]) -> str:
    host = (urlsplit(base_url).hostname if base_url else None) or "default"
    base = re.sub(r"[^A-Za-z0-9._-]+", "-", f"{provider}-{host}").strip("-")[:70]
    name, n = base, 1
    while name.casefold() in taken:
        n += 1
        name = f"{base}-{n}"
    taken.add(name.casefold())
    return name


async def import_models_file(
    uow: UnitOfWork,
    box: SecretBox,
    path: Path,
    environ: Mapping[str, str],
    *,
    created_by: str | None,
) -> tuple[ModelsConfig, ImportSummary]:
    """Create the connections the file needs (reusing one with the same kind and base URL) and
    return the configuration that refers to them. Nothing is committed."""
    parsed: ModelsFile = read_models_file(path)
    existing = await uow.providers.all()
    taken = {r.name.casefold() for r in existing}
    ids: dict[tuple[str, str], str] = {(r.provider, r.base_url or ""): r.id for r in existing}
    summary = ImportSummary()

    async def connection(kind: str, base_url: str | None, key_env: str | None) -> str:
        key = (kind, base_url or "")
        if key in ids:
            summary.connections_reused += 1
            return ids[key]
        secret = environ.get(key_env, "") if key_env else ""
        sealed: bytes | None = None
        hint: str | None = None
        record: ProviderRecord = await uow.providers.create(
            name=_name(kind, base_url, taken),
            provider=kind,
            base_url=base_url,
            key_blob=None,
            key_last4=None,
            created_by=created_by,
        )
        if secret and box.configured:
            sealed, hint = box.seal(secret, provider_context(record.id)), last_four(secret)
            record = await uow.providers.set_key(record.id, blob=sealed, last4=hint)
            summary.keys_stored += 1
        elif key_env and kind != "ollama":
            why = "the variable is not set" if not secret else "the server has no secret key"
            summary.notes.append(f"No key stored for {record.name}: {why} ({key_env}).")
        summary.connections_created += 1
        ids[key] = record.id
        return record.id

    tiers: dict = {}
    for tier, entries in parsed.tiers.items():
        chain = []
        for e in entries:
            provider_id = await connection(e.provider.value, e.base_url, e.api_key_env)
            chain.append(_entry(e, provider_id))
        tiers[tier.value] = chain
    embedding = None
    if parsed.embedding is not None:
        e = parsed.embedding
        provider_id = await connection("openai-compatible", e.base_url, e.api_key_env)
        embedding = EmbeddingEntry(
            provider_id=provider_id, model=e.model, dimension=e.dimension, uncensored=e.uncensored
        )
    classifier = None
    if parsed.classifier is not None:
        c = parsed.classifier
        provider_id = await connection(c.provider.value, c.base_url, c.api_key_env)
        classifier = _entry(c, provider_id)
    return ModelsConfig(tiers=tiers, embedding=embedding, classifier=classifier), summary


def _entry(e, provider_id: str) -> ModelEntry:  # e: a parsed models-file entry
    return ModelEntry(
        provider_id=provider_id,
        model=e.model,
        price_ref=e.price_ref,
        input_usd_per_mtok=e.input_usd_per_mtok,
        output_usd_per_mtok=e.output_usd_per_mtok,
        batch_cost_factor=e.batch_cost_factor,
        reasoning_in_output=e.reasoning_in_output,
        uncensored=e.uncensored,
        structured_output=e.structured_output,
    )
