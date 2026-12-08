# ADR-009: Machine learning with ML.NET only

**Status:** Accepted

## Context
Modules need multiclass text classification, binary classification with imbalance, and explainability.

## Decision
Use ML.NET exclusively: SDCA (max-entropy), logistic regression, LightGBM/FastTree, TF-IDF text featurization, Permutation Feature Importance, and per-prediction feature contributions for tree models. Models are trained and evaluated in-process; trained models are versioned files.

## Alternatives considered
- **Python sidecar (scikit-learn, XGBoost, SHAP)** — broader ecosystem, but a second runtime and language.
- **ONNX models from Python** — possible fallback if ML.NET hits a hard limit.

## Consequences
- Single-language stack; reproducible training within the Evaluation harness.
- Explainability via feature contributions instead of full SHAP.
