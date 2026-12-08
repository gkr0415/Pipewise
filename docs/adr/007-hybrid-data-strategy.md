# ADR-007: Hybrid data strategy — simulator + testbeds + public datasets

**Status:** Accepted

## Context
Precision/recall require ground truth, which real repositories do not provide (nobody labels which failures were flaky or why builds failed). Purely synthetic data would undermine external validity.

## Decision
Three complementary sources:
1. **Synthetic simulator** — deterministic (seeded) generator driven by scenario files; writes canonical data plus `GroundTruthLabel`s. Log text from a template corpus enriched once, offline, by Qwen and committed to the repo.
2. **Own testbed repos** on GitHub Actions — planted flaky tests, failures, and workflow inefficiencies; real CI with known truth.
3. **Public datasets** — GHALogs, LogChunks, TravisTorrent, IDoFT/iDFlakies (content and licenses verified in M0).

The LLM is **not** used to generate run histories (no statistical control, not reproducible, inconsistent data, circular evaluation).

## Alternatives considered
- Real data only — no ground truth for most metrics.
- Simulator only — weak external validity.
- LLM-generated histories — rejected for the reasons above.

## Consequences
- Simulator experiments enable sensitivity analyses; testbeds confirm results on real CI; datasets add realism.
- Testbed data collection must start early (GitHub retention ~90 days).
- Threats to validity (synthetic bias, dataset age) are discussed explicitly.
