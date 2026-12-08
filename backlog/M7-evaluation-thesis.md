# M7: Evaluation and thesis

## [M7-01] One-command reproducible experiment runner
- **Labels:** type:feature, area:evaluation, priority:p0, thesis
- **Depends on:** M2-10, M3-14, M3-15, M4-12, M5-11

### Description
`Pipewise.Evaluation run --all` runs every experiment with fixed seeds and writes CSV files and plots (ADR-013).

### Acceptance criteria
- [ ] Single command regenerates all results into `results/`
- [ ] Analyzer versions, model versions, prompt versions and seeds recorded in a manifest
- [ ] Plots generated with ScottPlot in a consistent style

## [M7-02] Freeze datasets and models for reproducibility
- **Labels:** type:task, area:evaluation, priority:p0, thesis
- **Depends on:** M7-01

### Description
Snapshot everything the results depend on.

### Acceptance criteria
- [ ] Database snapshot or export of evaluation data with checksums
- [ ] Trained ML models and the pinned LLM tag recorded
- [ ] Reproduction instructions in `docs/reproducibility.md`

## [M7-03] Results tables and figures for the thesis
- **Labels:** type:docs, area:evaluation, priority:p0, thesis
- **Depends on:** M7-01

### Description
Turn experiment outputs into thesis-ready tables and figures for RQ1 to RQ5.

### Acceptance criteria
- [ ] One results table and at least one figure per RQ
- [ ] Each number traceable to a CSV in `results/`

## [M7-04] Threats to validity analysis
- **Labels:** type:docs, area:evaluation, priority:p0, thesis
- **Depends on:** M7-03

### Description
Document internal, external and construct validity threats.

### Acceptance criteria
- [ ] Covers synthetic data bias, dataset age, testbed size, single annotator, LLM non-determinism, collector overhead
- [ ] Mitigation stated for each threat

## [M7-05] Defense demo script
- **Labels:** type:docs, area:devops, priority:p1, thesis
- **Depends on:** M6-07

### Description
A rehearsed demo that works offline using simulated data and cached LLM responses.

### Acceptance criteria
- [ ] Step-by-step script covering all three modules and one remediation
- [ ] Works without internet (simulator data, cached remediations)
- [ ] Backup screen recording
