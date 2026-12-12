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

## Bangla search (verified in M1)
PostgreSQL 18.7 ships no Bengali text-search configuration (the Indic ones it does have are
`hindi`, `nepali` and `tamil`). Bangla text therefore uses the `simple` configuration, which splits
Bangla words correctly but does not stem: a search for `ঘণ্টাঘর` does not full-text match
`ঘণ্টাঘরে`. Trigram matching covers that gap (similarity 0.70 between those two words, and 0.88 for the
shorter word against a sentence containing the longer), so every passage
is indexed for both full-text and trigram search, and recall merges the two with entity mentions by
reciprocal rank fusion. An integration test fails if PostgreSQL ever adds a Bengali configuration,
so this choice is revisited then.

Vector recall is not built yet. The embedding model is chosen by English and Bangla recall on an
annotated set, not by reputation, and its output size fixes the width of the vector column.

## Consequences
One datastore to back up and restore. Schema changes go through reviewed migrations.
