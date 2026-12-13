#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
GODOT_BIN="${GODOT_BIN:-godot}"

if ! command -v "$GODOT_BIN" >/dev/null 2>&1; then
  echo "ERROR: Godot executable not found: $GODOT_BIN" >&2
  echo "Set GODOT_BIN to the Godot 4 executable or add Godot to PATH." >&2
  exit 127
fi

version="$($GODOT_BIN --version 2>&1 || true)"
echo "Using: $version"
echo "Project: $PROJECT_DIR"

exec "$GODOT_BIN" --headless --path "$PROJECT_DIR" --script res://tests/automated_test_runner.gd "$@"
