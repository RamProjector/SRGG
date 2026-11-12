# 38. Seedrift Runtime Codebase Mapping: What Exists, What Is Dormant, and What to Build Next

**Status:** Source-inspection report and implementation triage. This document does not claim runtime validation or add runtime code.  
**Inspected ref:** `main` (source files fetched directly from GitHub on 2026-11-12); documentation branch: `docs/seedrift-research-encyclopedia`.  
**Engine baseline:** Godot 4.3, Compatibility renderer.

## 1. Executive finding

The modder-inspired techniques in document 37 are relevant, but the current codebase is not yet an integrated streaming-and-ecosystem architecture. It has three different terrain representations with different responsibilities, a player-following clipmap that performs synchronous mesh construction in small frame slices, and ecosystem/weather scripts that are not wired into the inspected playable scene or autoload configuration.

The safest conclusion is **do not add a second general-purpose chunk scheduler or a new ECS/region framework yet**. First reconcile the existing terrain paths, make the currently dormant systems' status explicit, and instrument the actual active path. The immediate engineering opportunities are:

1. Preserve the existing clipmap lifecycle that the master plan records as the measured-good baseline; do not replace it with an unbenchmarked worker system.
2. Add a real elapsed-time budget and stale-result/version checks only after current mesh-build timings show that the per-ring frame slice is insufficient.
3. Keep the cube-sphere map, playable clipmap, and longitude/latitude streamer as distinct representations until their actual usage and overlap are documented.
4. Make seam-aware distance semantics consistent before enabling the ecosystem director. Its despawn path uses Euclidean distance while beacon-tier calculations use wrapped distance; the current default 55 m despawn threshold is larger than the maximum horizontal wrapped separation in the current 34 m-wide cyclic domain, so the mismatch is a latent configuration/scale hazard rather than a demonstrated current-default despawn failure.
5. Reconcile claims in `PERFORMANCE_AND_EFFICIENCY.md` and `IMPLEMENTATION_STATUS.md` against the scene and autoload wiring before treating those claims as implemented features.

This is a source-level architecture audit. The latest GitHub Actions artifact was not downloaded in this inspection, and no Godot executable was available here. The historical audit figures quoted below are records already present in `docs/SEEDRIFT_MASTER_PLAN.md`, not a newly run benchmark.

## 2. Active project wiring

### 2.1 Project configuration

Inspected `project.godot`:

- Godot feature declaration is 4.3 with `GL Compatibility`.
- Rendering method is `gl_compatibility` for desktop and mobile.
- Autoloads are `InputRouter`, `GameState`, `EventBus`, and `SaveManager`.
- `Ecosystem` and `WeatherController` are not listed as autoloads in this file.

### 2.2 Playable scene

Inspected `scenes/main/main.tscn`:

- The active terrain node is `PlayableTerrain`, using `scripts/world/planetary_clipmap.gd`.
- The scene also wires `SeedriftPlanetaryWorld`, `EnvironmentProps`, player, HUD, and the starter creature/interaction resources.
- The scene does not contain a node named `Ecosystem` or `WeatherController`.
- The HUD constructs `SeedriftCubeSphereTerrain` for the map viewport and calls `stream_at(direction)` as the map focus changes.

Therefore, the playable scene's verified terrain path is the clipmap; the cube-sphere is used by the map presentation. The separate terrain streamer is not referenced by the inspected main scene.

### 2.3 Source wiring matrix

| System | Source of truth | Current observed role | Status from inspected wiring |
|---|---|---|---|
| Planetary data | `scripts/world/planet_sampler.gd` | Seeded climate, elevation, ocean, cave and biome samples | Active dependency of terrain/world systems |
| World coordinates | `scripts/world/planetary_world.gd` | Cyclic X/Z wrapping, wrapped distance, map coordinate conversion | Active in main scene |
| Playable terrain | `scripts/world/planetary_clipmap.gd` | Three concentric local mesh rings and persistent collision proxy | Active in main scene |
| Globe/map terrain | `scripts/world/cube_sphere_terrain.gd` | Six-face quadtree mesh for the HUD map | Instantiated by HUD |
| Alternate terrain streamer | `scripts/world/planet_terrain_streamer.gd` | Longitude/latitude chunks or optional planar playable chunks | Not referenced by inspected main scene |
| Ecosystem director | `scripts/systems/ecosystem.gd` | Spawn/despawn, tier selection, creature construction | Script exists; not in inspected autoloads or main scene |
| Weather | `scripts/systems/weather_controller.gd` | Weighted weather transitions and modifiers | Script exists; not in inspected autoloads or main scene |
| Session progression | `scripts/core/game_state.gd` | Discovery, map coverage, biome and expedition progression | Active autoload |
| Integration audit | `tests/automated_test_runner.gd` | Main-scene, gameplay, clipmap, wrap and timing assertions | Manual audit entry point |

**Interpretation:** A script existing in the repository is not evidence that its `_process` or `_physics_process` is running. The current main-scene and autoload wiring must be the basis for feature claims.

## 3. Terrain paths in detail

### 3.1 PlanetSampler — shared deterministic sampling

`planet_sampler.gd` creates four `FastNoiseLite` fields (continental, detail, climate and moisture). Each `sample(longitude, latitude)` converts the coordinates to a unit-sphere direction, evaluates all four 3D noise fields, derives elevation/ocean/cave/climate/moisture/erosion values, scores twelve biome candidates, sorts the scores, and returns the best and second-best blend.

**Good foundation**
- The 3D direction sampling avoids treating longitude as a simple unwrapped 2D noise axis.
- Terrain and biome outputs share a single seeded source.
- It returns useful reduced signals rather than creating cells or material particles as Nodes.

**Cost and correctness questions**
- Each call performs four noise evaluations plus biome-score construction and sorting. A mesh generator that calls it once per vertex multiplies that cost by the number of generated vertices.
- A dictionary and sorted key array are built for each sample. This is not necessarily a problem at current mesh sizes, but it is a measurable candidate before introducing caching.
- The `biome_blend` currently blends the winning biome toward the next-best index in score order, while consumers often blend toward `(biome_index + 1) % BIOME_COLORS.size()`. That means the returned second-best candidate is not necessarily the color neighbor chosen by the renderer. This is a semantic mismatch worth a targeted test and later correction, not a reason to rewrite the sampler immediately.
- The sampler should be tested for determinism, pole behavior, longitude seam continuity, and finite/range-bounded outputs.

**Modder transfer:** Lithium-style caching is relevant, but cache by canonical sampler inputs or stable spatial sample keys, include the planet seed and generator version, and bound memory. Do not add an unbounded dictionary keyed by raw floating-point coordinates.

### 3.2 PlanetaryClipmap — active local terrain

`planetary_clipmap.gd` defines three rings:

| Ring | Inner radius | Outer radius | Grid cells per side | Collision flag in definition |
|---|---:|---:|---:|---|
| Inner | 0 | 8 | 16 | true |
| Middle | 8 | 16 | 14 | false |
| Outer | 16 | 25 | 12 | false |

The current implementation builds a complete grid for each ring and omits triangles whose cell centers fall outside that ring's radial band. With the current definitions, the mesh buffers contain 683 grid vertices in total (289 + 225 + 169); the radial tests retain 392 cells / 784 triangles across the three rings. These are source-derived geometry counts, not timing measurements.

Rebuild behavior:
- Player focus is snapped to `cell_size`.
- A rebuild is requested after a meaningful 4.5 m snapped-focus displacement and cooldown.
- A pending rebuild creates one ring replacement per `_process` call.
- The old ring is hidden and queued for deletion after the replacement is attached.
- The persistent collision proxy is moved independently of visual ring replacement.
- Diagnostic counters record rebuild requests, ring builds, queued frees, and ring-build duration.

**Important limitation:** one ring per frame is *frame-sliced*, not a true millisecond budget. `_build_ring_mesh` still runs synchronously on the main thread for the entire ring. There is no worker queue, cancellation token, region generation ID, or measured time-budget loop in this script. A single ring can still exceed the frame budget on slower hardware.

The collision proxy is a persistent box-shaped floor, not a triangle-matched collision mesh generated from the visible terrain. The integration test verifies the stable `Collision/CollisionShape3D` path, not that collision conforms to every sampled elevation. Preserve this distinction when describing the current collision model.

**Modder transfer:** Sodium's build/commit separation is a possible future direction, but the existing replacement order and persistent collision proxy are stability-sensitive. First profile the current `last_ring_build_ms`, `max_ring_build_ms`, physics p95/p99 and warning counts. Only then consider moving pure vertex/index/sample preparation to workers. Keep scene-tree mutation, node attachment, collision publication and resource ownership on a verified safe path.

### 3.3 CubeSphereTerrain — map-only quadtree path

`cube_sphere_terrain.gd` starts from six cube faces and recursively splits tiles according to their direction's dot product with the map focus. Defaults are `max_level = 2` and `tile_resolution = 8`. Each newly required tile is synchronously built and attached; tiles no longer required are queued for deletion.

The HUD instantiates this class and updates it as the map focus changes. It is therefore a real runtime path, but it is not the playable surface clipmap.

**Risks to measure**
- A focus change can create several tiles in one call; there is no build queue or per-frame publication budget.
- Each tile performs sampler calls per vertex.
- Quadtree edge-neighbor level differences and cracks should be tested, especially across cube-face boundaries.
- Repeated focus changes can create and retire tiles; verify resource lifetime and memory plateau.

**Modder transfer:** Distant Horizons-style representation reduction applies to the globe view, but keep its tile hierarchy independent from the playable clipmap. Add neighbor-level constraints and crack tests before increasing `max_level`.

### 3.4 PlanetTerrainStreamer — alternate path, not active in main scene

`planet_terrain_streamer.gd` supports two modes:
- Longitude/latitude chunks around a focus, with longitude wrapping and latitude clamping.
- A planar playable-surface mode that creates a square neighborhood of chunks and can optionally attach concave collision.

The inspected main scene does not instantiate this script. Do not optimize it as if it were the live player terrain path, and do not activate it as a replacement without a parity test against the clipmap's world sampling, coordinate rules, spawn safety, collision, and save identity.

It currently creates required chunks synchronously inside the stream call. It has no bounded worker queue, upload budget, or stale-result rejection.

## 4. Ecosystem and weather: dormant wiring plus concrete seam risk

### 4.1 Ecosystem director

`scripts/systems/ecosystem.gd` exists and implements:
- A default 14-creature population cap.
- A six-second spawn interval.
- Random creature type selection.
- Procedural creation of CharacterBody3D creatures, visuals and scan targets.
- Tier calculation from nearest beacon distance.
- A despawn pass over all spawned creatures every process frame.

However, `Ecosystem` is not in the inspected `project.godot` autoload list and no `Ecosystem` node appears in `scenes/main/main.tscn`. This means the inspected playable scene does not currently run this director.

**Concrete semantic inconsistency if/when activated:** `distance_to_nearest_beacon()` uses the world's `wrapped_distance()`, while `_despawn_far()` uses ordinary Euclidean distance. This is incorrect for a cyclic world in principle. However, with the inspected defaults (world half-extent 18 m, wrap margin 1 m, despawn threshold 55 m), the maximum horizontal wrapped separation is about 24.0 m, so the mismatch alone cannot trigger despawn at the current default threshold for ground-level creatures. It becomes observable if the despawn threshold is lowered or the world scale changes. The follow-up fix routes both paths through one distance helper and adds a regression script for near-seam retention and genuinely distant removal in [PR #87](https://github.com/RamProjector/SRGG/pull/87); Godot 4.3 execution is still pending, so the fix is not yet runtime-verified.

Other follow-up issues:
- `_spawn_position()` uses the global random stream, so spawn results depend on unrelated random calls and load order.
- Creature IDs are derived from current array size; after despawns, IDs can be reused.
- Spawn positions are random offsets, not validated against terrain elevation, water depth, habitat suitability or occupied positions.
- The director scans its full active-creature list each frame for despawn; with the current cap of 14 this is bounded and should not be over-engineered. If the cap grows, schedule distance checks at a lower frequency and/or use region buckets.
- Full Node/physics actors are suitable only for nearby, interactive creatures; distant ecology should remain data records or cohort summaries.

### 4.2 Weather and day/night claims

`weather_controller.gd` exists, but `WeatherController` is not an inspected autoload and no corresponding main-scene node was found. Other scripts query `/root/WeatherController`, so those queries currently fall back when the node is absent.

The inspected `game_state.gd` does not define `is_night()` or a time-of-day clock. The ecosystem director calls `GameState.is_night()` only if present, then returns false. Thus the inspected code does not establish a functioning day/night gating system. This also conflicts with claims in `IMPLEMENTATION_STATUS.md` that a 240-second cycle drives nocturnal spawns and hazards.

Before enabling these systems, reconcile Kharon's sunless-rogue-planet canon: do not use an ordinary solar day/night cycle. A four-minute pulse may be a distinct environmental event, but it must not be silently reinterpreted as sunlight or a solar day.

## 5. Documentation-to-source discrepancies

The following items need reconciliation before the project documentation is treated as a reliable implementation inventory:

| Document claim | Source inspection | Required correction |
|---|---|---|
| `IMPLEMENTATION_STATUS.md` describes an active Ecosystem autoload and nocturnal/day-night behavior | No Ecosystem/WeatherController autoload or main-scene node; GameState has no `is_night()` | Mark these as dormant/unwired or implement only after canon and test approval |
| `IMPLEMENTATION_STATUS.md` says the loop is a complete end-to-end experience and lists features not demonstrated by the inspected scene | The master plan itself describes a stability-focused vertical slice and the scene is a bounded starter field | Separate playable and tested features from scripts/design intent |
| `PERFORMANCE_AND_EFFICIENCY.md` describes `SeedriftVfxManager`, `SeedriftLodManager`, and `SeedriftPerformanceDirector` | These systems were not found in the inspected main scene or autoload configuration; expected `scripts/systems/*_manager.gd` paths did not resolve | Verify actual file locations and scene wiring; otherwise label as planned, not applied |
| Terrain streaming is described broadly as one system | Main scene uses clipmap; HUD uses cube-sphere; longitude/latitude streamer is not wired into main scene | Name the representation and runtime owner in every performance claim |
| Clipmap collision is described as inner-ring collision | Runtime creates a persistent box collision proxy; audit checks path existence, not terrain-conforming mesh collision | Document it as a persistent flat proxy unless a separate test proves conformity |

The master implementation plan also records historical audit results and explicitly requires downloading the newest artifact before selecting a runtime change. Those historical results are not a substitute for checking the latest run.

## 6. Modder techniques mapped to the actual code

| Technique from doc 37 | Fit to current code | Decision |
|---|---|---|
| Sodium: worker-side build + bounded main-thread upload | Clipmap and cube-sphere mesh creation are synchronous; clipmap already slices one ring per frame | **P1 after profiling.** First split pure data generation from publication in a prototype; verify Godot thread-safety and stale-result handling |
| Distant Horizons: far-field LOD | Cube-sphere already has a small quadtree; environment props currently generate a bounded starter field | **P2.** Improve map tile neighbor LOD and add visual-distance tiers only when current scene needs them |
| OpenMW: paging/preload and merge heuristics | Clipmap rebuilds on movement threshold; no evidence yet of region paging for ecology | **P2.** Use spatial buckets for future persistent regions, not another terrain streamer |
| Lithium: cache stable derived data | PlanetSampler recomputes four noise fields and sorts biome scores per sample | **P1 candidate.** Benchmark a bounded cache keyed by quantized canonical sample coordinates + seed/version against direct sampling |
| Folia: region ownership | No region-owned simulation state exists in the inspected active scene; ecosystem director is dormant | **P3.** Introduce only with actual multi-region simulation and deterministic transfer tests |
| Factorio: event-driven updates | GameState/HUD already use signals; clipmap follow still polls player position | **P2.** Retain signal-driven UI; avoid converting simple movement polling until profiling justifies it |
| Cohort/far-field simulation | Current ecosystem script is capped at 14 actors and not wired | **P3.** Do not build large-population simulation before active population requirements exist |

## 7. Proposed measured implementation order

### P0 — source-of-truth and correctness
1. Reconcile `IMPLEMENTATION_STATUS.md` and `PERFORMANCE_AND_EFFICIENCY.md` against actual project wiring.
2. Add an integration test for wrapped creature despawn distance before enabling `Ecosystem`.
3. Test sampler seam continuity and ensure the renderer's biome color blend uses the actual second-best biome, or deliberately change the sampler contract.
4. Confirm whether the separate terrain streamer is obsolete, a map/legacy experiment, or a future path; do not delete it without checking references and tests.

### P1 — profile the active hot path
1. Record per-ring build p50/p95/p99/max, not just lifetime maximum.
2. Record sampler call count, vertices generated, mesh bytes, rebuild frequency, queued-free count, and time from request to final ring publication.
3. Correlate with physics worst sample and `mesh_get_surface_count` warnings.
4. Compare baseline with a bounded sample cache in an isolated branch; require identical sample output within explicit tolerances and lower measured cost.
5. If a ring still exceeds the frame envelope, prototype worker-side immutable vertex/index generation with a bounded queue, generation IDs and main-thread commit. Never mutate SceneTree from worker threads.

### P2 — rendering and streaming quality
1. Add cube-sphere neighbor LOD constraints and cross-face crack tests.
2. Add a map tile build queue only if focus changes produce measured spikes.
3. Add view-distance representation tiers for props/fauna only after GPU and draw-call profiling.
4. Keep Compatibility renderer fallback behavior and compare visual output at each tier.

### P3 — world-scale simulation
1. Define stable region/cell IDs from the canonical planetary coordinate system.
2. Use deterministic independent random streams per region and feature.
3. Keep nearby interactive actors as Nodes; represent distant populations as cohorts/fields.
4. Add region ownership and transfer records only when actual parallel simulation is required.
5. Validate population, biomass, resource and energy conservation across fidelity promotion/demotion.

## 8. Required tests before accepting implementation

- **Sampler:** deterministic repeat; same result across load order; longitude wrap; pole bounds; finite values; biome blend points to the intended second-best biome.
- **Clipmap:** no missing inner ring; no stale focus publication; no player fall-through during replacement; collision proxy alignment; ring geometry continuity; rebuild request coalescing; no resource leak after repeated wraps.
- **Cube-sphere:** all six faces; cross-face edge continuity; neighbor LOD difference bounded; no cracks or missing tiles during rapid focus movement.
- **Ecosystem:** wrapped despawn; stable non-reused IDs; deterministic region spawn; safe terrain placement; cap enforcement; no spawn inside protected player zone.
- **Wiring:** explicit tests that any claimed autoload is present and any claimed runtime system is instantiated.
- **Performance:** release build, fixed seed, fixed camera route, warm-up, p50/p95/p99/max CPU and GPU times, memory plateau, and warning counts. Run on at least one integrated-GPU machine before claiming low-spec support.

## 9. Source files inspected

- `project.godot`
- `AGENTS.md`
- `README.md`
- `IMPLEMENTATION_STATUS.md`
- `PERFORMANCE_AND_EFFICIENCY.md`
- `docs/SEEDRIFT_MASTER_PLAN.md`
- `scenes/main/main.tscn`
- `scripts/world/planet_sampler.gd`
- `scripts/world/planetary_world.gd`
- `scripts/world/planetary_clipmap.gd`
- `scripts/world/cube_sphere_terrain.gd`
- `scripts/world/planet_terrain_streamer.gd`
- `scripts/systems/ecosystem.gd`
- `scripts/systems/weather_controller.gd`
- `scripts/core/game_state.gd`
- `scripts/ui/hud.gd`
- `scripts/world/environment_prop_field.gd`
- `tests/automated_test_runner.gd`

## 10. Evidence boundary

This report is based on fetched source text at `main`, not a local checkout or Godot runtime session. It does not claim that every repository file was inspected, that the newest Actions artifact was reviewed, or that any performance result was reproduced. The geometry counts are calculated from the checked-in ring definitions. The historical 8 ms physics target and prior audit measurements remain historical project records until a current release-build benchmark confirms them.
