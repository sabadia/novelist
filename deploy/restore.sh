#!/usr/bin/env bash
# Restore a backup into an EMPTY Novelist database and bring the stack back.
#
#   deploy/restore.sh backups/novelist-20261213-101500Z.dump
#
# It refuses to touch a database that already has data. To restore over a live installation, take a
# fresh backup first, then remove the volume yourself (`docker compose down -v`), start only the
# database (`docker compose up -d db`), and run this. Nothing here deletes anything.
set -euo pipefail
COMPOSE=${COMPOSE:-docker compose}
FILE=${1:?usage: deploy/restore.sh BACKUP.dump}
test -r "$FILE" || { echo "cannot read $FILE" >&2; exit 2; }

$COMPOSE up -d db >/dev/null
for _ in $(seq 1 60); do $COMPOSE exec -T db pg_isready -U novelist -d novelist >/dev/null 2>&1 && break; sleep 2; done

TABLES=$($COMPOSE exec -T db psql -U novelist -d novelist -tAc \
  "select count(*) from information_schema.tables where table_schema in ('public','dbos')" | tr -d '\r ')
if [ "$TABLES" != "0" ]; then
  echo "the database is not empty ($TABLES tables); refusing to restore over it" >&2
  exit 3
fi
$COMPOSE stop api worker >/dev/null 2>&1 || true
$COMPOSE exec -T db pg_restore -U novelist -d novelist --no-owner --exit-on-error < "$FILE"
echo "restored $FILE"
$COMPOSE up -d >/dev/null
echo "started the stack; run deploy/smoke.sh to check it"
