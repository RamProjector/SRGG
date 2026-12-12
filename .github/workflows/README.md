# Seedrift GitHub Actions

## Pull-request validation

`build-release.yml` runs on pull requests, pushes to `main`, and manual dispatch. It imports the Godot project and exports the Linux/X11 build. Pull-request and manual runs upload a build artifact; only a push to `main` publishes a GitHub Release. This workflow does **not** run the automated gameplay test suite.

`seedrift-terrain-grounding.yml` runs on pull requests that change the clipmap, environment-prop field, terrain regression tests, visual-review runner, or this workflow. It imports the project, runs the full playable-slice suite, runs the focused terrain-grounding suite, captures startup/movement/planetary-wrap screenshots with the Compatibility renderer, and uploads the logs, JSON reports, and images. It can also be started manually.

## Manual workflows

`seedrift-tests.yml` is manual-only (`workflow_dispatch`). It runs the full automated test suite and provides a separate manual NPC physics stress benchmark. The benchmark sweeps 0, 8, 32, 64, and 128 NPCs with strict 8 ms physics and 16.7 ms process budgets. The hourly PR heartbeat job in this workflow is disabled.

`debug-audit.yml` is also manual-only. It imports the project, runs the bounded automated test suite with a five-minute command timeout, audits project references and whitespace, and uploads console output and the JSON report. It is not configured to run on every push, pull request, or hourly schedule.

`visual-review.yml` runs on pushes to `main` and manual dispatch. It captures rendered Compatibility screenshots at 1280×720 and uploads the visual-review report and images.

## Request and implementation workflows

`update-request.yml` provides a manual form for recording a requested game update as a GitHub Issue. It creates a reviewable request instead of silently editing code or merging changes.

`automated-feature-agent.yml` is a review-proposal step. Add the `automation-ready` label to an open issue, then run the workflow manually with the issue number. It creates a branch and pull request containing the request and an implementation checklist. A developer or coding assistant adds the actual Godot source, scenes, assets, and tests. It does not write directly to `main` and automatic merging is disabled.

## Published builds

The build workflow uses `export_presets.cfg` to export a Godot 4.7.2 Linux/X11 executable. Pull-request and manual runs retain the compressed build for 30 days as a workflow artifact. Main-branch pushes publish the same build as a GitHub Release asset.

## Local reproduction

From the repository root:

```bash
godot --headless --path . --script res://tests/automated_test_runner.gd
godot --headless --path . --script res://tests/environment_prop_surface_alignment_test.gd
```

The terrain workflow uses the same commands. Matching local and CI commands makes failures easier to reproduce.

## Godot version policy

The workflows pin Godot to `4.7.2`, while `project.godot` declares the `4.7` feature version. Keep all CI jobs and the art-pipeline validator on the same exact patch. For an engine upgrade, run the import/parser check, automated suite, terrain suite, rendered Compatibility review, art-pipeline validation, and Linux export before calling the migration verified.
