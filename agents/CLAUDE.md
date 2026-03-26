# Agents

Each agent lives in its own subdirectory with its own Dockerfile. Agents are containerized and run autonomously in the cloud.

## Types of agents

- **Full autonomous agents** (OpenClaws-style): long-running, self-directed, complex multi-step workflows
- **Specialized agents**: built with AI SDKs (Anthropic, OpenAI, etc.), focused on specific tasks

## Conventions

- Each agent gets its own directory: `agents/<agent-name>/`
- Each agent must have a `Dockerfile`
- Agents access Supabase via `service_role` key with RLS policies scoping their access
- TypeScript agents can depend on `@omg-stack/shared` for shared types
- Keep agents self-contained — all dependencies declared in their own package.json or requirements file

## Orchestration

An orchestration platform will manage agent lifecycle: scheduling, execution, monitoring, and logging. Details TBD.
