# M2: Flaky test detection

## [M2-01] Flaky test feature extraction from execution history
- **Labels:** type:feature, area:module-flaky, priority:p0
- **Depends on:** M1-09, M1-19, M1-22

### Description
Compute per-test features over a sliding window of executions, used by all flaky detectors.

### Acceptance criteria
- [ ] Features: same-commit flips, pass-on-retry count, flip rate (excluding runs where related files changed), failure-message variability, duration coefficient of variation, runner dependence, time-of-day clustering, co-failure with infrastructure errors
- [ ] Window size configurable
- [ ] Unit tests with hand-built histories for each feature

## [M2-02] Heuristic flaky test detector (baseline)
- **Labels:** type:feature, area:module-flaky, priority:p0, rq:rq3
- **Depends on:** M2-01

### Description
Interpretable baseline: flag a test when it passes and fails on the same commit, passes on retry, or exceeds a flip-rate threshold.

### Acceptance criteria
- [ ] Rules and thresholds configurable
- [ ] Each Finding explains which rule fired with links to the evidence runs
- [ ] Runs as an analyzer in the pipeline

## [M2-03] Bayesian flakiness score with credible interval
- **Labels:** type:feature, area:module-flaky, priority:p0, rq:rq3
- **Depends on:** M2-01

### Description
Beta-Binomial posterior over the intermittent failure probability, so a test is not flagged after a single flip and confidence grows with evidence.

### Acceptance criteria
- [ ] Prior configurable; posterior mean and 90 percent credible interval stored as score and confidence
- [ ] Only executions without related code changes count as evidence
- [ ] Unit tests verify behavior for few vs. many observations

## [M2-04] ML.NET flaky test classifier
- **Labels:** type:feature, area:module-flaky, priority:p1, rq:rq3
- **Depends on:** M2-01, M1-17

### Description
Supervised classifier (FastTree or LightGBM) trained on simulator and testbed labels, with per-prediction feature contributions for explainability.

### Acceptance criteria
- [ ] Training and evaluation code in the Evaluation project; model saved as a versioned file
- [ ] Per-test explanation shows the top contributing features
- [ ] Training data never includes the evaluation repositories (no leakage)

## [M2-05] Impact scoring and prioritization
- **Labels:** type:feature, area:module-flaky, priority:p0, rq:rq3
- **Depends on:** M2-02, M2-03

### Description
Priority = P(flaky) x Impact, where impact combines failure frequency, pipelines blocked, CI minutes wasted on reruns and developers affected. Output action: Quarantine, Fix soon or Monitor.

### Acceptance criteria
- [ ] Weights configurable and shown in the explanation
- [ ] Action thresholds configurable
- [ ] Wasted CI minutes computed from rerun durations

## [M2-06] IDoFT and iDFlakies dataset importer
- **Labels:** type:feature, area:datasets, priority:p1, rq:rq3
- **Depends on:** M1-03, M1-17, M0-07

### Description
Import confirmed flaky tests and their categories as ground-truth labels for partial validation and category statistics.

### Acceptance criteria
- [ ] Imports project, test identifier and category as labels
- [ ] Mapping of dataset categories to the project taxonomy documented
- [ ] Import is idempotent

## [M2-07] Testbed fixed-commit rerun experiment
- **Labels:** type:experiment, area:testbed, priority:p0, thesis, rq:rq3
- **Depends on:** M1-13

### Description
Rerun the testbed test suite many times on the same commit to measure the real failure rate of each planted flaky test.

### Acceptance criteria
- [ ] Workflow that runs the suite N times (N at least 50) on a fixed SHA
- [ ] Observed failure rate per planted test recorded in the ground-truth file
- [ ] Data ingested and available to the evaluation harness

## [M2-08] Flaky tests API
- **Labels:** type:feature, area:api, priority:p0
- **Depends on:** M2-05

### Description
Endpoints for the ranked flaky test list and per-test history.

### Acceptance criteria
- [ ] `GET /api/repositories/{id}/flaky-tests` with sorting, filtering by action and pagination
- [ ] `GET /api/tests/{id}/history` returns the pass and fail timeline with commits and retries

## [M2-09] UI: Flaky tests tab
- **Labels:** type:feature, area:frontend, priority:p0
- **Depends on:** M2-08

### Description
Ranked table and per-test detail with an outcome timeline and explanation.

### Acceptance criteria
- [ ] Table: test, P(flaky) with interval, impact, priority, action, last flip
- [ ] Detail: pass and fail timeline, same-commit flips highlighted, explanation of rules or features
- [ ] Flaky count shown in the repository list

## [M2-10] Evaluation: RQ3 flaky detection experiments
- **Labels:** type:experiment, area:evaluation, priority:p0, thesis, rq:rq3
- **Depends on:** M2-02, M2-03, M2-04, M2-07

### Description
Compare heuristic, Bayesian and ML detectors against ground truth from the simulator and testbeds.

### Acceptance criteria
- [ ] Precision, recall and F1 per detector on simulator and testbed data
- [ ] Detection latency (runs until flagged) per detector
- [ ] Flaky noise reduction: share of red builds that become green under quarantine; CI minutes saved
- [ ] NDCG@k of the priority ranking against true impact
- [ ] Sensitivity curves: flake probability (1 to 20 percent) and history length
- [ ] Results exported as CSV and plots
