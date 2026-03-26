# Plan: Initial Monorepo Setup

**Date**: 2026-03-25
**Status**: In Progress

## Context

Setting up a greenfield TypeScript monorepo for "omg-stack". The project will host a SvelteKit web app (Vercel), a Supabase data layer, shared packages, and eventually agents and mobile apps. The Supabase data layer is designed to be accessible not just to core apps but also to external Lovable apps and agents. Architecture decisions will be documented in-repo.

**Key choices**: Bun (package manager + runtime), SvelteKit (frontend), Supabase (data layer), Vercel (deployment).

**GitHub**: `justgoscha/omg-stack`

---

## Directory Structure (target)

```
omg-stack/
├── apps/
│   └── web/                  # SvelteKit app (Vercel)
├── packages/
│   └── shared/               # Shared TS types, models, utilities
├── supabase/                 # Supabase project (migrations, seed, config)
│   ├── migrations/
│   ├── seed.sql
│   └── config.toml
├── docs/
│   └── architecture/         # ADRs + plans
│       ├── decisions/
│       └── plans/
├── package.json              # Root workspace config (bun workspaces)
├── tsconfig.json             # Root TS config (shared base)
└── .gitignore
```

---

## Atomic Commits

### Commit 1: Initialize git repo + root config

- `git init`
- `.gitignore` (node_modules, .env\*, .supabase, dist, .svelte-kit, bun.lockb)
- Root `package.json` with bun workspaces: `["apps/*", "packages/*"]`
- Root `tsconfig.json` (base config, strict, ES2022+)
- Set remote: `git remote add origin git@github.com:justgoscha/omg-stack.git`

### Commit 2: Architecture docs structure + initial plan + first ADR

- `docs/architecture/README.md` — brief explanation of ADR format and plans structure
- `docs/architecture/decisions/001-monorepo-setup.md` — ADR documenting the tech choices (bun, SvelteKit, Supabase, monorepo layout) and data layer access strategy
- `docs/architecture/plans/001-initial-monorepo-setup.md` — this plan itself

### Commit 3: Supabase project init

- `supabase/config.toml` — Supabase CLI project config
- `supabase/migrations/.gitkeep`
- `supabase/seed.sql` — empty seed file
- Note: supabase/ is NOT a bun workspace (it's managed by Supabase CLI)

### Commit 4: Shared types package

- `packages/shared/package.json` — `@omg-stack/shared`, TypeScript-only package
- `packages/shared/tsconfig.json` — extends root config
- `packages/shared/src/index.ts` — barrel export
- `packages/shared/src/database.types.ts` — placeholder for Supabase-generated types

### Commit 5: SvelteKit web app scaffold

- `bun create svelte@latest apps/web` (skeleton project, TypeScript)
- Wire up dependency on `@omg-stack/shared` in `apps/web/package.json`
- Verify `bun install` resolves workspaces
- Verify `bun run --filter web dev` starts the dev server

### Commit 6: Supabase type generation script

- Add root script: `"db:types": "supabase gen types typescript --local > packages/shared/src/database.types.ts"`

---

## Data Layer Access Strategy

The Supabase instance will be accessible via:

- **Core apps** (this repo): Direct Supabase client via `@supabase/supabase-js`, shared types from `@omg-stack/shared`
- **Lovable apps** (external): Supabase REST API + published/shared type definitions
- **Agents**: Supabase client with service_role key (scoped permissions via RLS)

See ADR-001 for full details.

---

## Verification

After all commits:

1. `bun install` — resolves all workspaces
2. `cd apps/web && bun run dev` — SvelteKit dev server starts
3. `cd apps/web && bun run build` — production build succeeds
4. Workspace cross-references work (`@omg-stack/shared` importable from web app)
5. `supabase init` / config validates (if Supabase CLI installed)
