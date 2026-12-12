# Cube-Sphere Terrain Prototype Source Audit — 2026-12-12

## Scope and status

This is a source-level audit of `scripts/world/cube_sphere_terrain.gd`, `scripts/world/planet_terrain_streamer.gd`, `scripts/world/planetary_world.gd`, `scripts/world/planetary_clipmap.gd`, and `scenes/main/main.tscn`.

The current playable scene references `planetary_clipmap.gd`; it does not reference the cube-sphere terrain or the spherical terrain streamer. The planetary world and clipmap scripts inspected do not instantiate those prototypes. This is a bounded audit of the named integration points, not a claim that no other script can load them dynamically.

No runtime scene, mesh, player movement, collision, or terrain authority was changed.

## Existing cube-sphere prototype

The prototype has six cube faces, normalized cube-face coordinates, a quadtree-like recursive subdivision, deterministic sampling through `SeedriftPlanetSampler`, and radial vertex placement:

- Six face roots are selected on each stream update.
- Each selected face recursively splits into four children when its center-direction dot product exceeds a level-dependent threshold.
- Defaults are `max_level = 2` and `tile_resolution = 8`; exported values are clamped.
- Each tile builds an independent `ArrayMesh` and material.
- Vertex positions use `direction * (planet_radius + sampled_elevation * detail_scale)`.

This is a useful isolated geometry experiment. It is not yet an adaptive production terrain system.

## Confirmed limitations and risks

1. **No neighbor LOD balancing.** A tile is split based on its center facing score alone. Adjacent tiles, including tiles across cube-face boundaries, are not reconciled to a 2:1 level difference. A coarse edge can meet multiple finer edges and produce T-junction cracks.
2. **No edge stitching or geomorphing.** Tile boundaries have no transition indices, shared edge ownership, or morphing contract. Independent sampling may yield matching mathematical positions for shared directions, but it does not solve mismatched edge tessellation.
3. **LOD is not screen-space error.** The dot-product threshold is a direction-facing heuristic. It does not account for camera distance, viewport resolution, projected geometric error, terrain curvature, or measured frame budget.
4. **No collision path.** The prototype creates visual `MeshInstance3D` tiles only. There is no independent collision patch lifecycle, collision LOD, or player-grounding integration.
5. **Radial normals omit relief gradients.** The mesh assigns the unit direction as each vertex normal. This is the normal of a perfect sphere, not generally the normal of the displaced surface. Relief lighting will be inaccurate where elevation gradients are significant.
6. **Triangle winding needs a rendered gate.** The face basis is chosen so increasing local U crossed with increasing local V points outward. The index order `[a, c, b]` reverses that order, so the geometric triangle normal is opposite the assigned outward radial normal. Confirm actual front-face/culling behavior in a six-face rendered capture before reusing this index pattern.
7. **No implicit-field or edit-journal authority.** Sampling comes from `SeedriftPlanetSampler`; the sparse edit journal and radial implicit field are not consulted. This prototype does not demonstrate editable terrain.
8. **No bounded asynchronous build pipeline.** Tile mesh generation and recursive selection occur synchronously. There is no worker-result revision check, build queue budget, cancellation, or stale-result rejection.
9. **No validated face-neighbor topology.** Face direction mapping exists, but there is no explicit reciprocal edge/corner adjacency table or tests for cross-face neighbor traversal and pole/corner continuity.

The separate longitude/latitude streamer has a different topology and must not be treated as a repair for the cube-sphere prototype. Its playable-surface mode still creates planar X/Z chunks and retains the legacy rectangular domain.

## Recommended prototype gate

Before integrating this geometry path:

1. Add pure tests for all six face bases, outward orientation, corner equivalence, edge equivalence, and reciprocal face-neighbor mapping.
2. Add a six-face rendered capture with backface culling enabled and inspect every face and corner.
3. Implement a 2:1 neighbor-balance pass and deterministic edge stitching or a documented crack-free transition method.
4. Replace the facing threshold with a projected-error LOD policy that has a strict per-frame tile-build budget.
5. Derive normals from the displaced radial surface or a validated sampler gradient, including cross-face derivative handling.
6. Add asynchronous tile builds with generation/revision stamps, cancellation, and stale-result rejection.
7. Add collision as an independent lower-resolution product with explicit grounding continuity tests.
8. Feed the same canonical terrain authority to visual and collision extraction; do not silently keep the sampler as a second authority once edits are enabled.
9. Profile on low-end hardware before increasing tile resolution, maximum depth, or concurrent builds.

## Architecture recommendation

Keep the six-face cube-sphere as the leading candidate for square adaptive surface patches, but do not select it as final solely because it avoids the latitude wrap singularity. Its face topology is finite and explicit, while its patch edges still need exact adjacency and LOD transition rules. An icosphere hierarchy remains a useful comparison if cube-face distortion or edge stitching proves too costly. Compare both using the same criteria: worst-case angular distortion, patch-neighbor complexity, LOD balancing cost, vertex reuse, collision continuity, deterministic keying, and low-end build cost.

## Explicit non-goals

- No replacement of the playable planar clipmap.
- No change to player/world-up movement.
- No new collision or terrain edit behavior.
- No claim of crack-free streaming, performance, or rendered correctness.
- No engine or renderer dependency added.
