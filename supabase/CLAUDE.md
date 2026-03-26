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

## Local development

Always develop against a local Supabase instance (`supabase start`). Seed data should be maintained in `seed.sql` so any developer can get a working local environment with `supabase db reset`.
