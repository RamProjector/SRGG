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

## Clipmap ring continuity follow-up

The next rendered review exposed dark breaks around the LOD ring boundaries. Source inspection found that the rings used circular inclusion tests with different cell spacing, while their vertex sampling and triangle inclusion did not guarantee a continuous shared edge.

The clipmap now uses aligned square LOD rings with boundaries at **8 m, 16 m, and 24 m**, using 1 m, 2 m, and 4 m cell spacing. Triangle inclusion uses the same square metric, and boundary vertices retain sampler-derived heights/colors with a sampling margin so triangles at the LOD edges do not reference zero-height fallback vertices.

The focused terrain regression now checks projected triangle coverage around all four sides of both LOD boundaries and verifies that every vertex referenced by a rendered triangle has sampled biome data.

## Validation

All checks below completed successfully on code commit `3ed494812e1c0a25a3ddbd8c0ae98dbe05557b4b`:

- [Full playable-slice suite and rendered terrain review](https://github.com/RamProjector/SRGG/actions/runs/46239912538): **176 checks, 0 failures**; focused terrain/prop/spawn/clipmap suite: **1,618 checks, 0 failures**.
- [Camera orientation and scripted review](https://github.com/RamProjector/SRGG/actions/runs/46239912531): **7 checks, 0 failures**; three 1280×720 Compatibility captures saved and a 125-frame 30 FPS scripted review video verified.
- [Godot 4.3 Linux build/export](https://github.com/RamProjector/SRGG/actions/runs/46239912545): passed project import and Linux export.

The rendered captures use Mesa llvmpipe under Xvfb. They are regression evidence, not a hardware performance benchmark.

## Remaining presentation work

The ring coverage checks now pass and the screenshots show a continuous terrain surface across the tested LOD boundaries. However, the terrain still has low relief, strong color transitions, dark contact marks, and distant formations that can appear detached from the horizon. The tests prove projected triangle coverage and sampled boundary vertices; they do not prove final visual quality or physical terrain collision.

Next, investigate terrain relief and the terrain/sky horizon transition, and distinguish actual geometry gaps from shadow/contact artifacts before changing materials or increasing asset density. The gameplay collision surface remains the existing flat proxy.
