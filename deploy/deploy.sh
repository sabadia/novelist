#!/usr/bin/env bash
# Deploy (or upgrade) Novelist on THIS machine with Docker or Podman Compose.
#
#   deploy/deploy.sh                      # build the image from this checkout and (re)start
#   deploy/deploy.sh 1.0.0                # use the published image ghcr.io/sabadia/novelist:1.0.0
#   COMPOSE="podman compose" RUNTIME=podman deploy/deploy.sh
#
# What it does, in order: refuses to run without .env and models.toml; takes a backup if a database
# already exists; remembers the image now running; builds or pulls the new one; applies migrations
# (the `migrate` service) and restarts; runs deploy/smoke.sh; and if the smoke test fails, puts the
# previous image back. Migrations are NOT undone by a rollback: to go back past one, restore the
# backup it printed (deploy/restore.sh) into an empty database.
set -euo pipefail
SMOKE=${SMOKE:-}
COMPOSE=${COMPOSE:-docker compose}
RUNTIME=${RUNTIME:-docker}
VERSION=${1:-}
cd "$(dirname "$0")/.."

test -f .env || { echo ".env is missing (copy .env.example)" >&2; exit 2; }
test -f models.toml || { echo "models.toml is missing (copy models.example.toml)" >&2; exit 2; }
if [ "$(stat -c '%a' .env 2>/dev/null || stat -f '%Lp' .env)" != "600" ]; then
  echo "warning: .env is readable by other users; run chmod 600 .env" >&2
fi

PREVIOUS=$($RUNTIME image inspect novelist:local --format '{{.Id}}' 2>/dev/null || true)
if $COMPOSE ps --status running db 2>/dev/null | grep -q db; then
  echo "backing up before the upgrade"
  BACKUP=$(COMPOSE="$COMPOSE" deploy/backup.sh "${BACKUP_DIR:-backups}")
  echo "backup: $BACKUP"
fi

if [ -n "$VERSION" ]; then
  $RUNTIME pull "ghcr.io/sabadia/novelist:$VERSION"
  $RUNTIME tag "ghcr.io/sabadia/novelist:$VERSION" novelist:local
  $COMPOSE up -d --no-build
else
  $COMPOSE up -d --build
fi

if ${SMOKE:-deploy/smoke.sh}; then  # SMOKE=false is how the rollback is tested
  echo "deployed ${VERSION:-from this checkout}"
  exit 0
fi

echo "the smoke test failed" >&2
if [ -n "$PREVIOUS" ]; then
  echo "putting the previous image back" >&2
  $RUNTIME tag "$PREVIOUS" novelist:local
  $COMPOSE up -d --no-build
  echo "rolled back to the previous image (the database was migrated; see the note at the top)" >&2
fi
exit 1
