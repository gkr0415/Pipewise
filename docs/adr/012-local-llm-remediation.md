# ADR-012: Local LLM (Qwen via Ollama) as grounded remediation layer

**Status:** Accepted

## Context
The author wants an LLM to analyze CI/CD problems and propose fixes for all three modules. LLMs cannot reliably compute statistics over large histories, lose focus in long logs, hallucinate, and are non-deterministic.

## Decision
- **Algorithms detect, the LLM explains and proposes.** The AI layer operates on `Finding`s from M1–M3.
- Per module an **evidence pack** (ID-tagged key log lines, statistics, test source, YAML excerpt) and a **versioned prompt template**.
- **Qwen** coder variant, ~14B, 4-bit, served by **Ollama** on the local AMD RX 7800 XT (16 GB, ROCm); **LM Studio (Vulkan)** as fallback. Accessed via `Microsoft.Extensions.AI` `IChatClient` so the backend is swappable by configuration.
- Temperature 0, fixed seed, pinned model tag; **JSON-schema-constrained output**; validation (schema, cited evidence exists, YAML parses + actionlint, patch applies); responses cached by prompt hash and persisted as `Remediation`.
- Savings estimates come from the M3 what-if simulator, never from the LLM.
- Offline uses: enriching the simulator log corpus; pre-labeling real logs for human verification.
- Evaluated as **RQ5**, including a grounded vs. ungrounded ablation.

## Alternatives considered
- **LLM replaces analyzers** — not measurable or reproducible; rejected.
- **Cloud LLM API** — stronger models, but cost, privacy, and reproducibility concerns; usable as a comparison via configuration.
- **No LLM** — loses the explanation/fix capability the author wants.

## Consequences
- New milestone (M5) after the three modules.
- Thesis remains valid if the LLM underperforms (modules have independent baselines).
- Exact model tag and throughput confirmed by an M0 benchmark.
