#!/usr/bin/env bash
set -euo pipefail

# Pull staging data into local Supabase instance.
# Requires STAGING_DB_URL env var (connection string for the staging Supabase project).
#
# Usage:
#   STAGING_DB_URL="postgresql://postgres:password@db.xxx.supabase.co:5432/postgres" bun run db:pull-staging
#
# What it does:
#   1. Dumps data from staging (schema is managed by migrations, not copied)
#   2. Resets local DB (re-runs all migrations from scratch)
#   3. Loads staging data into local DB
#   4. Scrubs sensitive data (emails, tokens, etc.)

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
SUPABASE_DIR="$(dirname "$SCRIPT_DIR")"
DUMP_FILE="$SUPABASE_DIR/scripts/.staging-dump.sql"

# Local Supabase DB connection (default from supabase start)
LOCAL_DB_URL="${LOCAL_DB_URL:-postgresql://postgres:postgres@127.0.0.1:54322/postgres}"

# --- Preflight checks ---

if [ -z "${STAGING_DB_URL:-}" ]; then
  echo "Error: STAGING_DB_URL is not set."
  echo "Export it or pass inline: STAGING_DB_URL=... bun run db:pull-staging"
  exit 1
fi

if ! command -v supabase &> /dev/null; then
  echo "Error: supabase CLI not found. Install it: https://supabase.com/docs/guides/cli"
  exit 1
fi

if ! command -v psql &> /dev/null; then
  echo "Error: psql not found. Install PostgreSQL client tools."
  exit 1
fi

# --- Step 1: Dump staging data ---

echo "Dumping staging data..."
supabase db dump --db-url "$STAGING_DB_URL" --data-only > "$DUMP_FILE"
echo "  Saved to $DUMP_FILE"

# --- Step 2: Reset local DB (re-runs migrations + seed.sql) ---

echo "Resetting local database..."
cd "$SUPABASE_DIR/.."
supabase db reset

# --- Step 3: Load staging data ---

echo "Loading staging data into local DB..."
psql "$LOCAL_DB_URL" < "$DUMP_FILE"

# --- Step 4: Scrub sensitive data ---

echo "Scrubbing sensitive data..."
psql "$LOCAL_DB_URL" < "$SCRIPT_DIR/scrub-staging.sql"

# --- Cleanup ---

rm -f "$DUMP_FILE"
echo "Done. Local DB is now populated with scrubbed staging data."
