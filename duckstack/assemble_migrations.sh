#!/bin/sh
# Assembles a DuckStack SCHEMA_DIR containing the dev default-grants bootstrap
# followed by all PingDuck Supabase migrations, without modifying supabase/migrations/.
#
# Usage: sh duckstack/assemble_migrations.sh <dest-dir>
set -eu

if [ "$#" -ne 1 ]; then
  echo "Usage: $0 <dest-dir>" >&2
  exit 2
fi

DEST="$1"
ROOT="$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)"

rm -rf "$DEST"
mkdir -p "$DEST"
cp "$ROOT/duckstack/00_default_grants.sql" "$DEST/"
cp "$ROOT/supabase/migrations/"*.sql "$DEST/"
echo "Assembled $(ls -1 "$DEST"/*.sql | wc -l | tr -d ' ') SQL files into $DEST"
