# ADR-002: Backend stack — .NET 10 / C#

**Status:** Accepted

## Context
The author prefers C#. The backend needs a web API, background jobs, database access, ML, GitHub API access, and LLM access.

## Decision
- .NET 10 (LTS), C#, ASP.NET Core **controllers** with OpenAPI. Controllers stay thin (validate, call a module service, return a DTO); business logic lives in module services and analyzers; services depend on interfaces from `Abstractions`, implemented in `Infrastructure`. No MediatR/CQRS framework.
- Hosted Services for background sync/analysis (Hangfire optional if job dashboards are needed).
- Octokit.NET for the GitHub REST API.
- Own C# implementation of the Drain log-template algorithm.
- xUnit, FluentAssertions, Testcontainers (PostgreSQL) for tests.

## Alternatives considered
- **Python (FastAPI + scikit-learn)** — richer ML ecosystem, but conflicts with the C# preference and splits the codebase.
- **.NET 8** — also LTS but older; .NET 10 is the current LTS.
- **Minimal APIs** — less boilerplate, but controllers are the more familiar, self-structuring pattern for about 10 resources and easier to explain in the thesis.

## Consequences
- One language for backend, ML (ADR-009), and LLM integration (ADR-012).
- Drain implementation is a small, citable engineering contribution.
