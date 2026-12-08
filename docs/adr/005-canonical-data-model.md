# ADR-005: Platform-neutral canonical data model and connectors

**Status:** Accepted

## Context
GitHub Actions is the first provider; GitLab is planned later. The simulator and public datasets must produce data the modules can consume unchanged.

## Decision
- A canonical model (Connection, Repository, Workflow, Commit, PipelineRun, Job, Step, TestCase, TestExecution, LogTemplate, LogEvent, ResourceSample, CacheEvent, Finding, Remediation, GroundTruthLabel) — see ARCHITECTURE.md §5.
- Provider-specific identifiers stored as `ExternalId`.
- `Step` is optional because GitLab jobs have no step granularity.
- Every data source implements `IRunSource`: GitHub, Simulator, Dataset importers, later GitLab.
- Tests are identified by a normalized key `suite::class::method[params]`; renames are a documented limitation.

## Alternatives considered
- **GitHub-shaped schema** — faster initially, but would require a migration for GitLab and leak provider concepts into modules.

## Consequences
- Modules and UI are provider-agnostic; simulated repos look identical to real ones.
- Adding GitLab means writing one connector, not changing modules.
