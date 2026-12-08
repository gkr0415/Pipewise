# ADR-014: Single-user local deployment

**Status:** Accepted

## Context
The app is used by one person (the author) on their own machine, including a local GPU for the LLM.

## Decision
- `docker compose up` starts PostgreSQL, the API, and the web app (nginx); Ollama runs on the host for GPU access.
- No authentication in the MVP; the app binds to localhost.
- Secrets (PAT) encrypted at rest; additional secret masking on stored logs.

## Alternatives considered
- **Multi-user with GitHub OAuth login** — future extension.
- **Cloud hosting** — unnecessary cost; GPU access harder.

## Consequences
- Simple setup and demo; no user management.
- Must not be exposed to a network without adding authentication.
