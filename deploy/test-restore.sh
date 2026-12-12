#!/usr/bin/env bash
# Prove a backup restores: write data through the API, back it up, restore it into a brand-new empty
# database (a separate throwaway container, never the live one), and read the data back.
#   deploy/test-restore.sh      # needs the stack from compose.yaml to be running
set -euo pipefail
COMPOSE=${COMPOSE:-docker compose}
RUNTIME=${RUNTIME:-docker}
PORT=${API_HOST_PORT:-$(grep -E '^API_HOST_PORT=' .env 2>/dev/null | cut -d= -f2 || true)}
URL="http://127.0.0.1:${PORT:-8000}"
WORK=$(mktemp -d)
NAME="novelist-restore-check-$$"
trap '$RUNTIME rm -f "$NAME" >/dev/null 2>&1 || true; rm -rf "$WORK"' EXIT

TOKEN=$($COMPOSE exec -T api novelist admin token create restore-test --role owner | head -1 | tr -d '\r')
TITLE="Restore check $(date -u +%s)"
curl -sf -H "Authorization: Bearer $TOKEN" -H 'Content-Type: application/json' \
  -d "{\"title\":\"$TITLE\",\"language\":\"bn\"}" "$URL/v1/novels" >/dev/null

DUMP=$(deploy/backup.sh "$WORK")
test -s "$DUMP"
MODE=$(stat -c '%a' "$DUMP" 2>/dev/null || stat -f '%Lp' "$DUMP")
test "$MODE" = "600" || { echo "backup is mode $MODE, not 600" >&2; exit 1; }

# A second, empty database from the same image.
$RUNTIME run -d --name "$NAME" -e POSTGRES_USER=novelist -e POSTGRES_PASSWORD=restore-check \
  -e POSTGRES_DB=novelist docker.io/pgvector/pgvector:pg18 >/dev/null
for _ in $(seq 1 60); do $RUNTIME exec "$NAME" pg_isready -U novelist -d novelist >/dev/null 2>&1 && break; sleep 2; done
sleep 2
$RUNTIME exec -i "$NAME" pg_restore -U novelist -d novelist --no-owner --exit-on-error < "$DUMP"

COUNT=$($RUNTIME exec "$NAME" psql -U novelist -d novelist -tAc "select count(*) from novels where title = '$TITLE'" | tr -d '\r ')
test "$COUNT" = "1" || { echo "the novel is not in the restored database" >&2; exit 1; }
LIVE=$($COMPOSE exec -T db psql -U novelist -d novelist -tAc "select version_num from alembic_version" | tr -d '\r ')
GOT=$($RUNTIME exec "$NAME" psql -U novelist -d novelist -tAc "select version_num from alembic_version" | tr -d '\r ')
test "$LIVE" = "$GOT" || { echo "schema revision differs: $LIVE vs $GOT" >&2; exit 1; }
EXT=$($RUNTIME exec "$NAME" psql -U novelist -d novelist -tAc "select count(*) from pg_extension where extname in ('vector','pg_trgm')" | tr -d '\r ')
test "$EXT" = "2" || { echo "extensions missing after restore" >&2; exit 1; }
echo "restore ok: the novel, schema revision $GOT and both extensions came back"
