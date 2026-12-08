# ADR-010: Batch processing instead of real-time

**Status:** Accepted

## Context
Webhooks need a publicly reachable endpoint; the app runs locally. Analyses (flakiness windows, model training) are naturally periodic.

## Decision
Scheduled incremental polling plus a manual "Sync now"; after each sync, an analysis pass runs the analyzers on new data. LLM remediations are generated on demand as background jobs.

## Alternatives considered
- **Webhooks / near-real-time** — better freshness, requires a tunnel or public host. Future extension.

## Consequences
- Simple, deterministic pipeline; results show a "last analyzed" timestamp.
