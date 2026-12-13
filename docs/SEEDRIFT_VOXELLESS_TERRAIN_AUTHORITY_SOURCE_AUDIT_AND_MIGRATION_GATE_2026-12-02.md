# Seedrift Voxelless Terrain Authority: Source Audit and Migration Gate — 2026-12-02

## Executive finding

The PR #97 feature branch does **not yet implement** the requested voxelless editable-geometry architecture. The research direction is sound as a target, but the current runtime terrain remains conventional triangle-mesh geometry generated from a deterministic scalar sampler. This is a material architecture gap and must not be described as completed implementation.

The intended direction remains: a sparse hierarchical implicit field as the authoritative editable terrain representation, with a procedural planetary baseline and sparse local modifications. Triangle meshes may remain derived render and collision products. Dense planet-wide voxel storage and triangle-primary edit authority remain rejected.

## Source evidence inspected on the PR #97 head

### 1. Planetary sampler

`scripts/world/planet_sampler.gd` defines `SeedriftPlanetSampler`. Its `sample(longitude, latitude)` method computes a direction vector, evaluates seeded `FastNoiseLite` fields, adds the generation-version-2 tectonic relief term, derives elevation/ocean depth/climate/moisture/erosion/cave signals, scores biomes, and resolves a surface-material profile.

This is a deterministic procedural scalar sampling function. It is a useful candidate for the immutable/base field (F_0(p)), but it is not itself an editable implicit-geometry system:

- no signed-distance or other explicitly defined implicit surface contract is exposed;
- no sparse edit journal or edit composition is present in this sampler;
- no spatial hierarchy indexes local modifications;
- no brush/operation semantics, edit conflict policy, or undo/redo journal is visible here;
- no error-bounded adaptive surface extraction is implemented by this file.

The current elevation is a game-world scalar signal. Do not assume it is a physically calibrated elevation field or a mathematically valid signed-distance function.

### 2. Cube-sphere terrain

`scripts/world/cube_sphere_terrain.gd` creates `ArrayMesh` surfaces with `Mesh.PRIMITIVE_TRIANGLES`. Each tile samples a regular `(tile_resolution + 1)^2` grid, computes radial vertices from `planet_radius + elevation * detail_scale`, creates triangle indices, and stores the result in a `MeshInstance3D`.

Its quadtree selection is based on face direction and focus dot product. It is a coarse six-face cube-sphere visual terrain path with distance/facing subdivision. The mesh is generated directly from the sampler and is therefore the current visible geometry product, not a cache extracted from a separately editable implicit authority.

The inspected implementation has no local edit composition, sparse field hierarchy, adaptive error bound, transition stitching contract, or edit-aware tile invalidation.

### 3. Player-following clipmap and collision

`scripts/world/planetary_clipmap.gd` builds concentric square rings. Its ring mesh builder emits indexed triangle surfaces, and its collision update path derives collision shapes from those generated ring meshes. The current collision representation is therefore coupled to the same mesh rebuild pipeline rather than independently queried from an authoritative editable field.

The clipmap has bounded ring definitions and ring-by-ring rebuild scheduling. That is useful streaming discipline, but it does not change the underlying geometry authority. The fourth coarse collision ring extends finite player-centered coverage; it is not planet-wide collision residency or a terrain-edit system.

## Architecture status

| Capability | Current source evidence | Status |
|---|---|---|
| Deterministic procedural planetary baseline | Seeded noise + tectonic sampler | Implemented |
| Cube-sphere tile LOD | Direction/facing-based recursive tile selection | Implemented, coarse |
| Local player terrain clipmap | Four concentric generated rings | Implemented |
| Triangle render mesh generation | ArrayMesh indexed triangle surfaces | Implemented |
| Mesh-derived terrain collision | Collision updated from generated ring mesh | Implemented |
| Voxelless implicit geometry authority | No such authority found in inspected paths | Not implemented |
| Sparse localized terrain edits | No edit journal/composition found | Not implemented |
| Hierarchical acceleration for sparse edits | No field/edit hierarchy found | Not implemented |
| Adaptive error-bounded surface extraction | No extraction/error contract found | Not implemented |
| Independent collision queries against edited authority | Not found | Not implemented |
| Edit persistence, undo/redo and schema migration | Not found in inspected terrain path | Not implemented |

This is a bounded source audit of the three named files, not a claim that every repository path has been exhaustively searched. The finding is nevertheless sufficient to reject any claim that the current terrain already satisfies the voxelless-editable-geometry requirement.

## Required target representation

Use a compositional implicit field rather than storing a dense voxel grid:

[
F(p) = C(F_0(p), E_1(p), E_2(p), ldots, E_n(p))
]

Where:

- (F_0) is the deterministic procedural planetary baseline derived from the shared sampler and planet generation version;
- (E_i) is a localized, versioned edit operation with bounded spatial support;
- (C) is a deterministic composition rule with explicit ordering and conflict semantics;
- the zero isosurface (or another explicitly selected level set) defines the terrain boundary.

Important: if the base sampler supplies height rather than signed distance, convert it through a documented radial/surface-distance construction or use a height/displacement field with a clearly stated surface contract. Do not relabel arbitrary elevation as an SDF. A true signed-distance field has a distance interpretation and requires validation of its metric properties; approximate distance fields must be labelled as such.

Candidate edit operations include bounded additive displacement, smooth raise/lower, carve/cut, fill, tunnel/cavity, material/strata override, and localized fracture/debris state. Each operation needs stable ID, authoring parameters, support bounds, generation/schema version, deterministic order, and optional parent/undo relation. Prefer compact analytic operations and sparse patch records over dense per-cell writes.

## Derived products and low-end constraints

1. **Render surface:** extract only visible/nearby surfaces into chunk-local meshes. Triangles are disposable products and may be rebuilt from the field. Use adaptive sampling and a measured geometric error threshold; avoid full-screen ray marching.
2. **Collision:** build a separate near-player collision proxy from the same field/edit snapshot. Collision must not wait on visual LOD or depend on a stale visual mesh. Keep a conservative transition region while replacing collision.
3. **Far field:** use the procedural baseline and coarse regional summaries; do not materialize far-away edits as scene nodes.
4. **Hierarchy:** index edit bounds using a sparse hierarchy (for example, a loose octree/BVH or hierarchical spatial hash) and reject empty space before field evaluation. The hierarchy is an acceleration structure, not the source of truth.
5. **Streaming:** version each chunk result by world seed, generation version, edit-journal revision, LOD and extraction settings. Discard stale asynchronous results.
6. **Persistence:** save the procedural world definition plus sparse edit operations and compact region/chunk metadata. Use append/transactional journal semantics, bounded compaction, checksums and backward-compatible schema migration. Do not save generated triangle meshes as the authoritative terrain state.
7. **Determinism:** define stable edit ordering and numeric tolerances. Cross-platform bitwise equality is not assumed until measured; specify a reproducibility level for gameplay-critical collision and edit results.
8. **Failure safety:** invalid edits must be rejected before publication. A failed extraction must leave the previous valid render/collision product active. Never publish a partially applied edit journal.

## Migration plan

### Stage 0 — preserve and measure current baseline

- Keep current sampler, cube-sphere and clipmap paths working as the reference implementation.
- Add explicit metrics for field evaluations, mesh vertices/indices, collision rebuild duration, stale job discards, edit count, hierarchy nodes and resident chunk bytes.
- Capture representative scenes and regression fixtures before changing terrain authority.
- Do not remove the existing triangle path until the new path can reproduce its baseline.

### Stage 1 — define the field contract without gameplay edits

- Define world-space coordinate conventions, radial planet mapping, field sign, surface level, units and normal derivation.
- Derive a baseline field from the existing sampler without changing world generation output.
- Compare extracted heights against the current sampler over deterministic spherical and local test samples.
- Add finite-value, seam, pole, continuity and determinism tests.

### Stage 2 — sparse edits and hierarchy

- Add versioned localized edit operations and deterministic composition.
- Build a sparse bounds hierarchy with conservative support bounds.
- Test overlapping edits, ordering, cancellation, save/load, undo/redo and boundary conditions.
- Enforce hard caps on active edit operations, hierarchy traversal, memory and per-frame work.

### Stage 3 — derived render extraction

- Extract a small local region into a triangle proxy from the field.
- Add adaptive resolution and a geometric error budget; test cracks and transitions between LOD levels and cube-sphere faces.
- Keep old clipmap visual output available as fallback until visual parity and performance are demonstrated.

### Stage 4 — independent collision

- Build collision from the same immutable field/edit revision but on its own schedule and resolution.
- Validate grounding, slopes, ledges, tunnels, edited terrain, planetary wrap and collision handoff.
- Keep the last valid collision product until its replacement is ready; never expose a hole during rebuild.

### Stage 5 — persistence, streaming and wider rollout

- Persist edit operations, schema revisions and compact chunk metadata.
- Add stale-result rejection, bounded worker queues, cancellation and cache eviction.
- Expand from a local test patch to multiple chunks, then planetary traversal.
- Only then consider retiring any legacy geometry path.

## Acceptance gates

No stage is complete on design prose alone. Required evidence includes:

- sampler parity against the current baseline within a declared tolerance;
- deterministic edit replay and save/load equivalence;
- no visible cracks or collision holes at chunk/LOD/cube-face boundaries;
- no edit loss after interrupted save/reload tests;
- bounded worst-case hierarchy traversal and edit composition;
- measured resident memory and per-frame main-thread work on the low-end reference device;
- visual and collision review at 720p on the Compatibility renderer;
- a rollback path to the current mesh implementation.

The previously discussed 4-core / 8 GB / integrated-GPU / 720p profile and provisional terrain budgets remain planning targets only. They are not evidence that this architecture meets performance requirements.

## Decision

**Do not claim voxelless editable terrain is implemented.** The current code is a deterministic sampler feeding triangle-mesh cube-sphere and clipmap geometry, with clipmap collision derived from mesh products. The sparse hierarchical implicit-field design remains the target architecture. The next engineering step is a parity-tested field contract and source-of-truth prototype, not a wholesale replacement of the current terrain pipeline.


## 2026-12-12 — runtime source-of-truth audit and topology-edit gate

A source-level inspection of the current Godot 4.7.2 runtime found an important integration boundary that must remain explicit during the voxelless migration:

- `SeedriftPlanetaryClipmap._build_ring_mesh()` samples `_sample_world()`, which wraps X/Z coordinates and calls the clipmap's `SeedriftPlanetSampler.sample(longitude, latitude)`. Its visible ring vertices and `_update_collision_shape()` products are therefore still generated from the deterministic sampler and triangle meshes.
- `SeedriftImplicitPlanetField` is a separate read-only radial adapter over the same sampler. Its residual is `radial_distance - surface_radius` (negative inside, positive outside); it is not a Euclidean SDF. `evaluate_with_journal()` currently applies only the journal's supported DISPLACE result.
- `SeedriftTerrainEditJournal` stores DISPLACE, CARVE, FILL, FLATTEN, FRACTURE and MATERIAL_OVERRIDE record kinds, but `evaluate_displacement()` deliberately evaluates only DISPLACE. The other kinds are canonical stored records, not active geometric effects.
- The clipmap rebuild scheduler replaces one ring per scheduled step after player movement, while the full rebuild path replaces all rings synchronously. Collision shapes are recreated from each generated mesh via `create_trimesh_shape()`. This means rendering, collision and terrain sampling are still coupled to the legacy sampled height path; the implicit adapter and journal are not yet the live terrain authority.

### Consequence for migration

Do not describe the current edit journal as already carving terrain, and do not assume the clipmap is consuming its revision. Before adding local field caches or region revision stamps, introduce an explicit terrain-surface provider boundary and prove that the clipmap's sampler, the field adapter, and collision sampling agree at deterministic probes. The migration must make the provider/revision dependency visible rather than adding invalidation metadata to a cache that does not yet consume the field.

### CARVE topology contract — research gate, not implementation

The current scalar is a radial residual, not a distance field. Therefore the usual exact-distance assumptions behind smooth CSG operators do not hold globally, especially away from the surface and near the planet center. A CARVE operation must not be implemented by blindly applying a smooth maximum to this radial residual and a spherical brush SDF.

A safe first prototype should be restricted to a declared local patch where the baseline field is converted to a locally calibrated distance approximation, or should define the carve as an explicit radial-surface displacement with a clearly limited class of edits. These are different semantics: a radial depression changes the surface radius along rays; a true volumetric carve can create overhangs, tunnels, disconnected components and topology changes. The latter requires a genuine locally metric field and a 3D extraction/collision path.

Required CARVE gates before runtime activation:

1. Specify whether the operation is a surface depression or a volumetric subtraction; do not overload one enum kind with ambiguous behavior.
2. Define brush coordinates, support, falloff, composition order, sign convention, and behavior for overlapping/undo/deactivated edits.
3. Demonstrate local metric error bounds for the field representation over the complete brush support, not only at the zero surface.
4. Add analytic fixtures for a shallow depression, deep cut, intersecting cuts, thin wall, tunnel, and a cut that separates a connected component; check expected inside/outside signs and topology.
5. Ensure render and collision consume the same immutable journal revision, and retain the last valid products until both replacements are ready.
6. Measure extraction, collision rebuild, memory, stale-job rejection and frame spikes on the low-end reference profile. Headless CI is correctness evidence only.

No CARVE behavior, topology extractor, or live clipmap integration is claimed by this audit. The next implementation step remains the provider/parity seam, followed by a narrowly scoped local edit prototype.


## 2026-12-12 — first provider-boundary integration

The clipmap no longer performs its X/Z-to-angular conversion inline. A new `SeedriftPlanetarySurfaceProvider` now owns the legacy wrapped planar sampling contract and its `SeedriftPlanetSampler` instance. `SeedriftPlanetaryClipmap._sample_world()` delegates to this provider, including when the playable extent changes at runtime. Seed/generation updates replace the provider's sampler through the same explicit boundary.

The provider intentionally preserves the existing wrap function and longitude/latitude mapping exactly. It rejects non-finite X/Z coordinates and invalid extent updates. It does not consume `SeedriftImplicitPlanetField`, the terrain edit journal, or any topology-changing edit kind. The clipmap still builds its visible mesh and trimesh collision from the same legacy surface sample; this commit changes ownership of the sampling contract, not terrain shape or rendering representation.

Regression coverage now compares provider outputs with direct sampler outputs over deterministic positions including wrapped seams and coordinates outside the base extent; checks finite-input handling, extent changes, generation replacement, and confirms the live `PlayableTerrain` clipmap delegates through its provider. Godot 4.7.2 CI passed the full playable-slice and terrain grounding suites, Linux export, shader/VFX/LOD validation, and Compatibility visual capture on the provider integration head.

### Remaining integration gates

1. Establish an explicit mapping between the planar playable surface and the radial field's world-local coordinates before using the radial field as a clipmap provider. The current clipmap is a wrapped X/Z height surface; the radial adapter is a separate spherical representation. They are not interchangeable by naming alone.
2. Define a provider contract for baseline sample, edited sample, generation identity, and edit revision without forcing field semantics into callers that only need biome/material data.
3. Add independent field-vs-provider parity probes only after the coordinate mapping is mathematically specified. Do not claim radial-field/clipmap parity from the current sampler parity test.
4. Keep mesh and collision generation on the same immutable sample revision when edit integration begins; publish replacement products together or retain the last valid pair.
5. Prototype only supported DISPLACE behavior first. CARVE remains a separate volumetric/topology feature and requires its own metric field and extraction path.


### 2026-12-12 — provider parity tightened

The clipmap's former private X/Z wrapping helper was unused after provider extraction and has been removed. The provider is now the single owner of that wrapped coordinate conversion for the clipmap path; this does not alter the separate clamped coordinate mapping in `SeedriftPlanetaryWorld`.

The provider regression now compares the complete returned sample dictionary against the direct sampler result at each deterministic probe, in addition to the existing named-field checks. This covers biome scores, tectonic detail, cave/moisture/climate values, and resolved surface-material data rather than only elevation and a few climate fields. The test remains a wrapped-planar-to-angular sampler parity check; it is not radial-field parity and does not validate edited terrain integration.


### 2026-12-12 — explicit planar sample to radial direction mapping

The provider now exposes `surface_direction_from_world_xz(x, z)`. It applies the same wrapped planar coordinates and angular conversion as `sample_world_xz`, then constructs the sampler's unit-sphere direction:

```
longitude = wrapped_x / playable_extent * PI
latitude  = wrapped_z / playable_extent * (PI / 2)
direction = (
    cos(latitude) * cos(longitude),
    sin(latitude),
    cos(latitude) * sin(longitude)
)
```

This gives the two adapters an explicit common *sampling direction*. Regression tests compare the provider sample with `SeedriftImplicitPlanetField.sample_surface_direction()` for deterministic positions, including wrapped coordinates outside the playable extent. They also construct points on the implicit field's radial surface and verify the field residual is zero within tolerance.

This is deliberately a coordinate/sampler contract only. The planar clipmap still emits vertices in planar X/Z space with elevation on Y, whereas the implicit field's surface point is `direction * (planet_radius + elevation * elevation_scale)` in radial 3D space. The new mapping does **not** make those vertex positions equal, preserve the current planar geometry under spherical projection, define a playable-surface projection, or connect journal edits to clipmap render/collision. A separate geometry/projection decision and visual/collision parity gate are still required before replacing the current clipmap surface.

### 2026-12-12 — analytic direction-map derivatives and projection warning

SeedriftPlanetarySurfaceProvider.surface_direction_derivatives_from_world_xz() now exposes the analytic Jacobian of the unit-direction map. Let E be the playable half-extent, lambda = pi*x/E, and phi = pi*z/(2E). Then:

```
d       = (cos(phi) cos(lambda), sin(phi), cos(phi) sin(lambda))
d_x     = (pi/E)   (-cos(phi) sin(lambda), 0, cos(phi) cos(lambda))
d_z     = (pi/2E)  (-sin(phi) cos(lambda), cos(phi), -sin(phi) sin(lambda))
```

The deterministic regression compares the analytic derivatives with central finite differences and checks that both derivatives are tangent to the unit sphere and mutually orthogonal. This validates only the coordinate map at interior points; it is not a complete terrain-surface Jacobian.

For the radial terrain surface p(x,z) = r(x,z) d(x,z), where r = planet_radius + elevation(lambda,phi) * elevation_scale, the actual derivatives must include the sampler's elevation gradient:

```
p_x = r_x d + r d_x
p_z = r_z d + r d_z
r_x = elevation_scale * elevation_lambda * (pi/E)
r_z = elevation_scale * elevation_phi * (pi/(2E))
```

The induced local metric is g_ij = p_i dot p_j. Omitting r_x and r_z discards terrain slope and mis-estimates local distances and areas. The angular-coordinate contribution alone has |d_x| = (pi/E)|cos(phi)| and |d_z| = pi/(2E); longitude loses rank at the poles. Any future metric implementation must define stable finite-difference stencils for elevation, handle polar conditioning, and measure error against analytic fixtures before it is used for brush radii, falloff, collision, or edit bounds.

**Important inherited topology limitation:** the current legacy provider wraps both X and Z with fposmod, but its latitude mapping spans [-pi/2, +pi/2] rather than a periodic latitude coordinate. Consequently, the wrapped Z boundary joins opposite poles, not a continuous spherical seam. The existing planar clipmap may retain this legacy toroidal wrap behavior for compatibility, but the radial direction mapping is not a globally continuous torus-to-sphere projection. Do not use the current Z wrap as a valid spherical neighbor relation or build cross-boundary brush metrics/geometry from it. A proper spherical topology/projection contract must resolve pole neighborhoods and longitude convergence before live radial projection.

No live mesh, collision, player movement, or edit semantics were changed in this step.