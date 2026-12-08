# ADR-013: Evaluation protocol

**Status:** Accepted

## Context
The thesis must report reproducible, leakage-free metrics for RQ1–RQ5.

## Decision
- `GroundTruthLabel` is read only by `Pipewise.Evaluation`, never by analyzers.
- Time-ordered train/test splits for predictive tasks.
- Every advanced method is compared with its baseline(s) on identical data.
- Simulator sensitivity experiments vary one parameter at a time.
- Testbed experiments confirm simulator conclusions on real CI; before/after measurements for M3 and AI fixes.
- One command runs all experiments with fixed seeds and writes CSV + plots.
- Threats to validity are documented (synthetic bias, dataset age, testbed size, single annotator, LLM non-determinism).

## Consequences
- Every thesis number is regenerable from code and data.
- Analyzer and prompt versions are recorded with each result.
