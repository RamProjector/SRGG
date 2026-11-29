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

- The existing terrain-grounding workflow will run the full playable-slice suite, the focused environment alignment suite, and rendered Compatibility captures for this change.
- Final test counts, workflow run IDs, and the resulting screenshots will be recorded after CI completes.
