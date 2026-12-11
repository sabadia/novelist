# 0004. PostgreSQL with pgvector, full-text search and trigram matching

**Status:** accepted.

## Context
Continuity needs exact queries ("what is true about this character at scene 87?") and fuzzy recall
("where did we mention the signal bell?"), transactionally consistent with the manuscript.

## Decision
PostgreSQL 18 with the pgvector extension, full-text search and `pg_trgm`, accessed through
SQLAlchemy 2 (async) with Alembic migrations. Retrieval combines entity lookup, vector similarity and
keyword/trigram search, merged by reciprocal rank fusion. Redis is not used: Postgres is
intended to cover durable execution (ADR 0003) and change notification.

## Open question: Bangla search
PostgreSQL ships no Bengali text-search configuration that we have verified. Milestone M1 verifies
this and, unless it finds otherwise, Bangla text uses the `simple` configuration plus trigram
matching and vector recall. The embedding model is chosen by English and Bangla recall on an
annotated set, not by reputation.

## Consequences
One datastore to back up and restore. Schema changes go through reviewed migrations.
