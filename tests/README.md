# Seedrift Automated Tests

## Runner

`automated_test_runner.gd` is a dependency-free Godot 4 integration and performance test runner. It instantiates the real `res://scenes/main/main.tscn`, drives the player with Godot’s input API, and exits with status code `0` on success or `1` when one or more checks fail.

For concurrent NPC load testing, use [`npc_physics_benchmark.gd`](npc_physics_benchmark.gd) and read its [NPC benchmark guide](NPC_BENCHMARK.md). The benchmark sweeps multiple grazer counts and reports average, p50, p95, worst-case, FPS, and budget-pass metrics.

Run it from the project directory:

```bash
godot --headless --path . --script tests/automated_test_runner.gd
```

The repository also includes an executable wrapper:

```bash
./tests/run_automated_tests.sh
```

If Godot is not on `PATH`, provide its executable explicitly:

```bash
GODOT_BIN=/opt/godot/Godot_v4.x-stable_linux.x86_64 ./tests/run_automated_tests.sh
```

Run it with an explicit project path:

```bash
godot --headless --path /path/to/seedrift-godot --script res://tests/automated_test_runner.gd
```

The runner prints `PASS` lines, prints a final JSON summary, and writes:

```text
user://seedrift_automated_test_report.json
```

The report contains the test name, pass/fail state, details, timing metrics, sample count, budgets, and failure count. The user-data directory is platform-specific. Use `OS.get_user_data_dir()` from a temporary Godot script if the report must be located manually.

## Test coverage

The runner currently validates:

| Test area | Checks |
|---|---|
| Input Map | All movement, camera, interaction, and save/load actions exist |
| Physics startup | Player instantiates, settles on the floor, remains finite, and does not fall through the world |
| Movement | Forward movement changes position and remains bounded |
| Sprint | Sprint displacement exceeds normal walk displacement without becoming extreme |
| Jump | Jump produces a positive vertical impulse |
| Camera | First-person and third-person modes toggle and restore correctly |
| Scan | The actual raycast resolves the grazer’s `SeedriftScannable` target |
| Sampling | Held sampling increases inventory and unlocks `glide_weave` |
| Save/load | Position, inventory, and progression survive a save/load cycle |
| Physics budget | Godot `TIME_PHYSICS_PROCESS` average and worst values remain below 8 ms |
| Frame budget | Godot `TIME_PROCESS` average and worst values remain below 16.7 ms |

## Why the test measures performance monitors

The runner uses Godot’s `Performance` monitors rather than measuring the wall-clock interval between physics frames. Wall-clock intervals include the fixed timestep and process scheduling, so they would report approximately 16.7 ms even when the actual physics script work is inexpensive. The performance monitors measure the engine’s reported process cost.

The performance checks are intended as regression guards, not as a substitute for a full profiler session. Run the editor Profiler on a representative worst-case scene before a release decision.

## Headless and desktop runs

Headless mode is appropriate for deterministic integration checks. Run a desktop test as well when validating camera visibility, spring-arm collision, UI readability, input capture, rendering, animation presentation, or visual frame pacing.

For verbose output, redirect the console log:

```bash
godot --headless --path . --script tests/automated_test_runner.gd | tee automated-test-output.txt
```

For CI, preserve both the process exit code and the JSON report. A nonzero exit code means at least one check failed.

The repository includes a pull-request workflow at [`../.github/workflows/seedrift-tests.yml`](../.github/workflows/seedrift-tests.yml). It installs Godot 4.3.0, runs the same headless command, and uploads the console log and JSON report when the job finishes. See [`../.github/workflows/README.md`](../.github/workflows/README.md) for workflow behavior and artifact interpretation.

## Test isolation

The runner disables the grazer’s autonomous process during deterministic physics and scan tests. This prevents random creature movement from changing the raycast target or adding noise to movement assertions. The grazer remains present as the actual scannable target.

The save test writes through the project’s real `SaveManager` and may create a user-data save file. Run the test with a disposable Godot user-data directory in CI when supported by the local build setup.

## Failure handling

Read the first failing `FAIL:` line and inspect the corresponding result object in the JSON report. Fix the earliest failure before interpreting later failures because a missing scene node, input action, or autoload can cause a cascade.

Common causes include:

- Running an incompatible Godot major version.
- Running from the wrong directory.
- Missing `project.godot` input actions.
- A scene path changed without updating the runner.
- A physics test running before the player settles.
- A local machine exceeding the conservative performance budget.

Do not loosen a budget merely to make CI green. Record the measured hardware, Godot version, renderer, and profiler evidence before changing a threshold.


## Resource and pollination regression

Run the focused finite-resource and Lumen Moth pollen-state suite with:

```bash
godot --headless --path . --script res://tests/resource_pollination_test.gd
```

It checks bounded local nectar withdrawal, finite harvest charges, depletion/regrowth registration, same-species pollen carryover, cooldown behavior, and persistence of the current pollen abstraction. It does not claim flower-level fertilization or cross-scale nectar conservation.
