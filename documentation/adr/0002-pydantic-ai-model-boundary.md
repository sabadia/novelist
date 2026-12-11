# 0002. Pydantic AI at the model boundary

**Status:** accepted.

## Context
The system calls several providers (Anthropic, OpenAI-compatible endpoints, Google Gemini and local
models) with typed inputs and outputs, and must control cost.

## Decision
Use Pydantic AI for model access: typed structured output, provider-agnostic models, fallback between
models, usage limits, prompt caching and provider batch APIs, embeddings, and evaluation datasets.
The application, not the framework, decides what context a call receives, how often it retries, and
what a call is allowed to publish.

## Alternatives considered
- **LangGraph / Deep Agents:** a second framework with its own checkpointer that would duplicate the
  database state the application must own anyway.
- **Pydantic Graph as the orchestrator:** as of version 2.80 it exposes graph building and
  execution but no persistence API, and the novel pipeline is a fixed sequence that reads better as
  ordinary step code under a durable-execution engine (ADR 0003).
- **Direct provider SDKs:** the fallback if an adapter cannot represent a provider capability.

## Consequences
Provider differences stay behind one interface. Cost features (caching, batch) are used through the
framework rather than reimplemented.
