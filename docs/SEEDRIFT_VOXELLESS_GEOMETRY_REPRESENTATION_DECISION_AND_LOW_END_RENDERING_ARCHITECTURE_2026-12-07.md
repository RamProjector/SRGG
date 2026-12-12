# Seedrift Voxelless Geometry Representation Decision and Low-End Rendering Architecture — 2026-12-07

## Executive decision

Seedrift should use a **continuous, sparse, implicit terrain authority** whose persistent state is a procedural planetary definition plus compact, localized edit operations. Terrain must not be authored, saved, or edited as a triangle mesh, dense voxel volume, or planet-wide point cloud.

“Voxelless geometry” applies to the authoritative representation and edit model, not to a promise that a GPU can display an arbitrary continuous surface without rasterizable primitives. For the current Godot 4.7.2 GL Compatibility target, the recommended path is:

1. Evaluate a deterministic implicit field from the procedural planet baseline and a bounded set of nearby edit operations.
2. Store edits as compact analytic operations with stable IDs, bounded support and deterministic ordering.
3. Index edit bounds in a sparse BVH or loose hierarchy; do not store a dense 3D sample lattice.
4. Extract only visible local surfaces into adaptive, disposable render patches. The first compatible implementation may emit triangles as a practical raster product; those triangles are caches, never the source of truth.
5. Generate collision independently from the same immutable field/edit revision and publish it transactionally.
6. Keep far terrain procedural and coarse. Never create scene nodes or resident geometry for every distant edit.

This gives mesh-independent editing, topology changes, compact persistence, multi-resolution queries and deterministic replay without making full-screen ray marching or mandatory GPU compute a low-end dependency.

## Why “better than triangles” needs a precise boundary

Triangles are a surface tessellation and common rasterization input. They are poor **authoritative edit state**: topology changes require mesh surgery, edits can invalidate neighboring vertices and collision, and saving the mesh confuses a derived approximation with the underlying world definition.

A continuous implicit field is a better authority because terrain is defined by a scalar function and ordered local operations. Cavities, tunnels, overhangs, cuts, fills and smooth unions can change topology without maintaining a hand-authored triangle connectivity graph. The display representation can be regenerated at a resolution appropriate to distance and visual error.

The renderer still needs a displayable representation. A field does not make rasterization free. On the current Compatibility renderer, a practical path must remain compatible with OpenGL and must not depend on Godot's RenderingDevice or compute shaders. Godot 4.7 documents Compatibility as the OpenGL renderer and distinguishes it from RenderingDevice-based renderers. Therefore, compute-only extraction, SDFGI, and a GPU-resident sparse voxel structure must not be baseline dependencies.

## Representation candidates

| Candidate | Editing and topology | Low-end cost profile | Godot 4.7.2 Compatibility fit | Decision |
|---|---|---|---|---|
| Triangle-primary mesh | Mesh surgery and adjacency repair; topology changes are difficult | Efficient to rasterize when static, but edits/rebuilds and persistence can be expensive | Excellent native display support | Reject as authority; retain only as disposable output |
| Dense voxel volume | Straightforward local edits and topology changes | Storage and bandwidth scale with volume resolution; wasteful for mostly empty planetary space | CPU path possible; GPU acceleration is renderer-dependent | Reject planet-wide; sparse local samples may be temporary caches only |
| Sparse hierarchical implicit field + analytic edit journal | Natural local CSG-like edits; topology can change without mesh surgery | Work scales with nearby edits and queried surface area if hierarchy is effective | Strong CPU-compatible baseline; derived output still needed | **Preferred authority** |
| Direct per-pixel ray marching | Naturally handles caves/overhangs and avoids mesh extraction | Cost scales with covered pixels, field steps and edit candidates; difficult to bound at 720p | Fragment shader possible in principle, but no general compute backend in Compatibility | Research-only for small bounded effects; not default terrain |
| Point cloud / surfel field | Local updates and flexible density; no fixed triangle connectivity | Requires dense coverage, overdraw control and robust hole filling; collision remains separate | Custom point rendering and portability need proof | Not primary terrain; useful for debris, dust, scans or distant visual accents |
| NURBS / spline / patch surface | Smooth parameterized edits, but topology, trimming and patch joins are complex | Efficient on regular smooth surfaces; awkward for arbitrary caves and fractures | Requires tessellation or custom shader path and robust seam handling | Not suitable as universal terrain authority |
| Neural/radiance or learned field | Compact in some settings; inference cost, training/provenance, determinism and editability are unsuitable for authoritative gameplay terrain | Inference cost and deterministic replay are difficult to bound | No dependable baseline support | Reject as gameplay geometry authority |

## The proposed field contract

Use an **implicit level-set function**, not a casually named signed-distance field:

\[
\Phi(p; W, J) = \operatorname{Compose}\big(\Phi_0(p; W),\; E_i(p)\;\text{for nearby }E_i\in J\big)
\]

- p: world-space position in the planet's stable local frame.
- W: immutable world definition (seed, generation version, radius, sampler parameters and coordinate convention).
- J: append-only, versioned edit journal.
- Φ0: deterministic procedural baseline derived from the current planetary sampler.
- Ei: compact local operation with stable ID, operation type, support bounds, parameters, material/strata payload, authoring metadata and schema version.
- Compose: deterministic ordered composition with explicit overlap and conflict semantics.
- Φ = 0: terrain boundary. The sign convention, units and normal derivation must be fixed in the schema.

The current sampler produces procedural elevation and environmental signals; it must not be relabelled as a true SDF. A radial residual such as r − (planet_radius + sampled_elevation(direction)) is a valid implicit surface definition for a radial baseline, but it is not automatically a Euclidean signed-distance function. If an operation needs distance-like behavior, derive and validate a local distance approximation or explicitly define the operation in the scalar-field domain. Store the distinction in names and metadata.

### Initial operation vocabulary

- DISPLACE: bounded smooth raise/lower along the local terrain normal.
- CARVE: subtract a bounded analytic cavity, tunnel or cut volume.
- FILL: add material using an explicit smooth-union rule.
- FLATTEN: converge a region toward a target plane/curved reference with a bounded falloff.
- FRACTURE: record a localized structural discontinuity and derived debris event; do not bake every fragment into the terrain field.
- MATERIAL_OVERRIDE: apply strata/surface material metadata without changing geometry.
- UNDO / REVERT: append a compensating operation referencing the prior edit; never rewrite history invisibly.

Each operation must define its spatial support conservatively. Operations outside query bounds must be rejected by the hierarchy before expensive field evaluation. Ordering must use a stable journal sequence and stable operation ID tie-breaker; wall-clock timestamps must not determine geometry.

## Hierarchy and query design

Use a sparse BVH or loose octree over operation bounds, not a dense voxel octree of sampled values.

- Store each operation's conservative world-space AABB and optional bounding sphere.
- Query the hierarchy with the local extraction/collision region and collect only intersecting operations.
- Keep deterministic candidate ordering after the query.
- Bound hierarchy visits and candidate counts; if a query exceeds its budget, subdivide the work or defer it rather than silently truncating authoritative edits.
- Maintain a compact region-to-operation index for streaming and persistence; it is derived acceleration data and can always be rebuilt from the journal.
- Cache evaluated field samples only in bounded, revision-keyed local patches. A cache key must include world seed, generation version, journal revision, coordinate frame and sampling settings.
- Never persist cache samples as the canonical edit record.

The base planetary sampler remains the immutable baseline. An edit should invalidate only intersecting derived render/collision patches, plus a conservative seam margin. Unchanged regions should retain their cache identity.

## Rendering and collision architecture

### Compatibility-first rendering

The Compatibility renderer is the minimum feature baseline. Use CPU-side worker tasks for field evaluation and adaptive patch extraction, then publish completed resources on the main thread in bounded batches. Each worker result must be immutable and tagged with the exact world/edit revision it evaluated. Discard stale results rather than publishing a surface built from an older journal revision.

The first extractor should be a small-region adaptive surface method with an explicit geometric error bound and crack-free boundary contract. Compare adaptive dual contouring, adaptive marching tetrahedra and constrained patch extraction in a prototype; select by measured CPU time, vertex count, crack behavior, memory and collision agreement. Do not commit to a planet-wide extractor before a single local patch passes all tests.

Triangle indices may be emitted by the first compatible extractor. This is not a retreat to triangle-primary geometry: triangles are regenerated display caches and may be discarded at any time. Editing, persistence, undo/redo, collision queries and deterministic replay must use the implicit authority.

### Optional renderer acceleration

A future Vulkan/Direct3D 12/Metal path may use compute-assisted hierarchy traversal or extraction when the renderer exposes the needed backend. It must be optional, feature-detected and parity-tested against the CPU reference. The game must remain playable without it. Do not assume the Compatibility renderer can use RenderingDevice; Godot's 4.7 documentation distinguishes the OpenGL Compatibility path from RenderingDevice-based renderers.

### Collision is an independent product

Collision must query the same immutable field/edit revision but use its own resolution, update schedule and conservative safety envelope. It must not wait for visual LOD or inherit visual mesh staleness. During replacement, keep the previous valid collision product active until the new one passes validation and can be swapped atomically. The player must never cross an unbuilt hole because an edit or visual chunk update is in flight.

### Far terrain

Far terrain should use the existing procedural sampler and coarse representations. Do not stream detailed edit geometry for the entire planet. An edit remains in the journal and hierarchy while only nearby visual/collision products are materialized. When the player approaches, the relevant local patch is generated from the same journal revision.

## Low-end engineering budgets and measurement gates

These are **prototype acceptance targets**, not measured results or hardware guarantees. They refine the existing 4-core / 8 GB / integrated-GPU / 720p planning profile.

| Metric | Initial target | Hard safety behavior |
|---|---:|---|
| Main-thread terrain work | <=2 ms average per frame | Investigate any >4 ms spike; defer noncritical publication |
| Terrain worker count | 1–2 workers on the low-end profile | Never create an unbounded task per chunk/edit |
| Per-query edit candidates | <=32 typical | If >64, split query or report budget pressure; never drop edits |
| Hierarchy traversal | <=64 node visits typical per local query | Bound each work slice; resume deterministically |
| Active edit operation cap | 10,000 per loaded world as initial design ceiling | Refuse/compact safely before memory exhaustion; no silent journal loss |
| Local edit record | Target <=256 bytes before allocator/container overhead | Measure actual serialized and resident bytes; keep variable payloads bounded |
| Edit hierarchy resident budget | Target <=8 MB per loaded local region set | Evict rebuildable indexes, never canonical journal records |
| Derived render cache | Target <=64 MB in the active terrain bubble | LRU/priority eviction; regenerate from authority |
| Collision cache | Target <=32 MB in the active terrain bubble | Keep a safe old collision product until replacement succeeds |
| Stale worker results | 0 published | Revision mismatch always discards result |
| Visual/collision patch boundary | 0 visible cracks / 0 player-crossable collision holes | Reject patch publication if seam or collision validation fails |
| Active region refresh | Existing 5–10 Hz target | Coalesce edits and prioritize player-critical regions |

Do not add these subtotals blindly to the existing 320–544 MB terrain working-set planning range. First instrument current memory categories, determine whether existing terrain caches overlap these proposed allocations, then set one reconciled cap. Measure both peak resident memory and steady-state memory after eviction.

### Required telemetry

- field evaluations and time per query;
- edit hierarchy nodes visited and candidate operations returned;
- maximum/average operation support size and overlap count;
- local patch build time, sample count, vertex/index count and geometric error;
- worker queue depth, cancellation count and stale-result discard count;
- resource publication/upload time on the main thread;
- resident bytes by canonical journal, hierarchy, field cache, render cache and collision cache;
- collision revision, render revision and authoritative journal revision;
- seam error and player-grounding regression counts.

## Prototype and acceptance sequence

1. **Baseline capture:** preserve the current sampler, cube-sphere and clipmap as the reference; capture deterministic samples and terrain/collision fixtures at poles, cube-face seams, steep slopes and planetary wrap.
2. **Field contract:** implement a read-only radial implicit baseline wrapper around the current sampler. No gameplay edits, save changes or renderer changes yet.
3. **Parity tests:** compare zero-level surface positions and normals against the current sampler over a deterministic spherical sample set. Define numerical tolerances from measured baseline behavior rather than inventing a universal epsilon.
4. **One edit type:** add one bounded DISPLACE operation in a single local patch. Validate support bounds, deterministic composition, undo-by-compensation and save/load replay.
5. **Topology-changing edit:** add one CARVE operation and verify a tunnel/cavity changes topology without corrupting neighboring patches or collision.
6. **Hierarchy:** add the sparse operation BVH only after flat candidate evaluation is measured. Prove that it reduces candidate work and never excludes an intersecting operation.
7. **Adaptive render prototype:** compare candidate extractors at identical field revisions and error thresholds. Validate patch seams and 720p Compatibility captures.
8. **Independent collision:** build a collision patch from the same immutable revision and test grounding, slopes, ledges, caves, edits, stale jobs and rollback.
9. **Persistence/failure:** interrupt writes, corrupt records, reload older saves and replay the journal. Invalid or partially applied edits must never become visible.
10. **Hardware gate:** profile on a representative low-end physical PC. CI headless and virtual-display results do not certify frame time, GPU bandwidth, thermals or memory pressure.

## Rejected shortcuts

- Do not call the current procedural elevation a signed-distance field without a mathematical distance contract.
- Do not replace triangle authority with a dense planet-wide voxel grid.
- Do not ray march the full terrain screen as the default low-end renderer.
- Do not make compute shaders mandatory while GL Compatibility remains the baseline.
- Do not make point clouds/surfels the authoritative collision or terrain-edit format.
- Do not store generated meshes or sampled caches as canonical save data.
- Do not let visual LOD determine collision correctness.
- Do not drop operations when a per-frame query budget is exceeded.
- Do not remove the current terrain path until the new authority passes parity, persistence, seam, collision and physical-device performance gates.

## Evidence and references

- Godot 4.7 internal rendering architecture: https://docs.godotengine.org/en/4.7/engine_details/architecture/internal_rendering_architecture.html
  - Compatibility uses the OpenGL driver and is designed for older/low-end hardware; the OpenGL path is distinct from RenderingDevice-based Vulkan/Direct3D 12/Metal renderers.
- Godot 4.7 feature list: https://docs.godotengine.org/en/4.7/about/list_of_features.html
  - Documents the Compatibility renderer as the low-end desktop/mobile and web-oriented renderer.
- Godot 4.7 RenderingDevice API: https://docs.godotengine.org/en/stable/classes/class_renderingdevice.html
  - Documents RenderingDevice as a lower-level modern graphics API abstraction and notes it is unavailable with Compatibility.
- Godot 4.7 rendering limitations: https://docs.godotengine.org/en/4.7/tutorials/3d/3d_rendering_limitations.html
  - Documents practical GPU texture and depth-buffer constraints relevant to broad low-end support.

## Status

Research and architecture decision only. No runtime implementation, benchmark, platform certification or performance improvement is claimed by this document. The existing triangle-based terrain remains the current runtime path until the staged prototype proves a safe replacement authority.

## 2026-12-12 implementation checkpoint — read-only field adapter

The first code milestone now exists on PR #97:

- `scripts/world/implicit_planet_field.gd` wraps the existing `SeedriftPlanetSampler` without changing the sampler or current terrain render/collision path.
- Its scalar contract is explicitly a **radial surface residual**: `field_value = radial_distance - surface_radius`. Negative is inside, positive is outside, and zero is the sampled surface. It is not claimed to be a Euclidean signed-distance field.
- The adapter exposes the original environmental sample alongside radial distance, surface radius and field value.
- Invalid/non-finite positions are rejected. Zero direction uses a stable `Vector3.UP` fallback.
- Default radius follows `SeedriftPlanetaryWorld.planet_radius` (18.0). The default elevation scale is 0.18, matching the clipmap script's exported default; scenes may pass their own explicit scale. The current playable scene overrides its clipmap scale to 0.32, so that scene override must not be silently treated as a universal planetary constant.
- Regression coverage compares elevation, biome index, temperature and moisture against the baseline sampler across cardinal/polar and 48 deterministic quasi-uniform spherical directions. It also checks zero-surface and inside/outside signs, invalid inputs, default/fallback configuration and generation-version-1 compatibility.

The adapter is still read-only. It does not yet implement edit operations, edit persistence, a sparse operation hierarchy, adaptive surface extraction, independent collision generation, or a no-triangle renderer. The existing triangle terrain remains the active visual/collision implementation. The new field is a parallel reference API only until parity and migration gates are met.

### Validation checkpoint

On commit `b123c41`, the Art Pipeline Validation, Seedrift Build and Release, and Seedrift Terrain Grounding and Visual Tests workflows all passed. The expanded 2026-12-12 regression additions were committed afterward; their own CI run is the required validation gate before treating this expanded coverage as passed.


## 2026-12-12 implementation checkpoint — deterministic edit journal

The next prototype layer is now represented by `scripts/world/terrain_edit_journal.gd`. It is a canonical operation ledger, not a terrain renderer or a claim that topology-changing edits are already solved.

- Records carry a caller-supplied stable ID, operation kind, local-space center, bounded support radius, strength, falloff exponent, monotonic sequence and active flag.
- IDs cannot be reused within a journal. Deactivation retains the original record and sequence, so undo does not recycle identity or silently rewrite history.
- The journal revision increments for each accepted append or actual active-state transition. Repeating the same state transition is rejected as a no-op.
- Local candidate queries use conservative support-sphere overlap and preserve canonical sequence order. This is intentionally a flat scan at the current 10,000-record ceiling; a BVH is deferred until profiling proves it necessary.
- The first evaluator applies only bounded radial DISPLACE contributions, in append/sequence order. CARVE, FILL, FLATTEN, FRACTURE and MATERIAL_OVERRIDE can be retained as typed records but are not yet interpreted as geometry. In particular, carve/fill are not approximated with invalid min/max operations on the current radial residual, which is not a Euclidean SDF.
- Schema version 1 snapshots store compact scalar/vector data, sequence, active state, revision and next sequence. Restore validates into a temporary journal and swaps state only after the complete snapshot passes validation.
- Regression coverage exercises identity uniqueness, invalid/non-finite input rejection, overlap composition, falloff, candidate filtering, inactive records, topology-kind isolation, snapshot round-trip and transactional rejection of an unknown schema.

This milestone does **not** yet add edit persistence to the game's SaveManager, undo history UI, spatial hierarchy, region/chunk ownership, field-to-mesh extraction, collision updates, or gameplay terrain mutation. The journal is currently an isolated deterministic data structure; the existing terrain renderer and collision remain unchanged. The next gate is to validate journal replay and edit composition against a field adapter without allowing unimplemented operation kinds to affect the surface.


### Field integration follow-up — 2026-12-12

The read-only field adapter now exposes `evaluate_with_journal(position, journal)`. It evaluates the unchanged procedural baseline, applies the supported displacement sum to the sampled surface radius, subtracts that displacement from the radial residual, and stamps the result with the journal revision. Regression checks verify the expected sign and magnitude at an edit center and confirm the revision stamp.

Only DISPLACE currently changes the field. Other operation kinds remain retained-but-inert; there is still no renderer/collision publication, SaveManager integration, edit streaming, or topology-changing carve/fill behavior. The old clipmap and cube-sphere mesh paths remain authoritative for gameplay presentation and collision.


### Journal restore hardening — 2026-12-12

Version-1 journal restore now requires the complete typed record shape, numeric finite-compatible vector/scalar inputs, boolean active flags, and contiguous append-order sequence numbers. It rejects malformed JSON-shaped values rather than relying on permissive casts. All records are validated in a temporary journal before the live journal is replaced, and regression tests confirm malformed flags, coordinates, sequence numbers and unknown schemas leave the current revision unchanged.


### World ownership and save integration — 2026-12-12

The journal is now owned by the active `SeedriftPlanetaryWorld` as a single canonical `terrain_edit_journal` instance. This is data ownership only: the clipmap/cube-sphere renderer and gameplay collision are not yet consuming journal changes.

The existing SaveManager world snapshot now includes the journal's versioned snapshot under `terrain_edits`. Save preflight validates it by restoring into a temporary journal before any live world state is mutated. Loading restores it transactionally into the world's existing journal; older saves without the optional field reset the journal to an empty schema-1 state. Because the field is additive and older saves remain readable, the outer save schema version is unchanged. Backup recovery uses the same validation/restore path as primary saves.

Automated coverage now checks journal inclusion in the world snapshot, rejection of malformed sequence data without mutating live state, and recovery of the original active edit and displacement from the valid backup after the primary save is corrupted. This is persistence of edit records only; it does not yet persist generated mesh/collision caches, region extraction state, or visual terrain mutations.


### Persistence interoperability correction — 2026-12-12

Godot's JSON decoding can surface integral JSON number tokens as floating-point Variants. The journal restore validator therefore accepts integer Variants or finite, exactly integral floating-point values within the IEEE-754 safe-integer range for schema, revision, sequence and operation-kind fields. Fractional, non-finite and out-of-range counters remain rejected. This preserves strict deterministic ordering while allowing a save → JSON → load round trip.


### Bounded candidate acceleration — 2026-12-12

The edit journal now maintains a derived 3D uniform-cell index (8 world units per cell) for conservative support-sphere AABB coverage. It is an acceleration structure only; canonical edit records and their sequence order remain in the journal.

- Ordinary local queries visit intersecting cells, merge candidate indices without duplicates, sort by append sequence, and perform an exact support-sphere test before returning records.
- Edits whose support bounds would occupy more than 64 cells use a small overflow list instead of exploding index memory. Extreme finite centers also use that path.
- Queries wider than eight cells in radius or outside the safe cell-coordinate range fall back to the deterministic linear scan rather than iterating an unbounded grid.
- Displacement evaluation now uses the local candidate query, so a point sample no longer scans every ordinary edit record.
- Restore rebuilds the derived buckets from canonical records; the index is not serialized and cannot become stale independently of the journal.
- Tests cover cell-boundary overlap, large-radius overflow, broad-query fallback, indexed displacement, stable candidate order, inactive filtering, and index reconstruction after save/restore.

This is not yet a BVH, loose octree, or region-streaming partition. The 8-unit cell size and 64-cell overflow threshold are provisional engineering defaults, not measured optimums. The next performance gate should benchmark edit counts and query distributions on low-end CPUs before changing these limits or adding a deeper hierarchy.

## 2026-12-12 continuation — spatial-index correctness gate

The terrain edit journal's uniform-cell accelerator now has a deterministic reference-parity regression in `tests/automated_test_runner.gd`.

- Seed: `0x5EED71`.
- Fixture: 160 bounded displacement records with varied centers, radii, strengths, falloff exponents, and regularly deactivated records.
- Queries: 96 deterministic positions and query radii.
- Oracle: the journal's canonical linear candidate scan.
- Assertions: exact candidate count and stable edit-sequence identity order for every query.

This is a correctness gate, not a performance benchmark. It establishes that the accelerator preserves the reference result for the sampled distribution; it does not establish a speedup, worst-case bound, or low-end memory advantage. The existing overflow bucket and broad-query fallback remain part of the tested implementation.

### Validation record

The PR-head commit `f2f2cebe5eed2f78dd970e067bdc08a0062a01ab` passed:

- Full playable-slice regression, including the new terrain-journal parity test.
- Organism genome/inheritance and life-history regressions.
- Finite resource/pollination and regional fungal ecology regressions.
- Terrain grounding regression.
- Rendered Godot Compatibility review.
- Art pipeline validation.
- Linux export/build.

The Linux release-publication step was skipped because this is a pull-request build, not a main-branch release. No release was published.

### Next gates

1. Add a benchmark harness that reports indexed versus linear query time at 100, 1,000, and 10,000 records, including broad queries and overflow-heavy distributions. Record runtime and hardware; do not turn a single hosted-runner timing into a low-end-PC claim.
2. Track index cell count, total record-to-cell references, overflow count, and estimated allocation size. This is necessary because the cell index duplicates references across occupied cells.
3. Validate deterministic results across save/restore and region load order.
4. Only then select a hierarchical alternative if measured query or memory behavior justifies it.
5. Keep `CARVE` inert until the field's boolean sign/topology contract is separately tested. The current radial residual is not a Euclidean SDF, so smooth-min/smooth-max blend widths must not be interpreted as world-space distances without a calibrated metric.

The existing terrain mesh renderer and collision path remain unchanged. No topology-changing edit, adaptive extractor, or independent collision implementation is claimed by this checkpoint.

## 2026-12-12 continuation — spatial-index diagnostics and benchmark harness

The journal now exposes `get_spatial_index_stats()` with logical structural counters: canonical record count, active record count, occupied cell count, total record-to-cell references, overflow record count, configured cell size and per-edit cell cap. It deliberately does not invent a byte-accurate memory estimate: Godot container and allocator overhead varies by engine build and platform.

The automated runner now benchmarks deterministic fixtures at 100, 1,000 and 10,000 records, with 96 local point queries per size. It reports indexed and canonical-linear elapsed time, average microseconds per query, candidate-count parity and index structural counters in the test report/log.

**Interpretation limits:**
- Timings are informational and are not CI pass/fail thresholds.
- Hosted CI measurements are not evidence of low-end-PC performance.
- The benchmark currently measures candidate query cost, not displacement evaluation, world-frame cost, save/restore time, or end-to-end terrain extraction.
- Candidate-count parity is checked for each deterministic fixture. The separate seeded regression continues to compare exact ordered candidate identities.
- Logical cell/reference counts are suitable for comparing index amplification; they are not allocator-accurate memory usage.

Next, capture the benchmark output from the PR's Godot 4.7.2 workflow, compare index amplification across edit counts, and add save/restore plus region-order determinism tests. Do not choose a BVH/loose octree or retune cell dimensions from hosted timing alone.


## 2026-12-12 — restore-time spatial-index parity gate

The deterministic terrain journal restore test now checks more than snapshot dictionary equality. After restoring a versioned journal, it compares ordered candidate identities and evaluated displacement at five probes: a cell boundary, an overflow-record center, a distant indexed record, an empty region, and the origin. This exercises reconstruction of the derived uniform-cell index from canonical records without persisting implementation-specific buckets.

This is a correctness gate, not a region-streaming or low-end performance result. The current world owns one canonical journal and exposes a monotonically increasing journal revision; region-local revision stamps, cache invalidation, and load-order-independent region activation are not yet implemented or claimed. Before adding those systems, identify the actual terrain region lifecycle and its cache ownership in the current runtime. Any future region cache key must include both the relevant region identity and the source journal revision, and stale asynchronous results must be rejected before publication.

The test intentionally compares candidate order as well as membership because edit composition is sequence-sensitive. It also compares the resulting displacement values, so an index rebuild that returns the same count but a different edit subset/order cannot pass silently.
