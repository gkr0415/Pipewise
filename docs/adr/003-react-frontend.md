# ADR-003: Frontend — React + TypeScript

**Status:** Accepted

## Context
The UI needs data tables, time-series charts, heatmaps, and an interactive pipeline DAG view with critical-path highlighting. Blazor was the initial suggestion; the author prefers React.

## Decision
- React + TypeScript + Vite single-page app in `web/`.
- TanStack Query (server state), React Router, MUI (components + data grid), Apache ECharts (`echarts-for-react`), React Flow (`@xyflow/react`) for DAGs.
- API client generated from the backend OpenAPI spec (orval or NSwag) — C# DTOs remain the single source of truth.
- Vitest + React Testing Library; served by nginx in Docker Compose.

## Alternatives considered
- **Blazor** — single language, but weaker ecosystem for charts and graph visualization.

## Consequences
- Two toolchains (dotnet + npm) to maintain.
- Strong visualization capabilities for thesis figures and the defense demo.
- Generated client prevents frontend/backend contract drift.
