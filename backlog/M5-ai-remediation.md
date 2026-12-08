# M5: AI remediation layer

## [M5-01] LLM client integration with Ollama and Qwen
- **Labels:** type:feature, area:ai, priority:p0
- **Depends on:** M0-06, M1-22

### Description
Integrate the local Qwen model through `Microsoft.Extensions.AI` (`IChatClient`) with the Ollama provider (ADR-012). LM Studio must work through configuration only.

### Acceptance criteria
- [ ] Model tag, endpoint, temperature (0), seed and context size configurable; values recorded with every response
- [ ] Health endpoint reports whether the model is reachable and loaded
- [ ] JSON-schema constrained output supported
- [ ] Switching to an OpenAI-compatible endpoint (LM Studio) requires no code change

## [M5-02] Remediation storage, response cache and background queue
- **Labels:** type:feature, area:ai, priority:p0
- **Depends on:** M5-01

### Description
Generate remediations asynchronously and cache them by prompt hash for reproducibility.

### Acceptance criteria
- [ ] Remediation stores finding, model id, prompt template version, prompt hash, response, validation result
- [ ] Identical prompt returns the cached response without calling the model
- [ ] Background queue with status (queued, running, done, failed) and timeout

## [M5-03] Evidence pack builder for failure findings
- **Labels:** type:feature, area:ai, priority:p0, rq:rq5
- **Depends on:** M5-02, M3-08

### Description
Build an ID-tagged context for a failure: classified cause, key log lines, changed files, similar past failures and their fixing commits.

### Acceptance criteria
- [ ] Every evidence item has a stable id the model can cite
- [ ] Pack size bounded (token budget configurable)
- [ ] Unit tests on simulator failures

## [M5-04] Evidence pack builder for flaky test findings
- **Labels:** type:feature, area:ai, priority:p0, rq:rq5
- **Depends on:** M5-02, M2-05

### Description
Build context for a flaky test: statistics, failure messages and stack traces, and the test source code fetched at the commit through the GitHub Contents API.

### Acceptance criteria
- [ ] Test source located by test identity (file and method) with a fallback when not found
- [ ] Includes distinct failure messages and representative stack traces
- [ ] Token budget respected

## [M5-05] Evidence pack builder for optimization findings
- **Labels:** type:feature, area:ai, priority:p0, rq:rq5
- **Depends on:** M5-02, M4-03

### Description
Build context for an optimization finding: workflow YAML, bottleneck findings, rule recommendations, timing and resource summaries.

### Acceptance criteria
- [ ] Includes the relevant workflow excerpt with line numbers
- [ ] Includes what-if estimates computed by M4-08 (the LLM never produces savings numbers)

## [M5-06] Versioned prompt templates and output schemas
- **Labels:** type:feature, area:ai, priority:p0, rq:rq5
- **Depends on:** M5-03, M5-04, M5-05

### Description
One prompt template and JSON schema per module, stored in the repository with version numbers.

### Acceptance criteria
- [ ] Schema fields: explanation, category (failures and flaky), proposedPatch (unified diff), citedEvidenceIds, confidence
- [ ] Template version stored with each remediation
- [ ] Grounded and ungrounded (raw log only) variants available for the RQ5 ablation

## [M5-07] Remediation output validation
- **Labels:** type:feature, area:ai, priority:p0, rq:rq5
- **Depends on:** M5-06

### Description
Reject or flag answers that are not grounded or not applicable.

### Acceptance criteria
- [ ] Schema validation
- [ ] Every cited evidence id must exist in the pack; claims without citations flagged
- [ ] YAML patches must parse (YamlDotNet) and pass actionlint
- [ ] Patches must apply cleanly to the referenced file version
- [ ] Validation result stored and shown

## [M5-08] Remediation API and Explain and propose fix UI
- **Labels:** type:feature, area:ai, area:frontend, priority:p0
- **Depends on:** M5-07

### Description
Button on every finding that requests a remediation and a side panel that shows it.

### Acceptance criteria
- [ ] `POST /api/findings/{id}/remediation` queues generation; `GET` returns status and result
- [ ] Panel shows explanation, diff viewer, cited evidence links, confidence and validation status
- [ ] Copy patch button; no automatic changes to repositories (ADR-011)

## [M5-09] Simulator log corpus enrichment with Qwen
- **Labels:** type:task, area:simulator, area:ai, priority:p1
- **Depends on:** M5-01, M1-20

### Description
Offline tool that asks Qwen for many realistic log variants per failure category, then reviews and commits them to the simulator corpus.

### Acceptance criteria
- [ ] Command-line tool generates variants per category with seed and model recorded
- [ ] Output deduplicated, manually spot-checked and committed
- [ ] Simulator keeps producing identical output for the same seed and corpus version

## [M5-10] LLM-assisted pre-labeling of failure logs
- **Labels:** type:feature, area:ai, area:evaluation, priority:p1, thesis, rq:rq1
- **Depends on:** M5-01, M3-06

### Description
Qwen suggests a root cause in the labeling UI; the human confirms or corrects. Agreement is measured.

### Acceptance criteria
- [ ] Pre-label shown in the labeling queue, stored with source `llm-assisted`
- [ ] Human final label always stored separately
- [ ] Cohen's kappa between LLM and human reported

## [M5-11] Evaluation: RQ5 LLM remediation experiments
- **Labels:** type:experiment, area:evaluation, priority:p0, thesis, rq:rq5
- **Depends on:** M5-08, M2-07, M4-12

### Description
Measure whether grounded Qwen remediations are correct and useful.

### Acceptance criteria
- [ ] Failures: LLM root-cause macro-F1 compared with rules and ML on the same set; explanation correctness on a rubric
- [ ] Flaky: category accuracy against planted categories; fix success rate (apply patch, rerun test 50 times)
- [ ] Optimization: YAML validity rate; applied patches measured on the testbed
- [ ] Grounded versus ungrounded ablation; unsupported-claim rate; latency per remediation
- [ ] Results exported as CSV and plots
