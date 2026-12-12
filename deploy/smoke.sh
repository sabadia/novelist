#!/usr/bin/env bash
# Smoke test of a running Compose stack: ready, authenticated, can write, database not exposed.
#   deploy/smoke.sh                 # uses `docker compose`; COMPOSE="podman compose" deploy/smoke.sh
set -euo pipefail
COMPOSE=${COMPOSE:-docker compose}
PORT=${API_HOST_PORT:-$(grep -E '^API_HOST_PORT=' .env 2>/dev/null | cut -d= -f2 || true)}
URL="http://127.0.0.1:${PORT:-8000}"

echo "ready?"
for _ in $(seq 1 60); do curl -sf -m 3 "$URL/readyz" >/dev/null && break; sleep 2; done
curl -sf -m 3 "$URL/readyz" | grep -q '"ready"'

echo "unauthenticated requests are refused"
test "$(curl -s -o /dev/null -w '%{http_code}' "$URL/v1/novels")" = 401

echo "a token made inside the container works"
TOKEN=$($COMPOSE exec -T api novelist admin token create smoke-test --role owner | head -1 | tr -d '\r')
case "$TOKEN" in nvl_*) ;; *) echo "no token" >&2; exit 1;; esac
code=$(curl -s -o /dev/null -w '%{http_code}' -H "Authorization: Bearer $TOKEN" \
  -H 'Content-Type: application/json' -d '{"title":"Smoke","language":"en"}' "$URL/v1/novels")
test "$code" = 201
curl -sf -H "Authorization: Bearer $TOKEN" "$URL/v1/novels" | grep -q '"Smoke"'

echo "the API reference page is served"
test "$(curl -s -o /dev/null -w '%{http_code}' "$URL/docs")" = 200

echo "the database is not published on the host"
if $COMPOSE ps db --format '{{.Ports}}' | grep -q -- '->'; then echo "db port is published" >&2; exit 1; fi

echo "the API is published on loopback only"
$COMPOSE ps api --format '{{.Ports}}' | grep -q '127.0.0.1'
echo "ok"
