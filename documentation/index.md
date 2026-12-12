# Novelist

Novelist is an open-source (Apache-2.0) backend for an AI novelist. The goal is a system that plans,
writes, edits and revises long novels in English and Bangla, keeps canon consistent across hundreds of
chapters, and can resume interrupted work. It will be driven by a REST API and an equivalent CLI, and it
is designed to back a future Flutter app.

!!! warning "Early development"
    The narrative-memory layer (schema, canon, validators, retrieval, context builder) and the LLM
    layer (model routing, spend ledger, prompts, caching, telemetry) exist. There is no generation
    pipeline, REST API or CLI beyond `novelist version` yet. Pages here describe what is built;
    planned work is tracked in the [project board](https://github.com/users/sabadia/projects/7).

Start with [Getting started](getting-started.md) to run the checks locally, or read the
[architecture](architecture.md) overview for how the code is organised.
