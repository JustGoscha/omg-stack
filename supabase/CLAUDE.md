# Supabase Rules

## Migrations must be forwards AND backwards compatible

All migrations must be **non-breaking**. The database must work with both the old and new version of the application code at the same time. This enables zero-downtime deployments and safe rollbacks.

### How to apply

- **Renaming a column**: Add the new column, backfill data, update app code, then drop the old column in a later migration
- **Changing a column type**: Add a new column with the new type, backfill, migrate app code, drop the old column later
- **Removing a column**: First remove all references in app code and deploy, then drop the column in a subsequent migration
- **Adding a NOT NULL column**: Add as nullable with a default, backfill, then add the constraint in a later migration
- **Dropping a table**: Remove all app references first, then drop in a subsequent migration

### Never do in a single migration

- Drop or rename a column that existing code still reads/writes
- Change a column type in place (ALTER COLUMN ... TYPE)
- Add a NOT NULL constraint without a default to an existing column
- Drop a table that any running service still queries

## Database environments

| Environment       | Database                         | Data source                                                                      |
| ----------------- | -------------------------------- | -------------------------------------------------------------------------------- |
| Production        | Supabase cloud (prod project)    | Real user data                                                                   |
| Staging           | Supabase cloud (staging project) | Periodic prod snapshots (scrubbed)                                               |
| Local dev         | `supabase start` (Docker)        | Staging dump via `bun run db:pull-staging`, or `seed.sql` via `bun run db:reset` |
| Test (CI + local) | `supabase start` (Docker)        | Deterministic `seed-test.sql` via `bun run db:seed-test`                         |

All environments share the same migration chain. Only the data differs.

## Local development

Always develop against a local Supabase instance (`supabase start`). Use `supabase db reset` to reset and re-seed from `seed.sql`.

## Seed data maintenance

When adding a migration that creates or alters tables:

1. Update `seed.sql` with representative dev data for the new/changed tables
2. Update `scripts/seed-test.sql` with deterministic test data (fixed UUIDs, all roles/states/edge cases)
3. Update `scripts/scrub-staging.sql` if the new table contains PII or sensitive data

## Test data conventions

- Use fixed UUIDs in `seed-test.sql` (no `gen_random_uuid()`)
- Cover all user roles, entity states, and edge cases
- Keep test seeds idempotent where possible
- Tests must never depend on staging or production data
