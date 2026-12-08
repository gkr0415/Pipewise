# M1: Data foundation

## [M1-01] Implement canonical domain entities
- **Labels:** type:feature, area:domain, priority:p0
- **Depends on:** M0-01

### Description
Implement the platform-neutral model from `docs/ARCHITECTURE.md` section 5 (ADR-005): Connection, Repository, Workflow, Commit, PipelineRun, Job, Step (optional), TestCase, TestExecution, LogTemplate, LogEvent, ResourceSample, CacheEvent, Finding, Remediation, GroundTruthLabel.

### Acceptance criteria
- [ ] Entities and enums (status, conclusion, outcome, provider) exist in `Pipewise.Domain` with no external dependencies
- [ ] Provider identifiers stored as `ExternalId`
- [ ] Stable test identity helper normalizes `suite::class::method[params]` with unit tests
- [ ] Job DAG edges (`needs`) are representable

## [M1-02] EF Core DbContext, mappings and initial migration
- **Labels:** type:feature, area:persistence, priority:p0
- **Depends on:** M1-01, M0-03

### Description
Map the domain to PostgreSQL with EF Core, including indexes for the main analysis queries and bulk insert support for high-volume tables.

### Acceptance criteria
- [ ] Initial migration creates all tables; applied automatically on API startup in development
- [ ] Indexes on run (repository, created), test execution (test case, run), log event (job), resource sample (job, timestamp)
- [ ] Bulk insert path for TestExecution, LogEvent and ResourceSample
- [ ] Integration test with Testcontainers inserts and reads a full run graph

## [M1-03] Connector abstraction and sync orchestration
- **Labels:** type:feature, area:ingestion, priority:p0
- **Depends on:** M1-02

### Description
Define `IRunSource` and the sync engine that pulls data from any connector into the canonical model idempotently, with a resumable cursor per repository.

### Acceptance criteria
- [ ] `IRunSource` supports listing repositories and fetching runs since a cursor
- [ ] Re-running a sync does not create duplicates (upsert by ExternalId)
- [ ] Sync cursor and last-synced time stored per repository
- [ ] Failures in one run do not abort the whole sync; errors are logged per run
- [ ] Unit tests with a fake connector

## [M1-04] Encrypted credential storage and Connections API
- **Labels:** type:feature, area:security, area:api, priority:p0
- **Depends on:** M1-02

### Description
Store the GitHub fine-grained PAT encrypted with ASP.NET Core Data Protection (ADR-006) and expose endpoints to manage connections.

### Acceptance criteria
- [ ] `POST/GET/DELETE /api/connections`; the token is never returned by any endpoint
- [ ] Token encrypted at rest; key ring stored in a configurable path
- [ ] `POST /api/connections/{id}/test` validates the token and reports missing permissions (Actions, Contents, Metadata)
- [ ] Tokens are never written to logs

## [M1-05] GitHub connector: list repositories with PAT
- **Labels:** type:feature, area:connector-github, priority:p0
- **Depends on:** M1-03, M1-04

### Description
Implement the GitHub `IRunSource` using Octokit.NET to list repositories the PAT can access and let the user choose which to track.

### Acceptance criteria
- [ ] Lists accessible repositories with owner, name, default branch, visibility
- [ ] `POST /api/repositories` adds a tracked repository from a connection
- [ ] Rate-limit headers are read and remaining quota is logged

## [M1-06] GitHub connector: ingest runs, jobs, steps and commits
- **Labels:** type:feature, area:connector-github, priority:p0
- **Depends on:** M1-05

### Description
Backfill (default 90 days) and incrementally sync workflow runs, jobs with step timings, run attempts and commit metadata including changed files.

### Acceptance criteria
- [ ] Runs, attempts, jobs, steps with queued, started and completed timestamps are stored
- [ ] Commits with author, parent and changed files (path, additions, deletions) are stored
- [ ] Backfill window configurable; incremental sync fetches only new or updated runs
- [ ] Conditional requests (ETags) and backoff on rate limits
- [ ] Integration test against recorded API responses

## [M1-07] GitHub connector: download and store job logs
- **Labels:** type:feature, area:connector-github, area:ingestion, priority:p0
- **Depends on:** M1-06

### Description
Download job logs, split them by step, mask secrets and store them for later analysis (GitHub deletes logs after about 90 days).

### Acceptance criteria
- [ ] Logs downloaded for failed jobs always, for successful jobs configurable
- [ ] Log lines mapped to steps using the step group markers
- [ ] Additional secret masking (tokens, keys, connection strings) applied before storage
- [ ] Large logs handled with streaming and size limits

## [M1-08] Workflow YAML ingestion and job DAG extraction
- **Labels:** type:feature, area:ingestion, priority:p0
- **Depends on:** M1-06

### Description
Fetch the workflow file at each run's commit SHA, version it, and extract the job dependency graph from `needs`, plus step definitions (uses, run).

### Acceptance criteria
- [ ] Workflow YAML stored per SHA without duplicates
- [ ] Job DAG edges stored and linked to ingested jobs (matrix jobs handled)
- [ ] Parser built on YamlDotNet with unit tests for common workflow shapes

## [M1-09] Test report artifact parser (JUnit and TRX)
- **Labels:** type:feature, area:ingestion, priority:p0
- **Depends on:** M1-06

### Description
Download artifacts matching `test-results*`, parse JUnit XML and TRX, and store TestCase and TestExecution rows (ADR-008).

### Acceptance criteria
- [ ] JUnit and TRX parsers with fixtures from xUnit, NUnit, Jest and pytest output
- [ ] Outcome, duration, failure message, message hash and stack trace excerpt stored
- [ ] Retries and run attempts linked to the right execution
- [ ] Test identity normalized with the helper from M1-01

## [M1-10] Cache event extraction from actions/cache logs
- **Labels:** type:feature, area:ingestion, priority:p1
- **Depends on:** M1-07

### Description
Parse `actions/cache` (and setup-* built-in cache) log output to record cache hits, misses and restore duration per job.

### Acceptance criteria
- [ ] Detects "Cache restored from key" and "Cache not found" patterns
- [ ] CacheEvent stored with key, hit or miss, step and restore duration
- [ ] Unit tests with real log samples

## [M1-11] ci-metrics-collector GitHub Action
- **Labels:** type:feature, area:collector, priority:p0

### Description
Build a JavaScript (Node) GitHub Action in `tools/ci-metrics-collector` with `main` and `post` entry points. `main` records machine capacity (cores, total RAM) and starts a background sampler reading `/proc/stat`, `/proc/meminfo`, `/proc/diskstats` and `/proc/net/dev` every 2 seconds. `post` (runs even on failure) stops the sampler and uploads `ci-metrics-<job>` as an artifact.

### Acceptance criteria
- [ ] One line (`uses: <owner>/ci-metrics-collector@v1`) is enough to enable it
- [ ] CSV output: timestamp, cpu_pct, mem_used_mb, disk_read_mb, disk_write_mb, net_rx_mb, net_tx_mb, with a capacity header
- [ ] Artifact uploaded when the job fails or is cancelled
- [ ] Sampling interval configurable; Linux only (clear message on other OS)
- [ ] Published as a versioned action (tag `v1`) with README

## [M1-12] Metrics artifact ingestion and step alignment
- **Labels:** type:feature, area:ingestion, priority:p0
- **Depends on:** M1-06, M1-11

### Description
Download `ci-metrics-*` artifacts, parse samples into ResourceSample, and align each sample with the step running at that time.

### Acceptance criteria
- [ ] Samples stored with job, timestamp and all metrics; capacity stored on the job
- [ ] Per-step aggregates available: average and P95 CPU, peak memory, disk and network totals
- [ ] Clock alignment handled (samples outside the job window discarded)

## [M1-13] Testbed repository 1 (.NET) with planted problems
- **Labels:** type:task, area:testbed, priority:p0, thesis
- **Depends on:** M1-11

### Description
Create a small public .NET repository used as a controlled real CI environment (ADR-007). Start collecting history as early as possible.

### Acceptance criteria
- [ ] Planted flaky tests, at least one per category: async wait, order dependency, time, randomness, shared state, network
- [ ] Switchable planted failures: compile error, missing package, bad config, timeout
- [ ] Deliberately inefficient workflow: no cache, unnecessarily serialized jobs, one large test job
- [ ] Collector and `test-results` artifact enabled; scheduled and `workflow_dispatch` triggers
- [ ] Ground truth for every planted problem documented in a machine-readable file in the testbed repo

## [M1-14] Measure metrics collector overhead
- **Labels:** type:experiment, area:collector, priority:p1, thesis, rq:rq4
- **Depends on:** M1-12, M1-13

### Description
Show that the collector does not distort measurements by running the same job with and without it.

### Acceptance criteria
- [ ] At least 20 runs per variant
- [ ] Reported: duration difference, collector CPU share, with confidence interval
- [ ] Result written to `docs/experiments/collector-overhead.md`

## [M1-15] Testbed repository 2 (Node)
- **Labels:** type:task, area:testbed, priority:p2, thesis
- **Depends on:** M1-13

### Description
Second testbed in another ecosystem to strengthen external validity, with the same planted problem categories as testbed 1.

### Acceptance criteria
- [ ] Same categories of planted flaky tests, failures and inefficiencies as M1-13
- [ ] Jest JUnit reporter uploads `test-results`; collector enabled
- [ ] Ground-truth file in the same format as testbed 1

## [M1-16] Background sync scheduler and Sync now endpoint
- **Labels:** type:feature, area:ingestion, area:api, priority:p0
- **Depends on:** M1-06

### Description
Run incremental sync periodically with a hosted service (ADR-010) and allow a manual trigger.

### Acceptance criteria
- [ ] Polling interval configurable per installation
- [ ] `POST /api/repositories/{id}/sync` triggers a sync; concurrent syncs of the same repo are prevented
- [ ] Sync status (running, last success, last error) exposed through the API

## [M1-17] Ground-truth label store
- **Labels:** type:feature, area:evaluation, priority:p0
- **Depends on:** M1-02

### Description
Store labels separately from analysis data (ADR-013). Labels come from the simulator, testbed ground-truth files, datasets, manual labeling and LLM pre-labeling.

### Acceptance criteria
- [ ] GroundTruthLabel with entity reference, label type, value, source and annotator
- [ ] Importer for testbed ground-truth files
- [ ] Architecture test ensures analyzer modules cannot read the label store

## [M1-18] Simulator: scenario model and run generation
- **Labels:** type:feature, area:simulator, priority:p0
- **Depends on:** M1-01

### Description
Deterministic, seeded generator driven by YAML scenario files: commits, workflows, jobs with a DAG, steps with duration distributions, runner capacity.

### Acceptance criteria
- [ ] Scenario schema documented with an example file in `scenarios/`
- [ ] Same seed and scenario produce identical output
- [ ] Generates commits with changed files, runs, jobs, steps and timings (log-normal durations)
- [ ] Planted optimization issues configurable: missing cache, serialized jobs, unsharded tests

## [M1-19] Simulator: tests, flaky tests and bug commits
- **Labels:** type:feature, area:simulator, priority:p0
- **Depends on:** M1-18, M1-17

### Description
Generate test executions per run. Normal tests pass; bug commits break specific tests until a fix commit; flaky tests fail randomly with a configured probability and category.

### Acceptance criteria
- [ ] Flaky tests configurable by count, failure probability and category
- [ ] Retries simulated (flaky tests may pass on retry)
- [ ] Ground-truth labels written for every flaky test and every bug-induced failure
- [ ] Test durations with realistic variance

## [M1-20] Simulator: failure injection, log text and resource profiles
- **Labels:** type:feature, area:simulator, priority:p0
- **Depends on:** M1-19

### Description
Inject infrastructure, dependency, configuration, compilation and lint failures with realistic log text from a template corpus, and generate CPU and memory samples per step.

### Acceptance criteria
- [ ] Failure rates per root-cause category configurable; root cause written as ground truth
- [ ] Log templates stored in a versioned corpus file (later enriched in M5-09)
- [ ] Key error lines marked in ground truth for key-line evaluation
- [ ] Resource profile per step type (CPU-bound, IO-bound, memory-heavy)

## [M1-21] Simulator connector and Generate repository API
- **Labels:** type:feature, area:simulator, area:api, priority:p0
- **Depends on:** M1-03, M1-20

### Description
Expose the simulator as an `IRunSource` so simulated repositories go through the same ingestion path and appear in the UI like real ones.

### Acceptance criteria
- [ ] A Simulator connection exists by default
- [ ] `POST /api/simulator/repositories` with scenario name and seed creates and ingests a repository
- [ ] Simulated data stored in the canonical model; labels only in the label store

## [M1-22] Finding model, analyzer abstraction and analysis pipeline
- **Labels:** type:feature, area:analysis-core, priority:p0
- **Depends on:** M1-02, M1-16

### Description
Shared output for all modules: `IAnalyzer` interface and the pipeline that runs analyzers after each sync.

### Acceptance criteria
- [ ] Finding stores module, type, target entity, score, confidence, explanation, suggested action, evidence references and analyzer version
- [ ] Analyzers registered by dependency injection and run in a defined order (Flaky before Failures)
- [ ] Re-analysis replaces findings of the same analyzer version idempotently
- [ ] `GET /api/repositories/{id}/findings` with filters by module and type

## [M1-23] Repository onboarding check
- **Labels:** type:feature, area:ingestion, area:api, priority:p1
- **Depends on:** M1-09, M1-10, M1-12

### Description
Per repository, report which data is available for each module and give copy-paste YAML snippets for what is missing.

### Acceptance criteria
- [ ] Checks: test reports present, collector present, cache used, enough history
- [ ] Each missing item returns a YAML snippet and an explanation of which features it unlocks
- [ ] Exposed through `GET /api/repositories/{id}/onboarding`

## [M1-24] Read API for repositories, runs, jobs, steps and logs
- **Labels:** type:feature, area:api, priority:p0
- **Depends on:** M1-02

### Description
Paged read endpoints with an OpenAPI document, and a generated TypeScript client for the frontend.

### Acceptance criteria
- [ ] Endpoints for repositories with KPIs, runs (filters: branch, status, date), run detail with jobs and steps, step logs
- [ ] OpenAPI document generated at build time
- [ ] TypeScript client generated with orval or NSwag and committed under `web/src/api`
- [ ] Integration tests for each endpoint

## [M1-25] UI: Connections page
- **Labels:** type:feature, area:frontend, priority:p0
- **Depends on:** M1-04, M1-21, M1-24

### Description
Manage connections: add a GitHub PAT, test it, choose repositories to track, and generate simulated repositories.

### Acceptance criteria
- [ ] Add GitHub connection with step-by-step PAT instructions and permission check result
- [ ] Select repositories to track from the accessible list
- [ ] Simulator section to generate a repository from a scenario and seed

## [M1-26] UI: Repository list with KPIs
- **Labels:** type:feature, area:frontend, priority:p0
- **Depends on:** M1-24

### Description
List tracked repositories with health indicators and sync status.

### Acceptance criteria
- [ ] Columns: provider, name, success rate, median duration, flaky count (placeholder until M2), last sync
- [ ] Sync now button and sync status indicator
- [ ] Clicking a repository opens its detail page with tabs

## [M1-27] UI: Runs list and run detail
- **Labels:** type:feature, area:frontend, priority:p0
- **Depends on:** M1-26

### Description
Runs tab with filtering and a run detail page showing jobs, steps, timings and a log viewer.

### Acceptance criteria
- [ ] Runs table with filters (branch, status, date) and pagination
- [ ] Run detail: jobs with status and duration, step timeline, test summary
- [ ] Log viewer with virtualized scrolling and step sections

## [M1-28] UI: Repository Settings tab
- **Labels:** type:feature, area:frontend, priority:p1
- **Depends on:** M1-23, M1-26

### Description
Settings tab showing sync configuration, onboarding status and collector setup.

### Acceptance criteria
- [ ] Shows sync status, backfill window and last error
- [ ] Onboarding checklist with copyable YAML snippets
- [ ] Cost rate table per runner type editable (used in M4)
