# ADR-008: Metrics collection — API timings, report artifacts, own collector

**Status:** Accepted

## Context
M2 needs per-test results and M3 needs timings and CPU/memory usage. The GitHub API provides timings but neither test results nor resource metrics for hosted runners.

## Decision
- **Timings** (queue, job, step, attempts) and the job DAG: GitHub API + workflow YAML.
- **Test results:** convention — workflows upload JUnit/TRX as artifacts named `test-results*`; the ingestor parses them.
- **Cache hit/miss:** parsed from `actions/cache` log output.
- **Resource metrics:** own reusable action **ci-metrics-collector** (`tools/`): a first step starts a background `/proc` sampler (1–2 s interval); an automatic post-step (runs even on failure) uploads `ci-metrics-<job>` as an artifact. Linux runners only in the MVP.
- Per-repo **onboarding check** shows which data is available and provides YAML snippets.
- Duration-vs-cores data obtained on free runners by limiting CPUs (`taskset` / Docker `--cpus`).

## Alternatives considered
- **Self-hosted runner + Prometheus node exporter** — rich metrics but requires infrastructure and diverges from hosted-runner reality.
- **Parsing test results from logs** — fragile; kept as a stretch fallback.
- **Simulated metrics only** — no real validation of sizing advice.

## Consequences
- Repos without conventions still get timing-based features; modules degrade gracefully.
- Larger paid runners are not required for RQ4.
