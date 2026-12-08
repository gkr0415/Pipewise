# M6: Integration and hardening

## [M6-01] UI: Repository Overview tab
- **Labels:** type:feature, area:frontend, area:api, priority:p0
- **Depends on:** M2-09, M3-13, M4-10

### Description
Landing tab for a repository that combines all modules.

### Acceptance criteria
- [ ] KPIs: success rate, median duration, flaky noise, CI minutes per week, with trends
- [ ] Top 5 findings across modules ranked by score
- [ ] Links into the module tabs

## [M6-02] UI: Evaluation page
- **Labels:** type:feature, area:frontend, area:evaluation, priority:p1, thesis
- **Depends on:** M2-10, M3-14, M4-12

### Description
Global page to run experiments against ground truth and view result tables and charts.

### Acceptance criteria
- [ ] List of experiments with last run time and status
- [ ] Trigger an experiment run in the background
- [ ] Result tables and charts per RQ

## [M6-03] End-to-end tests
- **Labels:** type:test, area:frontend, priority:p1
- **Depends on:** M6-01

### Description
Playwright tests for the main user journeys using a simulated repository.

### Acceptance criteria
- [ ] Journeys: generate simulated repo, open repository, inspect run, flaky tab, optimization tab, request remediation (mocked LLM)
- [ ] Runs in CI with Docker Compose

## [M6-04] Performance pass
- **Labels:** type:task, area:persistence, area:ingestion, priority:p1
- **Depends on:** M6-01

### Description
Make sure a mid-size repository with 90 days of history syncs and analyzes in minutes.

### Acceptance criteria
- [ ] Benchmark on a simulated repository with at least 5000 runs
- [ ] Sync and full analysis times recorded before and after optimizations
- [ ] Slow queries identified and indexed

## [M6-05] Security hardening review
- **Labels:** type:task, area:security, priority:p0
- **Depends on:** M5-08

### Description
Review handling of tokens, logs and network exposure (ADR-014).

### Acceptance criteria
- [ ] API and web bound to localhost by default
- [ ] No token or secret appears in logs, API responses or LLM prompts (verified by tests)
- [ ] Dependency vulnerability scan in CI

## [M6-06] User and developer documentation
- **Labels:** type:docs, area:devops, priority:p0
- **Depends on:** M6-01

### Description
Documentation for setting up, using and extending the application.

### Acceptance criteria
- [ ] README: overview, screenshots, quick start
- [ ] Setup guide: PAT creation, Ollama and Qwen on AMD GPU, Docker Compose
- [ ] Extension guide: adding a connector (for example GitLab) and adding an analyzer

## [M6-07] Fresh-machine deployment verification
- **Labels:** type:task, area:devops, priority:p0
- **Depends on:** M6-06

### Description
Verify the documented setup works from a clean machine.

### Acceptance criteria
- [ ] Clean clone plus documented steps gives a working app with a simulated repo and a real GitHub repo
- [ ] Issues found during the run are fixed or documented
