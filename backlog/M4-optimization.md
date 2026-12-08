# M4: Pipeline and resource optimization

## [M4-01] Critical path analysis on the job DAG
- **Labels:** type:feature, area:module-optimization, priority:p0, rq:rq4
- **Depends on:** M1-08, M1-22

### Description
Critical Path Method over the job graph per run and aggregated over recent runs, including queue time.

### Acceptance criteria
- [ ] Critical path and slack per job computed for each run
- [ ] Aggregated view: jobs most often on the critical path and their median contribution
- [ ] Unit tests on hand-built DAGs including matrix jobs

## [M4-02] Duration statistics and regression detection
- **Labels:** type:feature, area:module-optimization, priority:p1, rq:rq4
- **Depends on:** M1-06, M1-22

### Description
P50 and P95 durations per job and step, and detection of duration regressions over time.

### Acceptance criteria
- [ ] Mann-Kendall trend test and CUSUM change-point detection
- [ ] Regression Finding names the step, the change point and the likely commit range
- [ ] Unit tests with synthetic series

## [M4-03] Workflow optimization rule catalog
- **Labels:** type:feature, area:module-optimization, priority:p0, rq:rq4
- **Depends on:** M1-08, M1-10, M4-01

### Description
Explainable rules that detect common inefficiencies and suggest a YAML snippet.

### Acceptance criteria
- [ ] Rules: missing dependency cache, low cache hit rate, unnecessary needs serialization, long single test job, missing path filters, Docker build without layer cache, redundant steps
- [ ] Each Finding includes evidence, a suggested YAML snippet and an estimated saving (from M4-07 when available)
- [ ] Rules defined in a catalog with id, description and unit tests

## [M4-04] Test sharding planner
- **Labels:** type:feature, area:module-optimization, priority:p0, rq:rq4
- **Depends on:** M1-09

### Description
Use historical test durations and LPT greedy bin packing to propose a shard count and test assignment with expected speedup.

### Acceptance criteria
- [ ] Proposes shard counts 2 to 8 with expected wall-clock time and imbalance
- [ ] Outputs a matrix YAML snippet and the test assignment
- [ ] Unit tests comparing LPT result with a known optimum on small inputs

## [M4-05] Runner sizing advisor
- **Labels:** type:feature, area:module-optimization, priority:p0, rq:rq4
- **Depends on:** M1-12

### Description
Classify each job as over-provisioned, right-sized or under-provisioned from P95 CPU and peak memory relative to runner capacity, and explain per step what limits it (CPU, memory, IO, network).

### Acceptance criteria
- [ ] Thresholds configurable and shown in the explanation
- [ ] Per-step bottleneck type reported
- [ ] Jobs without collector data are skipped with an onboarding hint

## [M4-06] Testbed CPU-limit experiment workflow
- **Labels:** type:experiment, area:testbed, priority:p0, thesis, rq:rq4
- **Depends on:** M1-13

### Description
Run the same build and test with 1, 2 and 4 CPUs (taskset or Docker cpus) on free runners to get real duration-versus-cores data.

### Acceptance criteria
- [ ] Workflow with a matrix over CPU limits, at least 10 runs per limit
- [ ] Collector enabled; CPU limit recorded with each run

## [M4-07] Duration versus cores model and cost-time Pareto front
- **Labels:** type:feature, area:module-optimization, priority:p1, rq:rq4
- **Depends on:** M4-05, M4-06, M1-28

### Description
Fit an Amdahl-style model per job to predict duration on other runner sizes, and combine with the cost rate table to show the cost-time Pareto front.

### Acceptance criteria
- [ ] Model fit with error metrics on held-out runs
- [ ] Recommendation shows predicted duration and cost per runner size
- [ ] Pareto-optimal options highlighted

## [M4-08] What-if simulator
- **Labels:** type:feature, area:module-optimization, priority:p0, rq:rq4
- **Depends on:** M4-01

### Description
Replay the job DAG with modified durations or structure (cache added, jobs parallelized, tests sharded, runner size changed) to estimate the new wall-clock time and CI minutes.

### Acceptance criteria
- [ ] Accepts a list of modifications and returns estimated wall-clock time and total minutes
- [ ] Used by rule findings to attach estimated savings
- [ ] Unit tests on known DAGs

## [M4-09] Optimization API
- **Labels:** type:feature, area:api, priority:p0
- **Depends on:** M4-03, M4-04, M4-05, M4-08

### Description
Endpoints for bottlenecks, recommendations, sharding plans, sizing advice, resource timelines and what-if requests.

### Acceptance criteria
- [ ] Recommendations list with snippet and estimated saving
- [ ] `POST /api/repositories/{id}/what-if` returns estimates
- [ ] Resource timeline per job aligned with steps

## [M4-10] UI: Optimization tab
- **Labels:** type:feature, area:frontend, priority:p0
- **Depends on:** M4-09

### Description
Recommendation cards, sharding plan, runner sizing advice and an interactive what-if panel.

### Acceptance criteria
- [ ] Cards with evidence, copyable YAML snippet and estimated saving
- [ ] Sizing view with cost-time options
- [ ] What-if panel to toggle modifications and see estimated results

## [M4-11] UI: Pipeline DAG view and resource chart
- **Labels:** type:feature, area:frontend, priority:p1
- **Depends on:** M4-09

### Description
React Flow job graph with the critical path highlighted, and an ECharts CPU and memory timeline with step bands, both in the run detail page.

### Acceptance criteria
- [ ] DAG nodes show job duration and status; critical path highlighted
- [ ] Resource chart shows CPU and memory over time with colored step bands
- [ ] Works for runs without collector data (chart hidden with onboarding hint)

## [M4-12] Evaluation: RQ4 before and after experiments
- **Labels:** type:experiment, area:evaluation, priority:p0, thesis, rq:rq4
- **Depends on:** M4-03, M4-04, M4-07, M4-08

### Description
Apply recommendations to the testbed workflows and measure real improvements; compare with what-if predictions.

### Acceptance criteria
- [ ] At least 20 runs before and 20 after each applied recommendation
- [ ] Reported: wall-clock time, CI minutes, cost, cache hit rate, CPU utilization, critical path reduction
- [ ] MAPE of what-if estimates versus measured results
- [ ] Recommendation precision (valid or not) on testbed and simulator planted issues
- [ ] Results exported as CSV and plots
