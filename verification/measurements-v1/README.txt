Dependency-Oriented Computation: A Persistent Graph Model for Incremental and Parallel Evaluation
Rituraj Basak

Aggregate measurements

These CSV files reproduce the values reported in the article. They contain summary statistics, counts and outcomes. They do not contain the original individual trials or device traces. No additional experiments or synthetic observations were used to make this archive.

Each numbered file corresponds to one table in Section 7. Timings are in milliseconds. Use only paired measurements within the same run. Speedup is baseline time divided by comparison time. Times and ratios are rounded separately.

02_repair
The cold baseline evaluates all 4,095 derived definitions. The last column reports the percentage of those evaluations avoided after each input change.

03_prime
Arithmetic means of ten executions per setting. Auto (4) selected four workers. Efficiency is speedup divided by the worker count, expressed as a percentage.

04_graphs
Serial and automatic CPU timings from the partitioned graph experiment. Each setting had three repetitions. Worker counts are unavailable for these rows.

05_cpu_gpu
Warm median times on a host with four CPU workers and one selected NVIDIA Tesla T4. The speedup baseline is one worker and the comparison is automatic backend selection. Across three processes, exclude the first round in each. Each median uses 15 warm observations for addition and polynomial workloads, 12 for modular map and three for sort and reduction. Staged timings sum the epochs in a round.

06_throughput
Polynomial evaluation on the GPU. For each interval, throughput is input count divided by the warm median time. Normalize to 1 at 64 inputs. The final column divides the normalized throughput at 4096 inputs by 64 and multiplies by 100.

07_games
Each column describes one game. Replay and device opening times are fresh-process medians. Warm dispatch time is the median of the process dispatch medians. Replay agreement and rollback are binary test outcomes.

additional_timings
These medians accompany Tables 3 and 5. The two-worker host used ten repetitions per setting. A and B label two separate warm timing runs in the order described in the article. These are distinct from the run in Table 5. The sort and modular map rows marked B come from the same run.
