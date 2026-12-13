# NPC Benchmark CSV Plotting

## CSV schema analysis

The Godot benchmark writes one row per requested NPC population with 14 columns:

| Column | Type | Meaning |
|---|---|---|
| `requested_npcs` | integer | Requested concurrent NPC count |
| `active_npcs` | integer | Number of active duplicated NPC nodes |
| `physics_average_ms` | number | Mean physics process time |
| `physics_p50_ms` | number | Median physics process time |
| `physics_p95_ms` | number | 95th-percentile physics process time |
| `physics_worst_ms` | number | Maximum physics process time |
| `process_average_ms` | number | Mean overall process time |
| `process_p95_ms` | number | 95th-percentile overall process time |
| `process_worst_ms` | number | Maximum overall process time |
| `fps_average` | number | Average reported FPS |
| `fps_worst` | number | Lowest reported FPS |
| `physics_budget_pass` | boolean | Whether the row stayed within the 8 ms physics budget |
| `frame_budget_pass` | boolean | Whether the row stayed within the 16.7 ms process budget |
| `sample_frames` | integer | Number of sampled frames for the row |

`plot_npc_benchmark.py` validates this schema before reading data. It rejects missing columns, malformed numbers, invalid booleans, negative NPC counts, and empty files.

## Run the plotting script

From the project root:

```bash
python3 tests/plot_npc_benchmark.py test-results/npc_benchmark.csv
```

By default, outputs are written beside the input CSV:

```text
npc_benchmark_trends.png
npc_benchmark_regression.csv
npc_benchmark_summary.json
```

Choose another output directory:

```bash
python3 tests/plot_npc_benchmark.py \
  test-results/npc_benchmark.csv \
  --output-dir test-results/plots
```

## Plot contents

The PNG contains four panels:

1. Physics average, p95, and worst time with the 8 ms budget line.
2. Overall process average, p95, and worst time with the 16.7 ms budget line.
3. Average and worst FPS with a 60 FPS reference line.
4. Percentage change versus the lowest NPC-count row.

The lowest NPC-count row is normally the 0-NPC baseline. The percentage change is labeled as baseline-relative overhead. It is not a claim that the baseline represents NPC-only work.

## Regression outputs

`npc_benchmark_regression.csv` adds baseline-relative percentage columns for physics time, process worst time, and FPS. `npc_benchmark_summary.json` records the worst rows, lowest FPS row, budget failures, and all regression rows in machine-readable form.

The utility does not invent measurements when no generated CSV is available. It requires an actual benchmark CSV produced by Godot.

## Dependencies

The script requires Python 3 and Matplotlib:

```bash
python3 -m pip install matplotlib
```

The project does not require pandas; the parser uses Python’s standard-library `csv` module so it remains lightweight and deterministic.
