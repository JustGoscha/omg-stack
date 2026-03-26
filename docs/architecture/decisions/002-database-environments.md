# ADR-002: Database Environments

**Status**: Accepted
**Date**: 2026-03-26

## Context

We need a consistent strategy for managing database state across environments. Developers need realistic local data for development, CI needs deterministic data for reproducible tests, and production data must never leak into local environments unscrubbed.

Key constraints:

- Supabase manages the database — migrations run via Supabase CLI
- Multiple consumers access the data layer (core apps, Lovable apps, agents)
- Migrations must be forwards and backwards compatible (see ADR-001, `supabase/CLAUDE.md`)
- Rollback strategy: never roll back the database, only roll back app code

## Decision

### Four environments, one migration chain

All environments run the same migration sequence. Only the **data** differs:

| Environment       | Database                        | Data source                             |
| ----------------- | ------------------------------- | --------------------------------------- |
| Production        | Supabase cloud (prod)           | Real user data                          |
| Staging           | Supabase cloud (staging)        | Periodic production snapshots, scrubbed |
| Local dev         | Local Docker (`supabase start`) | Staging dump or dev seed                |
| Test (CI + local) | Local Docker (`supabase start`) | Deterministic test seed                 |

### Data sources

- **`seed.sql`** — minimal, human-friendly data for local development. Runs automatically on `supabase db reset`.
- **`scripts/seed-test.sql`** — deterministic data with fixed UUIDs for CI and local test runs. Covers all roles, states, and edge cases. No randomness.
- **`scripts/pull-staging.sh`** — pulls staging data into local DB, then scrubs PII via `scripts/scrub-staging.sql`. Staging dumps are gitignored.

### Scrubbing

Any data pulled from staging or production must be scrubbed before use locally. `scrub-staging.sql` anonymizes emails, removes tokens, and strips PII. This file must be updated whenever new tables with sensitive data are added.

### CI workflow

```
supabase start → seed-test.sql → run tests → supabase stop
```

Tests must never depend on staging or production data.

## Consequences

- Developers can get a working local environment with a single command (`bun run db:reset` or `bun run db:pull-staging`)
- CI tests are fully deterministic — no flaky tests from random or stale data
- Staging data is always scrubbed — no risk of PII in local environments
- Three seed files to maintain (`seed.sql`, `seed-test.sql`, `scrub-staging.sql`) — each migration that adds tables with data must update all three
- No separate migration tooling needed — Supabase CLI handles everything
