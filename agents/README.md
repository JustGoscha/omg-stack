# Agents

Autonomous agents that run as Docker containers in the cloud.

## Types

- **Full autonomous agents** — long-running, self-directed (OpenClaws-style)
- **Specialized agents** — task-focused, built with AI SDKs (Anthropic, OpenAI, etc.)

## Structure

Each agent is a self-contained subdirectory:

```
agents/<agent-name>/
├── Dockerfile
├── package.json    # or requirements.txt, go.mod, etc.
└── src/
```

## Data Access

Agents connect to Supabase using a `service_role` key. Access is scoped via RLS policies.

TypeScript agents can import shared types:

```ts
import type { Database } from "@omg-stack/shared";
```

## Orchestration

An orchestration platform will manage scheduling, execution, monitoring, and logging. TBD.
