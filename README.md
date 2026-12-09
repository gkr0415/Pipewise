# Pipewise

Analysis and optimization of CI/CD pipelines, built as a bachelor's thesis project.

Pipewise connects to GitHub Actions, ingests pipeline history and provides:

1. **Failure analysis and prediction**: root-cause classification of failed runs and risk prediction for upcoming runs.
2. **Flaky test detection and prioritization**: identifies flaky tests from execution history and ranks them for quarantine or fixing.
3. **Pipeline and resource optimization**: bottleneck detection, caching, parallelization and test-sharding recommendations, runner sizing.
4. **AI-assisted fixes**: a local LLM (Qwen via Ollama) explains findings and proposes concrete fixes, grounded in evidence from the modules.

> Status: planning complete, implementation starting (milestone M0).

## Running locally

Prerequisites: .NET 10 SDK, Node.js 22+.

```powershell
dotnet run --project src/Pipewise.Api --launch-profile http
```

```powershell
cd web; npm install; npm run dev
```

Open http://localhost:5173. The web app proxies `/api` calls to the API on http://localhost:5084 (configurable in `web/.env`, see `web/.env.example`).

Frontend scripts (in `web/`): `npm run dev`, `npm run build`, `npm run lint`, `npm test`, `npm run format`.

## Documentation

- [Architecture and implementation plan](docs/ARCHITECTURE.md)
- [Architecture decision records](docs/adr/README.md)
- [Backlog and GitHub issue import](backlog/README.md)

## Planned technology

- **Backend:** .NET 10, ASP.NET Core, EF Core, PostgreSQL, ML.NET
- **Frontend:** React, TypeScript, Vite, MUI, ECharts, React Flow
- **AI:** Qwen via Ollama (local GPU), Microsoft.Extensions.AI
- **Deployment:** Docker Compose
