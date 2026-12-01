# Seedrift — Code Efficiency and Profiling Guide

## Efficiency objective

The project targets a stable 60 frames per second on a mid-range desktop in the vertical-slice scene. Efficiency work should preserve readability and deterministic gameplay. The project should not introduce an entity-component-system framework, broad pooling infrastructure, or speculative multithreading before profiling identifies a real bottleneck.

## Optimizations currently applied

| Area | Current approach | Benefit |
|---|---|---|
| Expedition raycast | Reuses one `PhysicsRayQueryParameters3D` and one exclusion array | Avoids per-frame query and array allocations |
| Expedition targeting | Emits `target_changed` only when the target changes | Prevents redundant HUD updates |
| Camera references | Caches first-person and third-person camera nodes | Avoids repeated `get_node()` calls in the physics loop |
| HUD | Uses target, progress, inventory, and splice signals | Removes the per-frame scene-tree search and repeated status calculation |
| HUD notifications | Uses a serial token instead of retaining stale timer messages | Prevents old timers from clearing newer notifications |
| Animation state | Reuses the latest snapshot and emits only when values change | Reduces dictionary creation and downstream animation updates |
| Grazer AI | Caches the player group reference and refreshes only if invalid | Avoids a tree-wide group search every physics tick |
| Clipmap rebuild | Rebuilds rings only after the focus moves several cells (inner 1, mid 3, outer 6) | Reduces mesh regeneration from every ~1.5 m to a few times per second |
| Lumen Moth | Uses `VisibleOnScreenNotifier3D` to skip physics when off-screen | Eliminates per-tick trig + look_at cost for off-screen creatures |
| Player wrap | Early-exits when the player is inside bounds | Skips wrap math on most frames |
| Time-of-day lighting | Caches the biome ambient color and lerps from the cache | Prevents ambient color from being double-applied every frame |
| Splice manager | `SAMPLE_TO_SPLICE` const map replaces 4 if-chains in `process_sample` | Simpler hot path for sample processing |
| Inventory | Rejects unknown item ids before any slot scanning | Avoids wasted slot iteration for invalid input |
| Scene ownership | Uses focused nodes and explicit references | Keeps systems inspectable and reduces hidden work |
| Terrain shading | Clipmap rings use the shared `terrain_biome` shader instead of per-ring `StandardMaterial3D` | One shader, consistent biome banding, distance detail fade, and a single global night-glow uniform |
| VFX | All effects spawn through the pooled `SeedriftVfxManager` with hard particle/overdraw caps | No per-spawn allocation; a burst can never blow the frame budget |
| LOD | `SeedriftLodManager` swaps prop/creature detail by distance with 2.5 m hysteresis | Cuts far-field draw cost without pop-in flicker |
| Adaptive quality | `SeedriftPerformanceDirector` steps quality tiers from measured frame time | Holds the frame budget on the lowest target hardware automatically |

## Runtime profiling workflow

Run the project from the editor and open **Debugger → Profiler**. Record a baseline before changing code. Profile at least thirty seconds of normal movement and another thirty seconds while looking directly at the grazer and HUD.

Press **F3** in-game to toggle the `SeedriftPerfProbe` overlay, which shows frame time, FPS, draw calls, active VFX particles, overdraw layers, LOD group count and the current adaptive quality tier without opening the editor.

Record the following values:

| Metric | Target for vertical slice |
|---|---:|
| Average frame time | Below 16.7 ms |
| Physics frame time | Below 8 ms |
| Script frame time | Below 4 ms during normal movement |
| Visible creature count | Capped for the slice |
| Per-frame allocations | No sustained allocation spike during idle movement |
| Save operation | No visible hitch longer than one frame in ordinary testing |
| VFX particles on screen | ≤ 500 mobile / ≤ 2000 desktop |
| VFX overdraw layers | ≤ 3 mobile / ≤ 6 desktop |

A frame time above 16.7 ms indicates that the scene is below 60 FPS. A sustained physics or script spike should be investigated before adding more creatures, transparent flora, fog, or dynamic lights.

## What to inspect first

When a frame is slow, check in this order:

1. **Rendering.** Disable transparent effects, shadows, and emissive materials one group at a time. This identifies overdraw and lighting costs.
2. **Physics.** Disable creature collision and interaction queries temporarily. This identifies excessive raycasts or collision pairs.
3. **Scripts.** Use the profiler to find functions with high self-time. Look for scene-tree searches, repeated string formatting, dictionary construction, and loops over large collections.
4. **Animation.** Disable `AnimationTree.active` on the two presentation nodes. If the cost falls substantially, inspect clip complexity and update frequency.
5. **AI.** Disable the grazer and compare. Scale visible creature count only after one creature is inexpensive and stable.

## Code rules for future systems

Use `@onready` references for stable scene-owned nodes. Do not call `get_tree().get_first_node_in_group()` in a high-frequency loop unless the reference can become invalid and the refresh is guarded.

Reuse query objects, arrays, and buffers in physics loops. A short-lived allocation is acceptable for a rare event, but it should not occur every frame for every actor.

Emit signals when state changes rather than emitting the same value every frame. UI should react to gameplay events and should not repeatedly search the scene tree for the same nodes.

Keep stable IDs as `StringName` values for event and content identifiers. Convert to display strings only at presentation boundaries.

Avoid building large dictionaries in per-frame code. If a snapshot must be sent, maintain a reusable snapshot or emit only the fields that changed.

Use distance tiers for future creatures. Near-field creatures may use full animation and perception. Mid-field creatures should update less often. Far-field creatures should contribute only to a region summary.

Do not optimize by removing gameplay clarity. A cached target must still update when the camera, player, target, or collision state changes. A deferred UI update must not hide a scan completion or inventory change.

## Before adding more content

Run the profiler with one grazer, then with the intended slice population. Add a second creature only after the baseline is recorded. Keep a small performance test scene with the worst expected combination of creatures, transparent flora, fog, lights, and collision bodies.

Every optimization should include a before-and-after measurement. Do not keep a complex optimization that does not improve the measured bottleneck or that makes the gameplay state harder to reason about.

## Art pipeline performance (shaders, VFX, LOD)

The art pipeline is documented in full in `docs/ART_PIPELINE.md`. The performance-relevant rules are:

- **Shaders.** Every custom shader in `res://shaders/` is mobile-safe: no texture fetches, no per-pixel loops, and any motion that can be computed per-vertex is computed in `vertex()`. Billboard effects do their billboarding in the vertex stage because the GL Compatibility backend does not support the `billboard` render mode. All shaders are registered in `SeedriftShaderLibrary` so gameplay code never hand-builds a material.
- **VFX.** All effects spawn through `SeedriftVfxManager`, which enforces per-tier particle and overdraw caps and drops low-priority effects instead of stalling the frame. Effects are pooled per id — no allocation at spawn time.
- **LOD.** `SeedriftLodManager` swaps detail by distance with hysteresis bands to prevent pop-in. LOD chains are validated against triangle budgets by `tools/validate_lod_chain.py` before merge.
- **Adaptive quality.** `SeedriftPerformanceDirector` measures frame time and steps the quality tier, which drives VFX density, LOD bias and terrain detail fade.

## Local command checks

Use the editor for visual profiling. Use the command line for parser and startup checks:

```bash
godot --headless --editor --path /path/to/seedrift-godot --quit
godot --path /path/to/seedrift-godot
```

Run the automated integration and budget suite with:

```bash
godot --headless --path /path/to/seedrift-godot --script res://tests/automated_test_runner.gd
```

Run the art-pipeline validator (shader compilation, uniform coverage, VFX budgets, LOD defaults) with:

```bash
godot --headless --path /path/to/seedrift-godot --script res://tools/validate_art_pipeline.gd
python3 tools/validate_lod_chain.py tools/lod_manifest.example.json
```

The suite measures Godot’s process-time monitors, not fixed-timestep wall-clock intervals. It is a regression guard for physics and frame budgets; use the editor Profiler for full rendering, memory, draw-call, and worst-case-world analysis. See `tests/README.md` for coverage and report handling.

The current sandbox does not include Godot, so the project still requires local runtime validation after each major optimization pass.


## Regional hydrology telemetry

The regional simulation metrics expose current combined soil/surface/groundwater stock as `hydrology_storage_total_mm` and the difference between receiver-side routed inflow and source-side routed outflow as `hydrology_net_routed_mm`. Use these alongside the separate storage and flux fields when profiling hydrology. They are diagnostic totals, not a conservation proof: a valid water-balance test still needs a fixed region domain, a recorded initial stock, explicit precipitation and evapotranspiration totals, exported runoff, and controlled handling of region creation and terrain-generation changes. Do not add `hydrology_routed_mm` and `hydrology_routed_in_mm` together as independent water fluxes.


The `hydrology_infiltration_mm` ledger includes both accepted rainfall infiltration and infiltration from existing surface-water storage. The latter is also available as the component `hydrology_surface_infiltration_mm`. When comparing ledger totals, treat the component as a breakdown of the total, not an additional independent input.


Live hydrology rejects non-finite/non-positive elapsed time and applies finite fallbacks/clamps to weather inputs, biomass, soil properties, and stored water before advancing fluxes. The guard does not cap valid elapsed time; simulation scheduling remains responsible for bounded work and time debt.


Dormant reactivation rollback can supply a validated original region key when restoring a claimed persistent identity. Normal storage still derives the region from current position; the override exists for claim rollback so a temporary spawn coordinate cannot shift regional ownership. Invalid overrides fail closed.


Fauna reactivation registration uses the persisted region key from the dormant record for regional metadata and genome-pool accounting. New actors without restoration records still derive their region from the spawn coordinate. This avoids extra global scans and keeps restoration ownership consistent with the existing region indexes.

Legacy dormant fauna records without an explicit region key derive regional ownership from their validated persisted position before registration. This applies both to records supplied by the reactivation query and records claimed internally during registration. The temporary nearby coordinate used to construct a reactivated scene node is not an ownership source; the restored position and regional metadata now share the same fallback basis.

Dormant grazer and predator snapshots now preserve their CharacterBody3D velocity as finite, length-bounded components. Reactivation restores that motion alongside position and behavior state; older records without velocity retain the engine's default zero velocity.

Lumen moth dormant snapshots now retain the nectar-search retry timer, bounded physiology catch-up accumulator, and carcass-deposit guard in addition to orbit, health, age, nectar, genome, and pollination state. This prevents reactivation from immediately repeating a nectar search or resetting a partially accumulated simulation interval, and preserves the one-time carcass accounting guard. Missing fields in older snapshots retain safe defaults.

Dormant fauna state continuity is extended beyond position and velocity. Grazers preserve their bounded simulation accumulator, forage retry/cooldown timers, vocalization cooldown, and one-time carcass guard; transient target-node references are deliberately cleared and reacquired after reactivation. Predators preserve their bounded simulation accumulator, last sampled player position (avoiding a false movement-speed spike on reactivation), and carcass guard alongside their existing combat, prey, scavenging, and growl timers. Older snapshots default missing fields safely.

Legacy Lumen Moth snapshots without an explicit `orbit_origin` now use the restored world position as their fallback orbit anchor. The ecosystem applies the saved position before restoring creature state, so an older moth no longer resumes circling the temporary nearby reactivation coordinate when no beacon anchor is available.

Legacy grazer and Rift Stalker snapshots that omit patrol/home/target coordinates now anchor those fields to the restored creature position. A missing predator last-known-player coordinate uses that same safe anchor. This prevents old dormant records from steering reactivated fauna toward the temporary construction coordinate or the world origin; explicit finite coordinates in newer snapshots remain authoritative.

Grazer dormancy snapshots also retain the last vocalized behavior state. Older records default that marker to the restored behavior state, preventing a reactivated grazer from emitting a duplicate alert/flee call solely because its transition marker was absent.

Resource-node regeneration now ignores non-finite or non-positive frame deltas, clamps regrowth countdowns at zero, and sanitizes exported charge, regrowth-duration, nectar-capacity, and nectar-regeneration settings at initialization. Nectar reserve is checked for finiteness before accumulation. This bounds malformed scene configuration and elapsed-time inputs without changing the sparse persistence format.
Resource-node restoration also rejects non-finite saved regrowth timers and nectar reserves before clamping them to the sanitized scene limits; malformed numeric values fall back to a safe timer or full nectar reserve rather than contaminating future simulation steps.

Legacy Rift Stalker snapshots without `player_last_position` now initialize the speed-sampling origin from the restored actor position. This avoids interpreting the first post-reactivation displacement from the default world origin as a real player-speed sample; newer snapshots with finite saved coordinates retain their sampling continuity.

Resource-node flora population registration is now idempotent and follows the node's depleted state. Because scene nodes enter the resource group and register their default active flora before save restoration runs, restoring a depleted sparse delta now unregisters that flora from its regional count; repeated restores do not double-decrement, and regrowth registers it exactly once.
Nectar collection rejects non-finite and non-positive requested amounts and clamps the stored reserve to its configured capacity before subtraction, preventing malformed callers from injecting NaN into the resource simulation.

Resource depletion and restoration now toggle collision shapes and collision polygons throughout the resource node's descendant subtree, not only direct children. This covers authored resource scenes that place harvest/scan collision beneath an intermediate `Area3D` or helper node, avoiding invisible but still-active nested colliders while depleted.

Moving resource nodes now synchronize their regional flora registration during the ecosystem's existing bounded resource-index refresh. A region crossing transfers the registered count from the previous region to the new one; depleted nodes update their stored region without becoming counted as living flora, so a later regrowth is credited to the current region. Non-finite transforms leave both the last valid spatial-index position and flora ownership unchanged. This avoids adding a per-resource every-frame region lookup.

Ecosystem metrics now expose resource spatial-index entries, resource cache records, and the regional flora population total alongside creature and dormant-identity counts. These are count-based diagnostics for detecting resource-index/cache divergence and tracking aggregate flora changes; they do not estimate memory usage or prove that active resource instances and regional ecological populations are one-to-one.

The ecosystem reads the flora total from the regional simulation's existing aggregate metrics snapshot rather than invoking a second full-region flora-count traversal. Resource-index counts remain local O(1) size reads; the regional metric aggregation is shared with the rest of the ecology telemetry.

Active fauna physics safety

Grazers and Rift Stalkers validate their runtime CharacterBody3D velocity at the start of each physics tick. Non-finite components reset to zero, and finite velocity is limited to 40 m/s before movement/collision integration. This mirrors the persisted-velocity restore bound and protects against malformed runtime forces without disabling distant actors, skipping floor contact, or treating visual/AI LOD as a physics residency system. The limit is a defensive envelope, not a movement-speed target; authored locomotion remains far below it.


Distant creature AI throttling does not suspend vertical body physics. Grazers and Rift Stalkers apply the body gravity vector on every physics tick, even when their AI accumulator has not reached its next decision step; downward velocity is cleared when grounded. Collision integration therefore continues without leaving airborne actors frozen between scheduled AI updates.


Rift Stalker detritus scavenging remains a stationary AI action while still completing `move_and_slide()` on that physics tick. This preserves gravity, floor contact, and collision resolution during the no-prey scavenging branch; AI/physiology throttling must not accidentally become a body-physics pause.


Predation-caused grazer deaths now use the same one-shot carcass-to-detritus pathway as starvation and senescence deaths. The carcass guard prevents duplicate biomass deposits if multiple damage or cleanup paths converge on the same actor.


Rift Stalker scavenging now limits requested detritus to the predator's remaining energy capacity before consuming the regional store. A zero conversion rate, full energy reserve, or invalid/nonpositive request consumes no detritus. This prevents biomass from disappearing when the predator cannot store the resulting energy; it does not claim a complete ecosystem mass/energy conservation model.

Regional surface-water phase changes are now represented as bounded transfers between liquid surface storage and a persistent surface-ice store. Sub-zero regional temperatures freeze available surface water; above-zero temperatures melt stored ice back into liquid water; a small cold-condition sublimation flux is recorded separately. Freeze/melt transfers are limited by both source stock and destination capacity, and the ice store participates in regional hydrology storage metrics and snapshot restoration. This is a coarse regional environmental model, not a local fluid solver, ocean-current simulation, or claim of full planetary water-cycle conservation.

The regional liquid interface now exposes a read-only water-state query plus bounded surface-water addition and consumption methods. Interactions consume only liquid water; ice remains unavailable until thawed. Precipitation arriving below freezing is accumulated as water-equivalent snow/ice instead of entering liquid runoff and infiltration, with separate snowfall and storage-overflow ledgers. Cold storm cooling can push the coldest regions below freezing; the temperature response remains a regional weather approximation. The model currently represents freshwater only and does not yet simulate brine, methane, lava, ocean currents, fluid pressure, local splash particles, or physical fluid forces.


The planetary world now exposes `get_liquid_state_at(position)` as the shared position-to-region freshwater query. It returns the regional liquid/ice/groundwater state plus the resolved contact material and explicit wet/frozen flags. `get_surface_material_at(position)` delegates to this contract, so the player controller's existing traction, footstep-splash, and landing-impact paths all consume the same regional phase decision. The returned millimetre values remain regional water-equivalent stores; they are not a geometric local water depth, and the contact classification must not be mistaken for a rendered lake or river.


Regional exposed-water presentation now has a bounded visual path. `RegionSimulation.get_surface_liquid_regions(64)` exposes only existing regions with at least 8 mm of surface liquid or ice, including their wrapped-region centre and cell width. The planetary clipmap refreshes at a bounded interval, samples a small 3×3 terrain neighbourhood to anchor each patch at a local low point, then samples radial shorelines so patch edges stop where the terrain rises above the approximate water level. It builds capped water/ice meshes using the existing water-pool shader and an ice material. Active drainage edges with exposed surface-water storage also produce terrain-following ribbon segments; seam-crossing edges are translated so the cyclic map remains visually joined. These are coarse drainage-flow hints, not measured discharge. Refreshes are interval-bounded and unchanged regional surface signatures reuse the existing meshes. Pool, ice, waterway and refresh counts are exposed through clipmap streaming metrics. This is a regional puddle/pool and drainage-ribbon presentation, not a complete river/lake shoreline solver, precise free-surface reconstruction, collision geometry, buoyancy, or local fluid simulation; the water-equivalent regional store controls approximate patch size and height.


Compact persistence keys (save schema 4)

The world save remains JSON for inspectability and backward compatibility, but repeated structural field names are now encoded with short, stable aliases before serialization. The alias table lives in SaveManager code rather than being repeated in every save file. This is dictionary-style key encoding: common schema keys such as region hydrology fields, ecological stores, world metadata, and organism state are written once per occurrence as compact two- or three-character keys. Dynamic identifiers (region coordinates, resource IDs, and species keys) are not intentionally assigned aliases. Repeated known biome IDs and surface-material IDs are also encoded with stable value codes; unknown values pass through unchanged so future content can still be loaded without silently mapping it to an unrelated definition.

The save envelope's top-level keys remain readable so the loader can identify the save version. On load, schema-4 nested keys are expanded before the existing validation and restoration paths run. Save schemas 1–3 continue to load through their existing uncompressed representation. Runtime systems continue to use descriptive dictionary keys; compact aliases are a persistence-boundary optimization and must never leak into gameplay code.

This first pass deliberately does not bit-pack arbitrary values or replace JSON with a custom binary format. JSON punctuation, numeric text, arrays, dynamic identifiers, and values still have their existing costs. The expected benefit is proportional to the frequency and original length of mapped keys, minus the short alias length. Actual file-size and load/save-time savings must be measured on representative world snapshots before expanding the alias table or introducing more complex encodings.

Future candidates, in order of safety:
- Stable compact IDs for high-reuse material, biome, species, behavior, fluid, and granular-profile definitions, with explicit registry versioning and unknown-ID fallback.
- Quantization/bit packing for bounded fields only where the gameplay precision budget is explicit (for example normalized traits or bounded visual parameters); keep authoritative simulation quantities at adequate precision.
- Delta encoding for sorted spatial coordinates and monotonically increasing identifiers where measured distributions justify it.
- Chunked regional save records so unchanged regions can be reused and loaded independently.
- Compression of the final serialized byte stream only after measuring CPU cost, memory peak, and actual on-disk reduction.

Do not use transient array indices as persistent IDs. IDs must remain stable across builds and content additions, and removed definitions must retain tombstones or explicit migration mappings. Never quantize values that participate in conservation, deterministic replay, collision, or save validation without a documented error bound and compatibility strategy. Keep runtime hot-path data in its convenient typed representation; decode compact save records once at the persistence boundary rather than repeatedly decoding during simulation.


## Regional granular sediment model

Granular matter is represented as a shared profile definition plus a bounded regional aggregate, not as one persistent object per grain. The physical material library now defines fine/coarse sand, silt, gravel, volcanic ash, salt grains, and snow granules with density, grain-size bounds, cohesion, friction/repose angles, porosity, wind susceptibility, water sensitivity, and erosion resistance. A coarse environmental resolver chooses a default profile from biome, surface material, moisture, and temperature when a region is first sampled; an existing non-empty sediment deposit keeps its profile when terrain is resampled.

Regional state stores only the profile ID, sediment mass per square metre, moisture, compaction, and cumulative exported mass. The public interface exposes derived approximate layer thickness, bounded addition/consumption, compaction updates, conservative region-to-region transfer, and aggregate stock/region/transfer metrics. Accepted additions, rejected overflow, explicit consumption, and internal transfers have separate cumulative ledgers. Transfer is limited by source stock and destination capacity; mass not accepted by the destination remains at the source. Mixed deposits use a dominant profile rather than allocating per-grain mixtures. Older regional saves default these fields safely; the existing region snapshot schema remains unchanged because the fields are additive and default-elided.

This is the persistence and transport foundation, not yet a wind/water sediment solver, dune-shape generator, particle renderer, or collision surface. Wind and runoff must later apply measured/controlled transport budgets using these profile properties, while local grain motion should be transient and distance-bounded. Do not instantiate or persist individual grains at planetary scale.
