# M0: Foundations

## [M0-01] Initialize repository structure and .NET solution skeleton
- **Labels:** type:task, area:devops, priority:p0

### Description
Create the backend solution with the project layout from `docs/ARCHITECTURE.md` section 4: Domain, Abstractions, Infrastructure, Ingestion, Connectors.GitHub, Connectors.Simulator, Connectors.Datasets, Modules.Failures, Modules.Flaky, Modules.Optimization, AI, Api, Evaluation, plus matching test projects.

### Acceptance criteria
- [ ] `Pipewise.sln` targets .NET 10 and builds with `dotnet build`
- [ ] Project references follow the dependency rule (modules reference only Domain and Abstractions)
- [ ] `Directory.Build.props` enables nullable reference types, warnings as errors and analyzers
- [ ] `.editorconfig` and `.gitignore` added
- [ ] One placeholder xUnit test per test project passes with `dotnet test`

## [M0-02] Scaffold React and TypeScript frontend
- **Labels:** type:task, area:frontend, priority:p0

### Description
Create the web app in `web/` with Vite, React, TypeScript, MUI, TanStack Query and React Router, plus linting and unit test tooling.

### Acceptance criteria
- [ ] `npm run dev`, `npm run build`, `npm run lint` and `npm test` work
- [ ] App shell with sidebar navigation (Connections, Repositories, Evaluation) and an empty page per route
- [ ] ESLint and Prettier configured; Vitest with React Testing Library has one passing test
- [ ] API base URL is configurable through an environment variable

## [M0-03] Docker Compose environment for local development
- **Labels:** type:task, area:devops, priority:p0
- **Depends on:** M0-01, M0-02

### Description
Provide one-command local startup for PostgreSQL, the API and the web app (served by nginx). Ollama runs on the host and is reached through a configurable URL.

### Acceptance criteria
- [ ] `docker compose up` starts postgres, api and web with health checks
- [ ] `.env.example` documents every variable (connection string, Ollama URL, data protection key path)
- [ ] API container can reach Ollama on the host
- [ ] Postgres data persists in a named volume

## [M0-04] Repository CI pipeline on GitHub Actions
- **Labels:** type:task, area:devops, priority:p0
- **Depends on:** M0-01, M0-02

### Description
Add a workflow that builds and tests backend and frontend on every push and pull request. This repository's own CI history later becomes an extra real data source.

### Acceptance criteria
- [ ] Workflow runs `dotnet build`, `dotnet test`, `npm ci`, `npm run lint`, `npm test`, `npm run build`
- [ ] Test results are uploaded as a `test-results` artifact in JUnit or TRX format
- [ ] NuGet and npm caches are used
- [ ] Status badge in README

## [M0-05] Architecture tests enforcing module boundaries
- **Labels:** type:test, area:devops, priority:p1
- **Depends on:** M0-01

### Description
Automatically verify the modular monolith rules from ADR-001 so module boundaries cannot erode.

### Acceptance criteria
- [ ] Tests (for example NetArchTest) fail if a module references another module or Infrastructure
- [ ] Tests fail if Domain references any other project
- [ ] Tests run in CI

## [M0-06] Install Ollama on RX 7800 XT and benchmark Qwen
- **Labels:** type:research, area:ai, priority:p0, thesis

### Description
Confirm that a Qwen coder model (about 14B, 4-bit) runs on the AMD RX 7800 XT (16 GB) through Ollama with ROCm on Windows. LM Studio with Vulkan is the fallback.

### Acceptance criteria
- [ ] Ollama detects the GPU (verified in logs) and the chosen Qwen model runs fully on the GPU
- [ ] Recorded: tokens per second, VRAM usage at 8K-token context, load time
- [ ] JSON-schema constrained output tested on 5 sample prompts with success rate recorded
- [ ] Exact model tag pinned and results documented in a new ADR (`docs/adr/015-llm-model-selection.md`)

## [M0-07] Verify public datasets availability, format and licenses
- **Labels:** type:research, area:datasets, priority:p0, thesis

### Description
Check GHALogs, LogChunks, TravisTorrent and IDoFT/iDFlakies: where to download, size, format, fields, labels, and license terms for academic use.

### Acceptance criteria
- [ ] `docs/datasets.md` lists for each dataset: source URL, license, size, format, relevant fields, which RQ it supports
- [ ] A small sample of each usable dataset is downloaded and inspected
- [ ] Decision recorded on which datasets get importers (unusable ones documented with the reason)

## [M0-08] Literature review notes
- **Labels:** type:research, area:evaluation, priority:p1, thesis

### Description
Collect and summarize related work: CI build failure prediction, CI log analysis and Drain, flaky test detection and categories, CI pipeline optimization and test sharding, LLMs for build repair.

### Acceptance criteria
- [ ] `docs/literature.md` with at least 20 sources grouped by topic, each with a 2-3 sentence summary
- [ ] Each module's baseline and advanced approach is linked to at least one source
- [ ] BibTeX file `docs/references.bib` started

## [M0-09] Contribution workflow, issue and pull request templates
- **Labels:** type:docs, area:devops, priority:p2

### Description
Define how work flows through the repository so the history stays clean and traceable to issues.

### Acceptance criteria
- [ ] `CONTRIBUTING.md` describes branch naming, commit message convention and linking PRs to issues
- [ ] Issue templates (feature, bug, experiment) and a PR template added under `.github/`
