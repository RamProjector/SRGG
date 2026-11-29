# Seedrift Spawn and Biome Presentation Review — 2026-11-29

## Evidence

The latest main-branch Compatibility review, [run 46236774896](https://github.com/RamProjector/SRGG/actions/runs/46236774896), produced valid 1280×720 startup, planetary-wrap, and movement captures. Inspection of the startup image identified a crowded landing view: the player spawn was surrounded by nearby corridor formations, and biome labels from multiple distant zones were simultaneously rendered.

The source confirmed two causes:

- The player starts at approximately `(0, 1.2, 6)`, while the two-row biome corridor places large showcase props and climate patches at `z = ±4`. The corridor creation path did not apply the protected-spawn exclusion used by the random prop field.
- Every corridor zone kept its title, climate tagline, and ecology readout visible regardless of player distance.

## Implementation

- Reorganized the twelve biome showcases into a deterministic ring around the landing area, with Bloomfields directly ahead of the starting position.
- Kept the ring and patch extents inside the cyclic playable boundary.
- Added proximity-based biome labeling: only the nearest zone can display its title, with tagline and ecology details appearing at shorter distances.
- Added regression assertions for patch clearance, corridor-prop clearance, Bloomfields starting-landmark placement, and single-zone label visibility.

## Scope

- No player movement, camera controls, scan targeting, collision, sampler output, inventory, or save/load contracts were changed.
- Environment corridor props remain visual-only.
- This is a spawn-readability and presentation correction, not a claim that the full planetary surface or all biome environments are complete.

## Validation

All checks below completed successfully on commit `62cecf01df3ca46d0321b3b58f6033da49e9ede2`:

- [Full playable-slice suite and rendered terrain review](https://github.com/RamProjector/SRGG/actions/runs/46238921248): **176 checks, 0 failures**; the focused terrain/prop/spawn alignment suite passed **1,203 checks**.
- [Camera orientation and scripted review](https://github.com/RamProjector/SRGG/actions/runs/46238921241): **7 checks, 0 failures**; all three 1280×720 Compatibility captures saved; a 125-frame 30 FPS scripted review video was encoded and verified.
- [Godot 4.3 Linux build/export](https://github.com/RamProjector/SRGG/actions/runs/46238921253): passed project import and Linux export.

The rendered captures were produced with Godot 4.3 Compatibility on Mesa llvmpipe under Xvfb. They are visual regression evidence, not a hardware performance benchmark.

## Remaining presentation work

The landing area is less obstructed and the biome labels are proximity-filtered, but the screenshots still show low-poly formations, a broad visually flat surface, and some distant props that appear detached from the horizon. These are not considered resolved by the spawn-layout change. The next visual investigation should target clipmap ring continuity and the terrain/background transition before increasing asset density.
