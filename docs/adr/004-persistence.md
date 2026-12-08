# ADR-004: Persistence — PostgreSQL + EF Core

**Status:** Accepted

## Context
The data is relational (runs → jobs → steps → tests) with a time-series component (resource samples) and moderate volume (thousands of runs, millions of test executions/log events in the worst case).

## Decision
PostgreSQL with EF Core migrations. Bulk inserts for high-volume tables (test executions, log events, samples). TimescaleDB extension is optional for `ResourceSample` if volume requires it.

## Alternatives considered
- **SQLite** — zero setup, but weaker concurrency and analytics performance.
- **SQL Server** — fine with .NET, but heavier container and licensing considerations.
- **Document DB** — poor fit for relational analysis queries.

## Consequences
- Runs in Docker Compose; Testcontainers for integration tests.
- Ground-truth labels live in their own table, isolated from analyzers (ADR-013).
