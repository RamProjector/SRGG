#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-godot}"

if ! command -v "$GODOT_BIN" >/dev/null 2>&1; then
  echo "ERROR: Godot executable not found: $GODOT_BIN" >&2
  exit 127
fi

exec "$GODOT_BIN" --headless --path "$PROJECT_DIR" --script res://tests/npc_physics_benchmark.gd "$@"
