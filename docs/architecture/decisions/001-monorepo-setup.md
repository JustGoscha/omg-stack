# ADR-001: Monorepo Setup

**Status**: Accepted
**Date**: 2026-03-25

## Context

We need a project structure that supports:

- A primary web application (SvelteKit on Vercel)
- Shared TypeScript types and models across multiple consumers
- A Supabase data layer accessible to core apps, external Lovable apps, and autonomous agents
- Future mobile apps (iOS, Android, cross-platform)
- Future autonomous agents (Dockerized)

## Decision

### Monorepo with Bun Workspaces

- **Package manager / runtime**: Bun — fast, native TypeScript support, built-in workspace management
- **Structure**: `apps/*` for deployable applications, `packages/*` for shared libraries, `supabase/` for the data layer
- **Frontend**: SvelteKit — lightweight, performant, excellent DX
- **Deployment**: Vercel for the web app
- **Data layer**: Supabase — managed Postgres with auth, realtime, storage, and auto-generated REST/GraphQL APIs

### Data Layer Access Strategy

The Supabase instance is designed for multi-consumer access:

| Consumer                | Access Method                                                   | Auth                              |
| ----------------------- | --------------------------------------------------------------- | --------------------------------- |
| Core apps (this repo)   | `@supabase/supabase-js` + shared types from `@omg-stack/shared` | anon key + RLS                    |
| Lovable apps (external) | Supabase REST API                                               | anon key + RLS                    |
| Agents                  | `@supabase/supabase-js`                                         | service_role key (scoped via RLS) |

### Shared Types

- `@omg-stack/shared` package contains TypeScript types generated from the Supabase schema
- Types are generated via `supabase gen types typescript` and committed to the repo
- All consumers import from this single source of truth

## Consequences

- All code lives in one repo — simpler dependency management, atomic cross-package changes
- Bun workspaces handle inter-package linking without extra tooling
- Supabase types are generated, not hand-written — schema changes automatically propagate
- External consumers (Lovable apps) rely on Supabase's REST API and RLS policies for access control
- Adding new apps or agents means adding a new workspace under `apps/` or a new top-level directory
