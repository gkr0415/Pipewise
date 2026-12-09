# Pipewise — Architecture & Implementation Plan

> Bachelor's thesis project. Status: **agreed plan, pre-implementation.**
> Every decision below is recorded in [`docs/adr/`](adr/README.md).

---

## 1. Purpose and scope

A web application that connects to CI/CD providers (GitHub Actions first), ingests pipeline history,
and provides three analysis modules plus an AI remediation layer:

| Module | Goal |
|---|---|
| **M1 — Failure Analysis & Prediction** | Classify the root cause of failed runs; predict failure risk of upcoming runs |
| **M2 — Flaky Test Detection & Prioritization** | Detect flaky tests from execution history; rank them for quarantine/fix |
| **M3 — Pipeline & Resource Optimization** | Detect bottlenecks; recommend caching/parallelization/sharding; right-size runners |
| **AI Remediation Layer** | Explain findings of M1–M3 in plain language and propose concrete fixes using a local LLM (Qwen) |

**Guiding principles**

1. **Modular monolith** — one deployable backend, strictly separated modules ([ADR-001](adr/001-modular-monolith.md)).
2. **One data model, many analyzers** — all modules read the same canonical model and emit the same `Finding` output.
3. **Baseline → advanced** — every module has an interpretable baseline (rules/statistics) and an advanced (ML) approach, compared on the same data.
4. **Ground truth first** — data with known labels exists before algorithms are written.
5. **Algorithms detect, the LLM explains and proposes** — the LLM never replaces measurable detection logic.
6. **Advisor, not actor** — the application never modifies a user's repository.

---

## 2. Research questions

| RQ | Question | Module | Primary metrics |
|---|---|---|---|
| **RQ1** | How accurately do rule-based and ML approaches classify CI failure root causes? | M1 | Macro-F1, per-class P/R, key-line recall |
| **RQ2** | Can build failure be predicted better than the "same as last build" baseline? | M1 | PR-AUC, ROC-AUC, Brier score |
| **RQ3** | How accurately and how early can flaky tests be detected from execution history alone, and how much build noise does priority-based quarantine remove? | M2 | P/R/F1, detection latency, noise reduction, NDCG@k |
| **RQ4** | How much CI time/cost do optimization recommendations save in measured before/after runs, and how accurate are what-if estimates? | M3 | Wall-clock & CI-minute reduction, MAPE |
| **RQ5** | Can a local LLM, grounded in algorithmic evidence, produce correct explanations and fixes for CI/CD problems? | AI | Fix success rate, YAML validity, grounded vs. ungrounded accuracy, unsupported-claim rate |

Engineering contribution: the extensible platform itself (architecture, canonical data model, connector abstraction).

---

## 3. Technology stack

| Concern | Choice | ADR |
|---|---|---|
| Backend runtime | .NET 10 (LTS), C# | [002](adr/002-backend-stack.md) |
| API | ASP.NET Core controllers (thin) + module services + OpenAPI | 002 |
| Background work | .NET Hosted Services (Hangfire optional) | [010](adr/010-batch-processing.md) |
| Persistence | PostgreSQL + EF Core (TimescaleDB optional for samples) | [004](adr/004-persistence.md) |
| ML | ML.NET (LightGBM/FastTree, SDCA, logistic regression, TF-IDF, PFI, feature contributions) | [009](adr/009-mlnet-only.md) |
| Log parsing | Own C# implementation of Drain | 002 |
| GitHub access | Octokit.NET + fine-grained PAT | [006](adr/006-github-auth-pat.md) |
| LLM | Qwen (~14B, 4-bit) via Ollama, accessed through `Microsoft.Extensions.AI` | [012](adr/012-local-llm-remediation.md) |
| Frontend | React + TypeScript + Vite, TanStack Query, React Router, MUI, ECharts, React Flow | [003](adr/003-react-frontend.md) |
| API client | Generated from OpenAPI (orval or NSwag) | 003 |
| Tests | xUnit, FluentAssertions, Testcontainers; Vitest + React Testing Library | 002/003 |
| Deployment | Docker Compose (Postgres, API, web/nginx); Ollama runs on host | [014](adr/014-single-user-local.md) |
| Experiments | `Evaluation` console app → CSV; plots via ScottPlot | [013](adr/013-evaluation-protocol.md) |

**Target hardware for the LLM:** AMD Radeon RX 7800 XT (16 GB VRAM). Ollama on Windows supports this card via ROCm;
LM Studio (Vulkan, OpenAI-compatible API) is the fallback. Verified with a benchmark in Milestone 0.

---

## 4. System overview

```
┌──────────────────────────── Data sources ────────────────────────────┐
│ GitHub Actions API (PAT) │ Test-report artifacts │ Metrics artifacts │
│ Synthetic simulator      │ Public datasets (GHALogs, LogChunks, …)  │
│ (GitLab — future)                                                    │
└──────────────────┬───────────────────────────────────────────────────┘
                   │  Connectors (IRunSource)
                   ▼
┌──────────────────────────────────────┐
│ Ingestion & Normalization            │  canonical model, stable test IDs,
│ (log chunking, Drain, report parsing,│  idempotent upserts, secret masking
│  metrics artifact parsing)           │
└──────────────────┬───────────────────┘
                   ▼
┌────────────── Unified CI Data Store (PostgreSQL) ──────────────┐
│ Connection · Repository · Workflow · PipelineRun · Commit       │
│ Job · Step · TestCase · TestExecution · LogEvent · LogTemplate  │
│ ResourceSample · CacheEvent · GroundTruthLabel                  │
└───────┬───────────────────────┬────────────────────────┬────────┘
        ▼                       ▼                        ▼
┌────────────────┐     ┌────────────────┐      ┌──────────────────┐
│ M1 Failures    │◄────┤ M2 Flaky Tests │      │ M3 Optimization  │
└───────┬────────┘     └───────┬────────┘      └────────┬─────────┘
        └──────────────┬───────┴────────────────────────┘
                       ▼
              Findings (shared output model)
                       │
                       ▼
        ┌──────────────────────────────┐
        │ AI Remediation Layer (Qwen)  │  evidence pack → prompt → JSON
        │ explanation + fix proposal   │  → validation → cached Remediation
        └──────────────┬───────────────┘
                       ▼
   ┌─────────────────────────┐      ┌──────────────────────────┐
   │ ASP.NET Core API        │◄────►│ React web app            │
   └─────────────────────────┘      └──────────────────────────┘
   ┌─────────────────────────┐
   │ Evaluation harness (CLI)│  experiments vs. ground truth → CSV/plots
   └─────────────────────────┘
```

### Solution structure

```
src/
  Pipewise.Domain                  entities, value objects (no dependencies)
  Pipewise.Abstractions            IRunSource, IAnalyzer, IRemediator, Finding model
  Pipewise.Infrastructure          EF Core DbContext, migrations, repositories, encryption
  Pipewise.Ingestion               sync orchestration, report/metrics parsers, Drain
  Pipewise.Connectors.GitHub       Octokit-based connector (PAT)
  Pipewise.Connectors.Simulator    synthetic CI history + ground truth
  Pipewise.Connectors.Datasets     importers for public datasets
  Pipewise.Modules.Failures        M1
  Pipewise.Modules.Flaky           M2
  Pipewise.Modules.Optimization    M3
  Pipewise.AI                      remediation layer (prompts, evidence packs, validation)
  Pipewise.Api                     ASP.NET Core host, endpoints, background services
  Pipewise.Evaluation              experiment runner (console)
web/                               React + TypeScript + Vite
tools/
  ci-metrics-collector/            reusable GitHub Action (Linux sampler)
testbeds/                          (separate GitHub repos, referenced here)
tests/                             unit + integration tests per project
docs/                              this document, ADRs, thesis figures
```

**Dependency rule:** modules depend only on `Domain` and `Abstractions`; they never reference each other directly.
M1 consumes M2 output through persisted `Finding`s / a read interface, not a project reference.

---

## 5. Unified data model

Platform-neutral ([ADR-005](adr/005-canonical-data-model.md)). GitHub-specific identifiers are stored as `ExternalId`.

| Entity | Key fields |
|---|---|
| **Connection** | id, provider (`GitHub`, `Simulator`, `Dataset`, later `GitLab`), display name, encrypted credential, created |
| **Repository** | id, connection, external id, owner/name, default branch, last synced, onboarding status |
| **Workflow** | id, repository, path, name, YAML content (versioned by commit SHA) |
| **Commit** | sha, repository, author, timestamp, parent sha, message, changed files (path, additions, deletions) |
| **PipelineRun** | id, workflow, commit sha, branch, trigger event, run attempt, status/conclusion, queued/started/completed |
| **Job** | id, run, name, runner label/size, `needs` (DAG edges), status, queued/started/completed |
| **Step** *(optional — GitLab has none)* | id, job, order, name, action/command, status, started/completed |
| **TestCase** | id, repository, stable identity `suite::class::method[params]` |
| **TestExecution** | id, test case, job, run, attempt, outcome, duration, failure-message hash, message, stack trace excerpt |
| **LogTemplate** | id, Drain template text, first seen |
| **LogEvent** | id, step/job, line range, template id, parameters, severity, is-key-line |
| **ResourceSample** | job, timestamp, CPU %, memory used, disk read/write, network |
| **CacheEvent** | job, step, cache key, hit/miss, restore duration |
| **Finding** | id, module, type, target entity (type + id), score, confidence, explanation (matched rule / feature contributions), suggested action, evidence refs, created, analyzer version |
| **Remediation** | id, finding, model id/version, prompt template version, prompt hash, explanation, proposed patch (diff), cited evidence, validation result, created |
| **GroundTruthLabel** | entity type + id, label type, value, source (`simulator`/`testbed`/`manual`/`dataset`/`llm-assisted`), annotator |

`GroundTruthLabel` is stored separately and **never read by analyzers** — only by the Evaluation harness.

---

## 6. Data sources and ingestion

Hybrid strategy ([ADR-007](adr/007-hybrid-data-strategy.md)):

| Source | Ground truth? | Realistic? | Role |
|---|---|---|---|
| **Synthetic simulator** | Exact | Partially | Controlled experiments, sensitivity analyses, unlimited data, demo |
| **Own testbed repos** on GitHub Actions | Yes (planted) | Fully | Validates simulator results on real CI; before/after experiments |
| **Public datasets** | Partly (existing labels) | Fully | External validity; labeled logs and flaky-test lists |

### 6.1 GitHub connector (PAT)

- Fine-grained PAT, read-only: **Actions**, **Contents**, **Metadata** ([ADR-006](adr/006-github-auth-pat.md)).
- Token stored encrypted (ASP.NET Core Data Protection), never sent to the browser.
- **Backfill** on repo add (default 90 days — GitHub's default log/artifact retention), then **incremental polling** + manual "Sync now".
- Fetched per run: run metadata, jobs + steps (timings), job logs, workflow YAML at the run's SHA, commit + changed files, artifacts.
- Rate-limit aware (5,000 req/h): conditional requests (ETags), backoff, resumable sync cursor.
- GitHub App support is a future extension behind the same `IRunSource` interface.

### 6.2 Metrics: three kinds ([ADR-008](adr/008-metrics-collection.md))

| Kind | Source | Availability | Powers |
|---|---|---|---|
| **Timing** (queue, job, step durations, attempts, DAG) | GitHub API | Every repo | M1 features, M3 critical path, bottlenecks, sharding, what-if |
| **Test results** | JUnit/TRX uploaded as artifact (convention: `test-results*`) | Repos following the convention | M2, M1 test-failure features |
| **Cache hit/miss** | Parsed from `actions/cache` log lines | Repos using actions/cache | M3 cache rules |
| **Resource** (CPU, memory, disk I/O) | Own **ci-metrics-collector** action → artifact `ci-metrics-<job>` | Repos with the collector (Linux runners, MVP) | M3 runner sizing |

**ci-metrics-collector** (in `tools/`): first step starts a background sampler (reads `/proc` every 1–2 s);
an automatic post-step (runs even on failure) stops it and uploads the samples. The ingestor aligns samples with step timings.

**Onboarding check:** per repository the app shows which data is available
(test reports ✔/✖, collector ✔/✖, cache ✔/✖) with copy-paste YAML snippets.

**Duration-vs-cores data without paid runners:** testbed workflows re-run the same build with
`taskset` / Docker `--cpus` limits (1, 2, 4 cores) on free runners.

### 6.3 Synthetic simulator

- Scenario files (YAML) define: commits, tests, flaky tests (count + failure probability + flakiness category),
  real-bug commits (break until fix), infra/dependency/config failure rates, step duration distributions,
  planted optimization issues (missing cache, serialized jobs, unsharded tests), resource profiles.
- Deterministic with a seed. Writes canonical data + `GroundTruthLabel`s.
- Log text comes from a **template corpus** — enriched once, offline, with Qwen-generated variants per failure category,
  committed to the repo (so the simulator stays reproducible).
- Appears in the UI as the `Simulator` connection ("Generate repository" from a scenario).

### 6.4 Testbed repos

1–2 small public repos (e.g. .NET and Node) with:
- planted flaky tests per category (async wait, order dependency, time, randomness, shared state, network);
- planted failures (compile, dependency, config, infra-like timeouts);
- deliberately inefficient workflows (no cache, serialized jobs, one giant test job);
- the metrics collector and test-report artifacts enabled.

Workflows are triggered N times (scheduled/`workflow_dispatch`) to build history. **Data collection starts early (Milestone 1).**

### 6.5 Public datasets (verify content and license in M0)

| Dataset | Use |
|---|---|
| GHALogs | Real GitHub Actions logs → M1 classification, M3 timings |
| LogChunks | Logs with labeled failure-explaining lines → RQ1 key-line extraction |
| TravisTorrent | Build outcomes + commit data → RQ2 prediction (older CI platform; threat to validity) |
| IDoFT / iDFlakies | Confirmed flaky tests (labels, not run histories) → partial RQ3 validation, flakiness categories |

Each dataset gets an importer in `Pipewise.Connectors.Datasets`.

---

## 7. Module specifications

All analyzers implement `IAnalyzer` and emit `Finding`s with an explanation (matched rule or feature contributions).

### 7.1 M1 — Failure Analysis & Prediction

**1A. Root-cause classification**

- **Input:** failed runs/jobs/steps, step logs, test executions, step type, exit info, M2 flaky scores.
- **Taxonomy:** Compilation · Test failure (deterministic) · Flaky test · Dependency/Network · Infrastructure (timeout, OOM, disk, runner lost) · Configuration (YAML, secrets, permissions) · Lint/Static analysis · Unknown.
- **Preprocessing:** Drain template extraction; error-region detection → key lines.
- **Baseline:** curated regex signature library + step-type rules (fully explainable: "matched rule `NU1101` → Dependency").
- **Advanced:** key-line templates → TF-IDF + structured features → ML.NET multiclass (SDCA max-entropy, LightGBM). kNN similarity over past failures ("seen before in run #X, fixed by commit Y").
- **Labels:** simulator, testbed, LogChunks, ~300–500 manually labeled real logs (Qwen pre-labels, human verifies).
- **Metrics:** macro-F1, per-class precision/recall, confusion matrix, top-3 accuracy, Unknown rate, key-line recall, log reduction ratio.

**1B. Failure-risk prediction**

- **Input:** commit features (churn, file count, file types touched: build files / CI config / tests), history (last status, failure rate last N, time since last green), author recent failure rate, branch, trigger.
- **Baselines:** majority class; "same as last build"; logistic regression.
- **Advanced:** LightGBM/FastTree with per-prediction feature contributions.
- **Protocol:** strictly time-ordered train/test split; imbalance handling.
- **Metrics:** PR-AUC (primary), ROC-AUC, F1@threshold, Brier score + calibration plot, % failures caught when flagging top-k% riskiest runs.

### 7.2 M2 — Flaky Test Detection & Prioritization

- **Input:** TestExecution history (outcome, duration, attempt, SHA, runner, timestamp, message hash), retries, changed files between runs.
- **Baseline heuristics:**
  1. Same-commit flip (pass + fail on identical SHA, or pass on retry) — strongest evidence.
  2. Flip rate in a sliding window, excluding runs where related code changed.
  3. Failure-message variability.
- **Advanced:**
  - Beta–Binomial posterior → `P(flaky)` with credible interval.
  - ML.NET classifier on flip rate, duration CoV, timeout keywords, runner dependence, time-of-day clustering, co-failure with infra errors.
- **Prioritization:** `Priority = P(flaky) × Impact`, Impact = weighted(failure frequency, pipelines blocked, CI minutes wasted on reruns, developers affected). Transparent weights + sensitivity analysis. Actions: **Quarantine / Fix soon / Monitor**.
- **Ground truth:** simulator, testbed (re-run N times on fixed SHA), IDoFT/iDFlakies.
- **Metrics:** precision/recall/F1, detection latency (runs until flagged), false-quarantine rate, flaky noise reduction (% red builds that become green under quarantine), CI minutes saved, NDCG@k.

### 7.3 M3 — Pipeline & Resource Optimization

- **Input:** job DAG, step/job timings, queue times, cache events, test durations, runner sizes, workflow YAML, resource samples, cost rate table.
- **Baseline:**
  - Critical Path Method on the job DAG.
  - P50/P95 durations; regression detection (Mann–Kendall / CUSUM).
  - Rule catalog: missing dependency cache, low cache hit rate, unnecessary `needs` serialization, long single test job, missing path filters, Docker build without layer cache, redundant steps.
- **Advanced:**
  - Test sharding planner — LPT greedy bin-packing on historical test durations → shard count + expected speedup.
  - Runner-sizing advisor — P95 CPU / peak memory → over/right/under-provisioned; Amdahl-style duration-vs-cores fit → cost/time Pareto front.
  - What-if simulator — replays the DAG with modified durations to estimate new wall-clock time.
- **Metrics:** measured before/after on testbeds (wall-clock, CI minutes, cost, cache hit rate, CPU utilization), MAPE of what-if estimates, critical-path reduction %, recommendation precision.

---

## 8. AI Remediation Layer

([ADR-012](adr/012-local-llm-remediation.md)) — *algorithms detect, the LLM explains and proposes.*

### Flow

1. **Evidence pack builder** (per module) collects a compact, ID-tagged context:
   - M1: classified cause, Drain key lines (~50), changed files, similar past failures + fixing commits.
   - M2: flakiness statistics, failure messages/stack traces, **test source code** at the SHA (GitHub Contents API).
   - M3: workflow YAML, bottleneck findings, rule recommendations, timing/resource summaries.
2. **Versioned prompt template** per module (stored in repo).
3. **Qwen via Ollama** through `IChatClient` (`Microsoft.Extensions.AI`); temperature 0, fixed seed, pinned model tag.
4. **Structured JSON output** enforced with a JSON schema: `explanation`, `category` (M1/M2), `proposedPatch` (unified diff), `citedEvidenceIds`, `confidence`.
5. **Validation:** schema check; every claim must cite existing evidence IDs; YAML patches must parse (YamlDotNet) and pass actionlint; patch must apply cleanly.
6. **Persist + cache** as `Remediation` keyed by prompt hash. Generation runs as a background job.

**Savings numbers are never produced by the LLM** — M3 estimates come from the what-if simulator.

### UI

"Explain & propose fix" button on each finding → panel with explanation, diff, evidence links, confidence, validation status. User copies the fix (advisor mode; auto-PR is future work).

### Model

Qwen coder variant, ~14B parameters, 4-bit quantization (~9–10 GB VRAM) on RX 7800 XT. Exact tag chosen in M0 after a benchmark (tokens/s, quality on 10 sample findings). Swappable via configuration (other Qwen versions, LM Studio, or a cloud model for comparison).

### Offline uses (same infrastructure)

- Enrich the simulator's log template corpus (run once, output committed).
- Pre-label real failure logs for human verification; report human–LLM agreement (Cohen's κ).

### RQ5 evaluation

| Module | Metric |
|---|---|
| M1 | Root-cause macro-F1: LLM vs. rules vs. ML on the same set; explanation correctness (rubric) |
| M2 | Flakiness category accuracy vs. planted category; **fix success rate** (apply patch, rerun test 50×, flakiness gone?) |
| M3 | YAML validity rate; patch applied in testbed → measured time saved |
| All | **Grounded vs. ungrounded** (evidence pack vs. raw log) ablation; unsupported-claim rate; latency |

---

## 9. Web application

```
Connections ─► Repositories ─► Repository
  GitHub ✔        list with KPIs     tabs: Overview · Runs · Failures ·
  Simulator ✔     (success rate,           Flaky tests · Optimization · Settings
  GitLab (later)   flaky count,
                   median duration,
                   last sync)
```

| Tab | Content | Module |
|---|---|---|
| Overview | Health KPIs, trends, top findings across modules | All |
| Runs | Run list → run detail: job DAG with critical path, steps/timings, log with highlighted key lines, root cause, risk | M1, M3 |
| Failures | Root-cause distribution over time, similar-failure clusters, risk of recent commits with explanation | M1 |
| Flaky tests | Ranked table (P(flaky), impact, action), per-test pass/fail timeline | M2 |
| Optimization | Bottlenecks, recommendation cards + YAML snippet + estimated savings, sharding plan, sizing advice, what-if | M3 |
| Settings | Sync status/backfill, onboarding check, collector setup, cost rates | — |

Plus a global **Evaluation** page that runs experiments against ground truth and shows result tables.
Each finding card offers **"Explain & propose fix"** (AI layer).

---

## 10. Evaluation methodology

([ADR-013](adr/013-evaluation-protocol.md))

- Ground-truth labels isolated from analyzers; only the Evaluation harness reads them.
- **Time-ordered splits** for anything predictive; no random shuffling across time.
- Every advanced method is compared against its baseline(s) on identical data.
- Simulator experiments vary one parameter at a time (flake probability, history length, noise level) → sensitivity curves.
- Testbed experiments validate that simulator conclusions hold on real CI.
- All experiments run from one command (`Pipewise.Evaluation run --all`) with fixed seeds; outputs CSV + plots for the thesis.
- Threats to validity documented: synthetic bias, dataset age (TravisTorrent), small testbeds, single annotator, LLM non-determinism.

---

## 11. Non-functional requirements

| Area | Requirement |
|---|---|
| Security | PAT encrypted at rest; never exposed to frontend; additional secret masking on stored logs; LLM runs locally (no data leaves machine) |
| Reproducibility | Seeds everywhere; pinned model tag; versioned prompts; cached LLM responses; analyzer version stored on each Finding |
| Extensibility | New CI provider = new `IRunSource`; new analyzer = new `IAnalyzer`; new LLM backend = config change |
| Performance | Analysis of a 90-day history for a mid-size repo completes in minutes in batch; LLM generation async |
| Deployment | `docker compose up` (Postgres, API, web); Ollama on host; single user, no auth (ADR-014) |
| Quality | Unit tests for algorithms, Testcontainers integration tests, repo CI on GitHub Actions |

---

## 12. Milestones

Ordered by dependency; sized by effort, no calendar dates yet. Each module milestone includes its UI tab.

| # | Milestone | Deliverables | Exit criteria |
|---|---|---|---|
| **M0** | Foundations | Literature notes; solution skeleton (backend + React); repo CI; Docker Compose; Ollama + Qwen benchmark on RX 7800 XT; dataset availability/license check | Solution builds and runs; LLM benchmark recorded; datasets confirmed |
| **M1** | Data foundation | Domain model + migrations; GitHub connector (PAT, backfill, incremental sync); test-report + cache parsing; ci-metrics-collector action; simulator v1; testbed repos running; UI: Connections, Repositories, Runs, Settings/onboarding | One real repo and one simulated repo browsable in the UI from the same schema |
| **M2** | Flaky tests (M2) | Heuristics, Beta–Binomial score, ML classifier, prioritization; IDoFT importer; Flaky tab | RQ3 metrics computed on simulator + testbed |
| **M3** | Failure analysis (M1) | Drain, key-line extraction, rule classifier, ML classifier, kNN similarity, risk predictor; LogChunks/GHALogs/TravisTorrent importers; labeling workflow; Failures tab | RQ1 + RQ2 metrics vs. baselines |
| **M4** | Optimization (M3) | Critical path, rule catalog, regression detection, sharding planner, sizing advisor, what-if simulator; Optimization tab with DAG view | RQ4 before/after measured on testbed |
| **M5** | AI remediation layer | Evidence pack builders, prompt templates, Ollama integration, JSON-schema output, validation, caching; "Explain & propose fix" UI; simulator corpus enrichment | RQ5 metrics incl. grounded vs. ungrounded ablation |
| **M6** | Integration & hardening | Overview tab, Evaluation page, end-to-end tests, performance pass, documentation | Fresh-machine demo via `docker compose up` |
| **M7** | Evaluation & thesis | All experiments reproducible from one command; result tables/plots; threats to validity | Thesis numbers reproduce exactly |

M2 (flaky) precedes M1 (failures) because "Flaky test" is a root-cause class that M1 consumes.

---

## 13. Out of scope (future work)

- GitLab connector; GitHub App authentication; webhooks / near-real-time processing
- Automatic pull requests with fixes; auto-quarantine
- Windows/macOS metrics collector
- Multi-user authentication and multi-tenancy
- Repo-level conversational assistant (chat)

---

## 14. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Too little real failure data | Simulator + testbeds generate data on demand; public datasets |
| GitHub log/artifact retention (~90 days) | Start testbed collection in M1; app persists everything it ingests |
| Labeling effort | Qwen pre-labeling + human verification; cap at ~300–500 logs |
| ROCm/Ollama issues on AMD | Benchmark in M0; LM Studio (Vulkan) fallback behind the same abstraction |
| LLM part underperforms | Modules have independent baselines and metrics; LLM results reported honestly as RQ5 findings |
| Scope creep | MVP cut lines in §13; milestones gate on exit criteria |
| Dataset format/licensing problems | Verified in M0; each importer is optional |
