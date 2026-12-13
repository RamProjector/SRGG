#!/usr/bin/env python3
"""Plot Seedrift NPC benchmark scaling and calculate baseline regressions.

Usage:
    python3 tests/plot_npc_benchmark.py test-results/npc_benchmark.csv

The input CSV is produced by npc_physics_benchmark.gd. The script creates:
- npc_benchmark_trends.png: four-panel performance plot
- npc_benchmark_regression.csv: baseline-relative regression summary
- npc_benchmark_summary.json: machine-readable summary and threshold findings

The baseline is the lowest requested_npcs row, normally 0 NPCs. Percent
changes are relative to that row and are intentionally labeled as overhead
relative to the empty-scene benchmark, not NPC-only cost.
"""

from __future__ import annotations

import argparse
import csv
import json
import math
import statistics
import sys
from pathlib import Path
from typing import Iterable

import matplotlib.pyplot as plt

REQUIRED_COLUMNS = {
    "requested_npcs",
    "active_npcs",
    "physics_average_ms",
    "physics_p50_ms",
    "physics_p95_ms",
    "physics_worst_ms",
    "process_average_ms",
    "process_p95_ms",
    "process_worst_ms",
    "fps_average",
    "fps_worst",
    "physics_budget_pass",
    "frame_budget_pass",
    "sample_frames",
}
NUMERIC_COLUMNS = {
    "requested_npcs",
    "active_npcs",
    "physics_average_ms",
    "physics_p50_ms",
    "physics_p95_ms",
    "physics_worst_ms",
    "process_average_ms",
    "process_p95_ms",
    "process_worst_ms",
    "fps_average",
    "fps_worst",
    "sample_frames",
}
BOOL_COLUMNS = {"physics_budget_pass", "frame_budget_pass"}


def parse_bool(value: str, column: str, row_number: int) -> bool:
    normalized = value.strip().lower()
    if normalized in {"true", "1", "yes"}:
        return True
    if normalized in {"false", "0", "no"}:
        return False
    raise ValueError(f"row {row_number}: {column} must be true/false, got {value!r}")


def load_rows(path: Path) -> list[dict]:
    if not path.is_file():
        raise FileNotFoundError(f"Input CSV does not exist: {path}")
    with path.open(newline="", encoding="utf-8") as handle:
        reader = csv.DictReader(handle)
        if reader.fieldnames is None:
            raise ValueError("Input CSV has no header row")
        missing = REQUIRED_COLUMNS.difference(reader.fieldnames)
        if missing:
            raise ValueError(f"Input CSV is missing required columns: {sorted(missing)}")
        rows: list[dict] = []
        for row_number, raw in enumerate(reader, start=2):
            if not any((value or "").strip() for value in raw.values()):
                continue
            parsed = dict(raw)
            try:
                for column in NUMERIC_COLUMNS:
                    parsed[column] = float(raw[column])
                for column in BOOL_COLUMNS:
                    parsed[column] = parse_bool(raw[column], column, row_number)
            except (KeyError, TypeError, ValueError) as exc:
                raise ValueError(f"row {row_number}: malformed benchmark data: {exc}") from exc
            if parsed["requested_npcs"] < 0 or parsed["active_npcs"] < 0:
                raise ValueError(f"row {row_number}: NPC counts cannot be negative")
            rows.append(parsed)
    if not rows:
        raise ValueError("Input CSV contains no benchmark rows")
    rows.sort(key=lambda item: (item["requested_npcs"], item["active_npcs"]))
    return rows


def relative_change(value: float, baseline: float) -> float | None:
    if math.isclose(baseline, 0.0, abs_tol=1e-12):
        return None
    return (value - baseline) / baseline * 100.0


def build_regression_rows(rows: list[dict]) -> list[dict]:
    baseline = rows[0]
    output: list[dict] = []
    for row in rows:
        output.append(
            {
                "requested_npcs": int(row["requested_npcs"]),
                "active_npcs": int(row["active_npcs"]),
                "physics_average_ms": row["physics_average_ms"],
                "physics_p95_ms": row["physics_p95_ms"],
                "physics_worst_ms": row["physics_worst_ms"],
                "process_average_ms": row["process_average_ms"],
                "process_p95_ms": row["process_p95_ms"],
                "process_worst_ms": row["process_worst_ms"],
                "fps_average": row["fps_average"],
                "fps_worst": row["fps_worst"],
                "physics_average_delta_pct": relative_change(row["physics_average_ms"], baseline["physics_average_ms"]),
                "physics_p95_delta_pct": relative_change(row["physics_p95_ms"], baseline["physics_p95_ms"]),
                "physics_worst_delta_pct": relative_change(row["physics_worst_ms"], baseline["physics_worst_ms"]),
                "process_worst_delta_pct": relative_change(row["process_worst_ms"], baseline["process_worst_ms"]),
                "fps_average_delta_pct": relative_change(row["fps_average"], baseline["fps_average"]),
                "fps_worst_delta_pct": relative_change(row["fps_worst"], baseline["fps_worst"]),
                "physics_budget_pass": row["physics_budget_pass"],
                "frame_budget_pass": row["frame_budget_pass"],
            }
        )
    return output


def write_regression_csv(path: Path, rows: list[dict]) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    fieldnames = list(rows[0].keys())
    with path.open("w", newline="", encoding="utf-8") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames)
        writer.writeheader()
        writer.writerows(rows)


def finite_values(rows: Iterable[dict], key: str) -> list[float]:
    return [float(row[key]) for row in rows if math.isfinite(float(row[key]))]


def plot_trends(rows: list[dict], output: Path, physics_budget: float, frame_budget: float) -> None:
    x = [row["requested_npcs"] for row in rows]
    fig, axes = plt.subplots(2, 2, figsize=(13, 8), constrained_layout=True)
    fig.suptitle("Seedrift NPC Physics Scaling Benchmark", fontsize=16, fontweight="bold")

    ax = axes[0, 0]
    ax.plot(x, [row["physics_average_ms"] for row in rows], marker="o", label="Average")
    ax.plot(x, [row["physics_p95_ms"] for row in rows], marker="o", label="p95")
    ax.plot(x, [row["physics_worst_ms"] for row in rows], marker="o", label="Worst")
    ax.axhline(physics_budget, color="crimson", linestyle="--", label=f"Budget {physics_budget:g} ms")
    ax.set_title("Physics process time")
    ax.set_ylabel("Milliseconds")
    ax.legend(fontsize=8)
    ax.grid(alpha=0.25)

    ax = axes[0, 1]
    ax.plot(x, [row["process_average_ms"] for row in rows], marker="o", label="Average")
    ax.plot(x, [row["process_p95_ms"] for row in rows], marker="o", label="p95")
    ax.plot(x, [row["process_worst_ms"] for row in rows], marker="o", label="Worst")
    ax.axhline(frame_budget, color="crimson", linestyle="--", label=f"Budget {frame_budget:g} ms")
    ax.set_title("Overall process time")
    ax.set_ylabel("Milliseconds")
    ax.legend(fontsize=8)
    ax.grid(alpha=0.25)

    ax = axes[1, 0]
    ax.plot(x, [row["fps_average"] for row in rows], marker="o", label="Average FPS")
    ax.plot(x, [row["fps_worst"] for row in rows], marker="o", label="Worst FPS")
    ax.axhline(60.0, color="seagreen", linestyle="--", label="60 FPS reference")
    ax.set_title("Frame-rate trend")
    ax.set_xlabel("Concurrent NPCs")
    ax.set_ylabel("Frames per second")
    ax.legend(fontsize=8)
    ax.grid(alpha=0.25)

    ax = axes[1, 1]
    baseline = rows[0]
    baseline_physics = baseline["physics_p95_ms"]
    baseline_fps = baseline["fps_average"]
    physics_delta = [relative_change(row["physics_p95_ms"], baseline_physics) for row in rows]
    fps_delta = [relative_change(row["fps_average"], baseline_fps) for row in rows]
    if any(value is not None for value in physics_delta):
        ax.plot(x, [value if value is not None else 0.0 for value in physics_delta], marker="o", label="Physics p95 change")
    if any(value is not None for value in fps_delta):
        ax.plot(x, [value if value is not None else 0.0 for value in fps_delta], marker="o", label="Average FPS change")
    ax.axhline(0.0, color="black", linewidth=0.8)
    ax.set_title(f"Change versus {int(baseline['requested_npcs'])} NPC baseline")
    ax.set_xlabel("Concurrent NPCs")
    ax.set_ylabel("Change (%)")
    ax.legend(fontsize=8)
    ax.grid(alpha=0.25)

    for ax in axes.flat:
        ax.set_xticks(x)
    output.parent.mkdir(parents=True, exist_ok=True)
    fig.savefig(output, dpi=180, bbox_inches="tight")
    plt.close(fig)


def write_summary(path: Path, input_path: Path, rows: list[dict], regression_rows: list[dict], physics_budget: float, frame_budget: float) -> None:
    worst_physics = max(rows, key=lambda row: row["physics_worst_ms"])
    worst_frame = max(rows, key=lambda row: row["process_worst_ms"])
    lowest_fps = min(rows, key=lambda row: row["fps_worst"])
    summary = {
        "input_csv": str(input_path),
        "row_count": len(rows),
        "baseline_npcs": int(rows[0]["requested_npcs"]),
        "physics_budget_ms": physics_budget,
        "frame_budget_ms": frame_budget,
        "worst_physics_row": {"npcs": int(worst_physics["requested_npcs"]), "ms": worst_physics["physics_worst_ms"]},
        "worst_process_row": {"npcs": int(worst_frame["requested_npcs"]), "ms": worst_frame["process_worst_ms"]},
        "lowest_fps_row": {"npcs": int(lowest_fps["requested_npcs"]), "fps": lowest_fps["fps_worst"]},
        "physics_budget_failures": [int(row["requested_npcs"]) for row in rows if not row["physics_budget_pass"]],
        "frame_budget_failures": [int(row["requested_npcs"]) for row in rows if not row["frame_budget_pass"]],
        "regression_rows": regression_rows,
    }
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(json.dumps(summary, indent=2), encoding="utf-8")


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("input_csv", type=Path)
    parser.add_argument("--output-dir", type=Path, default=None, help="Directory for PNG, CSV, and JSON outputs")
    parser.add_argument("--plot", type=Path, default=None, help="Explicit PNG output path")
    parser.add_argument("--summary-csv", type=Path, default=None, help="Explicit regression CSV output path")
    parser.add_argument("--summary-json", type=Path, default=None, help="Explicit summary JSON output path")
    parser.add_argument("--physics-budget-ms", type=float, default=8.0)
    parser.add_argument("--frame-budget-ms", type=float, default=16.7)
    args = parser.parse_args()

    try:
        rows = load_rows(args.input_csv)
        regression_rows = build_regression_rows(rows)
        output_dir = args.output_dir or args.input_csv.parent
        plot_path = args.plot or output_dir / "npc_benchmark_trends.png"
        summary_csv = args.summary_csv or output_dir / "npc_benchmark_regression.csv"
        summary_json = args.summary_json or output_dir / "npc_benchmark_summary.json"
        write_regression_csv(summary_csv, regression_rows)
        plot_trends(rows, plot_path, args.physics_budget_ms, args.frame_budget_ms)
        write_summary(summary_json, args.input_csv, rows, regression_rows, args.physics_budget_ms, args.frame_budget_ms)
    except (OSError, ValueError) as exc:
        print(f"ERROR: {exc}", file=sys.stderr)
        return 2

    print(f"Input rows: {len(rows)}")
    print(f"Plot: {plot_path}")
    print(f"Regression CSV: {summary_csv}")
    print(f"Summary JSON: {summary_json}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
