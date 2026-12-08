# M3: Failure analysis and prediction

## [M3-01] Drain log template parser
- **Labels:** type:feature, area:ingestion, priority:p0
- **Depends on:** M1-07

### Description
Own C# implementation of the Drain online log parsing algorithm to turn log lines into templates and parameters.

### Acceptance criteria
- [ ] Configurable depth, similarity threshold and preprocessing masks (numbers, paths, hashes, GUIDs)
- [ ] LogTemplate and LogEvent populated during ingestion
- [ ] Unit tests on known log samples; parsing throughput measured

## [M3-02] Error region and key-line extraction
- **Labels:** type:feature, area:module-failures, priority:p0, rq:rq1
- **Depends on:** M3-01

### Description
Find the lines that explain a failure (error markers, failing step tail, rare templates) so users and later the LLM see about 50 lines instead of thousands.

### Acceptance criteria
- [ ] Key lines flagged on LogEvent with a reason
- [ ] Log reduction ratio computed per failed job
- [ ] Heuristics documented and unit tested

## [M3-03] Root-cause taxonomy and rule-based classifier (baseline)
- **Labels:** type:feature, area:module-failures, priority:p0, rq:rq1
- **Depends on:** M3-02, M2-02

### Description
Classify failed jobs into Compilation, Test failure, Flaky test, Dependency or Network, Infrastructure, Configuration, Lint, Unknown using a curated signature library and step-type rules. Flaky test class uses M2 findings.

### Acceptance criteria
- [ ] Signature library in a versioned data file (regex, category, description)
- [ ] Each Finding shows the matched rule and the matching log line
- [ ] Unknown returned when nothing matches
- [ ] At least 40 signatures covering .NET, Node, Python and common infrastructure errors

## [M3-04] LogChunks dataset importer
- **Labels:** type:feature, area:datasets, priority:p1, rq:rq1
- **Depends on:** M1-03, M1-17, M0-07

### Description
Import LogChunks logs with their labeled failure-explaining lines for key-line evaluation.

### Acceptance criteria
- [ ] Logs stored as LogEvents; labeled lines stored as ground truth
- [ ] Import is idempotent and documented

## [M3-05] GHALogs dataset importer
- **Labels:** type:feature, area:datasets, priority:p1, rq:rq1
- **Depends on:** M1-03, M0-07

### Description
Import a sample of GHALogs runs and logs as real GitHub Actions failure data.

### Acceptance criteria
- [ ] Configurable sample size and selection (by repository or language)
- [ ] Runs, jobs, steps and logs mapped to the canonical model

## [M3-06] Manual labeling workflow for failure root causes
- **Labels:** type:feature, area:evaluation, area:frontend, priority:p0, rq:rq1
- **Depends on:** M1-17, M3-02

### Description
Small UI and API to label root causes of failed jobs quickly, showing key lines first. Has a slot for an LLM pre-label (filled in M5-10).

### Acceptance criteria
- [ ] Queue of unlabeled failures with key lines, keyboard shortcuts per category
- [ ] Labels saved with source `manual` and annotator
- [ ] Export of labels to CSV
- [ ] Goal: 300 to 500 labeled real failures

## [M3-07] ML.NET root-cause classifier
- **Labels:** type:feature, area:module-failures, priority:p0, rq:rq1
- **Depends on:** M3-03, M3-06

### Description
Multiclass classifier on TF-IDF of key-line templates plus structured features (step type, exit info, duration ratio, flaky score). Compare SDCA maximum entropy and LightGBM.

### Acceptance criteria
- [ ] Training and evaluation in the Evaluation project with time-ordered split
- [ ] Model versioned; prediction includes class probabilities and top features
- [ ] Used as the second analyzer next to the rule baseline

## [M3-08] Similar failure search
- **Labels:** type:feature, area:module-failures, priority:p1
- **Depends on:** M3-07

### Description
kNN over failure vectors to show similar past failures and the commit that fixed them (first later green run on the same branch).

### Acceptance criteria
- [ ] Top 5 similar failures with similarity score
- [ ] Fixing commit identified when available
- [ ] Evaluated qualitatively on testbed failures

## [M3-09] Failure-risk feature extraction
- **Labels:** type:feature, area:module-failures, priority:p0, rq:rq2
- **Depends on:** M1-06

### Description
Features available at run start: churn, file count, file types touched (build files, CI config, tests), last status, failure rate over last N runs, time since last green, author recent failure rate, branch, trigger.

### Acceptance criteria
- [ ] Features computed only from data before the run (no leakage), verified by tests
- [ ] Feature table exportable for experiments

## [M3-10] Failure-risk predictor with baselines
- **Labels:** type:feature, area:module-failures, priority:p0, rq:rq2
- **Depends on:** M3-09

### Description
Predict P(fail) for a run. Baselines: majority class, same as last build, logistic regression. Advanced: LightGBM or FastTree with feature contributions and probability calibration.

### Acceptance criteria
- [ ] All models trained on a time-ordered split
- [ ] Risk Finding per new run with probability and top contributing features
- [ ] Class imbalance handled and documented

## [M3-11] TravisTorrent dataset importer
- **Labels:** type:feature, area:datasets, priority:p2, rq:rq2
- **Depends on:** M1-03, M0-07

### Description
Import TravisTorrent build outcomes and commit data for additional RQ2 validation (older CI platform; noted as a threat to validity).

### Acceptance criteria
- [ ] Builds and commits mapped to runs and commits
- [ ] Subset selection configurable

## [M3-12] Failures API
- **Labels:** type:feature, area:api, priority:p0
- **Depends on:** M3-03, M3-08, M3-10

### Description
Endpoints for root-cause results, key lines, similar failures and risk predictions.

### Acceptance criteria
- [ ] Root-cause distribution over time per repository
- [ ] Per failed job: classification from each analyzer, key lines, similar failures
- [ ] Recent runs with risk and explanation

## [M3-13] UI: Failures tab and run detail enrichment
- **Labels:** type:feature, area:frontend, priority:p0
- **Depends on:** M3-12

### Description
Failures tab plus root cause and highlighted key lines in the run detail page.

### Acceptance criteria
- [ ] Root-cause distribution chart over time
- [ ] Run detail shows root cause, matched rule or top features, key lines highlighted in the log viewer
- [ ] Similar failures list with links
- [ ] Risk badge and explanation on recent runs

## [M3-14] Evaluation: RQ1 root-cause classification experiments
- **Labels:** type:experiment, area:evaluation, priority:p0, thesis, rq:rq1
- **Depends on:** M3-03, M3-04, M3-07

### Description
Compare rule-based and ML classifiers on simulator, testbed, dataset and manually labeled data.

### Acceptance criteria
- [ ] Macro-F1, per-class precision and recall, confusion matrix, top-3 accuracy per classifier
- [ ] Unknown rate of the rule baseline
- [ ] Key-line recall and log reduction ratio (LogChunks and simulator)
- [ ] Results exported as CSV and plots

## [M3-15] Evaluation: RQ2 failure prediction experiments
- **Labels:** type:experiment, area:evaluation, priority:p0, thesis, rq:rq2
- **Depends on:** M3-10

### Description
Compare risk predictors against baselines on time-ordered splits.

### Acceptance criteria
- [ ] PR-AUC (primary), ROC-AUC, F1 at chosen threshold, Brier score and calibration plot
- [ ] Share of failures caught when flagging the top k percent riskiest runs
- [ ] Feature importance analysis (PFI)
- [ ] Results exported as CSV and plots
