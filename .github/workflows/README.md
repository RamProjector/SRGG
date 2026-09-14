# Seedrift GitHub Actions

## Workflow

`seedrift-tests.yml` runs the Godot automated test suite for every pull request. It can also be started manually from the GitHub Actions page with **Run workflow**.

`build-release.yml` runs the same tests, exports a Linux build, and uploads it as an artifact for pull requests and manual runs. Every push to `main` also creates a versioned GitHub Release with the downloadable Linux build. The release job is guarded to run only on `main`; it does not merge pull requests automatically.

`update-request.yml` provides a manual **Run workflow** form for recording a requested game update as a GitHub Issue. It deliberately creates a reviewable request instead of silently editing code or merging changes.

`automated-feature-agent.yml` is the review-proposal step. Add the `automation-ready` label to an open issue, then run this workflow manually with the issue number. It creates a branch and pull request containing the requested change and an implementation checklist. A developer or coding assistant adds the actual Godot source, scenes, assets, and tests in that branch; the normal PR test/build workflow then validates the result. It never writes directly to `main` and automatic merging is disabled.

`debug-audit.yml` runs a bounded Godot test audit on every `main` push, pull request, manual run, and hourly at 17 minutes past the hour. It imports the project, runs the automated suite with a five-minute command timeout, records reference and whitespace diagnostics, and uploads the console log and JSON report for 14 days. A failed non-PR audit opens an `automation-ready` issue containing the run link and artifact name so the failure can be investigated as the next update request.

This review-only workflow requires no AI provider key or repository secret beyond GitHub's built-in workflow token.

The workflow:

1. Checks out the repository.
2. Installs Godot 4.3.0 in headless-compatible mode.
3. Verifies the Godot executable.
4. Runs `tests/automated_test_runner.gd`.
5. Preserves the test process exit code.
6. Copies the JSON report and console output into `test-results/`.
7. Uploads the results even when the test job fails.

A failed automated test causes the pull-request check to fail. The uploaded artifact is retained for 14 days and is named using the workflow run ID.

After the test artifact step, pull-request runs also call `scripts/update_pr_comment.py`. The script creates or updates one sticky comment containing the test status, failed-check names, timing information, and a workflow-run link. It uses a hidden marker to update the same comment on subsequent runs, preventing comment spam. The comment step is allowed to fail independently when a fork token lacks write permission; the test result remains authoritative.

The workflow also runs `hourly-pr-heartbeat` at `0 * * * *` UTC. That job updates a separate sticky heartbeat comment on every open pull request and does not rerun the full Godot test suite. See [`scripts/HOURLY_PR_HEARTBEAT.md`](../../scripts/HOURLY_PR_HEARTBEAT.md) for activation requirements.

## Published builds

The build workflow uses `export_presets.cfg` to export a Godot 4.3 Linux/X11 executable. Pull-request and manual runs retain the compressed build for 30 days as a workflow artifact. Main-branch pushes publish the same build as a GitHub Release asset.

## Manual NPC stress benchmark

The workflow also defines a separate `npc-stress-benchmark` job. It runs only when the workflow is started manually and sweeps 0, 8, 32, 64, and 128 NPCs with strict 8 ms physics and 16.7 ms process budgets. The job uploads JSON, CSV, and console artifacts for 30 days. Keeping this job manual prevents the slower, hardware-sensitive stress sweep from delaying every pull request.

## Local reproduction

From the repository root:

```bash
godot --headless --path . --script res://tests/automated_test_runner.gd
```

The GitHub job uses the same command. Matching local and CI commands makes failures easier to reproduce.

## Required repository layout

The workflow expects:

```text
project.godot
tests/automated_test_runner.gd
tests/run_automated_tests.sh
```

The workflow does not require repository secrets, a database, a package registry, or a game export.

## Godot version policy

The workflow currently pins Godot to `4.3.0`, matching the project’s declared feature version. Change the `version` input deliberately when upgrading Godot. Run the local parser check and automated suite before changing the pin in a pull request.

The setup action is provided by `chickensoft-games/setup-godot`. It installs Godot directly on the GitHub-hosted runner and exposes the `godot` executable to subsequent steps.

## Artifact interpretation

Download the artifact from the completed workflow run. It contains:

- `console.log` — complete Godot stdout and stderr.
- `seedrift_automated_test_report.json` — structured test results and frame-budget metrics.

If the JSON report is missing, inspect `console.log` first. The game may have failed before the test runner reached its report-writing phase.
