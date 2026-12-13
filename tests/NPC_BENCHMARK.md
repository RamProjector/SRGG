# Seedrift NPC Physics Stress Benchmark

## Purpose

`npc_physics_benchmark.gd` measures the cost of running multiple concurrent grazer NPC entities in the actual Bloomfields main scene. It is intended to detect physics and process-time regressions as the near-field population grows.

The benchmark uses the real grazer scene from `res://scenes/main/main.tscn`. It disables the original showcase grazer, duplicates it at deterministic positions, allows the population to warm up, and then samples Godot’s process-time monitors.

## Run the default sweep

From the project root:

```bash
godot --headless --path . --script res://tests/npc_physics_benchmark.gd
```

Or use the executable wrapper:

```bash
./tests/run_npc_benchmark.sh
```

The default sweep is:

```text
0, 8, 32, 64, 128 NPCs
60 warmup physics frames
240 sampled physics frames per count
```

## Configure the sweep

Pass user arguments after the script path:

```bash
godot --headless --path . \
  --script res://tests/npc_physics_benchmark.gd \
  --npc-counts=0,16,32,64,96,128,256 \
  --warmup-frames=120 \
  --sample-frames=600 \
  --benchmark-output=user://seedrift_npc_stress.json
```

The same options work with the wrapper:

```bash
./tests/run_npc_benchmark.sh \
  --npc-counts=32,64,128 \
  --warmup-frames=120 \
  --sample-frames=600
```

## Strict budget mode

By default, the benchmark records budget status but exits successfully after completing the sweep. Add `--fail-on-budget` when the benchmark is being used as a gate:

```bash
./tests/run_npc_benchmark.sh \
  --npc-counts=0,32,64,128 \
  --warmup-frames=120 \
  --sample-frames=600 \
  --fail-on-budget
```

Strict mode exits with status `1` if any sweep row exceeds the 8 ms physics budget or the 16.7 ms process budget. It still writes the JSON, CSV, and console output before exiting.

## Recorded metrics

Each NPC-count result includes:

| Metric | Meaning |
|---|---|
| `physics_average_ms` | Mean Godot physics process time during the sample window |
| `physics_p50_ms` | Median physics process time |
| `physics_p95_ms` | 95th percentile physics process time |
| `physics_worst_ms` | Maximum observed physics process time |
| `process_average_ms` | Mean general process time |
| `process_p95_ms` | 95th percentile general process time |
| `process_worst_ms` | Maximum observed general process time |
| `fps_average` | Average reported engine FPS |
| `fps_worst` | Minimum reported engine FPS |
| `physics_budget_pass` | Whether worst physics time is at or below 8 ms |
| `frame_budget_pass` | Whether worst process time is at or below 16.7 ms |

The report also records Godot version, sweep configuration, total duration, and the full result array.

## CSV output

The default CSV path is `user://seedrift_npc_benchmark.csv`. Override it with `--benchmark-csv`:

```bash
mkdir -p test-results
godot --headless --path . \
  --script res://tests/npc_physics_benchmark.gd \
  --benchmark-output=test-results/npc_benchmark.json \
  --benchmark-csv=test-results/npc_benchmark.csv
```

The CSV has one row per NPC count and is convenient for plotting scaling curves or comparing benchmark runs in a spreadsheet.

Use [`plot_npc_benchmark.py`](plot_npc_benchmark.py) to validate the CSV, create a four-panel PNG trend chart, and write baseline-relative regression summaries. See [NPC Benchmark CSV Plotting](NPC_BENCHMARK_PLOTTING.md).

## Report location

The default report path is:

```text
user://seedrift_npc_benchmark.json
```

Use `--benchmark-output` to write a specific path. In CI or a local shell, prefer a project-relative output path if the target directory already exists:

```bash
mkdir -p test-results
godot --headless --path . \
  --script res://tests/npc_physics_benchmark.gd \
  --benchmark-output=test-results/npc_benchmark.json
```

## Interpretation

The first count establishes scene and engine overhead. Compare each later count against the previous count rather than judging only the absolute value. A healthy scaling curve should rise gradually as NPC count increases. A sudden step indicates an avoidable threshold, such as a collision explosion, repeated scene-tree lookup, navigation rebuild, or expensive perception query.

Use `physics_p95_ms` to identify sustained tail cost and `physics_worst_ms` to identify spikes. Use `fps_worst` as a secondary player-facing signal. The automated pass flags use the documented 8 ms physics and 16.7 ms frame budgets, but a release decision should also consider the target hardware and a rendered worst-case scene.

## Reproducibility

The benchmark uses deterministic circular spawn positions and disables the original grazer’s autonomous process. It does not disable physics, collision, script processing, or scene ownership for duplicated NPCs. Therefore, it measures the actual concurrent NPC actor cost rather than an artificial arithmetic loop.

Run at least three repetitions when comparing code changes. Record:

- Git commit identifier.
- Godot version.
- Operating system.
- CPU and GPU.
- Renderer.
- NPC counts, warmup frames, and sample frames.
- JSON report.

Do not compare reports from different hardware without labeling the comparison.

## GitHub Actions stress run

The pull-request workflow keeps the normal integration suite fast. The same workflow includes a separate **NPC physics stress benchmark** job that runs when the workflow is started manually with **Run workflow**. It uses strict budget mode across `0, 8, 32, 64, 128` NPCs and uploads:

- `npc_benchmark.json`
- `npc_benchmark.csv`
- `npc_benchmark_console.log`

The stress job is intentionally manual because the full sweep is slower and hardware-dependent. The regular pull-request job remains the required fast correctness check.

## Limitations

This benchmark measures the current grazer actor. It does not yet include navigation regions, dense flora, fog, particles, dynamic lights, audio emitters, or a large-world streaming boundary. Those systems require a separate worst-case scene benchmark after they are implemented.
