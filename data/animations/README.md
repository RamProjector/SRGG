# Warden Animation Resources

## Current status

The supplied Seedrift archive did not contain a `.glb`, `.gltf`, `.fbx`, `.dae`, `.blend`, or other skeletal rig. This folder therefore contains a **concrete rig-ready animation setup** using placeholder clips and placeholder meshes.

The resources are already bound into `scenes/main/main.tscn`:

- `warden_third_person_library.tres` — third-person body clip library.
- `warden_first_person_library.tres` — first-person arms and tool clip library.
- `warden_third_person_tree.tres` — third-person locomotion state machine.
- `warden_first_person_tree.tres` — first-person arms/tool state machine.

## Replacing placeholders with final Warden rigs

1. Import the final Warden third-person mesh with a stable humanoid `Skeleton3D`.
2. Add or preserve the `AnimationPlayer` under the third-person visual node.
3. Replace the placeholder library entries with imported clips while retaining stable names: `RESET`, `idle`, `walk`, `sprint`, `jump_start`, `fall`, `land`, `scan`, `sample`, and `splice_activate`.
4. Import a lightweight first-person arms rig with scanner, vial, and tool sockets.
5. Replace the first-person library entries while retaining `RESET`, `neutral`, `locomotion_sway`, `scanner_pose`, `scan_loop`, `sample_loop`, `landing_impulse`, `stunned`, and `splice_activation`.
6. Keep the existing `AnimationTree` resource paths and `PlayerAnimationDriver` bindings.
7. Test camera switching, action interruption, landing, and save/load before adding additional clips.

## Stable socket requirements

Third-person: `scanner_hand`, `sample_hand`, `backpack`, `splice_left`, `splice_right`.

First-person: `scanner_grip`, `sample_vial_grip`, `tool_grip`, `splice_left`, `splice_right`.

The player simulation and animation snapshot must remain independent of the imported rig. A rig replacement should not require changes to movement, camera, scanning, sampling, inventory, or progression scripts.
