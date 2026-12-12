#!/usr/bin/env bash
# Back up the Novelist database: manuscripts, canon, tokens (digests), jobs, spend and workflow state.
#
#   deploy/backup.sh [DIR]            # writes DIR/novelist-YYYYmmdd-HHMMSSZ.dump (default ./backups)
#   KEEP=14 deploy/backup.sh          # then deletes all but the newest 14 backups in DIR
#   COMPOSE="podman compose" deploy/backup.sh
#
# The dump is PostgreSQL's custom format, taken by the database container's own pg_dump, so its
# version always matches the server. It holds private manuscripts: the file is created readable by
# its owner only, and you should store copies somewhere you trust, encrypted. It does NOT hold your
# provider keys (they live in .env) or models.toml; keep those separately.
set -euo pipefail
COMPOSE=${COMPOSE:-docker compose}
DIR=${1:-backups}
KEEP=${KEEP:-}
mkdir -p "$DIR"
chmod 700 "$DIR"
STAMP=$(date -u +%Y%m%d-%H%M%SZ)
OUT="$DIR/novelist-$STAMP.dump"
umask 077
$COMPOSE exec -T db pg_dump -U novelist -d novelist --format=custom --no-owner --compress=6 > "$OUT.partial"
# A dump that cannot be read back is not a backup.
$COMPOSE exec -T db pg_restore --list < "$OUT.partial" > /dev/null
mv "$OUT.partial" "$OUT"
echo "$OUT"
if [ -n "$KEEP" ]; then
  # Newest first; everything after the first KEEP goes.
  ls -1t "$DIR"/novelist-*.dump 2>/dev/null | tail -n +"$((KEEP + 1))" | while read -r old; do
    rm -f -- "$old"
    echo "removed $old" >&2
  done
fi
