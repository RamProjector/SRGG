# Seedrift implementation gap assessment — 2026-11-30

**Repository:** `RamProjector/SRGG`  
**Assessment target:** PR #97 head, `feature/biome-ground-cover-instancing`  
**Engine:** Godot 4.7.2-stable  
**Scope:** planetary generation, terrain, climate, geology, hydrology, ecology, acoustics, persistence, and adaptive presentation.

This assessment describes the feature branch, not the repository's default `main` branch. It distinguishes active integration from the existence of a script or prototype. It is a source-level architecture assessment; no tests or runtime audits were run as part of this update.

## Status definitions

- **Integrated:** an active scene, autoload, or runtime call path consumes the system and produces a gameplay effect.
- **Partial:** an active path exists, but the model or behavior is materially simplified.
- **Scaffold:** useful code exists, but the active game does not yet consume it end to end.
- **Missing:** no demonstrated implementation in the inspected project.

## 1. File-by-file implementation map

### Planetary foundation and generation

| File | Status | What is actually implemented | Remaining gap |
|---|---|---|---|
| `project.godot` | Integrated | Main scene and core services are registered. The feature branch autoloads `AudioDirector`, `RegionSimulation`, and `WeatherController`. | Generation configuration is still primarily fixed in scene/script exports; no player-facing planet-generation workflow. |
| `scenes/main/main.tscn` | Integrated | The playable exploration scene wires the player, local clipmap, environment props, scan targets, creatures, and HUD. | It remains a bounded playable slice, not a planet-scale streamed world. |
| `scripts/world/planetary_world.gd` | Integrated | Owns cyclic wrapping, shared coordinate conversion, biome refresh, and the authoritative sampler. | The gameplay world uses a compact cyclic X/Z domain mapped to spherical coordinates; it is not continuous spherical surface traversal with global curvature. |
| `scripts/world/planet_sampler.gd` | Integrated | Seeded noise fields produce elevation, temperature, moisture, erosion, ocean-depth, cave, and biome suitability signals. It now also resolves a shared physical surface ID and consumes tectonic signals. | Climate and terrain remain procedural approximations; there is no atmospheric circulation or calibrated planetary energy balance. |
| `scripts/world/planetary_geology.gd` | Partial | Seeded spherical plate regions derive boundary proximity, convergence/divergence/transform signals, uplift, trenches, rifts, and volcanism. Generation version 2 feeds a restrained relief and climate contribution into the sampler. | This is a static tectonic field, not geological time simulation. No mantle convection, evolving plate positions, isostasy, seismic cycles, or calibrated plate reconstruction. |
| `scripts/world/planetary_clipmap.gd` | Integrated | Three concentric local terrain rings are rebuilt around the player. The generated ring meshes also supply collision shapes. | Collision and terrain coverage are local and bounded. No planet-wide terrain streaming, geodetic precision, or independently streamed physics/navigation tiles. |
| `scripts/world/cube_sphere_terrain.gd` | Partial | Six cube faces and quadtree tiles provide a spherical terrain representation for the globe/map path. | This is separate from the player's local clipmap and is not a complete planet-scale surface/streaming solution. |
| `scripts/world/environment_prop_field.gd` | Integrated | Deterministic procedural props and biome corridor dressing are generated from the shared world sampler and local terrain height. | Placement is a finite starter field. No global scatter database, ecological succession-driven prop turnover, or persistent per-object world edits. |
| `shaders/ground_cover_wind.gdshader` | Partial | Provides a wind-deformation presentation path for ground cover. | Wind deformation is not yet coupled to a complete atmosphere, local gust field, plant biomechanics, or all vegetation types. |

### Geology, climate, and hydrology

| File | Status | What is actually implemented | Remaining gap |
|---|---|---|---|
| `scripts/systems/weather_controller.gd` | Partial | Clear, rain, storm, and spore-fog states cycle and expose gameplay multipliers; weather is persisted. | Weather is a timed weighted state machine, not a spatially continuous atmospheric simulation. |
| `scripts/systems/ecosystem.gd` | Partial | Creature spatial lookup now uses event-driven registration/removal and a 64-actor round-robin position refresh each frame instead of rescanning the entire creature group every 100 ms. The spatial hash remains the shared nearby-species query path. | Large populations can have position-index staleness while waiting for their refresh batch; simulation, rendering, collision, navigation, and audio residency are not yet coordinated. |
| `scripts/systems/region_simulation.gd` | Partial | Bounded regional ecology now includes soil-water, surface-water, and groundwater stores; precipitation, infiltration, percolation, baseflow, runoff, and evapotranspiration fluxes; a coarse downhill neighbor route; and persistent regional state. | Drainage is coarse and routes toward one lower adjacent region using an erosion/elevation proxy. No full watershed accumulation, river geometry, lakes, floodplains, aquifer connectivity, ocean exchange, or fluid dynamics. |
| `scripts/world/physical_material_library.gd` | Integrated | Shared material profiles describe relative density, hardness, roughness, porosity, elasticity, damping, friction, water content, grain size, and resonance. | Values are authored relative parameters, not empirically measured material constants. Geometry and collision surfaces do not yet carry a generalized material-ID channel. |

### Ecology and populations

| File | Status | What is actually implemented | Remaining gap |
|---|---|---|---|
| `scripts/systems/ecosystem.gd` | Partial | Individual creature spawning, persistence, dormancy, spatial indexing, and promotion from regional aggregate records are connected. | The active fauna roster and behaviors are limited. There is no complete planetary trophic web or globally calibrated population ecology. |
| `scripts/systems/creature_simulation_manager.gd` | Partial | Distance-tiered creature updates and bounded round-robin processing reduce AI update frequency. | It does not independently manage render, collision, navigation, animation, and audio residency as separate relevance channels. |
| `scripts/systems/region_simulation.gd` | Partial | Regional flora/fauna counts, seed banks, fungal stores, detritus, nutrients, gene pools, and ecological ledgers advance under bounded time debt. | Aggregate species are limited and simplified. Regional state is not yet a complete multi-trophic food web with spatial dispersal, carrying capacity, and calibrated life histories for every species. |
| `scripts/systems/organism_genome.gd` | Partial | Compact population-level trait inheritance and deterministic variation are represented. | No complete individual genotype/phenotype lifecycle across all species, mutation mechanisms, selection pressures, and reproductive strategies. |
| `scripts/systems/fungal_colony.gd` | Partial | Fungal colony behavior and regional fungal resource pathways are represented. | Fungal diversity, network transport, and organism-level interactions remain limited. |
| `scripts/world/resource_node.gd` | Integrated | Harvestable resources have finite charges, depletion, regrowth, nectar, scanning, and persistence state. | Resource nodes are not yet fully generated and replenished by ecological succession or material/soil formation across the planet. |
| `scripts/systems/spatial_index.gd` | Integrated | Provides bounded spatial lookup for creature/world interactions. | It is not a planet-wide distributed spatial database or streaming-cell authority. |

### Audio and acoustics

| File | Status | What is actually implemented | Remaining gap |
|---|---|---|---|
| `scripts/audio/audio_director.gd` | Integrated | Registered events, bus creation, voice limits, priority stealing, spatial playback, ambience/music orchestration, reverb presets, and occlusion routing are active through the feature-branch autoload. | Reverb and occlusion remain simplified zone/raycast treatments; there is no physical acoustic propagation solver. |
| `scripts/audio/audio_synth.gd` | Integrated | Runtime PCM synthesis covers procedural effects and music. Footsteps now derive resonant tone, contact noise, decay, and scrape from shared physical material profiles; landing impacts use material-dependent transients and resonance. | Grazer alert/flee vocalizations now use quantized thermal, moisture, mobility, and resilience traits to vary pitch, warble, breath noise, and envelope. It does not yet synthesize generalized rigid-body impacts, granular fracture, continuous friction, simulated fluid-body displacement, or spatially propagated wildlife acoustics from physical simulation inputs. |
| `scripts/world/physical_material_library.gd` | Integrated | The same material IDs influence player traction, footstep synthesis, and landing-impact synthesis. Regional saturation and standing water can change the live player surface material. | The material contract is not yet consumed by every terrain mesh, collision object, prop, creature, and fluid surface. |

### Persistence and adaptive presentation

| File | Status | What is actually implemented | Remaining gap |
|---|---|---|---|
| `scripts/core/save_manager.gd` | Partial | Version-3 JSON saves (with older version-1/2 compatibility), atomic temp-file replacement, backup recovery, world seed/generation metadata, ecosystem/region/weather snapshots, and sparse resource-node deltas are present. | JSON remains the container. There are no binary chunks, compression, region-file streaming, generalized terrain-edit journals, or stable content-addressed resource IDs. |
| `scripts/systems/region_simulation.gd` | Partial | Regional snapshots now omit default-valued scalar fields and empty optional stores while preserving required population maps and simulation epochs. | All known regions are still serialized in one save snapshot; no independent region load/unload or delta journal. |
| `scripts/world/resource_node.gd` | Integrated | Unchanged resource nodes can be reconstructed from scene defaults; only changed charges, depletion timers, nectar reserves, and scanned state are stored. New saves use deterministic world/position/species IDs, with legacy scene-path restore fallback. | The derived ID still depends on deterministic placement and node name unless an authored persistent ID is supplied. |
| `scripts/world/lod_manager.gd` | Partial | Bounded round-robin LOD group processing and visibility transitions are present. | It does not coordinate collision, navigation, audio, animation, or simulation residency. |
| `scripts/ui/hud.gd` | Integrated | HUD, map, expedition progression, and player-facing status are connected to the game state. | UI is not evidence of a corresponding world simulation; map and status views still represent a bounded game slice. |
| `scripts/player/player_controller.gd` | Integrated | Movement, jump, sprint, wrapping, save/load interaction, sampled surface traction, footsteps, and material-resonant landing sounds are connected. | Locomotion is still CharacterBody-based over the local clipmap; no full planetary gravity/orbit/curvature movement model. |

## 2. Cross-system integration verdict

| Vision area | Current verdict | Reason |
|---|---|---|
| Deterministic procedural generation | **Integrated foundation** | Shared seed-driven sampler is used by gameplay terrain and environment placement. |
| Planetary realism | **Partial** | Static tectonic fields now affect version-2 terrain, temperature, and erosion, but there is no evolving geology or global climate model. |
| Hydrology | **Partial** | Regional water stores and coarse downhill routing now influence ecological moisture and player material response; no full watershed or rendered fluid system. |
| Multiscale ecology | **Partial** | Regional aggregates and individual actors coexist, with bounded updates and persistence, but the planetary food web and species roster remain limited. |
| Material-driven audio | **Integrated first path** | Shared profiles influence player traction, footsteps, and landing impacts. General material contact and acoustic propagation remain unfinished. |
| Compact persistence | **Partial** | World identity and sparse resource/region state reduce repeated data, but saves remain monolithic JSON snapshots. |
| Adaptive world presentation | **Partial** | LOD and creature update tiers are bounded, but residency channels are not independently coordinated. |

## 3. Priority order from this assessment

1. **Preserve generation compatibility.** Keep world generation versions explicit whenever terrain formulas change; never silently reinterpret an existing save.
2. **Finish the physical material contract.** Extend material IDs from the player surface query into terrain/prop collision and impact events without duplicating material tables.
3. **Close the regional water loop.** Improve drainage routing, runoff accumulation, surface-water persistence, and ecological/visual feedback before attempting full fluid simulation.
4. **Deepen ecology before adding content.** Connect plant growth, resource regeneration, fauna carrying capacity, predation, and migration to water/nutrients and regional habitat suitability.
5. **Expand acoustics from events to contact.** Feed collision impulse, contact velocity, surface roughness, and water state into impact/friction/fluid synthesis; retain bounded voices and caches.
6. **Finish compact persistence.** Replace path-only resource keys with stable IDs, then introduce independently addressable region deltas and versioned compression.
7. **Unify adaptive residency.** Separate simulation, rendering, collision, navigation, animation, and audio relevance while preserving active/proxy state rather than merely hiding actors. The ecosystem spatial index now has bounded event-driven maintenance, but its position refresh is still round-robin and is not a residency manager.

## 4. What this assessment does not claim

- A deterministic noise field is not a physically simulated planet.
- A plate-boundary field is not geological time evolution.
- Regional runoff transfer is not a river or watershed simulation.
- Aggregate population counts are not a complete living food web.
- Runtime PCM synthesis is not automatically physical acoustics.
- A save schema and backup file are not compact world-delta persistence.
- A script or shader is not considered integrated unless the active runtime path consumes it.

The feature branch has moved beyond the initial exploration-only foundation, but the complete Seedrift vision remains a staged implementation target rather than a finished system.


### Update 2026-12-01 — bounded nearby population promotion

Regional simulation now exposes a nearby dormant-population query that returns explicit dormant individuals within the requested wrapped radius and bounded aggregate proxies for nearby regions, with a caller-supplied result cap. Aggregate counts subtract all explicit identities in the relevant regions (including explicit records outside the immediate radius) so a query does not double-count saved individuals as anonymous population. Ecosystem reactivation uses this query with a 32-record promotion window and retains the previous global-query fallback for compatibility.

This reduces global dormant-record materialization and bounds how many candidate records the ecosystem can consider in one spawn attempt. It does not yet provide a persistent spatial index over dormant identities, continuous aggregate migration of individual state, or a complete simulation-bubble residency system. Aggregate proxies remain regional summaries, not fully simulated individual actors.


### Update 2026-12-01 — indexed dormant identity residency

Dormant persistent fauna identities now have their own `SeedriftSpatialIndex` in regional simulation. Storing, claiming, migrating, starvation removal, restore, and reset maintain the index and a per-region/species explicit-identity count. Nearby promotion queries retrieve explicit dormant identities from the XZ spatial hash rather than scanning every dormant record; aggregate population proxies subtract the maintained explicit count without rebuilding that count from the full identity table. The index is derived runtime state and is rebuilt from the saved dormant records after restore. Metrics expose index record count and the number of tracked region/species count keys.

This closes the full dormant-identity proximity scan for normal nearby promotion. The regional aggregate-proxy discovery still scans the region table to identify nearby region centers, and this does not itself implement actor-to-proxy demotion, per-domain physics/render/audio residency, or a complete simulation bubble. No tests or runtime audits were run for this change.


### Follow-up 2026-12-01 — regional aggregate query indexing

The regional simulation now maintains a second spatial hash for region centers. Region creation inserts the region, restore rebuilds the index after restoring region size and world extent, and reset clears it. Nearby dormant-population discovery uses this index to find nearby regional aggregate proxies rather than scanning every region key. The existing dormant-identity index independently resolves explicit persistent individuals, while the region/species count ledger prevents those identities from being counted again as anonymous population. Both indexes are derived from canonical region/dormant records and are reconstructed rather than serialized.

The query is now spatially bounded for both explicit dormant individuals and aggregate region proxies. It still expands a bounded set of nearby region/species records and does not constitute full active/proxy actor simulation or independent render/physics/audio residency.


## 2026-12-01 — Independent creature visual cadence

- The distance scheduler now computes a visual update interval independently from the AI/physiology interval. Near actors retain per-frame visual updates; mid-, far-, and distant-tier visual intervals are 0.12 s, 0.30 s, and 0.60 s respectively.
- Grazers receive the visual cadence through `set_visual_simulation_interval`; nested procedural visual rigs inherit it. Their `CharacterBody3D` physics and collision remain active and are not disabled by this visual scheduler.
- Lumen moth wing animation now advances on its own visual accumulator while flight, feeding, and physiology continue on the gameplay simulation cadence.
- This is a first separation of the visual activity domain, not a complete simulation bubble. Rendering visibility, collision residency, navigation, audio residency, and aggregate-to-individual actor lifecycle still require separate integration.
- No tests or runtime checks were run for this implementation.


### Dec 1, 2026 — Predator visual cadence follow-through
- `predator.gd` now consumes the scheduler's separate visual interval and advances nested procedural visual rigs independently of AI/physiology updates.
- The predator's body physics and collision remain active; visual cadence does not disable or hide the gameplay actor.
- This is a partial activity-domain separation, not completion of collision, navigation, audio, or render residency.

- Lumen moth wing-phase advancement is now performed inside the independent visual update, using its bounded accumulated visual delta.


### Dec 1, 2026 — Dormant identity bucket indexing
- Added derived region/species identity buckets; claim, migration, mortality cleanup, and anonymous-proxy claims now avoid global dormant-record scans.
- Restore reconstructs buckets and counts from canonical records. Full snapshot serialization still enumerates records by design.

- Dormant identity candidates returned for proximity promotion are sorted by persistent ID before the result cap is applied, preserving deterministic selection order.

- Corrected predator growls to use a dedicated spatial event and the predator-specific procedural timbre; they no longer reuse the grazer call event.

- Dormant storage now rejects persistent-identity demotion at capacity, and ecosystem despawn retains the active actor when its dormant record cannot be stored. Anonymous aggregate demotion remains available for non-persistent actors.

- Predator growl cooldown is now persisted and uses its seeded behavior RNG, avoiding global-random timing drift across saves.


### Dec 1, 2026 — Creature scheduler cursor fairness
- The creature scheduler snapshots the bounded traversal order before processing a batch and, after stale-entry pruning/swap-removal, resumes at the next surviving actor from that original order.
- This prevents cache mutations inside a batch from shifting the cursor by the wrong amount and causing surviving actors to be skipped or revisited prematurely.
- The per-frame actor budget remains unchanged. This is scheduler fairness/lifecycle work only; it does not add physics, collision, navigation, or audio residency.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Spatial-index input safety
- The shared XZ spatial hash now rejects empty IDs and non-finite positions on insert/update, and rejects non-finite query centers or radii before cell-range calculations.
- Cyclic wrapping is applied only for finite positive world extents; invalid/non-finite cell sizes fall back to the index's standard 8 m cell size for coordinate quantization.
- This prevents malformed runtime coordinates or inspector values from contaminating spatial buckets or reaching invalid floor/modulo calculations. It does not change valid-coordinate query semantics or add a query-size/performance cap.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Seam-aware spatial audio placement
- Spatial one-shot events are now positioned at the listener-relative wrapped image of their world position, using the authoritative planetary world's `wrapped_delta` contract. This keeps nearby creatures and impacts audible across the cyclic seam instead of placing them at the opposite edge of the rendered world.
- The audio voice pool's `STEAL_FARTHEST` policy now compares wrapped world distance when the planetary world service is present, so seam-adjacent sounds are not incorrectly treated as the most distant voices.
- Invalid non-finite spatial event positions are rejected before creating or acquiring a voice. Non-cyclic scenes retain Euclidean placement/stealing fallback.
- Long-lived spatial loops are not yet continuously repositioned when the listener crosses a seam; this change covers placement at event start and wrapped steal scoring, not a full audio propagation/residency system.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Consistent wrapped placement for all spatial audio events
- Material footsteps, material impacts, fluid splashes, and creature vocalizations now use the same listener-relative wrapped placement as generic spatial events.
- All four dedicated playback APIs reject non-finite positions before acquiring a voice. This closes the bypass where helper-specific audio paths could still place sound at the opposite side of the cyclic world or inject invalid coordinates.
- Occlusion raycasts already use the listener and active voice positions, so after this change they also test the short wrapped path for these dedicated events.
- This remains event-start positioning: persistent loops are not yet reprojected while the listener moves, and propagation still uses a single ray with a fixed collision mask.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Active spatial voice seam reprojection
- Spatial voices now retain their original world-space source position and are reprojected to the nearest periodic image relative to the listener each frame. This keeps both one-shots and spatial loops on the short side of the cyclic boundary while the listener crosses a seam.
- The update iterates only the existing bounded voice pool; it does not scan scene actors or add an unbounded audio workload. Non-spatial voices are untouched.
- Voice-acquisition failure is checked before storing source metadata, preserving the existing voice-budget rejection path.
- Occlusion continues to use the active voice endpoint, which is now refreshed before the per-frame occlusion pass. This remains a single-ray approximation and does not provide diffraction, multi-obstacle propagation, or distance-delayed sound.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Bounded spatial-hash query traversal
- Spatial queries now cap grid-cell traversal at 4,096 cells. If a large-radius query would visit more cells, the index falls back to filtering its existing position records, avoiding pathological empty-cell loops while preserving exact radius filtering and deterministic result sorting.
- Cell-size inputs are normalized: non-finite or non-positive values use the 8 m default, and valid values are clamped to 0.25–128 m. Cell coordinates are clamped before integer conversion, and query-area arithmetic is performed in floating point to avoid integer overflow on extreme finite inputs.
- The fallback is bounded by the number of indexed entities rather than the query's geometric area; very large queries can still return many entities by design.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Spatial-audio world reference caching
- The spatial audio director now caches the active planetary-world node used for wrapped source placement and distance calculations, re-resolving it only when the cached node is invalid or leaves the scene tree.
- This avoids repeating a scene-group lookup for every active spatial voice during per-frame seam reprojection while still supporting scene replacement.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Creature scheduler fallback cadence and scannable lookup
- When the player reference is unavailable during loading or scene transitions, creature AI remains on the distant 0.40 s cadence and decorative visuals now correctly use the distant 0.60 s cadence rather than accidentally running at 0.40 s.
- The scheduler computes wrapped player distance once per selected creature and reuses that sample for both AI and visual tier selection, avoiding a duplicate world-distance call.
- Ecosystem-created fauna now resolves its direct `ScanTarget` child first when saving/restoring scanned state. The ancestry-based group lookup remains as a compatibility fallback for authored/legacy layouts.
- These changes do not alter actor residency or disable physics/collision for distant creatures.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Scheduler reference lifecycle and finite-distance safety
- The creature scheduler now re-resolves player references that are freed, detached, or no longer members of the player group, and re-resolves planetary-world references that leave the active scene tree. Scene transitions therefore fall back to the distant cadence until a live player is available instead of using stale transforms.
- Distance-tier selection now treats non-finite player/creature positions and invalid wrapped-distance results as infinitely distant. Malformed transforms cannot propagate NaN values into cadence selection.
- The distant fallback uses the independent 0.40 s AI/physiology and 0.60 s visual intervals, and wrapped distance is sampled once per actor per scheduler update.
- No physics, collision, navigation, or actor residency behavior is disabled by these scheduler safeguards.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Dormant-population distance lookup lifecycle
- Region simulation now caches the active planetary-world reference for wrapped dormant-population distance queries and re-resolves it when the node is invalid or detached, rather than performing a scene-group lookup for every candidate/region comparison.
- Dormant-population distance evaluation rejects non-finite endpoints and treats invalid wrapped-distance results as out of range, preventing malformed positions from entering proximity results.
- The existing spatial-index candidate caps and deterministic ordering remain unchanged; this is a lookup/lifecycle improvement, not a change to population counts or migration rules.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Active spatial occlusion refresh and stale-voice safety
- Occlusion queue entries are now validated against the current voice ID and player instance before a ray result is applied. A queued check left behind after a voice is stopped or removed is discarded rather than affecting a later pooled playback node.
- Pending checks are coalesced by voice ID, preventing repeated enqueue operations from growing duplicate work for the same active voice.
- Active spatial voices now request an occlusion refresh every 0.65 seconds. This updates obstruction state as the listener or source moves, including across wrapped-world reprojection, rather than retaining only the obstruction result measured at event start.
- The existing four-raycasts-per-frame budget remains in force. The queue is bounded by active spatial voice count; this remains single-ray line-of-sight occlusion, not diffraction, multi-bounce propagation, or physically modeled acoustic transmission.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Audio listener lifecycle across scene changes
- The audio director now discards a cached listener camera when it is freed or detached from the scene tree, then resolves the active viewport camera again. Spatial placement and occlusion no longer continue using a still-valid but detached camera from a previous scene.
- Combined with periodic occlusion refresh, active spatial voices re-evaluate obstruction against the current listener instead of retaining a stale scene's camera and a one-time ray result.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Moving resource spatial-index freshness
- The ecosystem now refreshes indexed resource-node positions through a separate bounded round-robin pass, capped at 32 resources per frame. This keeps moving resource nodes queryable at their current positions without a full resource-group scan every frame.
- Resource registration is idempotent, adds each resource to the refresh cache once, and updates an existing index entry if registration is repeated. A resource instance-ID-to-cache-index map enables swap-removal on scene-tree exit without a linear cache search, while preserving a valid round-robin cursor.
- The explicit `update_resource_spatial_position` API remains available for systems that need immediate position updates; the periodic pass is a safety net for moving resources that do not call it.
- Position freshness for large resource populations is bounded by the cache size and 32 updates per frame. This is not a general-purpose world spatial index or a residency system.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Deferred regional terrain initialization
- Newly created regions now record whether planetary terrain sampling succeeded. If a region was first requested before the planetary-world node became available, a later `ensure_region` retries climate/material/elevation/drainage initialization instead of leaving the region permanently on generic defaults.
- Successful sampling marks the region initialized. If the region accumulated simulation steps before the world became available, its soil, surface, and groundwater stores are retained while terrain-derived climate/material/elevation/drainage fields are initialized. Restored snapshots are treated as already initialized so loading saved climate and hydrology is never overwritten by a later scene-tree lookup.
- This specifically closes the world-startup ordering gap for newly created regional state; it does not resample regions when terrain-generation settings change, and it does not change saved region data during restore.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Bounded downstream runoff routing
- Regional runoff now transfers its routed share through up to eight successive drainage regions. A downstream region that has reached its 500 mm surface-water storage cap passes the remaining routed share to its own drainage target rather than blocking the entire chain at the first full cell.
- Routing tracks visited region keys, validates each key against the configured world grid, and stops on missing targets, cycles, exhausted water, or the hop budget. This prevents loops and unbounded work while preserving the existing 70% routing share and the separate exported-runoff ledger.
- This improves coarse regional drainage continuity; it is not a river-channel, watershed flow-accumulation, or hydrodynamic solver.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Spatially bounded offspring clearance
- Grazer, Rift Stalker, and Lumen Moth offspring placement now checks nearby active creatures through the ecosystem's existing wrapped spatial hash instead of scanning the entire scene-wide creature group for every candidate placement.
- The query radius covers the largest current species spacing threshold; the existing species-specific minimum distances, world-ancestry filter, parent exclusions, and wrapped-distance check remain authoritative.
- If the spatial index is unavailable, placement now fails closed rather than accepting a potentially overlapping birth. This keeps the safety invariant intact during initialization instead of silently reverting to an unbounded scan.
- This removes repeated global scans from the bounded eight-attempt placement loop; it does not change the number of placement attempts or population limits.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Terrain-derived regional runoff slope
- Regional runoff partitioning now derives its slope proxy from the steepest positive downhill elevation gradient between a region centre and its adjacent region centres, sampled from the planetary terrain.
- Uphill neighbours no longer inflate the runoff slope proxy. Gradients use finite terrain elevations, are normalized and bounded before influencing runoff fraction, and remain consistent with drainage direction toward the lowest adjacent region.
- This replaces the prior erosion/elevation-band heuristic with a local terrain-neighbour estimate. It remains a coarse regional approximation, not a fine-resolution watershed or channel model.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Bounded far-creature residency checks
- Far-creature despawn eligibility is now evaluated in a rotating batch capped at 32 actors per frame instead of scanning the complete active ecosystem every rendered frame.
- The cursor resumes at the next surviving actor after removals; failed dormant storage still leaves the actor active, and actors are only removed after their state has been stored successfully.
- This changes only the cadence of distance-based dormancy checks. It does not disable physics, collision, navigation, or audio on live actors, and it does not claim to implement full actor residency.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Expanded local terrain collision coverage
- The outer player-following clipmap ring now spans radius 16–40 instead of 16–25 and uses a 24-cell grid. Its collision trimesh is rebuilt from the same sampled mesh as the visible ring, extending continuous local terrain collision coverage to radius 40 around the player.
- Added the collision coverage radius to clipmap streaming metrics so runtime diagnostics can report the configured extent.
- This extends the local player-following surface; it does not create global terrain collision, independent terrain chunks, or collision residency beyond the clipmap.
- No tests, checks, or runtime audits were run for this change.



### Dec 1, 2026 — Corrected deferred-region runoff slope initialization
- Deferred terrain sampling now derives the regional runoff-slope proxy from the elevation returned by the successful terrain sample, rather than a placeholder elevation retained in the not-yet-sampled region state.
- The same finite-value fallback is used for the stored elevation baseline, keeping slope estimation and drainage-target selection grounded in the same sampled terrain height.
- Existing simulated water stores remain protected by the deferred-initialization preservation guard; this correction changes the terrain input used for the slope estimate, not accumulated hydrology.
- This corrects the regional slope input for late-initialized regions. It does not add fine-resolution watershed routing or hydrodynamic flow.
- No tests, checks, or runtime audits were run for this change.



### Dec 1, 2026 — Finite-safe drainage target selection
- Downhill-neighbour selection now normalizes the source-region elevation and each sampled neighbour elevation through the finite-value fallback before comparing heights.
- A malformed terrain sample can no longer poison the lowest-elevation comparison or silently prevent a valid downhill neighbour from being selected.
- The existing adjacency constraints and minimum downhill-drop threshold remain unchanged. This is input hardening for coarse drainage direction, not a new hydrology model.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Dormant reactivation input guards
- Nearby dormant-population queries now reject non-finite positions/radii, negative radii, and non-positive result limits before touching spatial indexes.
- Ecosystem reactivation now rejects non-finite wrapped-distance results instead of allowing invalid geometry to pass both distance-bound comparisons.
- These guards prevent malformed spatial inputs from promoting an unrelated dormant individual or aggregate proxy. They do not change the bounded 32-record promotion budget or add actor residency.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Clipmap full-refresh supersedes queued ring work
- A full clipmap rebuild now clears the pending ring-by-ring rebuild flag and cursor before replacing the complete ring set.
- This prevents an already queued incremental rebuild from resuming after a full refresh (for example, a restored planet seed/generation version) and appending rings generated against stale sampler state.
- Existing incremental per-ring rebuild behavior and collision-shape replacement remain unchanged. This is a rebuild-lifecycle correctness fix, not expanded terrain coverage or actor residency.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Clipmap streaming lifecycle and finite-position guards
- Full clipmap rebuilds now supersede queued ring-by-ring work by resetting the pending flag and cursor before rebuilding the complete ring set.
- Player-follow initialization and per-frame focus updates ignore non-finite player positions.
- A full refresh also cancels stale pending work before returning on an invalid focus, so an old incremental rebuild cannot continue against a changed sampler after a seed/generation restore.
- This protects existing terrain/collision geometry from invalid streaming coordinates; it does not expand the 40-unit collision radius or implement collision residency beyond the clipmap.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Cube-sphere stream input and tessellation bounds
- Cube-sphere streaming now rejects non-finite focus directions and non-finite direction magnitudes before normalization; near-zero finite directions retain the existing forward fallback.
- Exported quadtree depth and tile-resolution settings are clamped at initialization to bounded generation limits (depth 0–6, resolution 2–64), preventing accidental pathological mesh allocation from invalid inspector values.
- This hardens the alternate cube-sphere representation only; it does not add collision tiles, seamless cross-face stitching, or make the cube-sphere the active playable terrain path.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Runtime creature scheduler budget enforcement
- The creature simulation manager now clamps its exported per-frame actor budget at each scheduler update, not only through the Inspector's export hint.
- Runtime scripts or debug tooling can no longer set the scheduler budget outside 1–512 and accidentally create an unbounded actor-rate refresh batch (or silently disable scheduling with a negative/zero value).
- This remains a CPU scheduling bound only. It does not suspend CharacterBody3D physics, collision, navigation, or audio, and is not presented as a complete actor-residency system.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Runtime LOD scheduler safety
- LOD group processing now clamps its runtime-configurable batch budget (1–1024), update cadence (0.01–5 seconds), and detail bias (0.25–3.0) immediately before use.
- Non-finite or non-positive frame deltas are ignored, and wrapped/non-wrapped distance calculation rejects non-finite endpoint positions with an infinite-distance fallback.
- This protects the existing visual-only LOD scheduler from malformed runtime values and invalid transforms. It still changes visibility only; collision, navigation, physics, and audio residency remain separate unfinished work.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Multi-probe spatial audio occlusion
- Spatial voice occlusion now samples a bounded three-ray fan: centre, listener-right offset, and listener-up offset.
- Zero blocked probes route to the dry SFX bus, a fully blocked fan routes to the heavy low-pass bus, and partial blockage routes to the mid low-pass bus. This avoids classifying every single obstruction hit as equally severe.
- The complete three-query fan is reserved against the existing four-ray per-frame budget before execution; at most one full sample runs per frame and queued voices remain deferred rather than exceeding the budget.
- This is still a coarse line-of-sight approximation. It does not model diffraction, material transmission, multi-bounce reflections, propagation delay, or volumetric sound fields.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — LOD round-robin fairness under stale-group pruning
- LOD updates now snapshot the original group traversal order before processing a bounded batch.
- When detached/freed LOD groups are unregistered during that batch, the cursor resumes at the next surviving group from the original traversal rather than advancing against the compacted array. This prevents cache compaction from repeatedly skipping or revisiting live groups.
- Non-finite camera positions now defer the LOD pass instead of forcing every group into a distant tier.
- This is scheduling correctness for the existing visual LOD system, not a collision/navigation/audio residency implementation.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Regional hydrology follows terrain generation revisions
- Regional state now records the terrain generation version used to derive its elevation baseline, slope proxy, soil material/porosity, and drainage target.
- When a restored world uses a different generation version, ensure_region resamples those terrain-derived fields and recomputes the downhill drainage target instead of retaining a stale route from the previous terrain.
- Existing soil, surface, and groundwater stores are preserved across this terrain resampling (within their existing storage bounds); simulation history, ecology, and cumulative hydrology ledgers are not reset.
- Older saves without this provenance field naturally trigger one terrain resample on first access. This does not yet create a continuous river network or simulate water flow across terrain triangles.
- No tests, checks, or runtime audits were run for this change.


### Dec 1, 2026 — Dormant population index mutation safety
- Dormant identity indexing is now idempotent: registering an already-indexed identity updates its spatial position without duplicating its region/species bucket entry or count.
- Unregistration now changes the spatial index, bucket, and count only when that identity is actually present in the expected bucket, preventing repeated cleanup paths from decrementing counts twice.
- Empty IDs, region/species keys, and non-finite positions are rejected before registration.
- This hardens the explicit dormant-identity index; it does not yet provide a full actor residency manager or a global invariant audit. No tests or runtime audits were run.


### Follow-up 2026-12-01 — dormant identity reindex consistency

The dormant identity index helper now reconciles canonical record ownership before refreshing its spatial entry. If an existing identity is re-registered under a different region or species, its prior bucket membership and explicit-population count are removed before the new bucket is populated. Same-bucket registration remains idempotent, and the spatial position is refreshed without duplicating the identity. This protects derived index consistency when future migration, restore, or reactivation paths re-register an existing identity. No tests or runtime audits were run for this change.


### Follow-up 2026-12-01 — finite anonymous-population promotion positions

Promotion of an anonymous regional population member now validates all three fallback-position components before using the caller-supplied location. A non-finite fallback is replaced by the region centre, matching the defensive behavior of explicit dormant-identity promotion. This prevents invalid coordinates from entering newly materialized fauna state through the aggregate-population path. No tests or runtime audits were run for this change.


### Follow-up 2026-12-01 — keep creature scheduler traversal bounded

Removed the per-frame full-cache traversal snapshot from the creature distance-tier scheduler. It now captures only the next actor after the bounded batch and resumes directly from that actor when it survives stale-entry pruning. If that one look-ahead actor is stale, the scheduler resumes at the compacted cursor and continues on the next bounded turn. This removes an O(N) cache-copy pass from every rendered frame while retaining the configured actor-update budget. This scheduler remains an AI/visual cadence manager; it does not suspend CharacterBody3D physics or provide full actor residency. No tests or runtime audits were run for this change.


### Follow-up 2026-12-01 — bounded ecosystem despawn traversal

The ecosystem's per-frame despawn pass no longer duplicates the entire active-creature array before checking its bounded batch. It reads the original indexed entries directly, captures only the next cursor candidate, and defers list mutation until after the batch has been evaluated. This preserves stable batch indices and the existing maximum of 32 checks per frame while removing an avoidable O(N) allocation/copy from the normal despawn path. The later cursor lookup still uses the surviving candidate after removals. This does not provide independent actor physics/collision residency. No tests or runtime audits were run for this change.


### Follow-up 2026-12-01 — constant-time LOD continuation

The LOD scheduler no longer duplicates the full group-order array or linearly scans the pre-prune traversal to find its next cursor after each bounded update. It captures one next-group ID before processing, resolves its live index through a maintained ID-to-index dictionary, and repairs that dictionary only when a group is registered or removed. Stale registrations are still pruned after the batch, and cursor continuation remains tied to the next unprocessed group when it survives. The existing per-update group budget and visual-only LOD behavior are unchanged. This does not add collision, navigation, animation, audio, or simulation residency. No tests or runtime audits were run for this change.


### Follow-up 2026-12-01 — regional simulation runtime budget

`advance_regions_budgeted` now clamps its caller-supplied region budget to 1–64 before selecting the round-robin batch. This complements the inspector range on `max_regions_per_frame`: direct runtime callers can no longer bypass the intended per-call regional work ceiling by supplying an arbitrarily large integer. Invalid/nonpositive elapsed time and nonpositive budgets remain rejected. This bounds region count processed per call, not the complexity of each region's ecological step or the total simulation cost across multiple callers. No tests or runtime audits were run for this change.


### Follow-up 2026-12-01 — dormant claim ownership reconciliation

`claim_dormant_entity` now resolves the population decrement and canonical index cleanup from the saved identity record rather than assuming the lookup bucket is authoritative. If the record's region/species differs from the candidate bucket, it removes both possible bucket memberships so a stale pre-migration membership cannot leave a dangling spatial-index entry or explicit-identity count. Invalid ownership metadata is removed from the lookup bucket and skipped rather than being returned as a malformed actor. This is defensive reconciliation; normal migration/reindex paths should already keep the canonical record and bucket aligned. No tests or runtime audits were run for this change.


### Follow-up 2026-12-01 — resource spatial-index input validation

The ecosystem resource query now rejects non-finite positions/radii and negative radii before reaching the spatial hash. Resource registration and explicit position updates require an in-tree Node3D with finite world coordinates, preventing invalid transforms from entering or corrupting the resource index. This complements the existing bounded round-robin refresh and does not change resource simulation or add new residency behavior. No tests or runtime audits were run for this change.


### Follow-up 2026-12-01 — creature spatial-index input validation

Creature spatial registration and bounded position refresh now skip actors with non-finite world transforms or detached scene-tree state. Species queries reject invalid positions, negative/non-finite radii, and empty species identifiers before querying the spatial hash. Existing actors remain registered at their last valid indexed position until a later valid refresh or normal removal; this guard does not substitute for actor residency or physics lifecycle management. No tests or runtime audits were run for this change.


### Follow-up 2026-12-01 — extended active terrain collision band

The active planetary clipmap now includes a fourth coarse ring spanning radius 40–64, with collision enabled and terrain sampled from the same deterministic planetary sampler as the inner visible/collision rings. The inner three rings retain their existing resolutions; the new band extends the current player-following collision footprint without increasing near-player mesh density. The streaming metric `collision_coverage_radius` derives from the final ring definition and therefore reports the expanded radius. This remains a finite player-centered clipmap, not planet-wide collision residency or seamless collision streaming across the cube-sphere representation. No tests or runtime audits were run.


### Follow-up 2026-12-01 — clipmap configuration bounds

`planetary_clipmap.gd` now sanitizes exported sampling and streaming controls at startup and before each process update. Cell size, playable extent, elevation scale, rebuild cadence/distance, and generation version receive finite, non-degenerate bounds; non-finite or negative frame delta is ignored. This prevents runtime configuration changes from introducing zero-division, invalid focus quantization, or unbounded rebuild intervals. It does not replace profiling or guarantee a target frame budget. No tests or runtime audits were run.


### Follow-up 2026-12-01 — bounded regional species-map work

Regional flora growth, fungal growth/spore dispersal, genetics updates, and climate migration now share a capped species-key selector. It inspects at most 64 entries from the primary species map (then fills any remaining slots from the secondary map), sorts that bounded selection, and processes only those keys per fixed step. The cap applies to dictionary iteration itself rather than merely truncating a fully copied/sorted key list, preventing pathological imported species maps from creating unbounded per-step traversal. Species beyond the selected cap remain stored but are not advanced by these loops; this is an explicit scalability safeguard, not a substitute for validating and constraining species definitions at ingestion. No tests or runtime audits were run.


### Follow-up 2026-12-01 — bounded dormant aggregate queries

The nearby dormant-population query now uses the same capped species selector as regional simulation instead of copying and sorting every population key in each nearby region. This keeps anonymous aggregate enumeration bounded to at most 64 species per visited region, in addition to the existing 512-result maximum and bounded dormant-identity capacity. Species beyond the cap remain in saved state and are not returned by this query until the selected key set changes. No tests or runtime audits were run.


### Follow-up 2026-12-01 — preserve regional scheduler order

Regional snapshots now persist the exact `_region_order` used by the round-robin simulation scheduler, alongside its cursor. Restore validates saved entries against restored regions, ignores duplicates/invalid entries, and appends any missing regions in sorted order. Older snapshots without this field remain supported through the sorted fallback. This avoids restoring a cursor against a different region ordering than the one used when it was saved, which could otherwise change update fairness and temporal progression after load. No tests or runtime audits were run.


### Follow-up 2026-12-01 — enforce dormant identity capacity at runtime

`store_dormant_entity` now clamps the mutable exported `max_dormant_entity_records` value to 1–100,000 before applying the persistent-identity capacity check. This makes the storage ceiling effective even if a runtime script writes an out-of-range value that bypasses the Inspector annotation. Non-persistent aggregate population behavior is unchanged. No tests or runtime audits were run.


### Follow-up 2026-12-01 — resource spatial-index lifecycle repair

The bounded resource-index refresh now removes cached resources that are queued for deletion, detached from the scene tree, or no longer members of `resource_nodes`, and removes their corresponding hash entries and lookup references. A non-finite transform is skipped without replacing the last valid indexed position, allowing the resource to recover on a later finite transform. Missing hash entries for still-cached resources are repaired directly without appending duplicate cache entries. The refresh captures the next resource after its original bounded batch and resumes at that resource after stale-entry compaction, preserving round-robin fairness without a full cache scan. No tests or runtime audits were run.


### Follow-up 2026-12-01 — creature spatial-index lifecycle repair

The bounded creature-index refresh now removes actors that are queued for deletion, detached from the scene tree, no longer in the `creatures` group, or missing their stable entity ID. Removal clears the spatial hash and ID-to-node lookup before swap-removing the cache entry. Non-finite transforms leave the last valid spatial position intact for recovery. The refresh captures the next actor after its original bounded batch and resumes from that actor after compaction, avoiding a full-cache copy or cursor drift when stale entries are pruned. Physics and actor residency are not changed by this cleanup. No tests or runtime audits were run.


### Follow-up 2026-12-01 — canonical dormant identity bucket ownership

Added a reverse identity-to-population-bucket map alongside the existing per-bucket identity arrays. Indexing updates this ownership map idempotently; reindexing removes the prior canonical membership before adding the new one. Unindexing now removes the requested bucket membership and decrements that bucket's explicit-identity count independently, while only the canonical bucket removes the identity's single spatial-hash entry. This allows stale duplicate memberships to be cleaned without deleting the live spatial entry or corrupting another bucket's count. Invalid canonical ownership metadata is cleaned through the reverse map rather than relying only on the possibly stale query bucket. The reverse map is rebuilt with the other dormant indexes after restore/reset. No tests or audits were run.


### Follow-up 2026-12-01 — transactional regional snapshot restore

Regional restore now stages the normalized region dictionary and reconstructed round-robin order in local values, then validates the dormant-entity dictionary and each dormant record before publishing the staged region/order/entity state. Previously, the live region dictionary and scheduling order were replaced before dormant-record validation completed, so a malformed dormant record could make restore() return false after partially replacing live simulation state. The commit point now occurs only after those validations succeed. This protects against that specific partial-restore failure; it does not yet make every later restore operation or every external world-generation reconciliation transactional. No tests or runtime audits were run.


### Follow-up 2026-12-01 — validate restored region geometry against snapshot dimensions

Regional snapshot restore now derives sanitized region size and world half-extent from the incoming snapshot before validating region keys and drainage links. Region-key bounds and drainage adjacency are evaluated using those saved dimensions, rather than the dimensions of whatever world happened to be loaded before restore. The sanitized dimensions are applied only at the restore commit point. This avoids rejecting valid saved region coordinates or discarding valid drainage targets when loading a save created with different regional dimensions. The validation helpers mirror the existing bounded grid and wrap rules; no terrain or hydrology model is changed. No tests or runtime audits were run.

### Research note — safe actor residency constraints (Godot 4.7.2)

The current creature scheduler intentionally adjusts AI and visual cadence without disabling actor physics. Godot 4.7.2 documents that disabling a node's process mode can remove a CollisionObject3D from physics, make a PhysicsBody3D static, or leave it active depending on its disable mode. The engine's physics-processing guidance also distinguishes fixed-step physics from variable-rate idle processing and recommends physics callbacks for collision-driven movement. Therefore, a generic distant-actor `PROCESS_MODE_DISABLED` switch is not a safe residency implementation for Seedrift's CharacterBody3D fauna: a future residency layer must explicitly define collision, gravity/floor contact, velocity integration, and reactivation behavior before it changes process modes. References: https://docs.godotengine.org/en/4.7/classes/class_collisionobject3d.html ; https://docs.godotengine.org/en/4.7/classes/class_node.html . No tests or runtime audits were run.


### Follow-up 2026-12-01 — apply saved dimensions to dormant-record validation

A second region-key validation path in snapshot restore was still checking dormant entity ownership against the currently loaded world's dimensions, even after region records and drainage links had been corrected to use the snapshot's dimensions. Dormant entity records now use the same saved-dimension validator and must still reference a region present in the staged restored region dictionary. This closes the remaining cross-world-dimension validation inconsistency in the dormant-record stage. No tests or runtime audits were run.


### Godot 4.7.2 API revalidation — actor residency constraints — 2026-12-06

The earlier residency warning was rechecked against the Godot 4.7 class reference after the engine migration. The relevant contract remains unchanged: `DISABLE_MODE_REMOVE` removes a `CollisionObject3D` from physics while its node is disabled; `DISABLE_MODE_MAKE_STATIC` makes a `PhysicsBody3D` static; and `DISABLE_MODE_KEEP_ACTIVE` leaves its physics participation unchanged. `CharacterBody3D` remains script-moved, and its `move_and_slide()` method must run from `_physics_process()` (or a method called by it) to use the physics-step delta correctly. The safe-residency conclusion therefore still applies on Godot 4.7.2: do not implement distant-fauna suspension as a generic `PROCESS_MODE_DISABLED` toggle. A future proxy handoff must preserve transform, velocity, floor/contact semantics, behavior and physiology timers, deterministic RNG, identity, save ownership, and collision-safe reactivation.

References (Godot 4.7 documentation):
- https://docs.godotengine.org/en/4.7/classes/class_collisionobject3d.html
- https://docs.godotengine.org/en/4.7/classes/class_characterbody3d.html
- https://docs.godotengine.org/en/4.7/classes/class_node.html

This is an API/documentation revalidation only. It does not implement a residency proxy, change runtime code, or claim a performance improvement.


### Research follow-up 2026-12-01 — CharacterBody3D residency cannot be implemented by generic node disabling

The Godot 4.7.2 API confirms that CharacterBody3D is a scripted character body: it is not moved by physics forces and relies on calls such as move_and_slide() for collision-aware movement. CollisionObject3D's disable modes also have materially different effects when a node enters PROCESS_MODE_DISABLED: remove the object from physics, make a PhysicsBody3D static, or keep it active. Therefore, a distant-actor residency implementation cannot safely use one generic process-mode toggle. Grounded fauna need continued floor/collision integration or a deliberate handoff to a non-CharacterBody3D proxy with persisted position, velocity, behavior timers, and a collision-safe reactivation procedure. The current distance scheduler remains a cadence controller, not a residency manager. References: https://docs.godotengine.org/en/4.7/classes/class_characterbody3d.html ; https://docs.godotengine.org/en/4.3/classes/class_collisionobject3d.html ; https://docs.godotengine.org/en/4.7/classes/class_physicsbody3d.html . No tests or runtime audits were run.


### Follow-up 2026-12-01 — clear all dormant identity index state

`RegionSimulation.clear()` already removed dormant records, per-population ID buckets, counts, and the dormant spatial index, but it left `_dormant_identity_population_keys` populated. That reverse lookup could retain stale identity-to-bucket entries across a reset and undermine later re-registration/cleanup of a reused identity. The reset now clears this reverse map alongside the other derived dormant indexes. No tests or runtime audits were run.


### Follow-up 2026-12-01 — record receiving-side hydrology transfers

Downstream runoff routing previously updated a receiving region's surface-water store but only recorded the transfer in the source region's routed-out ledger. Receiving regions now accumulate `hydrology_routed_in_mm` for each accepted downstream transfer, and the field is included in restore-time ledger sanitization. This makes the internal transfer visible at both ends for regional water-budget diagnostics. It does not by itself establish a complete global water-balance proof; the model still has coarse routing and bounded surface storage. No tests or runtime audits were run.


### Source audit follow-up — exact distant fauna dormancy semantics — 2026-12-02

A direct review of the PR #97 head's `scripts/systems/creature_simulation_manager.gd` clarifies the current distant-fauna behavior. For `CharacterBody3D` actors beyond the sleep radius, the manager saves collision layer/mask and descendant `CollisionShape3D.disabled` states, sets collision participation to zero, hides the known `Visual` node when present, and marks the actor `seedrift_proxy_dormant`. It deliberately does **not** disable the CharacterBody3D's `_physics_process` callback. The manager continues calling `set_simulation_interval` and the species scripts may still execute reduced-rate behavior/physiology and movement code. Thus the present implementation is collision- and presentation-dormant with throttled actor work, not a fully suspended physics body or a true scene-to-proxy handoff. Non-CharacterBody3D fauna additionally have their own idle processing disabled and visibility hidden after collision-shape state is saved.

The distinction matters because a CharacterBody3D commonly relies on fixed-step script movement and `move_and_slide()` for floor/contact behavior. Disabling its physics callback without a validated proxy/grounding handoff risks stale floor state, tunneling, gravity accumulation, invalid wake placement and collision overlap. The next implementation should first measure per-species callback cost, then add a transactional compact proxy for one ordinary fauna class, including saved transform/velocity/behavior/RNG/physiology state, exact rollback, bounded proxy updates and collision-safe wake placement. Named, quest-relevant, scan-persistent or player-modified individuals must remain individually persistent. No code was changed by this audit; no runtime test, benchmark or hardware validation is claimed.


### Source audit follow-up — voxelless editable terrain is not implemented — 2026-12-02

A direct review of the PR #97 head's `scripts/world/planet_sampler.gd`, `scripts/world/cube_sphere_terrain.gd` and `scripts/world/planetary_clipmap.gd` found the current terrain authority is still a deterministic procedural sampler whose output is directly converted into indexed triangle meshes. The cube-sphere path creates `ArrayMesh` surfaces using `Mesh.PRIMITIVE_TRIANGLES`; the player clipmap also builds indexed triangle rings and updates collision from those generated mesh products. The sampler exposes procedural elevation/climate/biome signals but no signed-distance contract, sparse edit composition or edit journal. No sparse edit hierarchy, adaptive error-bounded extraction, or independent collision query against an editable field was found in these inspected paths.

Therefore the research target must not be described as implemented. The current implementation provides a useful deterministic baseline and derived triangle products, but it is not yet a voxelless editable geometry system. The target remains a sparse hierarchical implicit authority composed from the procedural baseline plus localized versioned edits, with triangle meshes retained as disposable render/collision products. The accompanying migration gate defines field semantics, edit ordering, hierarchy, derived render/collision separation, persistence, determinism, failure safety, staged rollout and acceptance tests. This is a bounded source audit of the named files; no code change, runtime test, benchmark or representative hardware validation is claimed by the audit.


### Source audit follow-up — trophic transfer and cross-species evolution — 2026-12-03

A direct audit of `ecosystem.gd`, `region_simulation.gd`, `organism_genome.gd`, `grazer.gd` and `predator.gd` found existing grazing, predator attacks, carcass-to-detritus deposition, bounded detritus scavenging, simplified regional decomposition, four-locus diploid inheritance and climate-trait migration. These are meaningful foundations, but the current predator receives gameplay energy from prey health reduction rather than a measured biomass transfer; grazer death adds a fixed detritus amount; scavenging treats all detritus as one generic substrate; and decomposition's 12/55/33 split spans state variables without a declared shared mass unit or C/N/P composition. The four shared loci (thermal, moisture, mobility, resilience) do not establish species-specific trait architectures or a complete selection loop based on realized survival and reproduction.

The new audit defines distinct energy, biomass, elemental and population/genetic ledgers; an atomic feeding transaction; carcass/substrate state transitions; cohort-level evolution; and conservation, idempotency, deterministic replay and bounded-work acceptance tests. No runtime code was changed and no tests or benchmarks were run. These are bounded source findings, not proof of absence elsewhere in the repository.


### Source audit follow-up — plant resources, pollination and cross-scale reproduction — 2026-12-03

A direct review of `resource_node.gd`, `lumen_moth.gd`, `grazer.gd`, `ecosystem.gd` and `region_simulation.gd` found finite harvest charges, renewable local nectar, persisted moth pollen-species carryover, regional seed-bank production/germination, nutrient-limited flora growth, active deterministic mating and aggregate regional fauna reproduction. The current design is a useful multi-fidelity gameplay ecology, but several quantities and transitions are not yet unified: resource charges are not plant biomass; local resource-node nectar and regional aggregate nectar are separate pools; moth pollination deposits seed-bank amount after same-species visits rather than fertilizing a tracked recipient flower; seed-bank float units have no declared viable-seed interpretation; authored flora identities and anonymous regional growth need a derived total-population partition; and active births/aggregate births require deterministic identity and allele-frequency reconciliation on promotion/demotion. The accompanying audit defines a typed idempotent transaction contract, low-cost regional/patch/active fidelity tiers, and acceptance tests for stock conservation, pollen/seed viability, population/genetic conservation and replay safety. No runtime code was changed; no tests or benchmarks were run. These are bounded findings from the named source files, not proof of absence elsewhere in the repository.


### Regression coverage follow-up — resource stocks and moth pollen — 2026-12-06

Added `tests/resource_pollination_test.gd` to cover finite local nectar withdrawal, harvest-charge depletion, regional flora registration/de-registration, idempotent restoration, regrowth, same-species pollen carryover, cooldown behavior and moth pollen persistence. The test is wired into the PR-triggered terrain/ecology workflow. It intentionally validates the current species-level pollen abstraction; it does not imply flower-level fertilization, viable seed-age accounting, cross-scale nectar stock reconciliation or event-ID idempotency. See `docs/GODOT_4_7_2_MIGRATION_AND_REGRESSION_AUDIT_2026-12-06.md` for the engine migration gates and exact validation status.


### Engine baseline and compatibility follow-up — Godot 4.7.2-stable — 2026-12-06

The project baseline is now Godot 4.7.2-stable with the GL Compatibility renderer. CI setup actions and the standalone art-pipeline validator use the same exact patch. A 4.7.2 regression pass surfaced and repaired detached-node tree lookups, JSON-decoded integral seed validation, atmosphere fungal-biomass aggregation, resource-query fallback, repeated dynamic-actor restoration, stale audio-player casts and offspring parent-spacing checks. The test fixtures were also brought into line with the strict coordinate-region-key and tracked-versus-aggregate identity contracts.

Final regression and rendered review passed on commit fd0b8427791dda7447a72fb5b879c26569f2aa52: playable-slice, genome/inheritance, life-history, resource/pollination, fungal ecology, terrain grounding, GL Compatibility captures and artifact upload all passed. Linux export/build and art-pipeline validation passed on 06eca334b5d359123c1943852cab6d37a38cb43b, which contains the same runtime source; subsequent commits changed only tests and documentation. The migration is validated at the CI/import/build/regression level. It is not a low-end performance certification: no representative hardware benchmark has been run. ObjectDB/resource-leak warnings remain separate diagnostic debt, and expected corrupt-save JSON parse errors plus the Xvfb V-Sync warning remain visible in logs.
