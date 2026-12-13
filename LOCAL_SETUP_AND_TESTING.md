# Seedrift Godot 4 — Local Setup and Testing Guide

## Purpose

This guide explains how to download, import, configure, run, and test the Seedrift Godot vertical-slice project on a local computer. It covers the project import path, the semantic input map, the configured main scene, the first playable expedition route, save/load testing, animation presentation checks, and common troubleshooting steps.

The project is a **Godot 4.x desktop project** using the Compatibility renderer. The current build is a compact greybox vertical slice for Kharon’s Bloomfields. It is not yet a finished open-world release.

## 1. Requirements

Install the following before opening the project:

| Requirement | Recommended setup |
|---|---|
| Godot | Godot 4.7.2-stable (exact version used by CI) |
| Operating system | Windows 10/11, macOS, or a recent Linux distribution |
| Renderer | Compatibility renderer, which is already configured in `project.godot` |
| Input | Keyboard and mouse for the current slice |
| Disk space | At least 500 MB for the project and imported editor cache |

The project does not require an external database, online service, package manager, or runtime network connection.

Download Godot from the official [Godot download page][1]. Use the standard Godot editor build rather than an export-template-only package.

## 2. Download and extract the project

The delivered archive is:

```text
seedrift-godot-vertical-slice.zip
```

Extract it into a directory with a short path and no unusual shell characters. Suitable examples are:

```text
Windows: C:\Projects\seedrift-godot
macOS:   ~/Projects/seedrift-godot
Linux:   ~/Projects/seedrift-godot
```

After extraction, the directory containing `project.godot` is the actual Godot project directory. The expected layout begins like this:

```text
seedrift-godot/
├── project.godot
├── scenes/
│   └── main/
│       └── main.tscn
├── scripts/
├── data/
│   └── animations/
├── assets/
└── IMPLEMENTATION_STATUS.md
```

Do not open the ZIP file as if it were the project. Godot must be pointed at the extracted folder containing `project.godot`.

## 3. Import the project in the Godot Project Manager

Open Godot and use the Project Manager.

1. Select **Import**.
2. Browse to the extracted project directory.
3. Select the directory containing `project.godot`.
4. Confirm the project name as `Seedrift`.
5. Choose an editor cache location if Godot asks for one.
6. Import and open the project.

If the Project Manager displays a project file directly, select `project.godot`. If it displays directories, select the folder that contains the file.

Godot may take a short time to scan scripts, scenes, textures, and resources on the first open. Allow this scan to finish before running the project.

## 4. Confirm the renderer and main scene

Open **Project → Project Settings** and verify the following settings:

| Setting | Expected value |
|---|---|
| Application → Run → Main Scene | `res://scenes/main/main.tscn` |
| Rendering method | `gl_compatibility` |
| Viewport width | `1280` |
| Viewport height | `720` |

The same values are already stored in `project.godot`. You normally do not need to edit the file manually.

If the main scene is not set, click the folder button beside **Main Scene**, select `res://scenes/main/main.tscn`, and save the project settings.

## 5. Verify the input map

The project uses named actions rather than scattering raw key checks throughout gameplay scripts. The actions are stored in the `[input]` section of `project.godot` and should appear in **Project → Project Settings → Input Map**.

### Required actions

| Action | Default key | Use |
|---|---|---|
| `move_forward` | W | Move forward |
| `move_back` | S | Move backward |
| `move_left` | A | Strafe left |
| `move_right` | D | Strafe right |
| `jump` | Space | Jump |
| `sprint` | Shift | Sprint |
| `interact` | E | Scan or sample the selected target |
| `toggle_camera` | V | Switch first-person and third-person cameras |
| `save_game` | F9 | Write a local save file |
| `load_game` | F10 | Load the local save file |

### Verify actions in the editor

1. Open **Project → Project Settings**.
2. Select the **Input Map** tab.
3. Search for each action by name.
4. Expand the action to confirm its key event.
5. If an action is missing, type its exact name into the action field and click **Add**.
6. Click the plus button beside the action.
7. Press the intended key in the event dialog.
8. Confirm the event and save the project.

The names must match exactly. For example, `toggle_camera` is different from `toggle-camera` and `camera_toggle`.

### Recommended input-map repair

If the editor opens the project but one or more actions are missing, restore the action definitions from the shipped `project.godot` rather than inventing new names. The gameplay scripts call these exact semantic actions.

Avoid replacing the actions with direct `Input.is_key_pressed()` checks. The input-map layer is intended to support later controller bindings and accessibility settings.

## 6. Run the main scene

There are two normal ways to run the project.

### Run the configured project

Press **F6** only when the main scene is open and selected, or press **F5** to run the project’s configured main scene. For the normal test, use **F5**.

The first run should open the greybox Bloomfields scene with:

- A dark teal test environment.
- A player capsule placeholder.
- A first-person arms placeholder.
- A grazer test creature.
- A field beacon.
- Floor, walls, and a pillar for camera collision testing.
- On-screen controls and HUD labels.

### Run the main scene directly

To run the scene directly from the FileSystem dock:

1. Open `res://scenes/main/main.tscn`.
2. Press the scene play button in the top-right toolbar.
3. If Godot asks whether to run the current scene, confirm.

This is useful when another scene is temporarily configured as the project main scene.

### Run from a terminal

From the extracted project directory, run:

```bash
godot --path /path/to/seedrift-godot
```

To run the project’s main scene headlessly for a basic startup check:

```bash
godot --headless --editor --path /path/to/seedrift-godot --quit
```

A headless editor check is useful for detecting malformed scene files, missing scripts, invalid resources, and autoload errors. It does not replace a visual playtest.

On Windows PowerShell, the command may be:

```powershell
& "C:\Path\To\Godot_v4.x-stable_win64.exe" --path "C:\Projects\seedrift-godot"
```

On macOS, use the Godot executable inside the application bundle if it is not available on `PATH`.

## 7. Perform the first smoke test

Use this sequence immediately after the project launches:

1. Click the game window if the mouse is not captured.
2. Press W, A, S, and D and confirm that the player moves in all four directions.
3. Hold Shift while moving and confirm that sprint movement is faster.
4. Press Space while grounded and confirm that the player jumps.
5. Move the mouse and confirm that the camera looks around.
6. Press V and confirm that the camera changes between first-person and third-person.
7. Move near the test walls and confirm that the third-person spring arm retracts instead of placing the camera inside the wall.
8. Press Esc and confirm that the mouse is released.
9. Click the game window and confirm that the mouse is captured again.
10. Confirm that changing camera mode does not reset the player’s position or movement.

If any movement or camera test fails, stop and resolve the foundation issue before testing scanning or persistence.

## 8. Test the scan and sample loop

The greybox scene contains a Bloomfields grazer with a scannable target.

### Scan

1. Face the grazer.
2. Move until the HUD displays a scan prompt.
3. Hold **E**.
4. Keep the target in view until the progress reaches 100 percent.
5. Confirm that a discovery notification appears.
6. Release E.

The scan should produce a stable discovery entry in the expedition controller’s field-log dictionary. It should not require the target to be destroyed.

### Non-lethal sample

1. Keep the grazer in view after scanning it.
2. Hold **E** again.
3. Maintain the interaction for approximately five seconds.
4. Confirm that the sample completes.
5. Confirm that the HUD or notification reports an acquired `organic_unit`.
6. Confirm that the carry state changes.
7. Confirm that the first splice unlock notification appears.

Release E before completion to test cancellation. A cancelled sample must not add an item to the inventory.

## 9. Test the animation presentation switch

The current build uses placeholder meshes because the supplied package did not contain a final skeletal Warden rig.

Perform these checks:

| Test | Expected result |
|---|---|
| Start in first-person | First-person arms placeholder is visible |
| Press V | Third-person body capsule becomes visible |
| Press V again | First-person arms return |
| Move while switching | Position and velocity remain continuous |
| Jump while switching | Vertical motion is not reset |
| Scan while switching | The shared player state remains consistent |
| Move behind a wall | Third-person camera retracts safely |

The concrete animation resources are located under:

```text
res://data/animations/
```

The final Warden meshes and authored animation clips can replace the placeholders while preserving the same player animation snapshot and driver architecture.

## 10. Test save and load

The project uses the `SaveManager` autoload and stores saves under the Godot user-data directory.

### Save test

1. Move the player to a recognizable location.
2. Scan the grazer.
3. Collect a sample.
4. Press **F9**.
5. Confirm that an “Expedition saved” notification appears.
6. Exit the game.

### Load test

1. Run the project again.
2. Move to a different location.
3. Press **F10**.
4. Confirm that the player returns to the saved position.
5. Confirm that inventory and splice data are restored.

The save file is normally located at the platform-specific Godot user-data path. Godot exposes that location through `OS.get_user_data_dir()` if it must be inspected from a debug script.

The save manager writes a temporary file and maintains a backup path. Do not edit the save while the game is running.

## 11. Inspect the input and autoload configuration manually

If a runtime error mentions a missing singleton, check **Project → Project Settings → Globals → Autoload**.

The following entries must be enabled:

| Name | Path |
|---|---|
| `InputRouter` | `res://scripts/core/input_router.gd` |
| `GameState` | `res://scripts/core/game_state.gd` |
| `EventBus` | `res://scripts/core/event_bus.gd` |
| `SaveManager` | `res://scripts/core/save_manager.gd` |

Autoload names are case-sensitive. `EventBus` and `eventbus` are not equivalent.

## 12. Troubleshooting

### The project does not appear in the Project Manager

Confirm that the extracted folder contains `project.godot` at its top level. If the archive created an extra nested folder, open the inner folder instead.

### Godot reports an invalid project version

Use Godot 4.7.2-stable or a later 4.7 maintenance release. The project configuration declares Godot 4.7 features. Do not open it in Godot 3.x or use an older 4.x version for validation.

### The project opens but the main scene is blank

Confirm that **Project Settings → Application → Run → Main Scene** points to `res://scenes/main/main.tscn`. Then open the scene manually and run it with the current-scene button.

### The player cannot move

Open **Project Settings → Input Map** and verify the movement actions. Confirm that the game window has focus. Press Esc and click the game window once to restore pointer capture.

### The camera does not switch

Verify that `toggle_camera` exists and is bound to V. Confirm that the `CameraRig` node is present under `Player` in `main.tscn`.

### The third-person camera clips through walls

Confirm that the `SpringArm3D` has a collision mask that includes world geometry. The test scene uses world collision on layer 1.

### The grazer has no scan prompt

Face the grazer from within range. Confirm that the `ScanTarget` child uses collision layer 4 and that `ExpeditionController.target_mask` includes the interactable layer. Check that `SeedriftScannable` is attached to the target body.

### F9 or F10 does nothing

Confirm that `save_game` and `load_game` appear in the Input Map. Check the Output panel for an autoload error involving `SaveManager`.

### AnimationTree errors appear

The project includes concrete tree resources, but the current clips are placeholder animations. Confirm that both `AnimationTree` nodes reference their sibling `AnimationPlayer` nodes and that the library names match the tree animation names. Review `res://data/animations/README.md`.

### Godot reports parser errors

Open the **Debugger** and **Output** panels and read the first parser error, not only the final cascade. Fix the earliest reported file and line. Then restart the editor and run the headless editor check again.

## 13. Test-report template

Record each local test run using this table:

| Field | Result |
|---|---|
| Godot version |  |
| Operating system |  |
| Renderer |  |
| Main scene launched | Pass / Fail |
| Movement and camera | Pass / Fail |
| Scan | Pass / Fail |
| Sampling and cancellation | Pass / Fail |
| Inventory update | Pass / Fail |
| Splice unlock | Pass / Fail |
| Save and load | Pass / Fail |
| Animation presentation switch | Pass / Fail |
| Parser/runtime errors |  |
| Known failures |  |

A feature should not be called complete if it passes only a static file check but fails the local runtime smoke test.

## 14. Efficiency and profiling

After the functional smoke test passes, open **Debugger → Profiler** and record approximately thirty seconds of normal movement and thirty seconds while looking at the grazer. The target is an average frame time below 16.7 ms for 60 frames per second, with script time below approximately 4 ms during normal movement. Investigate sustained physics spikes, repeated scene-tree searches, and allocation spikes before adding more creatures, fog, transparent flora, or dynamic lights.

The project already caches the main camera references, reuses the expedition ray query, updates the HUD through signals, and suppresses unchanged animation snapshots. See [Performance and Efficiency Guide](PERFORMANCE_AND_EFFICIENCY.md) for the complete optimization policy and profiling checklist.

For repeatable automated checks, run the dependency-free Godot test runner from the project directory:

```bash
godot --headless --path . --script tests/automated_test_runner.gd
```

The runner validates the input map, player physics, movement, sprinting, jumping, camera switching, scan and sample flow, save/load restoration, and Godot process-time budgets. It returns exit code `0` when all checks pass and exit code `1` when any check fails. It also writes a JSON report to `user://seedrift_automated_test_report.json`. See [Automated Testing Guide](tests/README.md) for coverage details and CI usage.

## References

[1]: https://godotengine.org/download/archive/ "Godot Engine download archive"

[2]: https://docs.godotengine.org/en/stable/tutorials/editor/project_manager.html "Godot Project Manager documentation"

[3]: https://docs.godotengine.org/en/stable/tutorials/inputs/inputevent.html "Godot input event documentation"

[4]: https://docs.godotengine.org/en/stable/tutorials/scripting/singletons_autoload.html "Godot Autoload documentation"

[5]: https://docs.godotengine.org/en/stable/tutorials/io/saving_games.html "Godot saving games documentation"
