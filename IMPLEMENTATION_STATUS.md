# Seedrift Godot Vertical Slice — Implementation Status

## What is implemented

The project now contains a playable vertical-slice foundation for Kharon’s Bloomfields:

- Godot 4 project configuration and semantic movement/camera/save/load actions.
- First-person and third-person camera presentation over one `CharacterBody3D` player.
- Shared player animation snapshot and two `AnimationTree` resource bindings.
- Placeholder third-person Warden body and first-person arms presentation nodes.
- Inventory with stable item IDs, stacks, ten slots, capacity, snapshots, and restore.
- Scan target contract with stable discovery ID, habitat, risk, and sample profile.
- Raycast-driven scan and non-lethal sample interaction using a held progress timer.
- Field-log discovery dictionary in the expedition controller.
- Sample-to-splice processing hook for the first `glide_weave` unlock.
- Splice manager with capacity, unlock, equip, unequip, and restore APIs.
- Bloomfields grazer actor with forage, alert, and flee behavior.
- Field beacon structure and recovery-point hook.
- Versioned atomic JSON save manager with rotating backup path.
- HUD prompt, scan/sample progress, notifications, carry state, and Weave capacity.
- Approved Seedrift visual assets copied into `assets/ui`, `assets/props`, and `assets/reference`.

## Current vertical-slice route

1. Launch into the greybox Bloomfields test area.
2. Move in first-person or third-person mode.
3. Aim at the grazer and hold `E` to scan it.
4. Hold `E` again to take a non-lethal sample.
5. The sample enters inventory and the first `glide_weave` splice is processed through the current prototype hook.
6. Save with `F9` and reload with `F10`.
7. Approach the beacon and use the recovery-point interaction when the generic interaction layer is expanded.

## Controls

| Input | Action |
|---|---|
| WASD | Move |
| Mouse | Look |
| Space | Jump |
| Shift | Sprint |
| V | Toggle first-person/third-person |
| E | Scan or sample the current target |
| F9 | Save |
| F10 | Load |
| Esc | Release mouse |

## Important limitations

The supplied package contained no actual skeletal Warden mesh or authored animation clips. Animation libraries and trees are therefore concrete, rig-ready resources with placeholder clips. Replace the placeholder `Visual` and `FirstPersonArms` meshes and clip resources when the final Warden rig is available.

The current scene is a compact greybox route, not a finished open world. Vehicles, full procedural terrain, advanced lab processing UI, generic construction preview, farming, weather, navigation regions, and a full predator are intentionally deferred until the core slice is runtime-validated.

## Runtime validation

Godot was not installed in the build sandbox. Run locally with Godot 4.x:

```bash
godot --version
godot --headless --editor --path /path/to/seedrift-godot --quit
godot --path /path/to/seedrift-godot
```

Verify:

1. The project opens without parser errors.
2. The player moves, jumps, sprints, and switches camera modes without position reset.
3. The grazer target produces a scan prompt and scan completion.
4. The second held interaction produces a sample and inventory update.
5. The sample unlock notification appears.
6. F9 writes a save and F10 restores position, inventory, and splice state.
7. The first-person arms and third-person body visibility follow camera mode.
8. The scene remains stable near the wall and beacon.

## Static checks performed

- Required scripts, scenes, resources, and copied assets exist.
- Scene resource references and animation bindings are present.
- No template TODO markers remain in the implementation files.
- Transparent cutout assets are imported as RGBA PNG files.

## Audio system

The vertical slice now ships a complete interactive audio layer with no imported
audio files. Every sound is synthesised procedurally at runtime, which keeps the
repository small and the memory budget predictable.

New files:

- `scripts/audio/audio_synth.gd` — deterministic 16-bit PCM synthesis for all
  one-shots, biome ambience beds and the five adaptive music stems.
- `scripts/audio/audio_director.gd` — the `AudioDirector` autoload: mixer bus
  layout, event registry, voice budget with priority stealing, parameter API,
  raycast occlusion, reverb zones and the adaptive music engine.
- `scripts/audio/audio_emitter.gd` — reusable spatial emitter for world objects.
- `scripts/audio/audio_diagnostics.gd` — developer overlay (F3) showing live
  voice count, reverb zone, biome, music section and parameters.

Capability areas delivered:

1. **Adaptive music** — five tempo-locked stems (pad, bass, pulse, lead, tension)
   across two sections (explore, discovery), driven by a smoothed `Tension`
   parameter and switched on the bar boundary (horizontal re-sequencing).
2. **Sound design** — procedural footsteps per surface, jump/land, glide loop,
   stamina breath, scan/sample loops and stings, creature calls, beacon hum and
   a full UI set, all randomised so nothing repeats identically.
3. **Spatial audio** — every world-space event uses `AudioStreamPlayer3D` with
   distance attenuation, raycast-driven occlusion (mid/heavy low-pass buses) and
   biome-matched reverb zones (outdoor, indoor, cave, metal).
4. **Audio performance budgeting** — per-platform voice ceilings (48 desktop /
   24 mobile), per-event voice limits, priority tiers and steal modes, a stream
   cache, and a capped four-raycasts-per-frame occlusion budget.

Integration points: player controller (footsteps, jump/land, glide, breath,
stamina parameter), grazer (call/alert/flee, tension), lumen moth (flutter),
field beacon (hum, activation), expedition controller (scan/sample tension and
music section), and the event bus (scan, sample, inventory, save/load, notify).
