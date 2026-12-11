# 0001. A Python modular monolith

**Status:** accepted.

## Context
Novelist must run long jobs that survive HTTP disconnects, be easy to self-host, and share its
business rules between a REST API and a CLI.

## Decision
One Python package with layered modules (see [architecture](../architecture.md)), shipped as one image
that runs as two processes: an API process and a worker process. Both use the same code and database
schema.

## Consequences
- Business rules live once, in inner layers; an import-linter contract keeps the layers honest.
- Self-hosting needs one image and one database.
- Scaling API and worker independently is possible later because they are separate processes.

## Revisit when
Independently deployed services show a measured operational benefit.
