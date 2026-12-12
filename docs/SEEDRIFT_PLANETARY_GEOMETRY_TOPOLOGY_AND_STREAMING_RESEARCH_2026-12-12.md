# Seedrift Planetary Geometry, Topology and Streaming Research

**Date:** 2026-12-12  
**Status:** Research and architecture proposal; no production terrain replacement claimed  
**Repository scope:** Existing PR #97 only  
**Target:** Seamless spherical planet, desktop first, low-end capable

## 1. Research objective

Define a planetary surface architecture that supports:
- continuous spherical coverage without latitude-wrap or cube-face discontinuities;
- near-player detail and distant planetary visibility;
- stable terrain LOD without cracks, popping or unbounded patch generation;
- a single authoritative terrain definition for rendering, collision and edits;
- large-world coordinate precision;
- deterministic reconstruction and compact persistence;
- bounded CPU, RAM, GPU, I/O and build latency.

A planetary renderer is not merely a high-resolution sphere mesh. It is a coupled topology, coordinate, sampling, streaming, collision and persistence problem.

## 2. Existing Seedrift baseline and known gaps

The current playable scene uses the planar player-following planetary clipmap. It samples the existing deterministic planetary sampler and derives collision from generated ring meshes. The cube-sphere implementation is an isolated prototype, not the active playable terrain path.

The current cube-sphere prototype already has six face roots, normalized face directions, recursive subdivision and radial placement. Its source audit identifies missing 2:1 neighbor balancing, edge stitching/geomorphing, projected-error LOD, collision integration, relief-aware normals, cross-face adjacency tests and bounded asynchronous generation.

The current compatibility longitude/latitude mapping wraps both axes. Longitude wrapping is periodic; latitude is bounded by poles and must not wrap north to south. The existing rectangular gameplay wrap must not be mistaken for spherical topology.

These are explicit migration gates. No existing playable terrain path should be replaced merely because a prototype renders a sphere.

## 3. Research findings

### 3.1 Geometry clipmaps

NVIDIA's GPU Gems 2 chapter on geometry clipmaps describes nested regular grids centered around the viewer, incrementally shifted as the viewer moves. Fine levels cover smaller regions; coarser levels form rings around them. Transition bands morph geometry and texture detail to avoid cracks and temporal popping. The approach supports efficient updates, compression and runtime detail synthesis.

Reference:
- https://developer.nvidia.com/gpugems/gpugems2/part-i-geometric-complexity/chapter-2-terrain-rendering-using-gpu-based-geometry

Clipmaps are attractive for local terrain because they provide predictable topology and incremental updates. Their classic formulation is a 2D height-field grid, so a planetary implementation must address curvature, local tangent frames, patch boundaries, polar behavior and global coverage. A planar clipmap alone does not solve the planet's topology.

### 3.2 Planetary/ellipsoidal clipmaps

The 2023 paper *High-performance Ellipsoidal Clipmaps* describes an out-of-core planetary terrain method using optimized level selection, geographic-space block culling and modern geometry pipelines. Its abstract reports tens of millions of triangles at 1080p on mid-range graphics cards, but those results are specific to the paper's method and hardware and must not be treated as Seedrift performance predictions.

Reference:
- https://doi.org/10.1016/j.gmod.2023.101209
- https://www.sciencedirect.com/science/article/pii/S1524070323000395

Implication: planetary clipmap research is viable and should remain in the comparison set. The paper does not remove the need for Seedrift-specific edit authority, collision continuity, low-end fallback or deterministic streaming.

### 3.3 Cube-face planetary mapping and QSC

The Quadrilateralized Spherical Cube (QSC) projection maps a sphere or ellipsoid onto six cube faces. PROJ documents it as equal-area with limited angular distortion and explicitly notes its suitability for planetary-scale terrain and per-face quadtree organization.

Reference:
- https://proj.org/en/stable/operations/projections/qsc.html
- https://proj.org/en/stable/operations/projections/qsc.html#references

QSC is a strong mapping candidate for uniform-area planetary patch indexing. It does not itself solve mesh seams, neighbor traversal, LOD transitions, normals, collision or terrain edits. Those are separate engine contracts.

Other candidates include gnomonic cube mapping, other cube-sphere parameterizations, HEALPix-like indexing and icosphere hierarchies. Compare them on distortion, patch topology, neighbor lookup, subdivision, storage keys, and low-end math cost rather than choosing by familiarity.

### 3.4 Large-world precision

Godot's large-world-coordinate documentation explains that floating-point precision decreases as coordinate magnitude increases, causing visible jitter and physics errors. It gives practical ranges where single-precision coordinates become unsuitable for 3D scenes and discusses double-precision large-world coordinates.

References:
- https://docs.godotengine.org/en/stable/tutorials/physics/large_world_coordinates.html
- https://doc.babylonjs.com/features/featuresDeepDive/scene/large_world

Implication for Seedrift:
- authoritative planet/world positions use f64 or an equivalent high-precision representation;
- local patch coordinates use bounded local frames;
- camera-relative positions are converted to f32 for GPU rendering;
- physics/collision operate in stable local frames with explicit transforms;
- origin shifts update presentation and local physics transforms without changing canonical world identity or saved coordinates.

A floating origin is not a substitute for a canonical planetary coordinate system. It is a local numerical conditioning technique.

## 4. Candidate architecture comparison

### Candidate A — six-face cube-sphere quadtree

Each cube face owns a hierarchical patch tree. Patch keys are stable tuples of face, level and integer tile coordinates. Each patch maps its local coordinates to a normalized planetary direction and samples the authoritative surface.

Strengths:
- explicit global coverage;
- bounded six-face topology;
- hierarchical patch indexing and streaming;
- natural support for quadtree refinement;
- easy association of persistent regional data with stable patch keys.

Risks:
- face-edge and corner adjacency complexity;
- distortion depends on face mapping;
- LOD balancing and crack-free transitions are mandatory;
- patch normals and derivatives must remain continuous across faces;
- cube-face seams must also be handled by texture/material sampling.

### Candidate B — planetary clipmap / ellipsoidal clipmap

Nested levels follow the viewer across a curved planetary surface. The local region receives fine sampling while coarser rings cover larger areas.

Strengths:
- predictable grid topology;
- incremental updates as the player moves;
- regular geometry and cache-friendly data;
- potentially efficient CPU/GPU work distribution.

Risks:
- global topology and pole handling are more complex than a planar clipmap;
- local tangent frames rotate over the planet;
- curvature and horizon coverage must be represented;
- player movement and clipmap recentering must not introduce seams or collision discontinuities.

### Candidate C — icosphere hierarchy

An icosahedron is subdivided into triangular patches with hierarchical refinement.

Strengths:
- more uniform angular distribution than an unmodified cube projection;
- no single cube-face corner where three square faces meet;
- natural triangular spherical coverage.

Risks:
- triangular patch adjacency and LOD transitions;
- irregular vertex valence and indexing;
- crack-free refinement and neighbor balancing still required;
- may complicate regular-grid sampling and some cache layouts.

### Candidate D — hybrid global patches plus local clipmap

Use a global spherical patch hierarchy for planet coverage and regional identity. Around the player, maintain a bounded local high-detail clipmap or equivalent regular patch cache. Both query the same canonical surface and edit authority.

Potential strengths:
- global topology is handled by spherical patches;
- local high detail benefits from regular grids and incremental updates;
- far regions remain compact and sparsely resident;
- the renderer can choose different derived mesh products without changing world truth.

Risks:
- two derived geometry representations require strict seam and revision contracts;
- local clipmap transition to global patches must be tested at every orientation;
- collision and terrain edits must not diverge between representations;
- complexity may outweigh gains on low-end hardware.

**Current recommendation:** retain all four as candidates. The hybrid is promising but not selected. First build a small comparative prototype and benchmark equivalent camera paths, terrain fields and edit cases.

## 5. Canonical coordinate and topology contract

Do not use wrapped longitude/latitude as the only canonical world coordinate.

A suitable design should distinguish:
1. **World identity:** stable world ID, seed and generator/model versions.
2. **Canonical surface location:** normalized direction or a stable global spatial key.
3. **Patch address:** face/projection identifier, hierarchy level and integer tile coordinates.
4. **Local patch coordinates:** bounded coordinates within a patch.
5. **Local tangent frame:** a stable orthonormal basis for movement, collision and local physical calculations.
6. **Render coordinates:** camera-relative f32 values.

A canonical direction avoids pole ambiguity in longitude/latitude keys. A patch address is useful for streaming and persistence, but must map deterministically to the same canonical region under a versioned projection.

Topology tests must include:
- face edge and corner equivalence;
- reciprocal neighbor traversal;
- pole neighborhood coverage where applicable;
- no duplicate or missing surface regions;
- unit-direction normalization and round-trip error;
- projection distortion and area distribution;
- stable patch keys across process runs;
- finite-input and degenerate-frame rejection.

## 6. LOD and crack prevention contract

Use projected geometric error, not only distance or face-facing dot products.

Each patch should declare or derive a conservative geometric error bound. Refine when projected error exceeds a screen-space threshold; coarsen with hysteresis to prevent rapid toggling. Account for viewport size, field of view, camera orientation, terrain curvature and elevation variation.

Neighbor rules:
- maintain a maximum level difference such as 2:1 where required by the selected transition scheme;
- enforce balancing across cube-face boundaries and corners;
- use deterministic edge stitching, shared edge vertices, skirts only where acceptable, or geomorphing with a documented error bound;
- avoid relying on skirts to conceal major topological errors or collision gaps;
- ensure material/normal sampling is continuous at patch boundaries.

A transition is complete only when it passes rendered captures and numerical edge tests at all face orientations and LOD combinations.

## 7. Terrain authority, rendering and collision

The authoritative surface must be independent of render mesh topology.

The existing sampler is a deterministic procedural baseline, not an editable signed-distance field. If sparse implicit edits are introduced, define the field semantics and composition contract explicitly. Do not relabel arbitrary elevation as an SDF.

All derived products must reference the same source revision:
- visual mesh or clipmap;
- near-player collision proxy;
- material/biome surface data;
- navigation or traversal queries if added;
- local normals and tangent frames.

Collision may use lower resolution than rendering, but it must approximate the same authoritative surface within a declared tolerance. During rebuilds, keep the previous valid collision product until the replacement is ready. A render LOD change must not move the player's physical ground.

Terrain edits increment a source revision. Derived products carry world/generator/edit revision plus LOD/extraction settings. Stale asynchronous results are discarded. A failed build must not publish partial state.

## 8. Streaming and memory model

Use a bounded residency system rather than loading the planet as one mesh.

Prioritize:
1. player collision and immediate traversal region;
2. visible near-field render patches;
3. visible horizon and silhouette patches;
4. likely near-future movement regions;
5. background regions required for simulation or persistence, not necessarily rendering.

Each resident patch should have separately accounted products:
- authoritative compact source parameters and sparse edits;
- derived CPU geometry;
- GPU geometry/texture allocations;
- collision representation;
- temporary build buffers;
- cache metadata and generation revision.

Cache policy must be bounded and deterministic in behavior where it affects reproducibility. Eviction removes derived products, never authoritative world edits or named entity history. Rebuilding an evicted patch must reproduce the same surface within the declared numeric tolerance.

## 9. Large-world coordinate model

Use high precision for canonical world position and planetary transforms. Keep local computations numerically conditioned:
- planet-fixed frame for canonical surface identity;
- local tangent frame for nearby movement and local physics;
- region/patch frame for geometry and collision;
- camera-relative frame for GPU presentation.

Origin rebasing must be an atomic coordinate-frame update from the perspective of physics and presentation. It must not modify world-space persistent coordinates, random streams, entity IDs, or terrain edit locations.

Test long-distance travel, pole transitions, seam crossings, local collision, ray casts, attachment transforms, and save/load after many origin shifts.

## 10. Proposed comparative prototype

Before selecting a topology, implement a test harness that samples one deterministic synthetic planet with:
- smooth low-frequency terrain;
- sharp ridges and craters;
- high-frequency detail;
- ocean/land transitions;
- a few localized edit operations.

Prototype the same surface through:
- cube-sphere quadtree;
- planetary clipmap or ellipsoidal clipmap candidate;
- icosphere hierarchy;
- hybrid global patches plus local clipmap if the first three reveal a justified combination.

Measure:
- maximum and RMS surface-position error;
- normal error;
- patch-edge gap and overlap;
- screen-space geometric error;
- number of active patches and triangles;
- CPU selection/build time;
- peak temporary and resident RAM;
- GPU allocation and frame time;
- collision deviation and rebuild time;
- bytes of persistent authoritative data;
- rebuild determinism after cache eviction and reload.

Use identical camera paths, resolutions, viewport sizes and hardware. Include equatorial, polar, cube-edge, cube-corner, high-relief and edited-terrain scenes.

## 11. Acceptance gates

No candidate is selected until it:
- covers the entire sphere with no missing/duplicated regions;
- has stable edge/corner topology;
- passes seam and pole tests;
- maintains bounded LOD differences and crack-free transitions;
- computes valid displaced-surface normals;
- shares authority between visual and collision products;
- supports deterministic patch keys and cache rebuilds;
- has bounded asynchronous build queues and stale-result rejection;
- survives repeated origin shifts and long-distance travel;
- meets measured low-end CPU, RAM and frame budgets;
- preserves existing playable terrain until migration parity is proven.

## 12. Implementation sequence

1. Add renderer-independent canonical spherical coordinate types and topology tests to the Rust core only after the API is reviewed.
2. Define stable patch keys and face-neighbor tables independently of rendering.
3. Build pure CPU surface sampling and projection tests.
4. Implement one patch mesh extractor with edge test fixtures.
5. Add 2:1 balancing and one documented transition method.
6. Add a bounded asynchronous patch-build scheduler and revision cancellation.
7. Add local collision proxy generation from the same surface revision.
8. Prototype clipmap and hybrid alternatives only after the global topology harness is stable.
9. Benchmark and compare before selecting a production representation.
10. Integrate with the playable Godot terrain only after visual, collision, persistence and performance gates pass.

## 13. Current implementation boundary

This is research guidance. The Rust core currently has no planetary coordinate topology, patch hierarchy, terrain sampler, mesh extractor, collision system, streaming scheduler or renderer. Existing Godot terrain remains the playable reference. No candidate has passed the comparative benchmark and no production topology is selected.

## 14. Research conclusion

The durable architecture is likely to separate global planetary topology from local high-detail presentation. Cube-sphere/quadtree, planetary clipmaps and icosphere hierarchies each solve parts of the problem. A hybrid may be beneficial, but it also introduces additional transition and authority complexity.

The engine should select the least expensive topology that satisfies full-sphere coverage, seamless transitions, editable terrain authority, collision continuity, deterministic reconstruction and low-end budgets. Visual elegance or a successful isolated demo is not sufficient evidence.
