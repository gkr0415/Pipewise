# ADR-011: Advisor mode — no automatic repository changes

**Status:** Accepted

## Context
Modules and the AI layer produce recommendations and patches (quarantine, YAML rewrites, code fixes). Applying them automatically carries risk and requires write permissions.

## Decision
The application only recommends: findings, suggested YAML snippets, and diffs the user copies. The GitHub token is read-only.

## Alternatives considered
- **Auto-generated pull requests / auto-quarantine** — future extension (would require write permissions or a GitHub App).

## Consequences
- No write access needed; safer and simpler.
- Applying fixes in testbeds for evaluation (RQ4/RQ5) is done manually or by experiment scripts outside the app.
