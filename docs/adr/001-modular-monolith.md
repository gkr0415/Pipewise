# ADR-001: Modular monolith architecture

**Status:** Accepted

## Context
The system has three analysis modules, an AI layer, ingestion, and a UI. It is built by one student within a thesis timeline and must be easy to run, test, and explain.

## Decision
One backend deployable composed of strictly separated projects (Domain, Abstractions, Infrastructure, Ingestion, Connectors.*, Modules.*, AI, Api, Evaluation). Modules depend only on `Domain` and `Abstractions` and never reference each other; they communicate through persisted `Finding`s and read interfaces.

## Alternatives considered
- **Microservices** — independent scaling and deployment, but adds networking, messaging, and operational overhead with no benefit at this scale.
- **Single unstructured project** — fastest start, but module boundaries would erode and could not be defended in the thesis.

## Consequences
- Simple deployment (one API process) and debugging.
- Module boundaries are enforced by project references (optionally architecture tests, e.g. NetArchTest).
- A module could later be extracted into a service because its interface is already explicit.
