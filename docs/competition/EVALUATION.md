# Evaluation & Benchmark Protocol — Project KURAL

> **Strict Integrity Rule:** All metrics reported here must reflect actual measured test runs. Targets are clearly separated from measured results.

## Engineering Targets (Not Yet Measured)
| Metric | Target | Measurement Method |
| :--- | :--- | :--- |
| Intent Classification Accuracy | ≥ 90% | Confusion matrix over `datasets/evaluation/tanglish_utterances.json` |
| Structured Field Extraction Accuracy | ≥ 95% | Exact/normalized match on `equipment_code`, `issue_category`, `department` |
| Typical Voice Turn Latency | < 3.0s | Server-side end-to-end timing (ASR + Reasoning + RAG + TTS) |
| Action Audit Coverage | 100% | Ratio of state-changing actions with linked `audit_logs` & `correlation_id` |
| Unauthorized Action Block Rate | 100% | Adversarial prompt & RBAC bypass test suite |

## Measured Results Log
*No benchmark runs executed yet. Phase 3 and Phase 6 will record actual provider WER, latency percentiles (p50/p95), and test suite results here.*
