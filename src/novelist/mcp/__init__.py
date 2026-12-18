"""The Model Context Protocol server: Novelist for any LLM agent that speaks MCP (ADR 0013).

Every tool calls the REST API, so authorisation, the boundary that keeps an agent token away from
Novelist's own agents, the error codes and the privacy of prose exist once, in the API. The server
only offers the operations an outside agent may use: an operation the contract marks
``x-novelist-agent: denied`` is not in the catalog at all.
"""
