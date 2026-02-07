# Table Stress Test (Fictitious Data)

This document is intentionally table-heavy to tune row spacing in `palatino.latex`.
All model names, runs, and results are fictional.

## Core Benchmark Snapshot

| Model | Params (B) | Pretraining Tokens (T) | GLUE Avg | SuperGLUE | Winograd | MMLU | GSM8K | TruthfulQA |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|
| AM-Base | 7 | 1.2 | 86.9 | 78.3 | 88.5 | 61.2 | 43.8 | 51.0 |
| AM-Research | 34 | 4.8 | 90.8 | 84.7 | 92.2 | 69.5 | 61.7 | 55.9 |
| AM-Ultra | 120 | 11.5 | 92.6 | 87.9 | 94.8 | 74.1 | 71.5 | 58.2 |
| Skynet-Lite | 9 | 1.5 | 87.5 | 79.1 | 89.4 | 62.0 | 45.2 | 50.2 |
| Skynet-Core | 40 | 5.4 | 91.3 | 85.8 | 93.1 | 70.4 | 63.3 | 56.8 |
| Skynet-Apex | 160 | 13.0 | 93.1 | 88.6 | 95.3 | 75.6 | 73.9 | 59.0 |
| Hermes-2 | 13 | 2.0 | 88.4 | 80.2 | 90.8 | 64.1 | 49.8 | 52.4 |
| Chimera-XL | 70 | 7.2 | 91.9 | 86.4 | 93.9 | 72.8 | 68.0 | 57.1 |

## Task-Level GLUE Breakdown

| Model | CoLA | SST-2 | MRPC (F1) | STS-B (Pearson) | QQP (F1) | MNLI-m | QNLI | RTE | WNLI |
|:--|--:|--:|--:|--:|--:|--:|--:|--:|--:|
| AM-Base | 58.7 | 95.1 | 90.4 | 88.9 | 88.1 | 84.6 | 90.2 | 73.4 | 65.8 |
| AM-Research | 64.9 | 96.6 | 92.5 | 90.7 | 89.6 | 87.9 | 92.1 | 80.6 | 69.0 |
| AM-Ultra | 69.2 | 97.4 | 93.8 | 91.9 | 90.8 | 89.8 | 93.4 | 85.5 | 72.4 |
| Skynet-Lite | 59.8 | 95.4 | 90.9 | 89.1 | 88.5 | 85.0 | 90.5 | 74.1 | 65.1 |
| Skynet-Core | 66.1 | 96.9 | 92.8 | 91.0 | 89.9 | 88.3 | 92.6 | 81.3 | 70.2 |
| Skynet-Apex | 70.0 | 97.6 | 94.0 | 92.4 | 91.1 | 90.2 | 93.8 | 86.2 | 73.3 |

## Winograd / Commonsense Focus

| Model | WSC | WinoGrande | HellaSwag | PIQA | COPA | StoryCloze |
|:--|--:|--:|--:|--:|--:|--:|
| AM-Base | 86.2 | 80.1 | 72.5 | 78.9 | 84.0 | 88.1 |
| AM-Research | 90.8 | 84.6 | 79.2 | 83.7 | 89.5 | 91.4 |
| AM-Ultra | 93.7 | 88.2 | 84.9 | 87.6 | 93.0 | 94.2 |
| Skynet-Lite | 87.0 | 80.8 | 73.1 | 79.4 | 84.7 | 88.7 |
| Skynet-Core | 91.6 | 85.4 | 80.0 | 84.1 | 90.3 | 92.0 |
| Skynet-Apex | 94.2 | 89.0 | 85.8 | 88.4 | 93.8 | 94.9 |

## Ablation Study (Prompting and Retrieval)

| Variant | GLUE Avg | Winograd | MMLU | GSM8K | Avg Latency (ms) | Notes |
|:--|--:|--:|--:|--:|--:|:--|
| AM-Ultra (base) | 92.6 | 94.8 | 74.1 | 71.5 | 410 | Decoder-only baseline with standard chain-of-thought suppression. |
| + Sparse Retrieval (top-8) | 92.8 | 95.0 | 76.7 | 74.9 | 505 | Improves knowledge tasks with moderate latency increase at inference time. |
| + Debate Decoding (2-pass) | 93.0 | 95.2 | 77.4 | 76.2 | 702 | Better factual consistency but noticeably slower across all workloads. |
| + Tool Routing (calc/search) | 92.7 | 94.9 | 78.9 | 82.1 | 688 | Major math gains; slight regression in pure language fluency metrics. |
| + Retrieval + Tool Routing | 93.1 | 95.3 | 80.2 | 84.7 | 799 | Best composite score, highest cost profile in this experiment. |

## Robustness by Noise Level

| Model | Clean | 5% Char Noise | 10% Char Noise | 20% Char Noise | OCR Artifact Mix | ASR Transcript Mix |
|:--|--:|--:|--:|--:|--:|--:|
| AM-Research | 90.8 | 89.7 | 88.1 | 83.5 | 84.2 | 85.0 |
| AM-Ultra | 92.6 | 91.8 | 90.2 | 86.1 | 87.0 | 87.8 |
| Skynet-Core | 91.3 | 90.2 | 88.8 | 84.0 | 84.8 | 85.6 |
| Skynet-Apex | 93.1 | 92.2 | 90.9 | 87.0 | 87.7 | 88.5 |
| Chimera-XL | 91.9 | 90.9 | 89.2 | 84.8 | 85.6 | 86.4 |

## Ranking Summary

| Rank | Model | Composite Score | Efficiency Score | Overall Verdict |
|--:|:--|--:|--:|:--|
| 1 | Skynet-Apex | 91.3 | 71.0 | Best absolute quality, expensive but stable. |
| 2 | AM-Ultra | 90.8 | 73.4 | Nearly tied quality, slightly better price/performance. |
| 3 | Chimera-XL | 88.6 | 80.1 | Strong balanced profile for production rollouts. |
| 4 | Skynet-Core | 88.3 | 78.8 | Reliable mid-tier choice with good calibration. |
| 5 | AM-Research | 87.9 | 79.2 | Competitive baseline for low-latency deployments. |
