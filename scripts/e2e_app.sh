#!/usr/bin/env bash
# Runs the app's end-to-end test against a real API and a real worker.
#
#   NOVELIST_DATABASE_URL=postgresql+asyncpg://... scripts/e2e_app.sh [device]
#
# The device is a Flutter device id: linux (CI, under xvfb), macos, windows, or flutter-tester (Flutter's
# own test device, with no window; the default). The database must be an empty throwaway one with pgvector: the script migrates it, starts
# the API and the worker on loopback, makes an owner and a one-time pairing code, and runs
# app/integration_test against them. No model is called, so it costs nothing. Everything it starts is
# stopped on exit.
set -euo pipefail

: "${NOVELIST_DATABASE_URL:?set it to an empty throwaway database}"
device="${1:-flutter-tester}"
port="${E2E_PORT:-8766}"
url="http://127.0.0.1:${port}"
root="$(cd "$(dirname "$0")/.." && pwd)"
work="$(mktemp -d)"
pids=()

cleanup() {
  for pid in "${pids[@]:-}"; do
    [ -n "$pid" ] && kill "$pid" 2>/dev/null || true
  done
  rm -rf "$work"
}
trap cleanup EXIT

cd "$root"
export NOVELIST_API_PORT="$port"
export NOVELIST_RATE_LIMIT_PER_MINUTE=0
# A key for the secret store, only for this run.
NOVELIST_SECRET_KEY="$(python3 -c 'import base64,os;print(base64.b64encode(os.urandom(32)).decode())')"
export NOVELIST_SECRET_KEY

uv run novelist db migrate >/dev/null
owner="$(uv run novelist admin token create e2e-owner --role owner --adult-content --json |
  python3 -c 'import json,sys;print(json.load(sys.stdin)["token"])')"

uv run novelist serve >"$work/api.log" 2>&1 &
pids+=($!)
uv run novelist worker >"$work/worker.log" 2>&1 &
pids+=($!)

for _ in $(seq 1 90); do
  curl -sf "${url}/healthz" >/dev/null 2>&1 && break
  sleep 1
done
curl -sf "${url}/healthz" >/dev/null || { echo "the API did not start:" >&2; tail -20 "$work/api.log" >&2; exit 1; }

code="$(curl -sSf -X POST "${url}/v1/pairing-codes" \
  -H "Authorization: Bearer ${owner}" -H 'Content-Type: application/json' \
  -d '{"name":"e2e app","role":"owner","adult_content":true}' |
  python3 -c 'import json,sys;print(json.load(sys.stdin)["code"])')"

cd app
flutter pub get >/dev/null
status=0
flutter test integration_test/real_server_test.dart -d "$device" \
  --dart-define="NOVELIST_E2E_URL=${url}" \
  --dart-define="NOVELIST_E2E_PAIRING=${code}" || status=$?
if [ "$status" -ne 0 ]; then
  echo "--- API log (last lines) ---" >&2
  tail -15 "$work/api.log" >&2 || true
  echo "--- worker log (last lines) ---" >&2
  tail -15 "$work/worker.log" >&2 || true
fi
exit "$status"
