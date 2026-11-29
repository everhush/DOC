# Native validation and reproducibility

The measurements describe the native execution profile, not the abstract model's universal performance. Measured source revision: `dbead7725a12cadf1bcca0861f3f7dc1bd141c20`. The [qualification run](https://github.com/everhush/DOC/actions/runs/46127519049) passed source staging, clean CPU qualification and physical execution. Results apply to that tested revision and workload.

## Measurement method

Four admitted CPU workers; one selected NVIDIA Tesla T4 (PCI vendor/device 10de:1eb8), driver 580.178.04. The host lists two T4s, but this experiment does not measure multi-GPU execution. Each configuration uses three fresh processes. Family runs record six epochs per process; modular maps record five rounds, sorting and reduction two. Warm timing excludes the first epoch or round. Family epoch timing and staged algorithm epoch-sum timing measure source ingress, evaluation and publication; device initialization, independent oracle and separately recorded algorithm orchestration are excluded. Warm sample counts are 15, 12 and 3 respectively. The medians below were recalculated from the original timing CSVs. The automatic backend is distinct from automatic CPU worker selection; CPU 1 is the comparison baseline, not the fastest CPU configuration.

Workloads and oracles are defined by the exact measured source under `runtime-doc/tests/`: `build_autonomous_scale.py`, `benchmark_autonomous_family.py`, `benchmark_autonomous_algorithms.py`, and `verify_autonomous_evidence.py`. Numerical and dispatch evidence: 19 workload sizes, 133 configurations, 399 processes, 1,827 observations, 114 physical sessions, 4,374 scaling dispatches. The physical job also checks five family smoke cases, five micrograph numerical comparisons, device retirement, graph replacement and rollback. The current local tests do not establish general distributed recovery or universal memory safety.

## Warm medians (ms)

| Workload | Lanes | CPU 1 | CPU 2 | CPU 3 | CPU 4 | Auto CPU | Strict GPU | Auto backend |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Add | 64 | 0.00364 | 0.07302 | 0.12880 | 0.13847 | 0.16022 | 0.22833 | 0.22635 |
| Add | 4096 | 0.12943 | 0.22077 | 0.24180 | 0.24793 | 0.26380 | 0.32368 | 0.33764 |
| Add | 65536 | 2.24304 | 2.15542 | 2.16498 | 2.13412 | 1.98493 | 1.85641 | 1.85812 |
| Add | 1048576 | 39.97946 | 34.51262 | 32.69686 | 31.85836 | 31.31771 | 32.57029 | 33.27792 |
| Add | 4194304 | 224.17407 | 191.10956 | 189.61581 | 183.76118 | 181.46426 | 214.27229 | 216.65437 |
| Polynomial | 64 | 0.00821 | 0.06991 | 0.13231 | 0.13940 | 0.13922 | 0.22457 | 0.20442 |
| Polynomial | 4096 | 0.28630 | 0.25866 | 0.34345 | 0.32033 | 0.31845 | 0.30105 | 0.34916 |
| Polynomial | 65536 | 4.71891 | 3.08416 | 3.64242 | 2.95661 | 2.88767 | 1.61191 | 1.64837 |
| Polynomial | 1048576 | 77.50804 | 49.92436 | 57.67939 | 47.22715 | 46.62537 | 28.08986 | 29.20514 |
| Polynomial | 4194304 | 371.25844 | 254.51755 | 256.41453 | 240.32844 | 240.46960 | 194.22198 | 198.37364 |
| Modular map | 4096 | 1.59164 | 0.96964 | 1.36627 | 1.09441 | 1.11650 | 0.33044 | 0.37118 |
| Modular map | 65536 | 25.82852 | 14.47139 | 19.68078 | 15.64085 | 15.55436 | 2.02026 | 2.02320 |
| Modular map | 262144 | 102.50870 | 57.41210 | 70.22937 | 61.38621 | 62.18532 | 7.73503 | 7.74803 |
| Sort | 1024 | 5.76037 | 8.45500 | 10.42100 | 11.77992 | 11.09799 | 12.42952 | 12.54167 |
| Sort | 16384 | 180.84743 | 129.06694 | 126.72777 | 117.77713 | 117.99072 | 95.06860 | 96.74251 |
| Sort | 65536 | 932.42641 | 650.57015 | 640.80561 | 571.82089 | 573.83555 | 413.39078 | 405.17531 |
| Reduction | 1024 | 0.08075 | 0.40345 | 0.67931 | 0.65366 | 0.69013 | 2.27919 | 0.94199 |
| Reduction | 16384 | 0.96382 | 1.71980 | 1.71886 | 1.95486 | 1.82051 | 3.58935 | 2.17334 |
| Reduction | 65536 | 3.56427 | 3.61986 | 3.80983 | 3.90828 | 4.04696 | 5.45969 | 4.13549 |

For a fixed workload, the speedup relative to one CPU worker is its median divided by the selected backend median. CPU efficiency additionally divides by the number of participants; accelerator speedup is not CPU-core efficiency. The table includes negative results and is descriptive, not a statistical population estimate. Source: [DOC repository](https://github.com/everhush/DOC).
