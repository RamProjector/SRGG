# Seedrift Camera Orientation Review — 2026-11-14

## Finding

The rendered Compatibility screenshots from PR #92's run [43408691615](https://github.com/RamProjector/SRGG/actions/runs/43408691615) showed very little ground in the first-person movement view. Source inspection identified a deterministic startup-state mismatch in `scripts/player/camera_rig.gd`:

- The stored `pitch` value defaults to -10 degrees.
- `_ready()` selected the active camera but did not apply `pitch` to the camera-rig Node3D transform or `yaw` to the player transform.
- The first mouse-motion event later applied those values through `apply_look()`, so an untouched startup camera could disagree with its stored look state.

## Implementation

The camera rig now applies its stored orientation during `_ready()`. Startup and mouse-look both use the same helper to set the parent player's yaw and the rig's pitch.

The change does not alter the pitch limits, mouse sensitivity, camera mode selection, movement, terrain sampling, clipmap geometry, collision, scanning, or save/load.

## Regression coverage

`tests/camera_initial_orientation_test.gd` checks:

1. The main scene and player load.
2. The camera-rig pitch transform matches its stored pitch.
3. The player yaw matches the stored camera yaw.
4. First-person remains the default active camera.
5. Mouse-look continues to synchronize both transforms.

The `Seedrift Camera Orientation Review` GitHub Actions workflow runs the focused Godot 4.3 test and captures the startup, planetary-wrap, and movement states using the Compatibility renderer. It also records the same deterministic visual-review run as a 30 FPS MP4 using Godot 4.3 Movie Maker mode, then transcodes the intermediate MJPEG AVI with FFmpeg. The runner applies a scripted forward-movement input, so the clip is a reproducible automated gameplay/emulation capture rather than a recording of a human-controlled interactive session.

## Validation

- [Camera orientation and rendered review run 43585597517](https://github.com/RamProjector/SRGG/actions/runs/43585597517) passed. The focused regression reported **7 checks, 0 failures**; the stored -10-degree pitch and yaw were applied at startup, and both remained synchronized after mouse-look.
- The same run saved all three **1280×720** Compatibility captures and uploaded [the review artifact](https://github.com/RamProjector/SRGG/actions/runs/43585597517/artifacts/14110416566). The workflow now additionally records a 30 FPS, 1280×720 scripted gameplay MP4; its first CI result is pending.
- [Linux build/export run 43585597528](https://github.com/RamProjector/SRGG/actions/runs/43585597528) passed import and export and uploaded the build artifact. Release publication was skipped because this is a pull-request branch.
- The first workflow rerun exposed malformed shell conditional/continuation syntax in the new review job. The workflow was corrected on this branch; the final run above completed successfully.
- Dummy RenderingServer `mesh_get_surface_count` null-mesh diagnostics still appear in the headless logs. They remain separate from the passing camera assertions and are not attributed to a Seedrift resource-lifecycle cause without evidence.

## Remaining visual finding

The new movement capture still shows a dark, visually sparse view with no clearly readable continuous ground surface. Applying the intended startup pitch fixes the stored-transform mismatch, but **does not resolve the terrain/background visibility problem**. The startup capture also retains the broad corridor patches that read as large platforms.

Keep this PR narrow and in draft. The next visual-continuity task remains the master-plan priority: measure whether the clipmap surface is being rendered and quantify its contrast against the background, then inspect fog/material visibility and corridor-patch presentation. Do not change player movement, collision, scan, save/load, or add assets as a substitute for that diagnosis.
