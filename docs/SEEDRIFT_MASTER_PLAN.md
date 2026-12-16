# ISOVYRA Master Implementation Plan

**Repository:** `RamProjector/SRGG`  
**Engine:** Godot 4.7.2-stable, Compatibility renderer  
**Current branch:** `main`  
**Working rule:** one focused change, one validation pass, one published commit

## 1. Mission and scientific priority

ISOVYRA's primary long-term objective is a scientifically grounded reconstruction and forward simulation of physical reality. The intended causal chain begins with explicitly declared and evidence-constrained cosmological boundary conditions, then proceeds through spacetime and fields, particles and matter, cosmic structure, stars, planetary systems, geochemistry, and potentially life. The Godot 4.7.2 exploration experience is a visualization and interactive investigation layer; it is not the authority that defines physical laws or creates physical outcomes.

**Scientific foundations take priority over universe generation.** Do not initialize a new universe or present a generated cosmos as scientifically meaningful until the prerequisite physics, mathematical calculations, assumptions, constants/data provenance, numerical methods, uncertainty, verification, and validation have been researched and implemented to their declared acceptance levels. Gate 0 and fundamental physical/quantum foundations must be closed before an authoritative cosmological generator is started. Metaphysics and philosophy of physics are maintained as a distinct research track: they clarify concepts such as existence, causality, time, laws, and nothingness, but are not to be mislabeled as experimentally established mechanisms.

The existing spherical-planet exploration slice remains part of the repository and should be kept stable. Its current terrain, ecology, scanning, persistence, and presentation systems are an existing interactive prototype, not evidence that the physical universe model is complete. Maintain that slice without allowing gameplay expansion or visual polish to displace the physics-first dependency order.

Repository workflow: make focused commits directly to `main`. Do not create pull requests or feature branches for this project workflow.

## 2. Current architecture

### Focus order — 2026-11-13

The 2026-11-09 clipmap lifecycle work is retained as the current performance baseline, not as permission for speculative cleanup. The latest debug-audit artifact located in the repository history, run `42726088828` on commit `eb87c4b7215d123fab87858e08b2186fe51e1d4f`, passed all bounded assertions with a 7.457 ms worst physics sample against the 8 ms gate. The maximum individual ring build was still 8.875 ms and total ring-build time was 27.749 ms, so those timings remain monitored; they are not themselves a failed physics assertion. The 104 Dummy RenderingServer `mesh_get_surface_count` messages match the upstream Godot issue/repair documented in `docs/seedrift/39_GODOT_43_DUMMY_RENDERER_MESH_LIFETIME_DIAGNOSTIC.md`. The exact ISOVYRA emitter is not proven. Do not add speculative resource-retention code, suppress the messages, weaken assertions, or upgrade the pinned engine solely to clean headless output.

The next active priority remains **camera/terrain continuity after movement**, as established by rendered review `42814877444`. PR #92 corrects the confirmed fixed-`ground_y` mismatch by placing props and biome patches from the clipmap's sampler-derived height. Its 1,117-check test passes, but the new rendered review still shows a dark, visually sparse movement view and corridor patches that read as broad platforms. Therefore source-height alignment is only the first isolated correction, not completion of visual continuity. The next investigation must measure terrain/background contrast and clipmap visibility, then compare camera pitch/height and patch presentation before changing the camera rig or adding body/animation systems. Keep player movement, collision, scan, and save contracts unchanged. The embodied eye-level/bodycam decision remains research-only in document 41 on PR #86; it is not an approved camera implementation.

### Update 2026-11-10 — clipmap lifecycle instrumentation

The clipmap now exposes low-overhead diagnostic counters for rebuild requests, ring mesh builds, queued ring frees, pending ring index, total ring-build time, maximum ring-build time, and the last ring-build time. The bounded audit records these metrics immediately after the forced planetary wrap without turning them into a pass/fail loophole. This is an evidence-only change: it does not alter rebuild cadence, mesh construction, collision, or node lifetime. The next audit must correlate these values with the strict physics sample and the remaining dummy-renderer `mesh_get_surface_count` warnings before any lifecycle optimization is selected.

Audit `42725621751` established the first measurable lifecycle correlation: one forced wrap produced six ring builds, three queued frees, a maximum ring-build time of 10.221 ms, total ring-build time of 35.454 ms, and a 9.255 ms physics worst sample. Three early `mesh_get_surface_count` warnings appeared during the streaming window. The first isolated hypothesis is that outgoing visible rings remain renderer-queryable while their mesh resources are entering deferred deletion. Outgoing rings are now hidden before `queue_free()`; geometry, cadence, collision, and replacement ordering remain unchanged. Keep this change only if the next audit reduces warnings or worst physics without breaking gameplay.

Audit `42726088828` validated the visibility change: every gameplay and reference check passed, worst physics fell to 7.457 ms, maximum ring-build time fell to 8.875 ms, and total ring-build time fell to 27.749 ms. The strict 8 ms physics gate is green again. The dummy renderer still emitted 104 `mesh_get_surface_count` log occurrences, so warning cleanup is not yet solved and must be treated as a separate experiment. The current retained baseline is therefore performance-green but diagnostically noisy; do not combine warning cleanup with ViewRelevanceManager or new content.

### World and planet

- `scripts/world/planetary_world.gd` is the authoritative cyclic-world controller.
- `scripts/world/planet_sampler.gd` is the deterministic source for biome, elevation, ocean, and cave signals.
- `scripts/world/cube_sphere_terrain.gd` supplies the spherical map’s six-face quadtree terrain.
- `scripts/world/planetary_clipmap.gd` supplies player-following concentric local terrain rings.
- `scripts/world/environment_prop_field.gd` creates deterministic procedural 3D environmental props.
- The current surface is a gameplay slice, not a full planet-scale continuous terrain implementation. Preserve that distinction in documentation.


### Update 2026-12-01 — dormant individual fauna physiology

Regional fixed-step advancement now applies a bounded offscreen physiology pass to explicit dormant grazer and predator identities. Their energy, health, age, reproduction cooldown, and accumulated offscreen simulation time continue advancing without keeping scene nodes, collision, navigation, sensory scans, or per-frame AI alive. Regional temperature and moisture stress affect individual condition; starvation and senescence can cause death, which removes the identity from the dormant indexes, decrements its species population, and returns a bounded carcass contribution to regional detritus.

This is deliberately a coarse survival model, not a claim that individual dormant animals continue full behavioral simulation. Their position and behavior state remain persisted rather than navigated while unloaded; lumen moths also continue nectar reserves, health, age, starvation, and senescence using their species-specific authored ranges. Species without an authored individual physiology profile retain their saved state while aggregate regional ecology advances. The regional fixed-step cap and per-region explicit-identity index bound the work. Individual offscreen migration, predation encounters, mating/reproduction, and navigation remain future work.


### Update 2026-11-30 — shared physical surface contract

The feature branch now has a shared `scripts/world/physical_material_library.gd` contract. It defines bounded profiles for organic ground, dry/wet soil, stone, crystal, metal, water, and ice. Profiles contain relative density, hardness, roughness, porosity, elasticity, damping, friction, water content, grain size, and resonance descriptors. These are authored simulation parameters, not measured laboratory constants.

The shared sampler resolves a deterministic `surface_material` from its existing biome, climate, elevation, cave, and ocean-depth outputs. The player caches that sampled material at a 4 Hz refresh cadence, applies its traction to grounded acceleration and top speed, and uses the same material ID to request footsteps. The playable clipmap rings, cube-sphere tiles, and procedural prop materials consume the profile's roughness for rendering. The audio synthesizer derives footstep resonant body tone, filtered contact noise, decay, and scrape from the shared profile. Landing impacts use the same profile for transient noise, low thump, and resonant decay. Water contact selects a separate deterministic fluid-splash synthesizer rather than reusing a generic ground footstep. Grazer alert/flee calls now vary pitch, warble, breath noise, and envelope from quantized thermal, moisture, mobility, and resilience traits, with a bounded phenotype/variant cache. `AudioDirector` provides bounded spatial voice paths and caches generated streams by material and variant; the feature branch registers it as an autoload.

This is the first integrated material-to-physics-to-audio path, not a complete physical acoustics engine. It does not yet derive contact-force impulses from arbitrary collision geometry, model frequency-dependent absorption or room impulse responses, simulate wave propagation, or provide material-aware impacts for props and generalized creature contact. Player landing impact intensity is currently derived from vertical landing speed; water splashes are tied to the sampled player surface rather than simulated fluid displacement. Terrain roughness is currently selected once per clipmap ring/tile from its center sample, not per vertex or collision face. Collision shapes do not yet carry per-surface material IDs; the shared sampler supplies the gameplay surface classification.



### Update 2026-11-30 — deterministic world identity and sparse resource saves

Save schema 3 now records the planet seed, generation version, radius, wrap extent, and wrap margin as a world definition. Restore validates the definition and applies the seed to both the authoritative planetary sampler and the playable clipmap before regional/ecosystem state is restored. Schema-1 saves remain readable because the world definition is optional.

Resource nodes now expose a sparse persistence delta relative to their deterministic scene defaults. Unchanged nodes are omitted; harvested charges, depletion/regrowth time, reduced nectar reserves, and scanned state are stored only when changed. Restore resets every current resource node to its scene defaults and then applies any stored delta, so a node omitted from an older snapshot cannot retain stale in-memory mutations.

Regional simulation snapshots now omit default-valued scalar fields and empty optional stores while preserving required population maps and each region's simulation epoch. This reduces repeated default state without changing the restore schema. This is still not the complete compact-storage target: saves remain JSON, every known region is still represented, resource nodes now use deterministic world/position/species IDs with legacy scene-path restore fallback, and there is no binary compression, independently streamed region file, or generalized sparse terrain-edit journal.



### Update 2026-11-30 — regional hydrology stores

Regional simulation now tracks soil-water and groundwater stores in millimetres of water-equivalent. Weather contributes bounded precipitation; sampled surface porosity and an erosion/elevation runoff proxy influence infiltration and runoff; soil saturation controls percolation; temperature, sunlight, and biomass influence evapotranspiration; groundwater contributes a small baseflow return. Regional moisture now follows both the climate target and the resulting soil-water fraction, so weather and hydrology affect the ecological moisture variable rather than remaining disconnected metadata.

Cumulative precipitation, infiltration, percolation, baseflow, runoff, evapotranspiration, groundwater overflow, routed flow, and exported flow are persisted and exposed through regional metrics. Each region selects its lowest adjacent region from the shared planetary elevation samples; a bounded portion of generated runoff is added to that downstream region's surface-water store, where it can later infiltrate or evaporate. The player-facing surface-material query also reads regional saturation and standing surface water, so hydrology can change traction and synthesized footstep/landing timbre. New fields restore with bounded defaults, preserving older regional snapshots.

This is a coarse regional drainage model, not a full watershed solver. It routes toward one lower neighbor using a slope proxy derived from current erosion/elevation signals rather than a measured terrain gradient. River networks with width/depth, lakes, floodplains, aquifer connectivity, watershed-scale accumulation, and ocean exchange remain unfinished.



### Update 2026-11-30 — seeded spherical tectonic plates

Planet generation version 2 adds `scripts/world/planetary_geology.gd`. A seed-derived set of spherical plates carries tangent drift vectors and continental/oceanic crust descriptors. The sampler finds the nearest plate pair at each direction and derives boundary proximity, convergence, divergence, transform motion, uplift, trench, rift, and volcanism signals. Generation version 2 feeds a restrained tectonic-relief term into elevation, a geothermal contribution into temperature, and boundary stress into the erosion signal. The same sampler is consumed by the authoritative world, playable clipmap, and procedural environment placement.

Planet generation version is now part of the saved world definition. Version 1 remains supported and disables tectonic relief so older saves retain their original elevation field; new worlds use version 2. This is a deterministic tectonic boundary model, not a time-evolving geodynamics solver: plates do not move through geological epochs, and mantle convection, isostatic adjustment, lithosphere thickness, earthquake cycles, and calibrated plate reconstruction are not modeled.


### Update 2026-12-01 — groundwater overflow routing

Regional hydrology now includes groundwater-capacity overflow in generated runoff. Previously, groundwater above the 1,000 mm store cap was recorded in a diagnostic overflow counter but did not enter the downstream routing/export calculation. It now follows the same bounded drainage path as direct runoff, infiltration overflow, and baseflow runoff. The overflow diagnostic remains a component ledger and should not be added again to total runoff when calculating water balance.

### Update 2026-12-01 — indexed resource discovery

Added a second wrapped-XZ spatial hash for nodes in the `resource_nodes` group. Resource membership is registered and removed through scene-tree events, with one startup discovery pass. Grazer forage-target and Lumen Moth nectar-target searches now query only nearby indexed resources rather than enumerating the entire resource group on each search cooldown. Resource implementations that move after registration can call `Ecosystem.update_resource_spatial_position(resource)` to keep the index aligned. Static resource nodes need no per-frame refresh.

This removes the repeated global resource-node scans from those two AI paths. It does not yet provide a general world-query service for every species, and resource position correctness for moving nodes depends on callers notifying the ecosystem. The fallback group scan remains for scenes without the ecosystem service.

### Update 2026-12-01 — bounded ecosystem spatial indexing

The ecosystem's nearby-species spatial hash no longer rebuilds its membership by scanning every creature every 100 ms. Scene-tree add/remove events maintain the indexed actor cache, and position updates run as a 64-actor round-robin batch each rendered frame. Startup registration resolves the planetary world first so deterministic behavior seeds use the actual world seed. This removes the periodic full-group membership scan from the normal update path while preserving the existing wrapped-XZ spatial query contract.

This is bounded index maintenance, not completed player-view residency. Position freshness is eventually consistent for populations larger than one batch, and the creature scheduler still does not independently coordinate physics, collision, navigation, rendering, animation, and audio. The index cache also remains a runtime acceleration structure rather than persisted world state.

### Player and creatures

- `scripts/player/player_controller.gd` owns movement, gravity, jump, sprint, wrapping, and fall recovery.
- `scripts/player/player_visual.gd` builds the assembled explorer suit from native Godot meshes.
- `scripts/player/camera_rig.gd` owns first-person/third-person camera switching.
- `scripts/systems/expedition_controller.gd` owns scan targeting, scan progress, and sample interaction.
- `scripts/creatures/grazer.gd`, `scripts/creatures/grazer_visual.gd`, and `scripts/creatures/lumen_moth.gd` preserve the creature gameplay slice and visual detail.

### State, persistence, and presentation

- `scripts/core/game_state.gd` owns discoveries, map coverage, biome state, and splice progression.
- `scripts/core/save_manager.gd` owns versioned save/load.
- `scripts/systems/inventory.gd` owns typed inventory slots.
- `scripts/systems/splice_manager.gd` owns sample-derived upgrades.
- `scripts/ui/hud.gd` owns HUD presentation, animated icon layers, notifications, and the spherical map viewport.
- `tests/automated_test_runner.gd` is a bounded integration audit. It is invoked deliberately through GitHub Actions; it is not a release gate.

## 3. Non-negotiable invariants

Every future change must preserve these invariants:

1. **One source of planetary truth.** Gameplay, map markers, terrain, biome presentation, and traversal progression use the shared sampler and shared coordinate helpers. Never duplicate a second projection formula in the HUD or a test.
2. **Seam safety.** Crossing the cyclic boundary must not create a large traversal distance or a map discontinuity. Use `wrapped_distance()` and `wrap_coordinate()` rather than raw Euclidean deltas for progression.
3. **No hard biome seams.** Biome color and terrain transitions must be sampler-driven and blended. Do not add per-biome isolated generation code that produces visible cuts.
4. **Playable collision is explicit.** Visual terrain may stream or rebuild, but the inner gameplay ring must always have a valid collision shape and a stable `Collision/CollisionShape3D` path.
5. **Player recovery is safe.** The player must never remain lost below the world after a terrain rebuild. Keep the last safe transform and beacon recovery behavior.
6. **Scan layers remain separated.** Scan targets use the dedicated collision layer. The expedition raycast must not be allowed to hit creature body geometry first.
7. **Typed persistence.** Save data is untrusted input. Restore it into `Array[Dictionary]` and normalized dictionaries; never assign a raw `Variant` array directly to a typed field.
8. **Visual scripts do not own gameplay collisions.** Player and creature visual rigs may be replaced independently of their `CharacterBody3D`, `StaticBody3D`, and scan-target collision nodes.
9. **Audit is diagnostic, not authority.** Fix real game behavior; do not weaken assertions just to turn the audit green. If a check is stale, update its expectation and explain why in the plan and README.
10. **One change at a time.** Avoid mixing new content, architecture rewrites, and unrelated cleanup in one commit.

## 4. Current known state

Latest published commit at the time this document was created:

```text
5785a3805fd0e96ac294c33a41c973dd37141198
Fix scan collision layer and clipmap shape lookup
```

Latest manual debug audit:

```text
Run: 39370507849
Commit: 5785a3805fd0e96ac294c33a41c973dd37141198
Result: failure
```

The audit reached the gameplay suite. The last reported failures included:

- `player_stands_on_floor`
- `clipmap_collision_mesh` in the previous run; the latest correction explicitly names the generated shape and adds a local collision fallback, which must be confirmed by the next run
- `jump_impulse`
- `scan_target_resolves` in the previous run; the latest correction limits the scan mask to layer 4, which must be confirmed
- `load_restores_inventory`
- `frame_worst_budget`
- an early `not enough arguments for format string` runtime diagnostic that still needs exact call-site tracing if it persists

Do not assume a fix worked until a new audit artifact confirms it. The first next action is to download the latest audit artifact and compare the failure list with the list above.

### Update 2026-10-20 — scan target alignment

The latest audit continued to report `scan_target_resolves` and `load_restores_inventory`. The inventory result is downstream because the scan never completed and therefore never inserted the sample. The first-person camera is at approximately world Y 2.1, while the grazer scan sphere originally ended below that ray. The dedicated `Grazer/ScanTarget/Collision` shape is now raised by 0.9 m relative to the grazer body; the visible grazer and its physical body are not changed. The next audit must confirm scan resolution before inventory persistence is evaluated again.

### Update 2026-10-21 — scan aim-assist fallback

Audit `39377519968` still reported `scan_target_resolves`, so collider repositioning alone was insufficient. The expedition controller now tries two small vertical aim-assist rays, offset by -0.6 m and +0.6 m, only after the primary camera ray misses. Both fallback rays preserve the dedicated scan collision mask, player exclusion, and target range. The next audit must confirm target resolution before treating inventory persistence as an independent defect.

### Update 2026-10-21 — aim-assist parser correction

Audit `39519396672` found a Godot 4.3 parser failure in the new fallback: `assist_origin` and `assist_end` could not be inferred. Those variables are now explicitly typed as `Vector3`. The HUD and scan-controller nil errors in that audit are treated as compile-cascade symptoms until the corrected script imports cleanly.

### Update 2026-10-21 — bounded player floor snap

Audit `39519743135` passed import and floor settlement but still failed `jump_impulse` with a negative sampled velocity. The player was being repositioned above the generated inner surface between checks, with no configured snap distance. The main player body now uses a bounded `floor_snap_length` of 0.6 m and the existing 50-degree floor angle limit, allowing reattachment to the clipmap without altering gravity or jump strength.

Audit `39520095855` changed the jump failure from `-2.333` to `0.000`, confirming the floor contact improved but the short synthetic press was still missed by the one-frame `is_action_just_pressed` check. The player controller now latches the jump button edge (`pressed && !was_down`) in addition to Godot's just-pressed query, preventing missed short presses without permitting held-button auto-repeat.

### Update 2026-10-22 — bounded scan-target fallback

Audit `39520436586` confirmed that jump no longer appeared in the failure list, while `scan_target_resolves` remained the first gameplay failure and inventory loss remained downstream. The expedition controller now falls back, only after the primary and vertical assist rays miss, to recursively inspect the current scene for unscanned `ISOVYRAScannable` nodes and accept only the nearest target within range and a forward-camera dot threshold of 0.82. This keeps scan selection bounded and directional rather than selecting arbitrary distant content.

### Update 2026-10-23 — headless scan search root

Audit `39698018826` showed the bounded fallback still returned no target. The audit instantiates the main scene directly under the tree root, so `SceneTree.current_scene` is unset even though the gameplay scene is valid. The fallback now traverses `player.get_parent()` as its scene root, preserving the same range, facing, and unscanned-target constraints.

### Update 2026-10-24 — reacquire scanned targets for sampling

Audit `39876587121` confirmed scan resolution passed, but `sample_enters_inventory` and `sample_unlocks_splice` failed. The fallback was filtering out `target.scanned` nodes, which is correct for discovery selection but prevents the second interaction phase from reacquiring the same target for sampling when the physics ray misses. The fallback now considers both unscanned and scanned targets; the interaction state still chooses scan versus sample from `current_target.scanned`.

### Update 2026-10-25 — cache scan fallback targets

Audit `40043892553` confirmed the scan, sample, splice, and inventory checks passed. The first remaining failure was `physics_worst_budget`: 10.899 ms exceeded the 8 ms diagnostic budget. The fallback target search recursively traversed the complete scene tree on every physics tick after ray misses. It now caches the scannable nodes for the current scene root and reuses that bounded list while retaining the same distance, facing, and validity checks. This reduces repeated tree traversal without weakening scan targeting.

Audit `40145637729` confirmed the average physics cost improved to 2.974 ms, but a one-time cache-build spike raised `physics_worst_budget` to 17.120 ms. The fallback cache is now primed deferred after the controller and scene children finish initialization, so cache construction is outside the measured gameplay physics window. The physics fallback only rebuilds when its scene root changes.

Audit `40248096955` confirmed the cache change preserved all gameplay assertions, but `physics_worst_budget` remained the sole failure at 11.095 ms. The expedition controller now refreshes its raycast and bounded fallback target at most every 0.08 seconds instead of performing up to three physics queries every tick. The first refresh remains immediate, and interaction state continues using the last valid target between refreshes so scanning and sampling remain responsive without weakening range or facing checks.

Audit `40425475724` showed the refresh cadence still allowed a 17.858 ms physics spike. Target acquisition is now performed only while the interact action is held; the first held frame refreshes immediately and subsequent refreshes remain capped at 0.08 seconds. Idle physics no longer performs scan raycasts, while the explicit scan test and active scan/sample loop retain the same target resolution and validation behavior.

Audit `40606663662` still reported only `physics_worst_budget`, at 18.464 ms. The Lumen Moth's orbit, wing phase, transform placement, and `look_at()` were decorative work running in `_physics_process` even though the moth has no gameplay physics dependency. That callback now runs in `_process`, keeping visual animation responsive while removing it from the physics budget.

Audit `40791856478` continued to show the physics outlier and also emitted `not enough arguments for format string` before the test suite. The earliest diagnostic came from HUD percentage labels using `%%` in format expressions. HUD percentage values now format the numeric portion and concatenate the literal percent sign explicitly, removing the ambiguous escape while preserving the displayed text.

Audit `40978158300` showed the format diagnostic persisted, so the correction is broadened within the same HUD startup path: all runtime HUD string formatting operators are removed, including prompt, progress, inventory status, objective, camera mode, and notification strings. These values now use explicit concatenation and zero-padding, eliminating any remaining format-operator ambiguity without changing presentation text.

Audit `41148887445` found the first concrete regression from that change: Godot could not infer the type of the conditional `next_prompt` expression, causing the HUD script to fail import and cascading into HUD/map assertions. The prompt variable now has an explicit `String` type; downstream HUD failures are not treated as independent until the script imports cleanly.

Audit `41255437567` confirmed the HUD imported, but the original `not enough arguments for format string` remained immediately after the first audit checks. The call site was `tests/automated_test_runner.gd`: formatting the empty `missing` Array directly makes Godot interpret it as a format-argument list of length zero. The diagnostic now converts the Array with `str()` before concatenation, keeping the empty success detail and any missing-action detail readable.

Audit `41365257186` cleared the format diagnostic. The first remaining issue was `physics_worst_budget` at 18.392 ms, accompanied by repeated dummy-renderer `mesh_get_surface_count` null warnings during movement. The local clipmap rebuilt all three rings immediately on every focus-cell change and synchronously freed the previous mesh nodes. Rebuilds now have a short coalescing interval, and old rings use `queue_free()` so physics and rendering do not observe synchronously destroyed mesh resources.

Audit `41551131179` showed the same warnings and a 22.600 ms physics outlier, so cadence alone was insufficient. The clipmap now establishes its follow origin on the first observed player position and rebuilds only after a meaningful 4.5 m snapped-focus displacement, in addition to the existing cooldown. Short walk/sprint steps no longer recreate collision terrain; larger traversal still refreshes the local streamed surface.

### Update 2026-11-04 — evidence-backed staggered clipmap streaming

Research compared the remaining failure against Godot's fixed-vs-idle processing model and NVIDIA's geometry-clipmap design. Geometry clipmaps use nested grids that shift incrementally; they do not destroy and recreate every level in one burst. ISOVYRA's previous displacement guard still rebuilt all three rings together, so the update now schedules one ring replacement per idle frame. The current ring remains active until its replacement is attached, then the old node is queued for deletion. This preserves collision continuity while distributing procedural `ArrayMesh` construction across frames. Research sources and limitations are recorded in `docs/SEEDRIFT_RESEARCH_2026-11-04.md`; the next audit must validate the physics worst-case and null-mesh warning count.

Audits `42429061399` and `42429215997` showed the restored staggered path still producing deterministic physics worst-case spikes of 9.238 ms and 11.225 ms, while average physics and frame timing remained healthy. Decorative formations had already disabled their collision shapes, but several global rock, relay, fungus, and root-arch props still remained `StaticBody3D` roots with no collision role. Those roots now use plain `Node3D` when `collision_for_large_props` is false; opt-in collision mode still creates the original static bodies. This preserves the persistent clipmap collision proxy and the 8 ms physics requirement without weakening the audit.

Audit `42429524503` measured 9.168 ms after the decorative-body change, confirming a real improvement but leaving a narrow worst-sample breach. The player controller now recognizes a grounded, zero-input, near-zero-velocity state and avoids a redundant `move_and_slide()` query for that frame. The normal physics path remains unchanged for falling, jumping, movement, sprinting, wrapping, and recovery; the optimization only holds the already-established floor state during idle.

Audit `42429792536` showed the idle shortcut was behaviorally safe but did not reduce the outlier: worst physics measured 10.998 ms. The scene still carried four legacy obstacle-course collision shapes alongside the persistent clipmap proxy. Since the clipmap is now the authoritative playable terrain surface, `ISOVYRAPlanetaryWorld` removes only those legacy `CollisionShape3D` nodes at startup while retaining the visible floor and wall meshes. This avoids duplicate static collision geometry without weakening floor settlement or boundary visuals.

Audit `42430048512` invalidated both follow-up experiments: removing legacy collision shapes raised worst physics to 11.488 ms, and the grounded-idle shortcut had already shown no improvement. Both changes are reverted. The current baseline retains only the measured decorative-body reduction, and the next optimization must target the clipmap mesh lifecycle/null-mesh diagnostics rather than altering player movement or authored scene collisions.

### Update 2026-11-10 — rendered visual review lane

CLI assertions validate loading, gameplay behavior, and timing but cannot prove that the rendered scene is visible, framed correctly, or free of black-screen and missing-asset regressions. A separate `.github/workflows/visual-review.yml` workflow now launches the real main scene under `Xvfb` at 1280×720 with Godot's Compatibility renderer and runs `tests/visual_review_runner.gd`. The runner captures deterministic `startup`, `planetary_wrap`, and `movement` PNGs plus a JSON manifest, and GitHub Actions uploads them as a 30-day artifact. This lane is observational and does not replace the strict CLI audit; it adds human-reviewable rendered evidence before visual polish or asset expansion is accepted.

The first visual run `42814277400` reached the real OpenGL Compatibility renderer and created a valid 1280×720 viewport, but all PNG saves failed with Godot error 7 because `user://visual_review` was not created. This was an emulator harness defect, not evidence of a black screen. The runner now creates the output directory before capture, and the workflow selects Godot's dummy audio driver so ALSA/audio-device noise cannot obscure graphics diagnostics. The next run must produce all three PNGs and a manifest before visual content is judged.

Visual run `42814877444` passed and uploaded all three 1280×720 captures plus its JSON manifest. Human inspection confirms the scene is rendered rather than black: startup shows the HUD, explorer view, props, lights, and biome corridor; planetary wrap shows terrain continuity and ecology metadata; movement shows biome transition feedback and changing environment. The first visual defects are presentation-level: startup HUD text is crowded and clipped near the top/side edges, while the movement capture becomes visually sparse with a large dark background and floating-looking props. The next visual task is therefore **camera/terrain continuity polish after movement**, not more assets or new simulation tiers. The emulator remains a required review gate alongside CLI tests.

### Update 2026-11-13 — sampled terrain grounding

The rendered review `42814877444` showed the local movement view becoming sparse, with several formations appearing detached from the visible surface. The source cause was confirmed: the clipmap's visible mesh uses `ISOVYRAPlanetSampler.elevation * elevation_scale - 0.12`, while the environment field and all twelve corridor patches used the constant exported `ground_y`. PR [#92](https://github.com/RamProjector/SRGG/pull/92) adds a read-only visual-height query to the clipmap, places generated prop roots and corridor props on that sampled surface, and builds each corridor patch as an 8×8 sampled `ArrayMesh` grid. Spore motes retain their intentional 0.8 m hover offset. The fallback `ground_y` remains available when the field is instantiated without a playable clipmap.

Validation on PR #92:
- Focused Godot 4.3 workflow [43407779748](https://github.com/RamProjector/SRGG/actions/runs/43407779748) passed **1,117 surface-alignment checks** after project import.
- Combined grounding and rendered-review workflow [43408468435](https://github.com/RamProjector/SRGG/actions/runs/43408468435) repeated the test successfully and captured all three 1280×720 Compatibility screenshots with no capture errors. Artifact: [terrain grounding and visual review](https://github.com/RamProjector/SRGG/actions/runs/43408468435/artifacts/14028277047).
- Human inspection of the new artifact shows the movement view is still dark and sparse, while the biome corridor patches still read as broad platforms. The source-height assertions prove that the dressing follows the sampler; they do not prove that the terrain is sufficiently visible, that every rendered triangle is visually indistinguishable from the sample surface, or that the flat collision proxy conforms to the terrain.
- Full Linux import/export workflow [43408468221](https://github.com/RamProjector/SRGG/actions/runs/43408468221) completed successfully and uploaded a Linux build artifact. The release-publication step was correctly skipped for a PR branch.
- The full-build log still reports the pre-existing five-argument `add_item()` parse errors in `tests/loop_test.gd`, four Warden animation `.tres` parse errors, and Dummy RenderingServer mesh warnings. These are not caused by PR #92; the related fixes remain in separate open PRs #90 and #91.
- Keep PR #92 in draft: it is a valid source-alignment correction, but it is not yet a complete visual-continuity fix. The next task is to measure terrain/background contrast and camera framing and then adjust the corridor patch presentation in a separate, reviewed change. The clipmap collision proxy remains flat; this change does not claim terrain collision or foot-IK support.

### Update 2026-11-04 — Expedition Progression 2.0

The playable loop now has a persistent planetary expedition layer rather than treating scanning, sampling, mapping, and traversal as disconnected checks. `GameState` tracks the current mission stage, expedition rank, total route distance, and discovered biome count. The stage advances from first contact, to sample return, to map crafting, and then to planetary survey. Biome discovery and map coverage contribute to rank milestones, and the HUD presents rank, charted biomes, and coverage alongside the current camera and biome. Save-map snapshots now preserve the expedition layer, and the audit asserts that rank, biome, and route tracking are available. This is additive: player movement, scan targeting, inventory, save/load, and the existing map remain authoritative.
### Update 2026-11-04 — persistent collision proxy for red-main physics spike

Audit `41819233177` verified the progression milestone and all core gameplay checks, but `physics_worst_budget` remained red at 22.828 ms while the average was only 3.703 ms. The spike was caused by replacing the inner clipmap's `StaticBody3D` collision hierarchy along with each visual ring refresh. The inner collision is now a persistent proxy that moves with the snapped focus; visual rings can stream independently without creating and freeing physics bodies. The existing `Collision/CollisionShape3D` path is preserved for diagnostics and gameplay compatibility.

The repository page continued to show an X because the separate `ISOVYRA Build and Release` workflow failed after the debug audit passed. Its log showed Godot 4.3 export templates were missing on the GitHub runner, so the Linux export never started. The workflow now sets `include-templates: true` on `chickensoft-games/setup-godot@v2`, matching the action's documented input and allowing the configured `Linux/X11` export to run.

### Research 2026-11-05 — connected planetary environments

Comparative research across No Man's Sky, Minecraft, Astroneer, Starbound, and Elite Dangerous supports a shared architecture: continuous sphere-space terrain/climate fields define geography; deterministic hierarchical seeds add formations; nearby-only streaming, collision, and simulation control cost. The exact commercial biome formulas and caches are not public and are not treated as facts. ISOVYRA's next environment milestone is **Climate Field Visualization and Connected Biome Scores**: extend the shared sampler with explicit temperature, moisture, and elevation bands; derive blended biome suitability with minimum region scale and boundary hysteresis; visualize the fields; and add golden-seed seam/revisit tests before adding more random props or creatures. Full findings, citations, invariants, and optimization recommendations are in `docs/SEEDRIFT_PLANET_GENERATION_RESEARCH_2026-11-05.md`.

### Update 2026-11-05 — climate-driven starter asset corridor

The first asset-backed implementation of that architecture is now in place without waiting for a large imported-asset library. `PlanetSampler` adds deterministic temperature, moisture, erosion, elevation-band, and twelve-biome suitability outputs. `BiomeAssetRegistry` maps those climate biomes to the existing procedural rock, crystal, reed, relay, fungus, root, pool, and spore assets; the environment field now chooses categories from the sampled biome while retaining a deterministic starter set for audit coverage. This keeps the current game visually playable and gives future GLB assets a registry replacement point rather than hard-coding meshes into climate logic. The audit now checks climate ranges, deterministic biome scores, and the shared asset-selection path.

### Update 2026-11-05 — Aurora Tundra to Crystal Canopy to Fungal Wetland corridor

The environment field now builds a visible three-zone starter corridor from reusable procedural assets. Each zone has a biome identity, climate-tinted ground patch, emissive profile, floating biome label, and deterministic formation kit: cold rock/crystal/relay for Aurora Tundra, crystals/roots/spores for Crystal Canopy, and fungi/pools/reeds/spores for Fungal Wetland. The corridor is additive to the existing 40-prop field, so the previous count and spawn-clearance invariants remain intact. The audit now verifies all three corridor zones exist; future imported models can replace the registry categories without changing corridor layout or climate logic.

### Update 2026-11-06 — six-biome environment corridor

The corridor is expanded to six connected starter zones: Aurora Tundra, Crystal Canopy, Fungal Wetland, Tidewater Expanse, Saltwind Dunes, and Hollowroot Caverns. The additional zones reuse the procedural starter library with distinct water/reed, dry rock/crystal, and root/fungus formation kits, palette, emission, and labels. The previous audit identified a naming mismatch caused by title-casing biome IDs (`Aurora Tundra` instead of the stable ID `aurora_tundra`); generated node names now preserve the canonical biome ID, and the audit checks all six exact IDs. The same audit still reported the independent physics worst-case spike at 13.104 ms, which remains a separate next fix rather than being hidden by the corridor expansion.

The six-zone audit `42134576482` kept every gameplay assertion passing but measured a 15.806 ms physics worst case and repeated null-mesh warnings. Corridor formations are presentation assets, not gameplay obstacles, so their collision objects are now disabled recursively while the original deterministic field retains its gameplay collision policy. This keeps the richer environment visible without registering decorative corridor bodies in the physics world.

### Update 2026-11-07 — full twelve-biome starter atlas

The visible starter environment now exposes all twelve biome identities defined by the shared planet sampler. The original six-zone north row remains intact, and a second deterministic row adds Bloomfields, Relay Scar, Twilight Ridge, Ember Mire, Deepsea Shelf, and Crystal Grotto with distinct palette, emission, and formation kits. The automated audit now checks all twelve canonical corridor node IDs. The latest physics optimization audit remains independently tracked: biome breadth is expanded without treating the unresolved physics worst-case budget as passed.

### Update 2026-11-07 — twelve-biome visual polish pass

All twelve zones now consume centralized `BiomeAssetRegistry` visual profiles instead of relying only on call-site colors. Each profile provides a display name, climate/ecology tagline, ground palette, and emission accent. Zone presentation now includes consistent emissive boundary strips, a larger biome title, and a secondary climate tagline while preserving visual-only corridor collision policy. The audit verifies every zone carries its profile metadata. This is presentation polish, not a claim that the procedural starter meshes are final production assets; imported models can still replace registry categories later.

### Update 2026-11-07 — biome ecology stack foundation

A biome is more than a color patch. `BiomeAssetRegistry` now defines fauna rosters, flora families, resource type, hazard, and landmark role for all twelve biomes. Each generated zone attaches that ecology contract as metadata and displays a lightweight in-world readout for its representative fauna, flora, and hazard. The current live fauna remains the existing Grazer and Lumen Moth; this update establishes the deterministic habitat contract that future fauna variants and spawn budgets will consume, rather than falsely claiming twelve finished animal ecosystems. The audit verifies complete ecology metadata on every zone.

### Research 2026-11-07 — real environment systems architecture

Research confirms that a robust procedural environment is normally a staged pipeline, not a single biome generator: terrain/climate, hydrology and underground features, structures, flora/resources, population, and presentation are separate passes over shared deterministic data. Minecraft's official documentation describes terrain, biome, structure, feature, sky, and mob passes; No Man's Sky's public GDC description describes voxel generation through polygonization, texturing, population, and simulation; Elite Dangerous documents hierarchical planetary data, cube-face quadtrees, separate physics patches, unique IDs, and prioritized streaming; Epic documents distance-based grid-cell streaming; Godot documents fixed physics, thread safety, navigation synchronization, and MultiMesh instancing. The recommended ISOVYRA model is aggregate/proxy/individual ecology tiers, not full-planet AI. Full evidence, limits, and the implementation order are recorded in `docs/SEEDRIFT_ENVIRONMENT_SYSTEMS_RESEARCH_2026-11-07.md`.

### Research 2026-11-07 — player-view simulation bubble

Research into GTA VI, GTA V technical analysis, Rockstar production reporting, and open-world streaming confirms the practical pattern: rich local simulation surrounded by lower-frequency proxy state and persistent world facts. Rockstar's exact cell sizes, engine internals, AI tick rates, and persistence algorithms are proprietary; GTA VI footage and reporting are evidence of visible goals and outcomes, not proof of those private implementation details. ISOVYRA's next systems milestone is a centralized `ViewRelevanceManager` that prioritizes cells and actors using camera, distance, velocity, mission, interaction, and event relevance; separates render, collision, AI, navigation, audio, and persistence residency; and promotes fauna from aggregate/proxy state to individual actors only near the player. Full findings and the proposed cell state machine are recorded in `docs/SEEDRIFT_PLAYER_VIEW_SIMULATION_RESEARCH_2026-11-07.md`.

### Update 2026-11-08 — decorative environment collision budget

The current main audit passes the complete gameplay suite and frame budget, but `physics_worst_budget` remains the first and only failing assertion at 10.935 ms. The remaining environment field creates many decorative `StaticBody3D` collision shapes, including relay and giant-fungus bodies that were not covered by the earlier corridor-only collision disable. These formations have no interaction, scan, or traversal requirement; their collision registration adds physics-server broadphase work without improving the playable slice. Decorative environment collision is now disabled by default and all remaining large-prop shapes are gated by the same explicit opt-in. The persistent clipmap collision proxy and authored gameplay bodies remain authoritative. The next audit must confirm the worst-case physics sample and null-mesh diagnostics before adding the viewpoint relevance manager.

Audit `42428467333` confirms the focused fix: physics worst-case improved from 10.935 ms to 7.117 ms, average physics time is 1.708 ms, frame worst-case is 0.379 ms, and `failure_count` is 0. The audit still emits 104 dummy-renderer `mesh_get_surface_count` null-mesh diagnostics during startup and movement. These warnings are now the first diagnostic cleanup target; do not treat the green assertion result as permission to add more active simulation until the transient mesh lifecycle is understood.

The null-mesh diagnostics begin when the forced planetary wrap schedules clipmap ring streaming. An experiment that reused existing ring nodes and replaced mesh/material content in place did not pass the stability gate: audit `42428799656` kept gameplay green but raised physics worst-case time from 7.117 ms to 11.083 ms. The experiment is reverted to the known-green staggered replacement path, which creates one replacement ring per idle frame and queues the previous node only after the replacement is attached. The null-mesh warning remains a non-failing diagnostic; preserving the measured physics budget takes priority over speculative renderer-lifecycle cleanup.

## 5. Foolproof implementation order

### Phase A — establish a trustworthy baseline

1. Download the newest `debug-audit` artifact.
2. Record the first failure, exact file/line if available, and whether it is a parser error, runtime error, assertion failure, or performance regression.
3. Reproduce locally only after importing the project and rebuilding the Godot class cache. A local parse failure caused by missing restored files or a stale cache is not evidence of a game regression.
4. Confirm the repository contains the complete project tree before publishing. A publisher that uploads only a partial tree can create false CI failures.

### Phase B — stabilize the playable loop

Fix in this order, one commit per focused change:

1. Player spawn and floor settlement.
2. Inner clipmap collision existence and alignment.
3. Jump impulse and gravity.
4. Walk and sprint speed separation.
5. Scan ray resolution and scan completion.
6. Sample insertion, splice unlock, and inventory persistence.
7. Camera toggling and player presentation.
8. HUD/map loading and marker projection.
9. Frame-time and terrain rebuild budget.

After each fix, run static validation, publish, invoke the manual audit, and compare the new failure list. Do not fix later failures while an earlier parser or scene-load failure is still present.

### Phase C — polish without destabilizing

Only after the core loop is reliable:

- Add environment props by biome category with deterministic seeds.
- Add creature behavior and animation states behind stable gameplay interfaces.
- Add ocean and cave traversal as explicit surface modes, not only color bands.
- Add map fog-of-war and survey beacons using the shared planetary coordinate API.
- Add streaming budgets and object pooling after measuring frame and physics time.
- Replace procedural visual rigs with imported assets only when the collision and scan contracts remain unchanged.

### Phase D — content expansion

Content additions must include:

- a discovery ID and sample item ID
- a scannable collision target on the dedicated scan layer
- deterministic placement or an explicit authored transform
- a visual asset or procedural visual builder
- an interaction/persistence path if the item affects progression
- an audit assertion
- README/catalog documentation

## 6. Validation protocol

### Before editing

```bash
cd /home/ubuntu/SRGG-remote
git status --short || true
find scripts scenes tests assets -type f | sort
```

Inspect the relevant script, scene binding, and existing audit assertion. Do not guess node paths.

### Static validation

```bash
cd /home/ubuntu/SRGG-remote
find scripts tests -name '*.gd' -print0 | while IFS= read -r -d '' f; do
  expand -t 4 "$f" > "$f.tmp" && mv "$f.tmp" "$f"
done
git diff --check 2>/dev/null || true
python3 -m py_compile /home/ubuntu/publish_pipeline.py
```

If the workspace has no `.git` directory, use the scripted publisher and validate file presence with explicit `test -s` checks. Never interpret the missing local Git metadata as a game failure.

### Publish and audit

The repository uses `/home/ubuntu/publish_pipeline.py`, which creates a Git tree and advances `main`. The temporary token file is created only for the command and removed immediately afterward:

```bash
mkdir -p /home/ubuntu/upload
gh auth token > /home/ubuntu/upload/keys.txt
chmod 600 /home/ubuntu/upload/keys.txt
python3 /home/ubuntu/publish_pipeline.py
rm -f /home/ubuntu/upload/keys.txt
gh workflow run debug-audit.yml --repo RamProjector/SRGG --ref main
```

Never print or commit token contents. The debug audit is manual-only. A failed audit does not automatically block the build; it produces downloadable artifacts for diagnosis.

### Artifact triage

```bash
gh run list --repo RamProjector/SRGG --workflow debug-audit.yml --limit 3 --json databaseId,status,conclusion,headSha
gh run download RUN_ID --repo RamProjector/SRGG --dir /tmp/seedrift-audit-RUN_ID
rg -n -i 'SCRIPT ERROR|Parse Error|ERROR: FAIL|FAIL:|Invalid|not enough arguments|Trying to assign' /tmp/seedrift-audit-RUN_ID
```

Classify each result:

- **Parser/import:** fix the script or resource dependency first.
- **Scene/runtime:** inspect node paths, initialization order, collision layers, and null resources.
- **Gameplay assertion:** fix behavior or update a stale test with evidence.
- **Performance:** profile and reduce rebuild/allocation cost; do not simply raise the budget.
- **CI/auth:** separate infrastructure errors from game errors.

## 7. Definition of done

The vertical slice is stable when:

- the main scene imports without parser errors;
- the player remains on the local surface after spawn and terrain rebuild;
- walk, sprint, jump, camera toggle, and seam wrapping work;
- scan resolves the intended target, completes, collects a sample, and unlocks the expected splice;
- save/load restores player position, inventory, splices, and map state;
- the spherical map loads with terrain, biome colors, player marker, and beacon marker;
- the manual audit completes with no unexplained failures;
- the frame budget is measured and any exceptions are documented;
- generated content remains deterministic for the same seed;
- the build workflow can export independently of the diagnostic audit.

## 8. Change log protocol

For every published change, record in the final response and, when materially important, in this file:

- commit SHA
- concise purpose
- files changed
- validation performed
- audit run ID and result
- remaining failures and the single next priority

Do not claim that a model is fully animated or production-ready unless the repository contains the required rig, animation resources, and runtime wiring. Procedural meshes are assembled 3D visuals, not authored character models.


### Update 2026-11-29 — clipmap visibility and terrain regression

PR [#96](https://github.com/RamProjector/SRGG/pull/96) removed the obsolete `tests/loop_test.gd` script. It referenced autoloads no longer present in `project.godot` and called the current inventory API with an invalid five-argument signature, causing import-time parser errors. The active integration runner was not weakened.

PR [#92](https://github.com/RamProjector/SRGG/pull/92) now addresses the rendered clipmap visibility defects found during the 2026-11-29 review:
- Environment props and biome corridor patches use the same sampler-derived visual height as the clipmap.
- Clipmap material uses white albedo with sampler-generated biome vertex colors, avoiding a second multiplication of the palette.
- Initial visual rings and the collision proxy are centered on the actual player spawn after the player group is available.
- Clipmap triangle indices now use Godot's clockwise front-face winding, so the top surface is not removed by back-face culling.
- The focused test checks the material, initial focus, triangle winding, prop/patch heights, X/Z wrap seams, and the no-clipmap `ground_y` fallback.

Validation on PR #92 head `67e4df65b16a04194ab50857bffcc3aba79a2ed1`:
- Full playable-slice suite: **176 checks, 0 failures**. Average physics 1.403 ms; worst physics 6.921 ms against the strict 8 ms budget. Average process 0.314 ms; worst process 0.437 ms against 16.7 ms.
- Focused terrain suite: **1,132 checks passed**.
- Godot 4.3 import and Linux export passed.
- Rendered Compatibility review saved startup, movement, and planetary-wrap captures at 1280×720. The terrain surface is now visible and follows the player through the tested wrap state.
- Workflow runs: [full terrain + playable-slice validation](https://github.com/RamProjector/SRGG/actions/runs/46236407253), [Linux build](https://github.com/RamProjector/SRGG/actions/runs/46236407285), [review artifact](https://github.com/RamProjector/SRGG/actions/runs/46236407253/artifacts/15300571039).

An earlier run on commit `adfa94058c18a380acde4c0cc093654fa2a46700` recorded a 10.866 ms worst-physics outlier and failed the 8 ms gate. The subsequent full run on the current head passed at 6.921 ms; the budget was not raised. Keep monitoring this metric rather than treating one successful sample as proof of a permanent margin.

Remaining limitations: terrain collision is still represented by the existing flat gameplay proxy, and the low-poly seam/biome-patch/prop presentation still needs a separate art-direction pass. Do not claim full terrain collision, foot IK, or final AAA presentation. The next priority is camera and environment presentation review, with the current player movement, scan, save, and world-wrap contracts preserved.


### Update 2026-11-30 — aggregate detritivore guild and nutrient recycling

The regional food web now includes an optional aggregate detritivore guild. When a region has detritivores, they consume a bounded share of available detritus, return part of processed material as organic waste and part as mineral nutrients, and use food availability to drive deterministic population growth or starvation. Starvation deaths return organic matter to the detritus pool. Population counts and growth/mortality remainders use the existing generic regional population and persistence dictionaries; no per-organism scene nodes are created. Regional metrics expose the detritivore population total.

Validation on head `fe85628aa897a19c9a9c2dfd422b951e4dfe8497`:
- Full playable-slice, genome/inheritance, life-history, fungal ecology (including detritivore feeding, nutrient return, starvation, and carcass recycling), and terrain-grounding regressions passed.
- Rendered Compatibility review and artifact upload passed.
- Godot 4.3 Linux build/export passed.
- Art-pipeline validation passed.

This is an aggregate ecological guild, not a fully modeled detritivore creature species with individual genetics, animation, or active scene behavior. Further work should add additional nutrient pathways only when their mass/energy transfers and persistence can be tested.


### Update 2026-11-30 — bounded creature-tier scheduling

The active creature distance-tier manager now uses a round-robin work budget: at most 32 cached creatures have their wrapped player distance and simulation interval recalculated per rendered frame. The cursor advances across batches so actors later in the cache are eventually serviced. Creature membership is now tracked through SceneTree node-added/node-removed events after one startup group scan; runtime no longer performs periodic O(N) group rescans. Cache deletion uses swap-remove plus an instance-ID index so removal is O(1) and repairs the round-robin cursor. Added integration coverage for live actor registration and removal. This still does not throttle every physics callback: creature scripts retain their own movement/physics behavior while their expensive decision/physiology updates use the assigned interval. Scheduler metrics expose cached count, cursor, per-frame budget, last-frame processed count, and cumulative rate updates.

Regression coverage checks the batch cap, wrap-around, complete round-robin coverage, and empty-cache behavior. This is a bounded distance-tier update pass, not the complete player-view simulation bubble: actor residency, render/collision/navigation/audio separation, per-region relevance priority, and incremental registration remain outstanding. The one-second group-cache rebuild is still an O(N) scan and should be profiled before increasing population caps.

Validation on code head `c2995dda558c8bf3864b4d1418d4cd8f06ea7598`:
- Full playable-slice regression: passed.
- Organism genome/inheritance: 52 checks, 0 failures.
- Organism life-history: 36 checks, 0 failures.
- Regional fungal ecology: 88 checks, 0 failures.
- Terrain grounding: passed.
- Rendered Compatibility capture and artifact upload: passed.
- Godot 4.3 Linux build/export: passed.
- Shader, VFX budget, and LOD validation: passed.

The headless runner reports performance metrics but explicitly marks physics/frame budgets as not enforced under headless execution. Its observed values were 17.672 ms average / 31.887 ms worst physics and 10.576 ms average / 20.808 ms worst frame. These are not representative hardware measurements and do not establish that the 8 ms physics or 16.7 ms frame targets are met. Representative-device profiling remains required.

The same run still logged 506 dummy-renderer `mesh_get_surface_count` null-mesh messages and ObjectDB/resource-leak warnings (including two resources still in use at one test-process exit). They remain unresolved diagnostics; successful CI and rendered captures do not make them clean-runtime results. The manual debug-audit workflow was not run.


### Update 2026-11-30 — event-driven creature residency cache

The creature distance-tier manager no longer rebuilds its group cache on a timer. It performs one startup discovery pass, then listens to SceneTree `node_added` and `node_removed` signals. Registration is deferred so creature scripts that join the `creatures` group in `_ready()` are visible. Removed actors are deleted from the cache with swap-remove and an instance-ID-to-index map; the round-robin cursor is repaired after removals. Detached actors are rejected by the deferred registration callback.

New integration checks add a live Grazer and verify it appears in the manager metrics, then queue its removal and verify the cache returns to baseline. This reduces repeated full-scene scans, but does not disable actor physics callbacks: existing creature scripts still run movement/collision callbacks while their behavior/physiology updates are interval-throttled. A complete player-view bubble still needs a deliberate active-vs-proxy representation and collision policy; it must not be approximated by hiding or despawning gameplay actors.


### Update 2026-11-30 — nutrient-limited active fungal growth

Active fungal colony growth now withdraws a bounded amount of mineral nutrient from its region. The regional simulation exposes validated `add_nutrients` and atomic `consume_nutrients` operations; colony growth is limited to the biomass increment supported by nutrients actually consumed. This closes a previous material-input gap where an active colony could increase biomass without drawing on a regional resource pool. Dry-condition colony decay continues to return a fraction of lost biomass to detritus.

Regression coverage creates one nutrient-rich colony and verifies growth plus nutrient withdrawal, then creates a separate nutrient-starved colony and verifies it cannot grow from an empty reserve. The aggregate dormant fungal guild remains a separate process and continues to consume detritus and return nutrients through the regional fixed-step simulation.


### Latest validation — 2026-11-30

Validated code head: `1a2243d036dff9c5e4038be254318037640ce111`.

- Full playable-slice regression: passed, including event-driven creature manager registration and removal, swap-remove index repair, and round-robin cache safety.
- Organism genome/inheritance: **52 checks, 0 failures**.
- Organism life-history: **36 checks, 0 failures**.
- Regional fungal ecology: **95 checks, 0 failures**, including nutrient-supported active fungal growth, exact biomass-to-nutrient cost, zero-nutrient growth prevention, and no overcharge at the biomass cap.
- Terrain grounding and rendered Compatibility review/capture: passed; artifact uploaded.
- Godot 4.3 Linux import/export: passed.
- Art-pipeline shader, VFX-budget, and LOD validation: passed.

Headless timing is not enforced and is not a hardware verdict: physics averaged **18.663 ms** (36.756 ms worst) against the 8 ms target; frame time averaged **12.695 ms** (24.872 ms worst) against the 16.7 ms target. Representative-device profiling remains required. The run still emitted **506** dummy-renderer null-mesh messages, four outside-tree transform errors, and ObjectDB leak warnings. These diagnostics remain unresolved despite successful test/build/render workflows. The manual debug-audit workflow was not run.


### Update 2026-11-30 — bounded LOD scheduling and transition safety

The distance-based LOD manager now recalculates at most 32 registered LOD groups per update by default, retaining the existing 0.15-second cadence and hysteresis. Groups are serviced with a round-robin cursor, so large prop/creature LOD registries do not trigger one unbounded distance pass. Scheduler metrics expose group count, cursor, configured budget, last processed count, and cumulative updates. LOD transitions are clamped to the number of detail nodes actually registered; the prior distance table could otherwise select a level that a short LOD group did not own. Transition logic is isolated as a pure policy and tested for clamping, near upgrades, one-tier downgrade behavior, fairness, and empty inputs.

### Latest combined validation — 2026-11-30

Validated code head: `4a5bed49ee4845906ba1aecb59a235a30a59d584`.

- Full playable-slice regression: passed, including event-driven creature registration/removal, creature-cache swap removal, and bounded LOD scheduler regressions.
- Organism genome/inheritance: **52 checks, 0 failures**.
- Organism life-history: **36 checks, 0 failures**.
- Regional fungal ecology: **95 checks, 0 failures**.
- Terrain grounding: passed, including **4,718** prop/surface alignment checks.
- Compatibility rendered review/capture and artifact upload: passed.
- Godot 4.3 Linux import/export: passed.
- Art-pipeline shader, VFX-budget, and LOD validation: passed.

Headless measurements remain explicitly unenforced and are not hardware performance results: physics averaged **17.275 ms** (30.931 ms worst) against the 8 ms target; frame time averaged **9.532 ms** (18.643 ms worst) against 16.7 ms. Device profiling is still required. The headless import/test run still logged 506 dummy-renderer null-mesh messages, four outside-tree transform errors, and ObjectDB/resource-leak warnings. They remain unresolved; successful CI/render capture does not imply clean runtime diagnostics. The manual debug-audit workflow was not run.


### Update 2026-12-01 — defensive LOD profile handling

The distance LOD manager now filters invalid level references during registration and normalizes each group's distance thresholds to a finite, non-negative, strictly increasing curve with one threshold per retained level. Missing or invalid authored thresholds use the default progression, extended for groups with more than four levels. Applying a level clamps the requested index to the group's actual level count and skips freed level nodes safely. This prevents malformed inspector arrays or stale level references from producing invalid LOD transitions.

This does not complete the player-view simulation bubble. LOD still changes visual visibility only; it does not independently promote aggregate populations into scene actors or manage collision, navigation, physics, and audio residency. Those systems must remain separate from visual LOD so distant gameplay actors are not silently hidden or despawned as a substitute for proxy simulation.


### Update 2026-12-01 — regional restore key validation

Regional snapshot restore now rejects region entries whose keys are malformed or outside the configured finite world grid. Persisted drainage targets are retained only when the target itself is a valid in-grid region key and is orthogonally adjacent under the world's wrap rules. Invalid or stale drainage targets are cleared rather than creating out-of-grid regional state during runoff routing. This is input/state validation only; it does not change the hydrology model or claim a complete river network.


### Update 2026-12-01 — bounded scheduler cache lifecycle

The creature simulation scheduler now prunes stale registrations encountered within its existing round-robin batch: freed cache slots, detached actors, actors removed from the creature group, and actors that no longer expose the simulation-interval contract are removed rather than consuming future scheduling budget indefinitely. Pruning is deferred until the stable batch has been processed; freed slots are removed in descending index order and live entries use swap-remove, preserving bounded per-frame discovery and O(1) live-entry removal.

The visual LOD manager now detects groups with freed or detached level nodes during its existing bounded batch and unregisters those groups, preventing invalid scene references from occupying the LOD rotation forever. Neither change hides or despawns gameplay actors as a residency substitute. They improve scheduler lifecycle correctness but do not implement the missing actor/proxy promotion system or physics, collision, navigation, and audio residency controls.


### Update 2026-12-01 — bounded nearby population promotion

Regional simulation now exposes a nearby dormant-population query that returns explicit dormant individuals within the requested wrapped radius and bounded aggregate proxies for nearby regions, with a caller-supplied result cap. Aggregate counts subtract all explicit identities in the relevant regions (including explicit records outside the immediate radius) so a query does not double-count saved individuals as anonymous population. Ecosystem reactivation uses this query with a 32-record promotion window and retains the previous global-query fallback for compatibility.

This reduces global dormant-record materialization and bounds how many candidate records the ecosystem can consider in one spawn attempt. It does not yet provide a persistent spatial index over dormant identities, continuous aggregate migration of individual state, or a complete simulation-bubble residency system. Aggregate proxies remain regional summaries, not fully simulated individual actors.


### Update 2026-12-01 — indexed dormant identity residency

Dormant persistent fauna identities now have their own `ISOVYRASpatialIndex` in regional simulation. Storing, claiming, migrating, starvation removal, restore, and reset maintain the index and a per-region/species explicit-identity count. Nearby promotion queries retrieve explicit dormant identities from the XZ spatial hash rather than scanning every dormant record; aggregate population proxies subtract the maintained explicit count without rebuilding that count from the full identity table. The index is derived runtime state and is rebuilt from the saved dormant records after restore. Metrics expose index record count and the number of tracked region/species count keys.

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


### Dec 1, 2026 — Predator visual activity separated
- Rift stalker visual rigs now receive an independent distance-tier cadence through `set_visual_simulation_interval`, rather than inheriting the AI/physiology interval.
- Predator visual animation is advanced from its own bounded `_process` accumulator; the physics/AI callback no longer advances visual rigs as a side effect of an AI tick.
- The creature scheduler already supplies the separate visual interval. CharacterBody3D physics and collision remain active at every physics tick; this change does not claim physics residency or collision LOD.
- Remaining simulation-bubble work includes independent physics/collision/navigation/audio residency and aggregate-to-individual actor promotion. No tests or runtime profiling were run for this change.

- Lumen moth wing phase accumulation now runs only when its independent visual cadence fires; accumulated visual time is applied in one bounded step rather than doing phase work every rendered frame.


### Dec 1, 2026 — Dormant identity buckets
- Added a derived region/species-to-identity bucket index alongside the dormant spatial hash and count ledger.
- Dormant claims, anonymous proxy claims, migration, mortality cleanup, and aggregate enumeration now use the bucket/count indexes instead of repeatedly scanning every dormant identity.
- The bucket index is rebuilt from canonical dormant records after restore and cleared with runtime state; it is not serialized separately.
- This reduces repeated full-population scans but does not remove all global enumeration: full save snapshots and diagnostic listing still intentionally enumerate canonical records.

- Nearby dormant identity candidates are sorted by persistent ID before the bounded promotion pass, keeping reactivation selection deterministic when spatial-hash bucket iteration order differs.


### Dec 1, 2026 — Predator vocal identity
- Rift stalker growls now route through the phenotype-driven procedural creature-call synthesizer using the predator timbre and a dedicated spatial `Predator_Growl` event, rather than reusing the grazer call event.
- The event retains the bounded creature voice pool and cached synthesized streams. Full acoustic propagation and broader creature vocal behavior remain unfinished.


### Dec 1, 2026 — Dormant identity capacity safety
- Persistent individual identities are no longer silently collapsed into anonymous regional counts when the dormant-record cap is full: `store_dormant_entity` rejects that transition.
- Ecosystem manual and distance-based despawn now proceed only after dormant storage succeeds. If storage is unavailable or at capacity, the active actor remains registered and alive rather than being discarded.
- Non-persistent actors can still be represented by regional aggregate counts. This protects identity-bearing actors without removing the configured storage bound.


### Dec 1, 2026 — Deterministic predator vocal scheduling
- Predator growl intervals now draw from the predator's seeded behavior RNG instead of the global random stream.
- The remaining growl cooldown is included in predator persistence and restored with a bounded finite value, so save/load does not arbitrarily restart the vocal schedule.
- This makes the timing reproducible for a given predator RNG state and save state; it does not yet provide a general persisted audio-event queue or spatial propagation model.

### Update 2026-12-01 — regional atmosphere foundation

Added `scripts/systems/atmosphere_controller.gd` as the `AtmosphereController` autoload. The controller derives seeded regional composition from the authoritative planetary sampler, includes tectonic-volcanism and biome composition offsets, advances bounded horizontal wind with first-order upwind gas advection and neighbor diffusion, and applies simplified gas reaction/deposition terms. Regional biomass and fungal-biomass aggregates contribute small carbon/oxygen and spore fluxes. A bounded local-emitter API supports vents, fires, colonies, and leaks without particle-per-molecule simulation.

The player samples oxygen partial pressure and a multi-species toxicity index at a one-second cadence and receives a transition warning when the local atmosphere becomes hazardous. Atmosphere region state and explicit local emitters are validated and persisted through the existing SaveManager; vector data is normalized to JSON-safe arrays. The model is deliberately regional and compact, with fixed-step scheduling and hard region/source caps.

This is a gameplay atmosphere foundation, not a complete planetary climate or CFD model. Vertically resolved layers, pressure-gradient circulation, Coriolis effects, terrain-channelled wind, cloud microphysics, full photochemistry, calibrated gas thermodynamics, dedicated vent, fire, and leak source registration (fungal colonies are now connected), and health/suit-consumption gameplay remain outstanding. See `docs/seedrift/42_REGIONAL_ATMOSPHERE.md` for the precise model and boundaries. No performance or parser validation is claimed in this change.


### Update 2026-12-01 — atmospheric emitter integration correction

The local emitter registry now has an explicit dictionary initialization, matching its existing registration, sampling, snapshot, and restore paths. Fungal-colony nodes now publish short-leased local spore and carbon-dioxide emissions using their live biomass and world position, refresh those leases while active, and remove their source on tree exit. Active emitters inject bounded flux into the containing regional gas field so wind advection and neighbor diffusion transport their emissions beyond the near-field sample. Source expiry now runs on every atmosphere simulation step even when no player is present, preventing stale leased emitters from persisting solely because regional transport has no player anchor. The regional atmosphere documentation records this integration and retains the remaining dedicated vent/fire/leak, vertical-layer, circulation, cloud, chemistry, and gameplay boundaries. This correction has not been parser- or gameplay-tested.


### Update 2026-12-01 — atmospheric exposure enters hazard gameplay

The environmental hazard field now samples `AtmosphereController.sample_at` at up to 2 Hz, refreshing sooner when the player moves at least 2 m. Atmospheric hazard levels contribute a bounded accumulation rate to the existing non-lethal hazard meter, so low oxygen partial pressure and toxic gas/spore concentrations have a gameplay consequence rather than only producing a HUD warning. Field beacons suppress both biome and atmospheric accumulation. Equipment counters are exposure-specific: the spore filter only counters spore-dominant exposure, and the pressure shell only counters low-partial-pressure exposure; neither falsely protects against unrelated toxic gases. The existing hazard recovery and faint/respawn flow remains the consumer of the combined meter. This does not add direct hypoxia damage, oxygen-tank consumption, general toxic-gas filtration, or medical treatment. The sampling and gameplay integration have not been parser- or gameplay-tested.


### Update 2026-12-01 — regional cloud-water and hydrology coupling

The atmosphere now estimates a regional saturation mixing ratio from temperature and pressure, condenses excess water vapor into a bounded cloud-water reservoir, evaporates stored cloud water when the air dries, and exposes relative humidity, cloud fraction, and cloud-water storage through `sample_at`. Rain, storm, and spore-fog states release bounded precipitation from the regional cloud-water store. `RegionSimulation.advance_regions_budgeted` queries the atmospheric precipitation rate per region and adds it to the existing weather precipitation baseline, so the resulting water enters the established soil infiltration, surface-water, snow, groundwater, runoff, and hydrology-ledger pathways. The cloud process is a deliberately simplified gameplay reservoir, not droplet microphysics or a resolved weather front. Vertical atmospheric layers, pressure-gradient/terrain circulation, spatial precipitation fronts, and full cloud dynamics remain outstanding. No parser, regression, or runtime validation was run.


### Follow-up 2026-12-01 — atmospheric cloud-state persistence validation

Regional cloud-water, cloud-fraction, relative-humidity, and precipitation-release values are part of the existing atmosphere region snapshot. Restore validation now rejects non-finite or out-of-range cloud water (0–250 mm), cloud fraction (0–1), relative humidity (0–2), and precipitation rate (0–0.12 mm/s), while older schema-1 region entries that lack these optional fields retain safe defaults. The atmosphere reference document now describes the actual condensation reservoir and its regional hydrology coupling. No parser, save/load regression, or gameplay validation was run.


### Follow-up 2026-12-01 — deferred regional precipitation delivery

Cloud-derived precipitation is accumulated as a bounded pending-water amount in each atmospheric region rather than exposed only as a short-lived rate. Regional hydrology consumes that amount exactly once when its round-robin scheduler next advances the matching region, converts the pending millimeters over that region's elapsed simulation interval, and applies the resulting rate through the existing hydrology step. This avoids dropping brief cloud-rain events when regional ecological updates are less frequent than the two-second atmospheric cadence. Pending precipitation is included in the atmosphere snapshot and validated to remain finite and within 0–250 mm. No parser, save/load regression, or gameplay validation was run.


### Update 2026-12-01 — terrain-contoured regional wind

Regional atmospheric wind now samples the planetary terrain elevation at four wrapped offsets around each region center. The resulting finite-difference gradient biases flow toward contour-following motion and damps the cross-slope component without fully stopping it; influence is bounded and flat terrain retains the seeded wind. Samples use the planetary world's wrap function to avoid a false gradient at the seamless world boundary. This is a low-cost terrain influence, not a resolved valley/ridge fluid solver or pressure-gradient circulation model. No parser, performance, or gameplay validation was run.


### Update 2026-12-01 — sampler-driven tectonic vent emitters

Atmospheric regions now retain the planetary sampler's volcanism strength. Regions above the configured threshold register a persistent, region-keyed local vent source that emits bounded sulfur dioxide, carbon dioxide, and water vapor. These emissions affect near-field samples and enter the regional gas field for subsequent wind advection and diffusion. Vent registrations are refreshed as retained regions enter the active neighborhood and are removed when their backing region is pruned. The emitter uses deterministic region identity and the existing bounded/persisted local-source registry; authored vent scene owners and fire/leak owners remain outstanding. No parser, save/load, or gameplay validation was run.


### Update 2026-12-01 — coarse vertical atmospheric profiles

Each regional atmosphere now stores a surface gas profile plus two coarser boundary/upper profiles initialized by attenuating surface/biome composition toward the seeded baseline. The two upper profiles receive bounded horizontal diffusion and wind advection, exchange gases vertically with the layer below, relax toward altitude-attenuated biome baselines, and gradually lose spores. `sample_at` interpolates between the profiles by altitude and returns the resolved layer identity, altitude-adjusted temperature, and pressure-derived oxygen partial pressure. Vertical profiles are included in region snapshots and validated when present; older snapshots without the optional profiles fall back to surface composition until the region advances. This is a three-band regional approximation, not a resolved vertical column, pressure-gradient circulation model, or full atmospheric thermodynamics. No parser, save/load, or gameplay validation was run.


### Update 2026-12-01 — regional pressure-gradient and thermal wind forcing

Atmospheric region surface pressure is now initialized from sampled terrain elevation with a bounded scale-height approximation. During each fixed step, neighboring pressure differences add a bounded acceleration toward lower-pressure regions, while a smaller thermal-gradient term biases flow toward warmer neighboring columns. This pressure/thermal forcing is applied before terrain-contour channeling and wind transport. Pressure and terrain elevation are validated when restoring snapshots; older region snapshots retain safe sea-level defaults. This remains a local gameplay circulation approximation without global pressure systems, Coriolis forces, or resolved fluid dynamics. No parser, performance, or gameplay validation was run.


### Follow-up 2026-12-01 — legacy atmospheric region migration

When a retained region loaded from an earlier schema-1 save lacks the newer terrain-elevation or tectonic-vent fields, neighborhood activation now resamples those derived values from the authoritative planetary sampler, reconstructs bounded surface pressure, and synchronizes its geology-driven vent source. Vent synchronization now runs for existing neighbors as well as newly created regions, avoiding a migration gap for regions that were already resident. Existing saved vertical profiles remain optional and are initialized on the next atmosphere step when absent. This migration preserves the existing schema and does not require a destructive save reset. No parser or save/load regression was run.


### Update 2026-12-01 — finite player oxygen reserve and inventory safety

The player now consumes one `oxygen_canister` from inventory when sampled oxygen partial pressure falls below 16 kPa, receives 120 seconds of oxygen reserve, and drains that reserve while remaining hypoxic. The reserve pauses in breathable air and is included in player save payloads; older saves default to zero reserve. Atmospheric samples now report independent oxygen and toxicity hazard levels, and the hazard field suppresses only the oxygen component while a reserve is active, leaving toxic exposure unaffected. The inventory now enforces `max_weight` for additions and performs quantity removals atomically, preventing partial item loss when a requested amount is unavailable. A world pickup/production path for canisters and an oxygen HUD gauge remain to be integrated. No parser, save/load regression, or gameplay validation was run.


### Follow-up 2026-12-01 — oxygen canister crafting and HUD feedback

Field beacons now craft one oxygen canister for one signal shard plus one organic unit. Crafting checks that the inventory can accept the canister before consuming materials, so a full inventory does not destroy the recipe inputs. The expedition HUD now displays remaining oxygen reserve time, canister count, and a critical no-reserve warning when the player is hypoxic. This closes the immediate acquisition and player-feedback gaps for the finite oxygen reserve. Dedicated world loot spawns, refill stations beyond field beacons, and broader suit-pressure equipment behavior remain separate work. No parser or gameplay validation was run.


### Update 2026-12-01 — complete atmospheric counter-splice definitions

The hazard field previously referenced `thermal_weave` and `pressure_shell` even though neither had a definition or unlock path in SpliceManager. Both are now defined and unlocked through existing sample resources: lumen dust unlocks Lumen Sense and Thermal Weave; signal shards unlock Resonance Map, Pressure Shell, and Toxin Scrubber. Atmospheric toxicity now selects the spore filter for spore-dominant exposure and the toxin scrubber for non-spore toxic gases; pressure shell independently counters hypoxia, while oxygen canisters provide a finite full hypoxia bypass. This keeps the hazard channels distinct and makes all referenced counters obtainable and equippable through the existing splice API. No parser or gameplay validation was run.


### Follow-up 2026-12-01 — precipitation backpressure preservation

Regional precipitation consumption now respects the hydrology rate ceiling without clearing water that could not be delivered during the current regional update. The weather baseline is bounded first, pending cloud water is consumed only up to the remaining rate budget multiplied by that region's elapsed interval, and the unconsumed remainder stays in the region for a later hydrology step. This prevents high accumulated cloud-water pulses from being silently discarded when a region has a short elapsed interval or an already-heavy weather baseline. No parser or hydrology regression was run.


### Follow-up 2026-12-01 — field oxygen cache and splice loadout

The main expedition scene now includes a scannable field oxygen cache backed by the finite ISOVYRAResourceNode lifecycle. It provides two oxygen-canister samples, depletes when its charges are consumed, and regrows after 90 seconds. The expedition controller calls a resource node's on_sampled() only after inventory accepts the sample, so a full inventory cannot consume a world resource charge. The HUD now exposes every splice with its unlock/equip state and capacity cost; players can equip or unequip unlocked splices by clicking the loadout or pressing keys 1–7. Saved splice arrays are sanitized against current definitions, duplicates are removed, and restored equipment is constrained by available capacity. No parser, runtime, or gameplay validation was run.


### Follow-up 2026-12-01 — atmospheric source owners and collapse recovery

Added a reusable authored atmospheric emitter owner that leases its source into AtmosphereController, refreshes its location/emissions on a bounded cadence, supports runtime activation and validated emission replacement, and removes the source on exit. The expedition scene now includes example sulfur-vent, methane-leak, and combustion-flare emitters so the API has actual scene owners. Hypoxic movement is directly impaired when oxygen partial pressure is low and no canister supply is active. The hazard field's collapse callback now resolves to a player recovery implementation: the explorer returns to the last registered beacon, loses carried organic/lumen/spore/signal samples, retains oxygen canisters and progression, and resets the active oxygen reserve. Documentation records the remaining absence of direct health damage, complete pressure-suit behavior, medical treatment, and source-specific suppression/repair interactions. No parser, runtime, or gameplay validation was run.


### Follow-up 2026-12-01 — bounded acoustic stimuli

The creature scheduler now accepts sound stimuli and evaluates them against its cached fauna in a bounded per-frame batch. The queue is capped, event delivery is deterministic in cache order, and distances use the planet's wrapped-world delta when available. Player footsteps emit movement stimuli independently of AudioDirector playback; grazers transition to alert or flee behavior based on attenuated received intensity. This is an AI stimulus approximation rather than physical acoustics: occlusion, material absorption, diffraction, wind propagation, and full acoustic-field simulation remain outstanding. No parser, runtime, or gameplay validation was run.


### Acoustic simulation continuation

Added bounded obstruction-aware delivery for creature hearing. Sound candidates are distance-attenuated during the creature-cache pass, then processed through a separate capped physics-query queue. Obstructed paths receive additional attenuation; wrapped-world geometry is respected and dead creature references are dropped. The queue and ray budget prevent sound bursts from creating unbounded per-frame physics work. Remaining acoustic fidelity work includes material absorption, diffraction, frequency-dependent propagation, wind influence, and room/terrain reverberation for fauna stimuli.


### Fauna acoustic interaction follow-up

Grazer alert/flee vocalizations now emit ecological sound stimuli through the creature simulation manager. Stimuli carry an emitting-actor exclusion so callers do not respond to themselves, then pass through bounded distance and obstruction attenuation before reaching other fauna. This extends player-noise reactions into basic fauna-to-fauna signaling. Remaining acoustic work includes species-specific call semantics, frequency/material response, diffraction, wind effects, masking, group coordination, and integration with the larger actor-residency system.


### Acoustic material response and predator stimuli

Added an authored acoustic absorption model for creature hearing. Collision owners can author normalized `acoustic_absorption` metadata, with a generic fallback for unannotated blockers; the resulting transmission attenuates stimuli rather than applying one fixed obstruction multiplier. Predator growls now emit long-range ecological sound events, so fauna can react to predators through the same bounded, obstruction-aware queue as player movement and grazer calls. The initial implementation evaluated one obstruction; the later multi-surface continuation is documented below.


### Cross-species acoustic listener behavior

Lumen moths now respond to sufficiently strong nearby sound events by temporarily displacing their beacon-orbit path away from the source. Their avoidance timer and direction are persisted and restored with existing creature state. This connects the acoustic pipeline to another fauna class without coupling it to audio playback. It remains a lightweight stimulus response; species-specific sensory thresholds, flocking, frequency response, and full actor residency remain future work.


### Acoustic propagation environment coupling — 2026-12-01

Fauna sound delivery now applies the active weather noise-masking multiplier and a bounded wind-alignment adjustment sampled from the atmosphere at the sound source. Downwind propagation receives a modest gain and upwind propagation a modest loss; calm air leaves the signal unchanged. Weather masking is bounded to prevent configured multipliers from fully muting ecological stimuli. These effects run after distance and first-obstruction attenuation and before species-specific hearing thresholds. This remains a gameplay approximation: it does not model frequency bands, humidity/temperature refraction, diffraction, multi-surface transmission, or reverberant energy.


### Acoustic surface authoring follow-up — 2026-12-01

The expedition test scene now assigns distinct acoustic absorption metadata to its enclosing walls and central pillar. Creature hearing therefore exercises authored material response instead of relying exclusively on the generic obstruction fallback. The collision owners remain compatible with the existing optional `acoustic_absorption` metadata contract; unannotated world geometry continues to use the conservative default.


### Distant fauna physics residency — 2026-12-01
The creature simulation manager now separates actor AI/visual cadence from active-world residency. CharacterBody3D fauna beyond 50 m enter a lightweight proxy state: collision layers/masks are cleared and descendant CollisionShape3D nodes are disabled, while their scheduled AI/physiology callbacks remain active. Their physics callback is intentionally retained because the current creature AI and CharacterBody3D movement share `_physics_process()`; collision participation is removed, but the actor is not yet fully removed from the physics-server update loop. Non-physics fauna (currently Lumen Moths) also enter proxy state beyond 50 m: their actor process and visibility are suspended, while the regional population simulation continues to represent their species. All actors are promoted below 44 m, providing 6 m of hysteresis against boundary thrashing. Original body collision settings and shape enabled states, or moth process/visibility state, are retained on the live actor and restored on promotion. Distant proxies are excluded from acoustic hearing work. Scheduler metrics expose the last processed batch's dormant-proxy count and the residency thresholds; the count is not a global population total. The ecosystem now caps active actor residency at 50 m: beyond that boundary it first serializes the actor's individual persistence state into the regional dormant-entity store and removes the live node. This prevents the 50–55 m band from retaining collisionless but still AI-updating actors. Reactivation remains proximity-driven through the existing dormant-record claim path. This does not yet implement impostor rendering, a separate audio/navigation residency tier, or individual off-screen regional movement while an actor remains as a proxy.


CharacterBody3D proxies hide their direct `Visual` child while dormant and restore its original visibility on promotion. Non-physics fauna hide the actor root and suspend its `_process()` work until promoted. Both paths retain the live actor only until the 50 m ecosystem handoff, where the existing persistence path stores the individual record and removes the live actor. The acoustic queue now rejects new events from dormant sources, excludes dormant listeners during candidate scans, and drops already-queued hearings if the listener becomes dormant before raycast delivery. This bounds sound work to active fauna without changing world audio playback.


### Acoustic propagation continuation — 2026-12-01

Creature hearing now traces up to three sequential obstruction intersections per stimulus. Each surface applies its authored normalized absorption (or the conservative generic fallback), and transmissions multiply across the path rather than stopping at the first wall. The per-frame ray budget counts actual physics queries, so stacked blockers cannot bypass the existing work cap. This improves layered occlusion but is not frequency-dependent acoustics: diffraction, frequency bands, refraction, and reverberation remain unimplemented.


### Dormant fauna movement and predation — 2026-12-01

Explicit dormant grazer, predator, and lumen-moth records now retain a deterministic low-frequency movement heading and advance their saved world position during regional fixed steps. Heading changes are seeded by persistent entity identity and turn index, and wrapped-world coordinates are normalized before regional ownership is updated. Crossing a region boundary transfers one species population count and reindexes the individual record, subject to the destination regional species cap. Dormant predators bias movement toward the nearest persisted grazer within a bounded local detection radius; low-energy predators can damage a nearby dormant grazer and recover energy from the encounter. Prey death removes its identity, decrements the regional grazer population, and contributes carcass detritus. This is a coarse offscreen ecology model, not full navigation or perception: it does not resolve obstacles, forage-resource seeking, group behavior, or live-vs-dormant cross-boundary encounters in a single unified simulation pass.


### Physical simulation and collision research — 2026-12-01

A consolidated research document now records the collision/rigid-body findings and the broader physics research from ISOVYRA discussions: conservation contracts, fluids and CFD tiers, soil/hydrology, sediment, thermodynamics, phase changes, planetary forcing, geomechanics, chemistry and biogeochemical cycles, plant/fungal/faunal energetics, waves, optics, electromagnetism, numerical stability, and multiscale residency. It distinguishes existing source-inspected approximations from proposed systems and includes a dependency-ordered implementation direction. This is research documentation only; it does not mark any proposed physics feature as implemented or validated. See [ISOVYRA Physical Simulation and Collision Research](SEEDRIFT_PHYSICAL_SIMULATION_AND_COLLISION_RESEARCH_2026-12-01.md).


### Advanced physics research continuation — 2026-12-01

A companion research document extends the physical-simulation synthesis into irreversible thermodynamics, seismic wave propagation, reactive water-rock chemistry, radiation transport and shielding, plasma/magnetosphere forcing, tidal deformation, phase-field methods, fatigue/damage accumulation, and numerical positivity/conservation safeguards. It focuses on history-dependent physical effects and reusable architecture services. These are research directions only, not implemented or validated gameplay systems. See [ISOVYRA Advanced Physics Research](SEEDRIFT_ADVANCED_PHYSICS_RESEARCH_2026-12-01.md).


### Coupled THMC physics research — 2026-12-01

A further research document develops the coupling between heat, groundwater, pore pressure, deformation, fracture aperture, permeability, and reactive mineral transport. It covers poroelastic effective stress, Darcy flow, advective heat, reactive transport, fracture-network abstractions, freeze-thaw damage, rainfall-driven slope failure, conservative state transfers, and partitioned versus fully coupled numerical strategies. This remains research guidance; no THMC runtime system is claimed implemented. See [ISOVYRA Coupled THMC Physics Research](SEEDRIFT_COUPLED_THMC_PHYSICS_RESEARCH_2026-12-01.md).


### Fracture propagation, induced seismicity and multiphase physics — 2026-12-01

Research extension covering fracture initiation and propagation, fault slip and fluid-induced seismicity, pressure diffusion through connected fracture networks, liquid-gas capillary flow, cavitation bubble dynamics, cyclic fatigue, and bounded event-driven simulation architecture. This is research guidance, not a claim of runtime implementation. See [ISOVYRA Fracture, Seismicity and Multiphase Physics Research](SEEDRIFT_FRACTURE_SEISMICITY_MULTIPHASE_PHYSICS_RESEARCH_2026-12-01.md).


### Granular-fluid catastrophes, shock waves and fluid-structure interaction — 2026-12-01

Research on evolving granular-fluid mixtures, non-Newtonian rheology, entrainment, segregation, deposition, hydraulic bores versus compressible shocks, and fluid-structure interaction during flood impacts and structural failure. Includes conservation-aware local event simulation recommendations. Research guidance only; no runtime implementation is claimed. See [ISOVYRA Granular-Fluid Catastrophe Physics Research](SEEDRIFT_GRANULAR_FLUID_CATASTROPHE_PHYSICS_RESEARCH_2026-12-01.md).



### Extreme-energy physics research — 2026-12-01

A further research document covers detonation versus deflagration and blast waves, Chapman–Jouguet/ZND wave structure, electrical breakdown and streamer plasma, plasma chemistry, thermal radiation and ablation, hypervelocity impact shock stages, crater scaling across water/ice/regolith/rock, and coupled impact-to-geology/atmosphere/THMC event chains. It proposes a shared bounded event descriptor with explicit energy, momentum, and mass ledgers while keeping shock, seismic, hydraulic, acoustic, discharge, and detonation models physically distinct. This is research guidance only; none of these extreme-event systems is claimed implemented or validated. See [ISOVYRA Extreme-Energy Physics Research](SEEDRIFT_EXTREME_ENERGY_PHYSICS_RESEARCH_2026-12-01.md).



### Planetary interior, mantle convection and volcanic-system physics research — 2026-12-01

A further research document extends ISOVYRA's planetary physics beyond static seeded tectonic boundaries into internal heat budgets, mantle convection, temperature-dependent lithosphere rheology, isostasy/flexure, magma generation and transport, reservoir mechanics, eruption columns, ash transport, pyroclastic density currents, caldera collapse, and core geodynamo evolution. It defines separate geological/event clocks and explicit heat, melt, gas, ash, mass, and momentum transfers. This is research guidance only; no runtime geodynamics, magma plumbing, volcanic eruption, or geodynamo system is claimed implemented or validated. See [ISOVYRA Planetary Interior, Mantle Convection and Volcanic-System Physics Research](SEEDRIFT_PLANETARY_INTERIOR_MANTLE_VOLCANIC_PHYSICS_RESEARCH_2026-12-01.md).

### Planetary impact aftermath research — 2026-12-01

A continuation of the extreme-energy research follows impacts beyond contact and crater excavation: shock metamorphism, gravity-controlled transient-crater collapse, impact melt transport and cooling, vapor-plume evolution, ejecta-atmosphere coupling, re-entry heating, ocean/steam-greenhouse response, volatile retention and escape, and long-tail geological/ecological consequences. It proposes staged event clocks and mass/energy/momentum/volatile ledgers to connect crater, atmosphere, hydrology, geology, and ecology without treating the aftermath as one global damage pulse. Research guidance only; no impact-aftermath runtime system is claimed implemented or validated. See [ISOVYRA Planetary Impact Aftermath Research](SEEDRIFT_PLANETARY_IMPACT_AFTERMATH_RESEARCH_2026-12-01.md).

### Magnetosphere, space weather and atmospheric escape research — 2026-12-01

A new research layer examines planetary dynamo evolution, stellar-wind pressure and magnetic coupling, reconnection, radiation-belt transport, auroral/ionospheric energy deposition, species-specific atmospheric escape, exosphere/surface exposure, and long-term habitability feedback. It explicitly avoids treating a magnetic field as a universal atmospheric shield: intrinsic and induced magnetospheres can redirect solar-wind interaction while also enabling cusp/polar outflow, and escape depends on gravity, atmospheric composition, stellar XUV/wind forcing, and ionospheric conditions. This is research guidance only; no magnetosphere, radiation-belt, or atmospheric-escape runtime system is claimed implemented or validated. See [ISOVYRA Magnetosphere, Space Weather and Atmospheric Escape Research](SEEDRIFT_MAGNETOSPHERE_SPACE_WEATHER_ATMOSPHERIC_ESCAPE_RESEARCH_2026-12-01.md).

### Cosmic radiation, radiolysis and isotope production research — 2026-12-01

A further research layer separates galactic cosmic rays, stellar energetic particles, trapped particles, and secondary cascades through atmospheres and regolith. It covers composition/depth-dependent shielding, altitude-resolved ionization, water-ice and mineral radiolysis, sputtering/desorption, cosmogenic isotope records, and radiation effects on organics and habitats. It proposes distinct services for source forcing, transport approximation, energy deposition, chemistry, volatile exchange, exposure history, and biological response, with explicit species/energy and elemental ledgers. This is research guidance only; no particle-transport solver, calibrated dosimetry, radiolysis, or isotope-production runtime system is claimed implemented or validated. See [ISOVYRA Cosmic Radiation, Radiolysis and Isotope Production Research](SEEDRIFT_COSMIC_RADIATION_RADIOLYSIS_ISOTOPE_RESEARCH_2026-12-01.md).

### Planetary electrochemistry, prebiotic chemistry and bioenergetics research — 2026-12-01

Research on mineral redox couples, serpentinization, hydrothermal fluid circulation, electrochemical gradients, mineral surface catalysis, carbon/nitrogen/phosphorus mobilization, prebiotic reaction networks, compartmentalization, and the thermodynamic transition toward biological energy conservation. It emphasizes the separation of thermodynamic favorability, kinetics, transport, catalysis, and compartment retention; includes stoichiometric/charge conservation requirements, uncertainty, and tiered implementation guidance. Origin-of-life pathways remain hypotheses, not established complete mechanisms. Research only; no runtime implementation or validation claimed. See [ISOVYRA Planetary Electrochemistry, Prebiotic Chemistry and Bioenergetics Research](SEEDRIFT_PLANETARY_ELECTROCHEMISTRY_PREBIOTIC_CHEMISTRY_BIOENERGETICS_RESEARCH_2026-12-01.md).

### Geological–biological co-evolution, oxygenation and nutrient cycles research — 2026-12-01

Research on mineral evolution, early atmosphere/hydrosphere redox history, oxygenic and anoxygenic metabolisms, local oxygen oases, the Great Oxidation Episode, and coupled carbon/nitrogen/phosphorus/sulfur/iron cycles. Covers nutrient limitation, sedimentary nutrient recycling, microbial guild succession and cross-feeding, climate/geological feedbacks, proxy interpretation, and a modular long-timescale reservoir-and-flux architecture. Emphasizes that gross photosynthesis is not atmospheric oxygen accumulation, oxygenation is spatially heterogeneous, and GOE timing/magnitude remain uncertain. Research only; no global biogeochemical runtime solver or validation claimed. See [ISOVYRA Geological–Biological Co-evolution, Oxygenation and Nutrient Cycles Research](SEEDRIFT_GEOLOGICAL_BIOLOGICAL_COEVOLUTION_OXYGENATION_NUTRIENT_CYCLES_RESEARCH_2026-12-01.md).

### Microbial community complexity, biofilms, quorum sensing and evolution research — 2026-12-01

Research on microbial mats, EPS matrices, spatially stratified micro-niches, metabolic cross-feeding, context-dependent quorum sensing, cooperation/cheating, priority effects, community coalescence, phages, horizontal gene transfer, mutation/selection/drift, microbial multicellularity, and biofilm mechanics. It proposes modular habitat, transport, signal, interaction, colonization-history, and strain-evolution systems with explicit conservation and scale separation. It emphasizes that spatial proximity and transport govern interactions, signal concentration is not a direct cell counter, and co-occurrence is not proof of causation. Research only; no runtime biofilm or evolutionary system is claimed implemented or validated. See [ISOVYRA Microbial Community Complexity, Biofilms, Quorum Sensing and Evolution Research](SEEDRIFT_MICROBIAL_COMMUNITY_COMPLEXITY_BIOFILMS_QUORUM_EVOLUTION_RESEARCH_2026-12-01.md).

### Evolutionary transitions in individuality, endosymbiosis and morphogenesis research — 2026-12-01

Research on evolutionary game theory and adaptive dynamics, major transitions in individuality, endosymbiotic integration, eukaryogenesis hypotheses, gene regulatory networks, reaction-diffusion pattern formation, morphomechanics, cell differentiation, division of labor, conflict suppression, and alternate evolutionary routes to multicellular organization. It emphasizes that cooperation, cohesion, heritable group variation, and reproductive alignment are distinct properties; symbiosis does not automatically become organelle integration; and complexity is not an inevitable monotonic progression. Includes tiered architecture, conservation safeguards, and validation scenarios. Research only; no evolutionary/genetic/developmental runtime implementation or validation claimed. See [ISOVYRA Evolutionary Transitions in Individuality, Endosymbiosis and Morphogenesis Research](SEEDRIFT_EVOLUTIONARY_TRANSITIONS_INDIVIDUALITY_ENDOSYMBIOSIS_MORPHOGENESIS_RESEARCH_2026-12-01.md).

### Active matter, mechanochemistry and cellular fluid dynamics research — 2026-12-01

Research on nonequilibrium living matter, active gels, viscoelastic cell mechanics, mechanotransduction, collective motility, polar/nematic order, topological defects, multiphase-field tissue models, poroelastic extracellular flow, ciliary hydrodynamics, morphogen advection, pressure-driven morphogenesis, and energy/matter accounting. Recommends a scale-separated architecture spanning active forces, cell mechanics, tissue transport, and regional ecological fluxes. Emphasizes that biological mechanics is history-dependent and actively fueled, that mechanical and chemical fields feed back on one another, and that detailed fluid-structure simulation should not run at gameplay-frame frequency. Research only; no cell/tissue mechanics runtime or validation claimed. See [ISOVYRA Active Matter, Mechanochemistry and Cellular Fluid Dynamics Research](SEEDRIFT_ACTIVE_MATTER_MECHANOCHEMISTRY_CELLULAR_FLUIDS_RESEARCH_2026-12-01.md).

### Neural dynamics, sensory intelligence and embodied behavior research — 2026-12-02

Research on sensory receptor evolution and transduction, neuronal excitability and ion-channel diversity, endogenous neural dynamics, central pattern generators, proprioceptive feedback, multisensory integration, active sensing, reafference prediction, learning and memory, uncertainty-aware decisions, distributed nerve nets, non-neural bioelectricity, and collective intelligence. Proposes physically grounded sensor-to-action loops, interpretable behavioral traces, energy-aware neural tiers, and multirate active/offscreen simulation. Emphasizes that sensory systems can predate nervous systems, distributed control is a viable alternative to centralized brains, and bioelectric signaling does not by itself imply cognition. Research only; no neural or learning runtime implementation claimed. See [ISOVYRA Neural Dynamics, Sensory Intelligence and Embodied Behavior Research](SEEDRIFT_NEURAL_DYNAMICS_SENSORY_INTELLIGENCE_EMBODIED_BEHAVIOR_RESEARCH_2026-12-02.md).

### Neural information, predictive perception and cognitive navigation research — 2026-12-02

Research synthesis covering information theory and neural coding, sensory uncertainty, efficient coding trade-offs, multi-mechanism attention, predictive processing and its empirical limits, episodic/semantic/procedural memory, sleep-associated consolidation, spatial cognition and path integration, neural synchrony, and metabolic/wiring constraints on biological computation. It proposes a confidence- and provenance-aware sensor observation contract, bounded attention and event memory, landmark correction for spherical/wrapped navigation, low-frequency offline consolidation, and near/proxy/dormant cognition tiers. It explicitly distinguishes established foundations from contested predictive-processing and oscillatory theories, and rejects equating information processing with consciousness. Research only; no neural, memory, predictive, or cognitive-navigation runtime implementation or validation is claimed. See [ISOVYRA Neural Information, Predictive Perception and Cognitive Navigation Research](SEEDRIFT_NEURAL_INFORMATION_PREDICTIVE_PERCEPTION_COGNITIVE_NAVIGATION_RESEARCH_2026-12-02.md).

### Evolutionary development, embodied learning and adaptive complexity research — 2026-12-02

Research on developmental bias and evolvability, gene-regulatory-network structure, genotype-to-phenotype mapping, tissue morphogenesis and physical self-organization, transitions in individuality, embodied learning, cognition's energetic costs, population genetics, ecological feedback, and social learning. It proposes a traceable, bounded architecture separating heritable regulatory descriptors, expressed phenotype, reversible plasticity, lifetime memory, population/lineage state, and group-level integration. It emphasizes that selection acts on heritable reproductive success rather than a designer-defined intelligence score; aggregation is not equivalent to a new evolutionary individual; and cognitive energy costs include substantial baseline maintenance. It distinguishes well-supported foundations from active research and game-design extrapolations. Research only; no genetic, developmental, learning, or evolutionary runtime implementation or validation is claimed. See [ISOVYRA Evolutionary Development, Embodied Learning and Adaptive Complexity Research](SEEDRIFT_EVOLUTIONARY_DEVELOPMENT_EMBODIED_LEARNING_AND_ADAPTIVE_COMPLEXITY_RESEARCH_2026-12-02.md).

### Sensory evolution, neural development and comparative intelligence research — 2026-12-02

Research on ancient sensory receptor families, neuronal origins, sensory transduction, sensory ecology, environmental cue reliability, neural development and cell-type diversification, distributed versus centralized nervous systems, multisensory decision-making, active sensing, neural dynamics, comparative cognition, and energetic/wiring constraints. It proposes modality-specific sensor observation contracts, capability profiles rather than a universal intelligence score, sensorimotor processing pipelines, and near/mid/far/dormant fidelity tiers. It emphasizes that sensory capability can predate centralized nervous systems, that environmental complexity does not automatically select for greater cognition, and that sensory absence is not proof of source absence. Well-supported findings, active research questions, and game-design abstractions are separated. Research only; no sensory, neural, cognition, or evolutionary runtime implementation or validation is claimed. See [ISOVYRA Sensory Evolution, Neural Development and Comparative Intelligence Research](SEEDRIFT_SENSORY_EVOLUTION_NEURAL_DEVELOPMENT_AND_COMPARATIVE_INTELLIGENCE_RESEARCH_2026-12-02.md).

### Evolutionary biomechanics, locomotion and sensorimotor co-evolution research — 2026-12-02

Research on muscle force–length–velocity mechanics, fatigue, tendon elasticity and energy return, skeletal leverage and material failure, friction/contact stability, foot-placement control, gait transitions, aquatic fluid–structure interaction, flight feasibility and allometric scaling, and the co-evolution of body mechanics with sensory feedback. It proposes bounded morphology descriptors, actuator/contact contracts, layered mechanical/reflex/gait/task/learning/evolution control, and near/mid/far/dormant fidelity tiers. It emphasizes that locomotion is an emergent body–environment interaction, animation should follow physical contact, and aquatic/flight movement require distinct mechanics. Evidence boundaries distinguish established mechanics from cross-taxon open questions and game abstractions. Research only; no locomotion, muscle, skeletal, gait-learning, or biomechanical runtime implementation or validation is claimed. See [ISOVYRA Evolutionary Biomechanics, Locomotion and Sensorimotor Co-evolution Research](SEEDRIFT_EVOLUTIONARY_BIOMECHANICS_LOCOMOTION_AND_SENSORIMOTOR_COEVOLUTION_RESEARCH_2026-12-02.md).

### Biological materials, armor, structural color and tissue repair research — 2026-12-02

Research on hierarchical biomaterials, fracture resistance and biological armor, biomineralization, structural and dynamic coloration, observer-dependent camouflage, extracellular-matrix signaling, wound repair versus regeneration, tissue maintenance, material aging and ecological trade-offs. It proposes region-aware material profiles, layered armor response, observer-specific optical descriptors, staged repair and resource-conserving maintenance across near/mid/far/dormant simulation tiers. It emphasizes that hardness, strength, stiffness and toughness are distinct; armor trades protection against mobility and resource costs; and wound closure does not imply full functional regeneration. Research only; no armor, optical camouflage, biomineralization or tissue-repair runtime implementation or validation is claimed. See [ISOVYRA Biomaterials, Armor, Structural Color and Repair Research](SEEDRIFT_BIOMATERIALS_ARMOR_STRUCTURAL_COLOR_AND_REPAIR_RESEARCH_2026-12-02.md).

### Bioenergetics, metabolic diversity and evolutionary energy allocation research — 2026-12-02

Research on thermodynamic/redox constraints, membrane gradients and ATP synthesis, oxygenic and anoxygenic photosynthesis, chemosynthesis, fermentation, anaerobic respiration, methanogenesis, extremophile metabolism, metabolic symbiosis, microbial mats, cellular energy budgets, metabolic plasticity and evolutionary maintenance costs. It proposes distinct energy/carbon/electron/nutrient ledgers, bounded metabolic capability profiles, resource-limited pathway fluxes, explicit symbiotic exchange and near/mid/far/dormant fidelity tiers. It emphasizes that energy, carbon and nutrients are distinct; pathways require compatible electron donors and acceptors; photosynthesis is not unlimited under high light; and every persistent biological trait carries a maintenance burden. Research only; no metabolic pathway, bioenergetic, photosynthetic, chemosynthetic or symbiosis runtime implementation or validation is claimed. See [ISOVYRA Bioenergetics, Metabolic Diversity and Energy Allocation Research](SEEDRIFT_BIOENERGETICS_METABOLIC_DIVERSITY_AND_ENERGY_ALLOCATION_RESEARCH_2026-12-02.md).

### Biological communication and ecological information networks research — 2026-12-02

Research on volatile and dissolved chemical signals, pheromones, quorum sensing, microbial electrical coordination, plant electrical/calcium/ROS/hydraulic signaling, cross-kingdom chemical interactions, mycorrhizal connectivity, receiver inference, signal reliability, deception, and information-theoretic limits. It proposes physically distinct transport backends, modality-specific receiver profiles, provenance-aware observations and memory, conservation-aware signal budgets, and near/mid/far/dormant fidelity tiers. It emphasizes that cues differ from evolved signals, nutrient transfer is not automatically communication, quorum concentration is not a universal cell counter, and fungal network connectivity does not prove a generalized plant-warning network. Research only; no generalized biological communication or ecological information-network runtime implementation or validation is claimed. See [ISOVYRA Biological Communication and Ecological Information Networks Research](SEEDRIFT_BIOLOGICAL_COMMUNICATION_AND_ECOLOGICAL_INFORMATION_NETWORKS_RESEARCH_2026-12-02.md).

### Ecological memory, environmental DNA and biological archives research — 2026-12-02

Research on seed and microbial banks, dormancy, structural and material legacies, soil functional memory, physiological priming, epigenetic inheritance, environmental DNA and sedimentary archives, archive preservation and translocation, ecosystem hysteresis, and proxy uncertainty. It proposes typed legacy stores for viable propagules, dormant organisms, material pools, biological state, epigenetic state, and environmental archives, with distinct persistence, activation, decay, and retrieval mechanisms. It emphasizes that DNA detection is not proof of living presence, dormant organisms are not guaranteed to reactivate, epigenetic inheritance is species- and locus-dependent, and ecological recovery can diverge from chemical or visual recovery. Research only; no generalized ecosystem-memory, environmental-DNA archive, or transgenerational-memory runtime implementation or validation is claimed. See [ISOVYRA Ecological Memory, Environmental DNA and Biological Archives Research](SEEDRIFT_ECOLOGICAL_MEMORY_ENVIRONMENTAL_DNA_AND_BIOLOGICAL_ARCHIVES_RESEARCH_2026-12-02.md).


### Cooperation, competition, symbiosis and evolutionary individuality research — 2026-12-02

Research on by-product mutualism, kin selection, reciprocity, spatial assortment, public goods, partner choice, sanctions, mutualism breakdown, endosymbiotic integration, multicellularity, eusociality, conflict mediation, and reversals in biological individuality. It proposes typed relationship records, explicit resource-exchange and transmission accounting, a multidimensional collective-integration profile, and near/mid/far/dormant fidelity tiers. It emphasizes that cooperation is not necessarily altruism, mutualism is context-dependent, physical cohesion is not proof of collective-level selection, and higher-level individuality requires evidence of reproductive integration and heritable collective variation. It also treats conflict suppression as ongoing and potentially reversible. Research only; no evolutionary game theory, partner-choice, endosymbiotic integration, group-selection, or collective-reproduction runtime implementation or validation is claimed. See [ISOVYRA Cooperation, Competition, Symbiosis and Evolutionary Individuality Research](SEEDRIFT_COOPERATION_COMPETITION_SYMBIOSIS_AND_EVOLUTIONARY_INDIVIDUALITY_RESEARCH_2026-12-02.md).


### Host–parasite coevolution, immune ecology and disease dynamics research — 2026-12-02

Research on reciprocal host–parasite selection, genotype-by-genotype interactions, arms races and fluctuating selection, resistance versus tolerance, immune costs and immunopathology, innate/adaptive defense diversity, immune memory, microbiome-mediated colonization resistance and facilitation, parasite immune evasion and persistence, environmental and vector transmission, spillover, and eco-evolutionary feedback. It proposes typed infection episodes, separate burden/damage/shedding/reservoir state, species-specific defense profiles, explicit transmission provenance, and near/mid/far/dormant simulation tiers. It emphasizes that resistance is not tolerance, internal pathogen burden is not infectious shedding, microbiomes can protect or facilitate, and exposure does not guarantee establishment or sustained transmission. Research only; no generalized immune, infection, pathogen-evolution, or epidemic runtime implementation or validation is claimed. See [ISOVYRA Host–Parasite Coevolution, Immune Ecology and Disease Dynamics Research](SEEDRIFT_HOST_PARASITE_COEVOLUTION_IMMUNE_ECOLOGY_AND_DISEASE_DYNAMICS_RESEARCH_2026-12-02.md).

### 2026-12-02 — sensory ecology and ecological disease-defense networks

Research synthesis: `docs/SEEDRIFT_SENSORY_ECOLOGY_BEHAVIORAL_IMMUNITY_AND_ECOLOGICAL_DISEASE_DEFENSE_NETWORKS_RESEARCH_2026-12-02.md`. The document connects multimodal parasite host-finding, cue reliability and stage-specific sensory behavior with host avoidance, grooming, self-medication, sickness behavior, and social immunity. It distinguishes adaptive parasite manipulation from incidental pathology using causal-evidence criteria, and analyzes predator-mediated disease reduction versus amplification, including selective predation, partial attacks, mechanical transfer, and environmental deposition. It proposes decomposed ISOVYRA state for exposure, establishment, burden, damage, shedding, and infectiousness; modality-specific cue fields; uncertain host behavioral policies; predator/pathogen interaction profiles; defense-network records; and near/mid/far/dormant fidelity tiers. These are research proposals, not implemented features. No gameplay code, tests, audits, or PR/merge actions were performed.

### 2026-12-02 — ecological networks and complex adaptive systems

Research synthesis: `docs/SEEDRIFT_ECOLOGICAL_NETWORKS_COMPLEX_ADAPTIVE_SYSTEMS_AND_REGIME_SHIFT_RESEARCH_2026-12-02.md`. Covers multilayer trophic, mutualistic, competitive, parasitic, microbial, information, habitat-engineering, and material-flow networks; dynamic topology and interaction-strength rewiring; nested ecological and geo-evolutionary feedbacks; multidimensional resilience; alternative states, hysteresis, and distinct tipping mechanisms; trophic and functional cascades; network robustness and redundancy; fallible early-warning signals; spatial patch/metacommunity dynamics; adaptive landscapes and path dependence. Proposes bounded typed interaction layers, candidate-link activation, conserved flux ledgers, disturbance histories, resilience observables, regional coupling, evolutionary timescale separation, and near/mid/far/dormant fidelity tiers. Emphasizes that resilience is not one score, centrality is context-dependent, early-warning indicators are probabilistic, and tipping/cascade mechanisms must not be collapsed into arbitrary thresholds. Research only; no general network solver, rewiring, tipping detector, runtime implementation, or validation is claimed.

### 2026-12-02 — nonequilibrium thermodynamics and biological self-organization

Research synthesis: `docs/SEEDRIFT_NONEQUILIBRIUM_THERMODYNAMICS_DISSIPATIVE_STRUCTURES_AND_BIOLOGICAL_SELF_ORGANIZATION_RESEARCH_2026-12-02.md`. Covers open nonequilibrium systems, chemical/electrochemical potentials, free energy and exergy, entropy production, dissipative structures, organism maintenance budgets, energetic limits of sensing and information processing, reaction–diffusion, Turing instabilities, mass-conserving redistribution and interface dynamics, biological waves/fronts, vegetation/resource patterning, convection, efficiency trade-offs, conservative numerical methods, and multiscale thermodynamic architecture. Emphasizes that entropy is not a generic disorder/fitness score, dissipation alone does not create life or complexity, maximum entropy production is not a universal ecological law, and reaction–diffusion patterns require mechanism-specific conditions. Proposes explicit pools, fluxes, driving potentials, stoichiometric reactions, boundaries, dissipation accounting, and near/mid/far/dormant fidelity. Research only; no entropy solver, general reaction–diffusion engine, thermodynamic engine, or runtime implementation is claimed.


### 2026-12-02 — quantum biology and biological coherence

Research synthesis: `docs/SEEDRIFT_QUANTUM_BIOLOGY_AND_BIOLOGICAL_COHERENCE_RESEARCH_2026-12-02.md`. Covers the evidence boundary between universal quantum chemistry and specialized biological quantum effects; local proton/hydrogen tunnelling and isotope effects in selected enzyme reactions; electron-transfer and redox-chain physics; photosynthetic excitons, electronic/vibronic coherence and ongoing functional debate; cryptochrome radical-pair magnetoreception and unresolved spin/behavioral transduction; DNA tautomerism and the unproven causal role of proton tunnelling in mutation; contested vibrational olfaction; proton wires and biological water networks; experimental standards, evidence tiers, and proposed bounded ISOVYRA data contracts. Emphasizes that quantum effects are local and mechanism-specific, enzyme tunnelling is not automatically catalytic, photosynthetic coherence does not imply quantum computation, and cryptochrome magnetoreception remains a plausible but unsettled hypothesis. Recommends ordinary reaction kinetics and redox/energy accounting as the baseline, with optional precomputed quantum-sensitive modifiers only for validated molecular processes. Research only; no quantum solver, gameplay implementation, tests, audits, or runtime validation claimed.


### 2026-12-02 — membrane biophysics, electrochemical gradients and bioelectric signaling

Research synthesis: `docs/SEEDRIFT_MEMBRANE_BIOPHYSICS_ELECTROCHEMICAL_GRADIENTS_AND_BIOELECTRIC_SIGNALING_RESEARCH_2026-12-02.md`. Covers lipid bilayer structure, composition and temperature/pressure phase behavior; electrochemical potential, Nernst/Goldman voltage, membrane capacitance and conductance; channels versus carriers, pumps and exchangers; proton-motive force as a shared energetic resource; osmosis, cell volume and membrane tension; mechanosensitive channel families and force-from-lipid/force-through-tether gating; membrane curvature and phase-separated domains; non-neural bioelectricity, calcium/pH signaling and collective cell behavior; coupled membrane–mechanics–metabolism feedbacks; quantitative equations, proposed ISOVYRA state contracts, fidelity tiers and safeguards. Emphasizes that membrane voltage is not an ATP meter, channels do not pump ions uphill, PMF has both electrical and chemical components and multiple consumers, mechanosensitivity depends on membrane/protein context, and bioelectricity is not synonymous with neural activity or cognition. Research only; no membrane solver, ion-channel system, bioelectric runtime, PMF engine, tests, audits, or runtime validation claimed.


### 2026-12-02 — cellular mechanochemistry, cytoskeletal force transmission, adhesion and matrix coupling

Research synthesis: `docs/SEEDRIFT_CELLULAR_MECHANOCHEMISTRY_CYTOSKELETON_ADHESION_AND_MATRIX_COUPLING_RESEARCH_2026-12-02.md`. Covers actin, microtubule and intermediate-filament mechanics; active motor stress and force balance; integrin-based focal adhesions, talin/vinculin mechanosensing and molecular-clutch behavior; cell–cell junctions and tissue force transmission; ECM composition, anisotropy, stiffness, viscoelasticity, poroelasticity and failure; cell-driven matrix deposition, alignment, cross-linking and degradation; nuclear mechanotransduction and context-dependent gene regulation; migration modes, collective active matter, morphogenesis, wound repair and mechanical memory; organelle mechanics; proposed ISOVYRA material/cell/adhesion/remodeling contracts; fidelity tiers and validation concepts. Emphasizes that stiffness alone is insufficient, adhesion can be load-sensitive and dynamic, cell movement depends on energy and substrate mechanics, and mechanical correlations do not establish deterministic cell fate. Research only; no cell mechanics, adhesion, cytoskeletal, ECM remodeling, tissue mechanics, gameplay implementation, tests, audits, or runtime validation claimed.


### 2026-12-02 — integrated morphogenesis, pattern formation and multiphysics of living systems

Research synthesis: `docs/SEEDRIFT_INTEGRATED_MORPHOGENESIS_PATTERN_FORMATION_AND_MULTIPHYSICS_RESEARCH_2026-12-02.md`. Integrates developmental gene-regulatory networks, morphogen reaction–diffusion and mass-conserving pattern formation, advection on moving tissues, bioelectric signaling, active mechanics, differential growth and tissue pressure, tissue phase behavior, collective active matter, intercellular fluid transport, mechano-metabolic feedback, plant auxin and cell-wall growth, fungal/microbial colony mechanics, branching/folding/segmentation/symmetry breaking, robustness under noise, organoid self-organization, numerical multiphysics coupling, and ISOVYRA applications. Establishes a coupled six-layer view (regulatory, chemical, bioelectric, mechanical, transport/material, energetic/history) with conservation-aware equations and multirate computation. Emphasizes that patterning is not universally Turing-driven, tissue motion changes signal transport, voltage and stiffness are not master controls, and gene networks and physical self-organization are complementary causal layers. Includes a broader cross-domain research program spanning living materials, planetary biophysics, ecology, evolution, fundamental physics, and scientific computing. Research only; no runtime implementation, tests, audits, validation, PR or merge actions claimed.


### 2026-12-02 — integrated developmental morphogenesis, pattern formation, tissue growth and regeneration

Research synthesis: `docs/SEEDRIFT_INTEGRATED_DEVELOPMENTAL_MORPHOGENESIS_PATTERN_FORMATION_AND_REGENERATION_RESEARCH_2026-12-02.md`. Treats development as one coupled system spanning axis formation and symmetry breaking; positional information and morphogen transport; gene-regulatory networks, competence and cell-state transitions; reaction–diffusion, mass-conserving patterns and oscillatory segmentation; cell division, intercalation, sorting and collective migration; tissue force balance, constitutive mechanics, pressure, differential growth, residual stress, folding and buckling; lumen hydraulics and branching; plant turgor/cell-wall/poroelastic growth; fungal hyphal tip mechanics and microbial colony development; mechanochemical and bioelectric coupling; wound repair, regeneration and developmental/material memory; evolutionary plasticity, canalization, modularity, allometry and evolvability. Compares model families (GRN/ODE, reaction–diffusion, cellular Potts, vertex, off-lattice, continuum, poroelastic, active-gel, phase-field and hybrid), conservation laws, numerical stability, multirate simulation, uncertainty/provenance and proposed ISOVYRA contracts/fidelity tiers. Emphasizes complementary genetic and physical causation, mechanism-specific pattern formation, finite mass/water/energy, context-dependent mechanosignaling, and the distinction between repair and regeneration. Research only; no developmental, tissue-growth, patterning, regeneration or gameplay runtime implementation, tests, audits or runtime validation claimed.


### 2026-12-02 — integrated organismal physiology, transport, sensing and locomotion

Research synthesis: `docs/SEEDRIFT_INTEGRATED_ORGANISMAL_PHYSIOLOGY_TRANSPORT_SENSING_AND_LOCOMOTION_RESEARCH_2026-12-02.md`. Connects scaling and diffusion constraints; transport-network topology and resilience; animal circulatory architectures, fluid mechanics, pigments and heat transfer; gas exchange, ventilation/perfusion and water balance; feeding, gut motility, digestion, absorption and microbiomes; excretion, osmoregulation, acid–base regulation and homeostasis; neural/endocrine/local control; sensory receptor evolution and sensorimotor feedback; muscle, elastic power amplification, hydrostatic/exoskeletal/endoskeletal support and substrate mechanics; plant xylem/phloem/stomatal hydraulics; fungal mycelial transport and mycorrhizal trade; microbial biofilm transport. Includes quantitative relationships for diffusion, Poiseuille flow, Murray-type branching, gas transfer, osmotic pressure, work/power, mass/energy budgets, exchange surfaces and coupled transport graphs. Emphasizes cross-system bottlenecks, lineage-specific solutions, conditional optimality, uncertainty, species capability profiles and proposed ISOVYRA fidelity tiers. Research only; no physiology runtime, gameplay implementation, tests, audits, or runtime validation claimed.


### 2026-12-02 — integrated life histories, reproduction, population dynamics and ecosystem engineering

Research synthesis: `docs/SEEDRIFT_INTEGRATED_LIFE_HISTORY_REPRODUCTION_POPULATION_AND_ECOSYSTEM_DYNAMICS_RESEARCH_2026-12-02.md`. Integrates individual allocation, growth, maturation, iteroparity/semelparity, capital/income breeding, parental investment, dormancy and propagules; sexual/asexual reproduction, alternation of generations, fungal and plant reproductive ecology, microbial horizontal gene transfer; senescence, damage/repair and competing mortality risks; stage-structured demography, density dependence and recruitment; dispersal, metapopulations, source–sink dynamics and spatial synchrony; competition, predation, mutualism, parasitism, disease and coexistence; ecosystem engineering, ecological memory, decomposition, food-web material flows, nutrient/carbon cycles, disturbance and succession; eco-evolutionary feedback. Includes resource allocation, population, matrix, dispersal, interaction-network and conservation abstractions, plus proposed ISOVYRA fidelity tiers and implementation sequence. Emphasizes that connectivity is not always beneficial, observed coexistence may be transient, offspring production is not recruitment, and ecological interactions modify both vital rates and evolution. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — integrated Earth systems, soils, hydrology, biogeochemistry and regime shifts

Research synthesis: `docs/SEEDRIFT_INTEGRATED_EARTH_SYSTEMS_SOILS_HYDROLOGY_BIOGEOCHEMISTRY_AND_REGIME_SHIFTS_RESEARCH_2026-12-02.md`. Connects geological parent material, physical/chemical/biological weathering, pedogenesis, soil horizons, texture/structure, biocrusts and soil carbon; soil-water retention, infiltration, unsaturated flow, evapotranspiration, groundwater recharge, surface-water/groundwater exchange, watershed routing and floodplain connectivity; carbon, nitrogen, phosphorus, sulfur, iron and trace-element cycling, stoichiometry and hydrological export; vegetation/root/canopy feedbacks on climate, water and carbon; biome boundaries, disturbance regimes, fire, drought, flood, erosion and compound events; post-disturbance recovery, resilience, hysteresis, tipping mechanisms and early-warning limitations; landscape fragmentation, patch mosaics and species-specific connectivity. Includes mass-balance equations, Richards-equation context, multi-pool nutrient exchange, disturbance and resilience state contracts, proposed ISOVYRA regional data contracts, fidelity tiers and calibration targets. Emphasizes bidirectional land–atmosphere coupling, groundwater delays, nutrient availability versus total stock, multi-timescale recovery, probabilistic warnings and strict conservation of water, carbon, nutrients and sediment. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — integrated planetary climate, atmospheric circulation, ocean systems and habitability

Research synthesis: `docs/SEEDRIFT_INTEGRATED_PLANETARY_CLIMATE_ATMOSPHERIC_OCEAN_AND_HABITABILITY_SYSTEMS_RESEARCH_2026-12-02.md`. Connects planetary energy balance, radiative transfer, greenhouse forcing and feedbacks, thermal inertia, atmospheric rotation/pressure/circulation, convection, jets, storm tracks, monsoons and tropical cyclones; cloud microphysics, aerosols and precipitation; ocean heat storage, mixed layers, salinity, stratification, gyres, overturning, eddies and air–sea energy exchange; ocean carbonate chemistry, oxygen minimum zones, nutrients, marine heatwaves and sea ice; glacier/permafrost biogeochemistry, ice-sheet dynamics and sea-level change; ENSO and other climate modes, compound extremes, planetary habitability, carbon–silicate regulation, atmospheric escape, redox evolution and tipping cascades. Includes conserved planetary reservoirs, latitude-band energy balance, ocean vertical-column concepts, water/salt/carbon/energy conservation, multirate climate hierarchy, proposed ISOVYRA planetary and regional state contracts, fidelity tiers and staged implementation order. Distinguishes existing regional atmosphere/weather systems from proposed global climate/ocean/cryosphere architecture; explicitly records uncertainty in clouds, aerosols, circulation thresholds and tipping cascades. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — integrated planetary geology, tectonics, geodynamics and habitable landscapes

Research synthesis: `docs/SEEDRIFT_INTEGRATED_PLANETARY_GEOLOGY_TECTONICS_GEODYNAMICS_AND_HABITABLE_LANDSCAPES_RESEARCH_2026-12-02.md`. Connects planetary thermal evolution, mantle convection and rheology, stagnant/mobile/sluggish/episodic lid regimes, crust formation and differentiation, mineral evolution, lithosphere mechanics, fault networks and permeability, earthquake rupture and secondary hazards, magmatism and eruption dynamics, volcanic gas/climate effects, hydrothermal circulation, serpentinization and subsurface microbial energy, weathering, erosion, sediment routing, groundwater and basins, core-mantle coupling and dynamo history, tectonic controls on topography, biogeography, disturbance and ecological opportunity. Includes conservation-based thermal, stress, magma, hydrothermal, sediment and carbon abstractions; proposed ISOVYRA planetary/province/regional/local state contracts; multirate timescale architecture; fidelity tiers; implementation order; uncertainty and evidence boundaries. Explicitly distinguishes existing seeded atmosphere and volcanic emitters from unimplemented mantle convection, plate motion, fault rupture, hydrothermal and geological carbon-cycle engines. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — integrated hydrospheres, ocean worlds, water-rock-life systems

Research synthesis: `docs/SEEDRIFT_INTEGRATED_HYDROSPHERES_OCEAN_WORLDS_WATER_ROCK_LIFE_SYSTEMS_RESEARCH_2026-12-02.md`. Connects planetary water inventories and phase behavior; surface ocean circulation, tides, stratification, thermohaline transport and mixing; heat, salinity, oxygen and nutrient budgets; carbon/alkalinity chemistry; aquatic food webs and chemosynthesis; sea ice, glaciers, subglacial hydrology and ice-ocean pumping; Europa, Enceladus, Titan and Ceres ocean-world structures; groundwater, catchments, rivers, lakes and wetlands; compound hydrological hazards; and coupled climate-geology-ecology feedbacks. Includes conservation equations, planetary/ocean/aquifer/ocean-world state contracts, multirate numerical architecture, fidelity tiers, integration boundaries, uncertainty and evidence safeguards. Explicitly distinguishes existing regional hydrology/atmosphere approximations from unimplemented global ocean circulation, tides, carbonate chemistry, aquifers, cryosphere flow and ocean-world interior systems. Research only; no runtime implementation or validation claimed.


### 2026-12-02 — integrated planetary biospheres, origin, evolution and life detection

Research synthesis: `docs/SEEDRIFT_INTEGRATED_PLANETARY_BIOSPHERES_ORIGIN_EVOLUTION_AND_LIFE_DETECTION_RESEARCH_2026-12-02.md`. Connects planetary geochemical disequilibria and candidate abiogenesis environments; heterogeneous prebiotic reaction networks, concentration and activation; RNA-world, metabolism-first, protocell-first and hybrid origin frameworks; transition to heredity and Darwinian evolution; genetic information, horizontal gene transfer and LUCA reconstruction; chemiosmosis and metabolic guilds; microbial communities, syntrophy and endosymbiosis; multicellularity, developmental integration and evolutionary transitions in individuality; population genetics, speciation, extinction and ecological networks; biosphere-scale carbon, oxygen, nutrient and redox feedbacks; extremophile constraints, dormancy and planetary habitability; biosignatures, false positives, false negatives, preservation and sampling bias. Includes reaction-network, replicator, resource-limited population, metabolic-flux and multilevel-selection models; proposed ISOVYRA causal layers, state contracts, fidelity tiers, integration order and numerical safeguards. Explicitly separates existing regional ecology/atmosphere/fauna foundations from unimplemented abiogenesis, genetic evolution, population genetics, planetary biosphere feedback and life-detection systems. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — deep-time biosphere evolution, oxygenation, extinctions and planetary transitions

Research synthesis: `docs/SEEDRIFT_DEEP_TIME_BIOSPHERE_EVOLUTION_OXYGENATION_EXTINCTIONS_AND_PLANETARY_TRANSITIONS_RESEARCH_2026-12-02.md`. Integrates early atmosphere/hydrosphere redox evolution; oxygenic photosynthesis, oxygen sinks and nutrient-limited delayed oxygenation; heterogeneous atmospheric and ocean oxygenation; Proterozoic microbial/eukaryotic transitions; Phanerozoic climate-carbon regimes and biosphere vulnerability; paleogeography, tectonic forcing and habitat connectivity; the Big Five mass extinctions, trigger-versus-kill cascades, selectivity, refugia and extinction debt; ecological and functional recovery, evolutionary radiations and ecosystem engineering; comparative rocky-planet trajectories; deep-time biosignature preservation and proxy uncertainty. Includes reservoir/redox/climate budgets, biodiversity hazard and recovery abstractions, proxy observation models, proposed ISOVYRA epoch/biosphere/archive layers, event-driven multirate architecture, fidelity tiers and conservation safeguards. Explicitly separates existing regional ecology/atmosphere foundations from unimplemented geological time, long-term carbon-redox cycling, macroevolution, mass-extinction and proxy archive engines. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — planetary biodiversity, biogeography and ecosystem complexity

Research synthesis: `docs/SEEDRIFT_PLANETARY_BIODIVERSITY_BIOGEOGRAPHY_AND_ECOSYSTEM_COMPLEXITY_RESEARCH_2026-12-02.md`. Integrates spatial population ecology, metapopulations, source–sink dynamics, species-specific dispersal and connectivity; island and habitat-island biogeography, area/isolation/age and dynamic archipelagos; planetary biodiversity gradients, environmental heterogeneity, species–area scaling and observation bias; community assembly, competition, facilitation, priority effects and stochastic coexistence; weighted trophic food webs, dynamic and multiplex interaction networks, rewiring and trophic cascades; biodiversity–ecosystem-function mechanisms, functional redundancy and function-specific fluxes; biome feedbacks, disturbance mosaics, succession, ecological memory, resilience and regime shifts; evolutionary biogeography, speciation and adaptive radiation. Includes quantitative model candidates, proposed ISOVYRA habitat/population/trait/interaction/disturbance contracts, active–dormant population reconciliation, fidelity tiers, conservation and determinism safeguards, calibration targets and implementation ordering. Explicitly distinguishes existing seeded planet/regional ecology/fauna/atmosphere foundations from proposed macroecological and biogeographic systems. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — spatial genomics, local adaptation and eco-evolutionary geography

Research synthesis: `docs/SEEDRIFT_SPATIAL_GENOMICS_LOCAL_ADAPTATION_AND_ECOEVOLUTIONARY_GEOGRAPHY_RESEARCH_2026-12-02.md`. Extends planetary biogeography into population-genetic structure, drift, effective population size, mutation, recombination, selection and genetic load; landscape-genetic connectivity, resistance graphs, isolation by distance/environment and spatial replication; local adaptation, reaction norms and phenotypic plasticity; demographic, genetic and evolutionary rescue; hybridization, introgression, hybrid zones, speciation and lineage divergence; phylogenetic diversity and spatial community assembly; coevolution across mutualism–antagonism continua; eco-evolutionary range feedbacks and deep-time diversification integrated with Earth history. Includes quantitative model candidates, proposed population-genetic/trait/gene-flow/lineage/hybridization data contracts, fidelity tiers, evolutionary update cadence, active–dormant accounting safeguards, calibration plan and evidence limits. Explicitly distinguishes existing ISOVYRA ecological foundations from proposed genetic/evolutionary systems. Research only; no runtime implementation or tests claimed.


### 2026-12-02 — evolutionary development, major transitions and ecosystem engineering

Research synthesis: `docs/SEEDRIFT_EVOLUTIONARY_DEVELOPMENT_MAJOR_TRANSITIONS_AND_ECOSYSTEM_ENGINEERING_RESEARCH_2026-12-02.md`. Integrates gene-regulatory networks and cis-regulatory evolution; developmental modularity, pleiotropy, co-option, duplication, heterochrony, plasticity and canalization; cell differentiation, pattern formation and morphogenesis; eukaryogenesis, mitochondrial and plastid endosymbiosis, organelle integration and horizontal gene transfer; repeated origins of multicellularity, group reproduction, life cycles, division of labor and conflict suppression; cancer as somatic evolution within multicellular constraints; eusociality and transitions in individuality; Ediacaran-Cambrian ecological restructuring, predation, defense and macroevolutionary radiations; ecosystem engineering by microbial mats, plants, soils, reefs and bioturbators; niche construction and local-to-planetary feedbacks across carbon, oxygen, sulfur, nutrients, sediment and hydrology. Includes quantitative conceptual models, proposed lineage/development/life-cycle/symbiosis/multicellular/engineer data contracts, integrated causal layers, multirate update sequence, fidelity tiers, numerical safeguards, calibration strategy, uncertainty register and conservative implementation order. Explicitly distinguishes current ISOVYRA foundations from proposed genetic, developmental, endosymbiotic, multicellular, macroevolutionary and planetary engineering systems. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — life-history evolution, reproduction, dispersal, dormancy, senescence and ecological succession

Research synthesis: `docs/SEEDRIFT_LIFE_HISTORY_REPRODUCTION_DISPERSAL_DORMANCY_SENESCENCE_AND_ECOLOGICAL_SUCCESSION_RESEARCH_2026-12-02.md`. Integrates life-history allocation and vital rates; fast–slow continua and their empirical limits; age/stage-structured demography; asexuality, sex, recombination, mating systems, sex allocation, adult sex-ratio feedbacks, sexual selection and parental care; iteroparity, semelparity, reproductive timing and complex life cycles; multiphase dispersal, abiotic/biotic vectors, kernels, establishment and disperser networks; biological dormancy, diapause, quiescence, seed/propagule banks and bet-hedging; growth, maturation, mortality, senescence theories and decomposition; disturbance regimes, primary/secondary succession, facilitation/inhibition/tolerance, ecological memory, alternative states and hysteresis; fire ecology, resprouting, reseeding, serotiny, compound disturbances and ecosystem recovery. Includes demographic and dispersal equations, proposed life-history/reproductive/propagule/dispersal/dormancy/senescence/disturbance/succession contracts, links to existing regional and dormant-fauna systems, fidelity tiers, numerical safeguards, future validation strategy and uncertainty register. Explicitly separates biological dormancy from simulation residency and current ISOVYRA foundations from proposed life-history and succession systems. Research only; no runtime implementation, tests, audits or validation claimed.

## Additional integrated research

- [Movement ecology, migration, navigation, foraging and collective spatial behavior](./SEEDRIFT_MOVEMENT_ECOLOGY_MIGRATION_NAVIGATION_FORAGING_AND_COLLECTIVE_SPATIAL_BEHAVIOR_RESEARCH_2026-12-02.md) — locomotor biomechanics and energetics; patch foraging and risk; multisensory navigation, magnetoreception and spatial memory; migration and functional connectivity; territoriality, collective movement, trails, burrows and ecosystem engineering. Research only; no runtime implementation.

## Additional integrated research

- [Information ecology, communication networks, social learning and cultural evolution](./SEEDRIFT_INFORMATION_ECOLOGY_COMMUNICATION_SOCIAL_LEARNING_AND_CULTURAL_EVOLUTION_RESEARCH_2026-12-02.md) — information theory and signal detection; multimodal animal communication; acoustic, chemical, vibrational and electrical channels; microbial quorum sensing; plant/fungal signaling evidence; social learning, traditions, network dynamics, cultural evolution and bounded simulation architecture. Research only; no runtime implementation.


### 2026-12-02 — collective intelligence, distributed computation, self-organization and emergent ecosystem decision-making

Research synthesis: `docs/SEEDRIFT_COLLECTIVE_INTELLIGENCE_DISTRIBUTED_COMPUTATION_SELF_ORGANIZATION_AND_ECOSYSTEM_DECISION_MAKING_RESEARCH_2026-12-02.md`. Integrates operational definitions and evidence standards for collective intelligence; pool-of-competence, wisdom-of-crowds, social amplification and distributed consensus; local interactions, positive/negative feedback and self-organization; collective sensing, correlated errors, information provenance and network topology; group motion and active matter; flexible division of labor, task queues, cooperation, conflict and public goods; stigmergy, environmental memory and collective construction; biological computation across cells, colonies and ecosystems; failure modes including misinformation cascades, lock-in, fragmentation, congestion and specialist loss. Includes consensus, interaction-graph, reaction-diffusion, task-allocation and active-matter model families; proposed ISOVYRA collective, social-state, decision, sensing, task, trace, structure and ecological-flux contracts; deterministic multirate integration, fidelity tiers, bounded-work budgets, evidence limits and research-to-implementation ordering. Explicitly distinguishes current regional simulation, acoustics, atmosphere, hydrology and fauna foundations from unimplemented collective cognition, swarm decision, task allocation, social learning and stigmergic systems. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — evolutionary game theory, ecological strategies, conflict, cooperation and social evolution

Research synthesis: `docs/SEEDRIFT_EVOLUTIONARY_GAME_THEORY_ECOLOGICAL_STRATEGIES_CONFLICT_COOPERATION_AND_SOCIAL_EVOLUTION_RESEARCH_2026-12-02.md`. Integrates context-dependent evolutionary payoffs; byproduct mutualism, kin selection, direct/indirect reciprocity, partner choice, assortment and network structure; public goods, free-riding, common-pool resources and intergenerational dilemmas; spatial structure, mobility and environmental feedback; exploitative/interference competition, contest assessment and resource-holding potential; context-specific dominance, hierarchy, coalitions and alliances; signaling, honesty and deception; punishment, policing, reward and withdrawal; microbial public goods, cheating and biofilm spatial ecology; bounded behavioral economics, risk, opportunity cost and learning; eco-evolutionary cycles and strategy polymorphism. Includes matrix games, replicator/replicator-mutator, repeated agent games, spatial/network games, contest and resource-feedback models; proposed ISOVYRA strategy, condition, relationship, partner-choice, social-dilemma, resource-governance, contest, hierarchy, coalition, network and eco-evolutionary state contracts; deterministic multirate integration, fidelity tiers, calibration questions and evidence safeguards. Explicitly distinguishes current regional ecology/fauna foundations from unimplemented social strategy, reputation, hierarchy, punishment and evolutionary dynamics. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — predator–prey coevolution, camouflage, mimicry, defense and sensory arms races

Research synthesis: `docs/SEEDRIFT_PREDATOR_PREY_COEVOLUTION_CAMOUFLAGE_MIMICRY_DEFENSE_AND_SENSORY_ARMS_RACES_RESEARCH_2026-12-02.md`. Integrates reciprocal selection, evolutionary trade-offs and diffuse coevolution; staged predation from encounter/detection/recognition/localization through pursuit/capture/handling; predator-relative visual systems, background matching, disruptive coloration, countershading, masquerade, transparency, motion camouflage and dazzle; non-visual acoustic/olfactory crypsis and less-established mechanosensory/thermal channels; aposematism, Batesian/Müllerian/aggressive mimicry, frequency dependence, predator learning and synchrony; chemical, structural, physiological, behavioral and group defenses; predator sensory switching, search images, prey switching and handling adaptations; ontogeny, seasonality and environmental mismatch. Includes signal-detection, staged encounter, functional-response, optimal-foraging, evolutionary and agent-based model families; proposed ISOVYRA sensory, camouflage, signal, chemical/structural defense, escape, predator search/handling/learning, encounter and risk-field contracts; links to acoustic, atmospheric, fauna, biomaterial and regional simulation foundations; deterministic bounded updates, fidelity tiers, validation questions and evidence caveats. Explicitly distinguishes existing systems from unimplemented multisensory perception, camouflage evaluation, warning learning, mimicry and coevolution. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — host–parasite coevolution, parasitoids, host manipulation and biological control

Research synthesis: `docs/SEEDRIFT_HOST_PARASITE_COEVOLUTION_PARASITOIDS_HOST_MANIPULATION_AND_BIOLOGICAL_CONTROL_RESEARCH_2026-12-02.md`. Covers parasite/pathogen/parasitoid distinctions; exposure, entry, establishment, infection, pathology and transmission stages; host resistance versus tolerance, avoidance, repair and immunopathology; immune evasion and parasitoid effectors; parasitoid host-stage compatibility, superparasitism, multiparasitism and priority effects; adaptive host manipulation versus incidental pathology with causal evidence criteria; neural, endocrine and metabolic effects; trophic transmission and stage-specific manipulation; reproductive manipulation by endosymbionts and vertical/horizontal transmission; defensive microbiomes, symbiosis and host–parasite–microbiome interactions; coinfection, competition, facilitation, hyperparasites, environmental reservoirs, vectors, virulence evolution and biological control. Includes quantitative model families, proposed ISOVYRA parasite profiles, host-defense and infection-state contracts, life-cycle and transmission records, manipulation confidence, microbiome state, regional reservoirs, bounded active/dormant integration, fidelity tiers and calibration questions. Explicitly distinguishes current ecology/atmosphere/hydrology/fauna foundations from unimplemented infection and coevolution systems. Research only; no runtime implementation or validation claimed.


### 2026-12-02 — plant–herbivore coevolution, plant immunity, chemical ecology, root networks and pollination

Research synthesis: `docs/SEEDRIFT_PLANT_HERBIVORE_COEVOLUTION_IMMUNITY_CHEMICAL_ECOLOGY_ROOT_NETWORKS_AND_POLLINATION_RESEARCH_2026-12-02.md`. Covers plants as spatially structured, resource-limited ecological agents; plant–herbivore reciprocal adaptation and molecular defense/counterdefense; damage- and herbivore-associated cues; pattern- and effector-triggered immunity; JA/SA/ET crosstalk, calcium, ROS, electrical signals, systemic defense and priming; structural and chemical defenses, herbivore detoxification/sequestration and microbial effectors; herbivore-induced volatiles, indirect defense and plant–plant cues; root exudates, rhizosphere transport, allelopathy evidence requirements and belowground herbivory; mycorrhizal exchange/common networks with evidence caveats; pollination, floral rewards/deception, phenological mismatch, seed dispersal and recruitment; plant microbiomes, ecosystem engineering and plant–soil feedback. Includes quantitative model families, proposed ISOVYRA plant functional/tissue/defense, herbivory, chemical signal, rhizosphere, mycorrhizal, pollination and seed-dispersal contracts; integration with regional ecology, hydrology, atmosphere, microbes, fauna, acoustics and biomaterials; bounded simulation, fidelity tiers and calibration questions. Explicitly distinguishes existing foundations from unimplemented plant immunity, rhizosphere, symbiosis, pollination and coevolution systems. Research only; no runtime implementation or validation claimed.


### 2026-12-02 — plant hydraulics, photosynthesis, forest architecture and vegetation–climate feedbacks

Research synthesis: `docs/SEEDRIFT_PLANT_HYDRAULICS_PHOTOSYNTHESIS_FOREST_ARCHITECTURE_AND_VEGETATION_CLIMATE_RESEARCH_2026-12-02.md`. Covers soil–plant–atmosphere water-potential gradients; root uptake by soil layer and hydraulic redistribution; xylem transport, embolism, hydraulic safety margins, capacitance and drought mortality; stomatal regulation, VPD, leaf energy balance and C3/C4/CAM photosynthesis; source–sink carbon allocation, NSC storage and allometric growth; crown architecture, canopy stratification, light competition, self-thinning, gap dynamics and mechanical stability; plant functional traits, phenology, succession and biome migration; vegetation effects on albedo, evapotranspiration, roughness, atmospheric moisture, carbon and fire feedbacks. Includes quantitative model families, proposed ISOVYRA plant/cohort/region state contracts, interfaces with hydrology, atmosphere, soil, fire, fauna and rendering, deterministic bounded scheduling, fidelity tiers, calibration experiments and common modeling errors. Explicitly distinguishes existing regional ecology/hydrology/atmosphere foundations from unimplemented mechanistic plant hydraulics, photosynthesis, carbon allocation, forest demography and vegetation–climate feedbacks. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — soil formation, rhizosphere biogeochemistry, nutrient acquisition, decomposition and soil food webs

Research synthesis: `docs/SEEDRIFT_SOIL_FORMATION_RHIZOSPHERE_NUTRIENT_CYCLING_DECOMPOSITION_AND_SOIL_FOOD_WEBS_RESEARCH_2026-12-02.md`. Covers soil-forming factors and parent material; mineral weathering, horizons, texture, aggregates, pore networks, water retention and redox; litter, POM, DOM, microbial biomass, necromass, MAOM and pyrogenic carbon; microbial carbon-use efficiency and mineral stabilization; root exudates, rhizosphere priming and nutrient mobilization; nitrogen pools, mineralization, immobilization, nitrification, denitrification and biological fixation; phosphorus weathering, sorption, occlusion and microbial mobilization; mycorrhizal nutrient exchange and soil-carbon effects; soil food webs, microbial grazers, earthworms, termites, ants and bioturbation; erosion, deposition, fire and flood legacies. Includes quantitative model families, proposed ISOVYRA soil-layer and pool-ledger contracts, integration with geology, hydrology, vegetation, microbes, fauna, atmosphere and fire, deterministic scheduling, fidelity tiers, conservation equations, calibration experiments and common modeling errors. Explicitly separates current regional foundations from unverified/unimplemented soil biogeochemistry mechanisms. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — freshwater, groundwater, wetlands, river networks and aquatic–terrestrial connectivity

Research synthesis: `docs/SEEDRIFT_FRESHWATER_GROUNDWATER_WETLANDS_RIVER_NETWORKS_AND_AQUATIC_TERRESTRIAL_CONNECTIVITY_RESEARCH_2026-12-02.md`. Covers watershed topology and multidimensional aquatic connectivity; unconfined, confined, perched, fractured-rock, karst and alluvial aquifers; groundwater head, recharge, baseflow, springs, groundwater-dependent ecosystems and water quality; river hydraulics, channel patterns, sediment budgets, flood thresholds and hyporheic exchange; lake thermal structure, light, oxygen budgets, eutrophication and internal nutrient loading; wetland hydroperiod, redox gradients, carbon/peat storage, methane pathways, nutrient retention and vegetation succession; estuaries, salinity intrusion, aquatic primary production, microbial loops, freshwater food webs, fish movement, amphibian life histories, aquatic–terrestrial subsidies, riparian corridors and floodplain pulse dynamics; drought propagation, floods and regime shifts. Includes quantitative model families, proposed ISOVYRA watershed/reach/aquifer/lake/wetland contracts, ownership boundaries, deterministic coupling sequence, water/sediment/nutrient/carbon/oxygen conservation ledgers, fidelity tiers, region streaming, integration with existing atmosphere/hydrology/soil/geology/vegetation/fauna systems, calibration data families and common modeling failures. Explicitly distinguishes current regional hydrology/atmosphere foundations from unverified or unimplemented groundwater, morphodynamics, lake, wetland, water-quality and aquatic food-web mechanisms. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — marine ecosystems, ocean circulation, coastal dynamics and blue carbon

Research synthesis: `docs/SEEDRIFT_MARINE_ECOSYSTEMS_OCEAN_CIRCULATION_COASTAL_DYNAMICS_AND_BLUE_CARBON_RESEARCH_2026-12-02.md`. Covers ocean-basin structure, water masses, air–sea exchange, surface and thermohaline circulation, Coriolis/geostrophic flow, tides, waves, storm surge, eddies, fronts and upwelling; mixed layers, thermoclines, light and water-column structure; carbonate chemistry, acidification, carbon pumps, nitrogen/phosphorus/silica cycling, oxygen minimum zones, marine snow and microbial transformations; phytoplankton functional groups, harmful blooms, kelp, seagrass and coral holobionts; reef carbonate production/erosion, bleaching and recovery; mangroves, salt marshes, tidal flats, coastal blue carbon and habitat mosaics; deep-sea benthos, hydrothermal vents, cold seeps, marine food webs, larval connectivity, migration, disease and compound climate extremes; coastal geomorphology, sea-level change and sediment dynamics. Includes quantitative model families, proposed ISOVYRA marine basin/region/habitat/reef/blue-carbon contracts, ownership boundaries, deterministic coupling sequence, water/salt/heat/carbon/nutrient/oxygen/sediment ledgers, fidelity tiers, region streaming, integration with atmosphere, freshwater, hydrology, geology, vegetation, fauna and terrain, calibration data families and common modeling failures. Explicitly distinguishes current regional simulation/atmosphere/hydrology foundations from unverified or unimplemented ocean circulation, tides, waves, carbonate chemistry, marine food webs, reef budgets and coastal carbon systems. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — polar ecosystems, sea ice, glaciers, permafrost and cryosphere–climate feedbacks

Research synthesis: `docs/SEEDRIFT_POLAR_ECOSYSTEMS_SEA_ICE_GLACIERS_PERMAFROST_AND_CRYOSPHERE_CLIMATE_FEEDBACKS_RESEARCH_2026-12-02.md`. Covers Arctic–Antarctic distinctions; sea-ice formation, brine rejection, snow insulation, melt ponds, albedo, leads, ridging, drift, polynyas and ice categories; snowpack, firn, active layers and ground frost; permafrost, ground-ice types, thermokarst, carbon decomposition and methane uncertainty; glacier and ice-sheet mass balance, ice flow, grounding lines, ice shelves, basal melt, buttressing, calving and iceberg lifecycles; ice–ocean–atmosphere exchange, stratification, overturning circulation and polar amplification; ice algae, phytoplankton, krill, polar food webs, tundra and species life histories; sea-level fingerprints, isostatic adjustment, glacial erosion, coastal thaw and freshwater regimes. Includes quantitative model families, proposed ISOVYRA cryosphere modules and ownership contracts, typed exchange records, water/salt/energy/carbon/sediment/ice-mass ledgers, deterministic multi-rate coupling, fidelity tiers, integration with existing atmosphere/hydrology/soil/marine/geology/vegetation/fauna foundations, calibration data families and failure modes. Explicitly distinguishes current regional foundations from proposed/unverified cryosphere mechanisms. Research only; no runtime implementation, tests, audits, parser checks or validation claimed.


### Atmospheric chemistry, aerosols, cloud microphysics, precipitation and atmospheric electricity — 2026-12-02

Research document: `docs/SEEDRIFT_ATMOSPHERIC_CHEMISTRY_AEROSOLS_CLOUD_MICROPHYSICS_PRECIPITATION_AND_ATMOSPHERIC_ELECTRICITY_RESEARCH_2026-12-02.md`

Comprehensive research covering atmospheric species and phase-aware chemistry; oxidation and photochemistry; aerosol sources, size modes, transport, aging, deposition and cloud activation; cloud thermodynamics; warm-rain and mixed-phase microphysics; precipitation phase and routing; cloud/aerosol radiation; storm electrification and lightning; atmospheric nutrient deposition; extreme events; quantitative model families; proposed ISOVYRA architecture, ownership contracts, conservation ledgers, deterministic scheduling, persistence, fidelity tiers, calibration targets and failure modes. Explicitly separates the existing regional gas/wind/cloud-water/hydrology foundation from proposed aerosol, chemistry, microphysics, radiation and electricity mechanisms. Research only; no runtime implementation claimed.



### Planetary atmospheric circulation, monsoons, jet streams, storm tracks and extreme weather — 2026-12-02

Research document: `docs/SEEDRIFT_PLANETARY_ATMOSPHERIC_CIRCULATION_MONSOONS_JET_STREAMS_STORM_TRACKS_AND_EXTREME_WEATHER_RESEARCH_2026-12-02.md`

Comprehensive research covering planetary energy forcing and rotating-fluid dynamics; Hadley/Ferrel/Polar circulation and pressure belts; jets, Rossby waves and wave breaking; storm tracks, fronts and extratropical cyclones; monsoon onset/withdrawal and intraseasonal variability; ENSO/MJO-like modes and teleconnections; tropical cyclone genesis, intensification, steering, landfall and ocean coupling; atmospheric rivers; blocking; severe convection; compound extremes; quantitative model families; proposed ISOVYRA architecture and ownership contracts; moisture, energy and momentum accounting; deterministic multirate scheduling, spatial LOD, persistence, calibration targets and failure modes. Explicitly distinguishes the existing regional atmosphere/weather approximations from proposed planetary circulation mechanisms. Research only; no runtime implementation claimed.



### Integrated planetary water cycle, moisture recycling, precipitation extremes and hydrological memory — 2026-12-02

Research document: `docs/SEEDRIFT_INTEGRATED_PLANETARY_WATER_CYCLE_MOISTURE_RECYCLING_PRECIPITATION_EXTREMES_AND_HYDROLOGICAL_MEMORY_RESEARCH_2026-12-02.md`

Comprehensive research covering global water inventory and control volumes; atmospheric vapor/cloud/precipitation reservoirs; evaporation, transpiration, sublimation and canopy interception; moisture transport, source attribution and precipitation recycling; cloud/precipitation formation and phase; rain-on-snow; infiltration, soil water, groundwater and aquifer exchange; catchment, river, lake, wetland, floodplain and coastal routing; multi-stage drought propagation and hydrological memory; pluvial, fluvial, flash and compound coastal flooding; sediment, nutrient and water-quality transfers; water-energy-carbon coupling; quantitative model families; proposed ISOVYRA ownership contracts, paired transfers, conservation ledgers, deterministic scheduling, LOD, persistence, calibration and failure modes. Explicitly distinguishes existing regional systems/research foundations from unverified unified water-cycle mechanisms. Research only; no runtime implementation claimed.



### Planetary biogeochemical cycles, elemental transport and ecosystem stoichiometry — 2026-12-02

Research document: `docs/SEEDRIFT_PLANETARY_BIOGEOCHEMICAL_CYCLES_ELEMENTAL_TRANSPORT_AND_ECOSYSTEM_STOICHIOMETRY_RESEARCH_2026-12-02.md`

Comprehensive integration of carbon, nitrogen, phosphorus, sulfur, oxygen, iron and silicon cycles; mineral weathering and geological supply; atmospheric dust/deposition; soil and rhizosphere transformations; microbial guilds and redox pathways; plant nutrient uptake and mycorrhizal exchange; river, wetland, estuary and ocean transport; marine biological pumps; sediment diagenesis and burial; ecological stoichiometry and co-limitation; eutrophication, hypoxia and acidification; fire/volcanic/disturbance pulses; quantitative reaction networks; proposed ISOVYRA pool ownership, stoichiometric transfer contracts, deterministic scheduling, LOD and calibration. Includes a broader cross-domain research gap map covering geomorphology, natural hazards, cryosphere, radiation/photochemistry, sensory ecology, animal movement, reproduction, evolutionary genetics, succession, habitability, world generation and simulation engineering. Explicitly separates known project foundations from proposed mechanisms. Research only; no runtime implementation claimed.



### Planetary geomorphology, landscape evolution, sediment connectivity and mass wasting — 2026-12-02

Research document: `docs/SEEDRIFT_PLANETARY_GEOMORPHOLOGY_LANDSCAPE_EVOLUTION_SEDIMENT_CONNECTIVITY_AND_MASS_WASTING_RESEARCH_2026-12-02.md`

Comprehensive research covering tectonic uplift/subsidence and base-level change; physical, chemical and biological weathering; regolith and soil production; hillslope creep, colluvial storage and rockfall; bedrock incision and alluvial channel morphodynamics; sediment budgets, grain classes, provenance and catchment connectivity; glacial abrasion, moraines, outwash, glacial lakes and permafrost mass wasting; aeolian entrainment, saltation, dunes and dust; karst dissolution, cave evolution and sinkhole collapse; coastal sediment cells, estuaries, deltas, sediment retention, avulsion and subsidence; landslides, debris flows, lahars and cascading hazards; vegetation/root biogeomorphic feedbacks; quantitative landscape-evolution model families; proposed ISOVYRA sediment ledger, terrain/material ownership, deterministic multiscale scheduling, streaming boundaries, persistence, calibration and failure modes. Includes a further cross-domain research sequence. Explicitly distinguishes known project foundations from proposed mechanisms. Research only; no runtime implementation claimed.



### Natural hazards, cascading disasters, multi-hazard risk and environmental recovery — 2026-12-02

Research document: `docs/SEEDRIFT_NATURAL_HAZARDS_CASCADING_DISASTERS_MULTIHAZARD_RISK_AND_RECOVERY_RESEARCH_2026-12-02.md`

Comprehensive research on hazard/exposure/vulnerability/impact/risk distinctions; triggering, amplification, compound, cascading and recovery-interference relationships; earthquake source mechanics, ground motion, liquefaction, rupture and tsunami generation; volcanic eruptions, lava, pyroclastic density currents, ash, gases and lahars; landslides, rockfalls, debris flows and channel blockage; wildfire spread, soil changes and post-fire erosion; pluvial/fluvial/flash floods and dam-break waves; glacial lake outburst floods and permafrost failure; tsunamis, storm surge and compound coastal flooding; karst collapse and subsidence; atmospheric extremes; ecological and asset vulnerability; warning/detection latency; recovery and persistent disturbance memory; proposed deterministic Hazard Event Orchestrator, causal graph, event lineage, domain ownership, multiscale scheduling, streaming-safe persistence, uncertainty, calibration and integrated cascade scenarios. Includes further research gaps. Explicitly distinguishes known ISOVYRA foundations from proposed mechanisms. Research only; no runtime implementation claimed.



### Cryosphere physics: snow, glaciers, ice sheets, sea ice, permafrost and climate feedbacks — 2026-12-02

Research document: `docs/SEEDRIFT_CRYOSPHERE_PHYSICS_SNOW_GLACIERS_ICE_SHEETS_SEA_ICE_PERMAFROST_AND_FEEDBACKS_RESEARCH_2026-12-02.md`

Comprehensive research covering snow accumulation, SWE, redistribution, metamorphism, stratigraphy, compaction, albedo, energy balance, melt/refreezing, avalanches; firn and glacier mass balance, ice deformation, basal sliding/hydrology, glacier geometry, surges, debris cover and proglacial landscapes; ice-sheet stress balance, grounding lines, ice-shelf buttressing, marine ice-sheet instability, basal melt and calving; sea-ice thermodynamics, brine rejection, thickness distributions, melt ponds, leads, polynyas, drift, ridging and Arctic–Antarctic distinctions; permafrost temperature/enthalpy, active layers, unfrozen water, taliks, frozen-soil hydrology, thermokarst, ground-ice collapse, thaw subsidence and mass wasting; subglacial drainage, ocean/atmosphere coupling, albedo and insulation feedbacks, cryosphere microbial ecology, sediment/nutrient/carbon transfer, hazards, exoplanetary volatile ice, quantitative model families, proposed ISOVYRA domain ownership, conserved phase/energy/material transfers, deterministic scheduling, LOD, persistence, calibration and failure modes. Includes additional cross-domain research topics. Explicitly distinguishes known project foundations from proposed mechanisms. Research only; no runtime implementation claimed.



### Planetary radiation, radiative transfer, photochemistry, aerosols and biological light — 2026-12-02

Research document: `docs/SEEDRIFT_PLANETARY_RADIATIVE_TRANSFER_PHOTOCHEMISTRY_STELLAR_SPECTRA_AEROSOLS_AND_BIOLOGICAL_LIGHT_RESEARCH_2026-12-02.md`

Comprehensive research covering stellar spectra and orbital forcing; planetary energy budgets; radiation quantities and wavelength bands; atmospheric radiative-transfer equation, optical depth, direct/diffuse flux and multiple scattering; gas absorption, greenhouse behavior, pressure broadening and collision-induced absorption; Rayleigh/Mie scattering; cloud and aerosol optical/microphysical effects; volcanic haze and organic aerosol formation; surface spectral albedo, BRDF and emissivity; ocean optics, underwater attenuation and photic zones; photolysis, actinic flux, radical chemistry, ozone-like shielding, methane/sulfur/nitrogen chemistry and multiphase reactions; UV biological dose, PAR/PUR, photosynthesis, pigment adaptation and photoreception; cryosphere, atmosphere, ocean and biosphere coupling; atmospheric escape and exoplanet generalization; radiative-transfer model families; proposed ISOVYRA ownership contracts, deterministic update order, energy/photon ledgers, LOD, persistence, calibration and failure modes. Includes further research domains. Explicitly distinguishes existing foundations from unimplemented mechanisms. Research only; no runtime implementation claimed.



### Planetary electricity, lightning, atmospheric plasma, auroras and electrochemistry — 2026-12-02

Research document: `docs/SEEDRIFT_PLANETARY_ELECTRICITY_LIGHTNING_ATMOSPHERIC_PLASMA_AURORAS_AND_ELECTROCHEMISTRY_RESEARCH_2026-12-02.md`

Comprehensive research covering atmospheric ions and conductivity; global electric circuit; mixed-phase cloud electrification and charge separation; hydrometeor charge transfer; dust, ash, snow and sea-spray triboelectric effects; uncertainty in lightning initiation; streamers, leaders, return strokes and continuing current; energy partition, thunder and wildfire ignition; lightning NOx/HOx chemistry and nitrogen deposition; plasma–liquid electrochemistry and experimental prebiotic chemistry; sprites, halos, blue/gigantic jets, elves and terrestrial gamma-ray flashes; volcanic lightning; non-Earth atmospheric discharge physics; magnetosphere–ionosphere coupling, energetic particle precipitation and auroras; reduced model families; proposed ISOVYRA domain ownership, deterministic charge/energy/element ledgers, LOD, persistence, calibration and failure modes. Includes further research topics. Explicitly distinguishes existing foundations from unimplemented mechanisms. Research only; no runtime implementation claimed.



### Planetary spectroscopy, remote sensing, environmental observation and scientific discovery — 2026-12-02

Research document: `docs/SEEDRIFT_PLANETARY_SPECTROSCOPY_REMOTE_SENSING_ENVIRONMENTAL_OBSERVATION_AND_SCIENTIFIC_DISCOVERY_RESEARCH_2026-12-02.md`

Comprehensive research covering radiometry and measurement physics; multispectral/hyperspectral instruments; spectral libraries and open-set material recognition; mixture analysis; atmospheric correction; BRDF and terrain geometry; mineral/geological mapping; vegetation and pigment sensing; ocean color; cryosphere observation; thermal infrared; radar/SAR/InSAR; lidar; atmospheric gas retrieval; in-situ instruments; calibration/noise/uncertainty; Bayesian inversion and retrieval degeneracy; change detection; sensor platforms and mission planning; data products/provenance; proposed Planetary Observation System architecture, deterministic acquisition pipeline, LOD, cross-domain integration and validation. Includes further research topics. Explicitly separates authoritative simulation truth from measured data and inferred scientific products. Research only; no runtime implementation claimed.



### Planetary geodesy, navigation, spatial reference systems and world-scale localization — 2026-12-02

Research document: `docs/SEEDRIFT_PLANETARY_GEODESY_NAVIGATION_SPATIAL_REFERENCE_AND_WORLD_SCALE_LOCALIZATION_RESEARCH_2026-12-02.md`

Comprehensive research covering planetary shape models and reference figures; inertial, body-fixed rotating/non-rotating and local tangent frames; planetocentric/planetodetic coordinate distinctions; planetary orientation and time; ellipsoidal, geoid-like and terrain vertical references; gravity direction; map projections and distortion; geodesics, bearings and areas; coordinate transforms and numerical precision; floating-origin rebasing and large-world coordinates; hierarchical planetary tiling, adjacency and spatial indexes; navigation truth versus estimated pose; odometry, inertial navigation, visual/LiDAR/radar localization, terrain-relative navigation and landmark matching; sensor fusion and uncertainty; metric/topological/semantic maps; traversability; surface, aerial, orbital and underwater navigation; environmental sensor degradation; scientific georeferencing and temporal maps; deterministic region ownership and persistence; proposed PlanetarySpatialReferenceService, SpatialAddressService, NavigationEstimator, SpatialObservationArchive and WorldOriginManager contracts; calibration, fidelity tiers, failure modes and cross-domain scenarios. Explicitly distinguishes the known seeded sampler, 8m regional simulation and terrain streaming foundations from proposed geodetic CRS, global tiling, uncertainty-aware navigation, SLAM and atomic origin rebasing. Research only; no runtime implementation, tests, audits or validation claimed.


### Planetary timekeeping, ephemerides, orbital cycles and chronometry — 2026-12-02

Research document: `docs/SEEDRIFT_PLANETARY_TIMEKEEPING_EPHEMERIDES_ORBITAL_CYCLES_AND_CHRONOMETRY_RESEARCH_2026-12-02.md`

Comprehensive study of monotonic simulation time, astronomical time scales (TAI, UTC, UT1, TT, TDB, TCB/TCG), epochs and Julian dates; sidereal versus solar days, mean/apparent solar time and equation of time; planetary rotation/orientation models; Keplerian elements, ephemerides, N-body perturbations, resonances and spin-orbit coupling; obliquity, eccentricity, precession, nutation and long-term insolation cycles; local solar geometry, polar day/night, twilight and season length; moons, synodic phases, eclipses/occultations, tidal potentials, dissipation and orbital evolution; fictional calendars/time zones; stellar variability; circadian clocks, photoperiodism, phenology and deep-time chronology; simulation time acceleration, deterministic scheduling, long-jump aggregation and persistence. Proposes PlanetaryTimeService, EphemerisService, PlanetaryOrientationService, SolarGeometryService, CalendarService, AstronomicalForcingService, BiologicalClockModel and SimulationEventScheduler contracts. Explicitly distinguishes known deterministic regional fixed-step and persistence foundations from unimplemented astronomical/timekeeping systems. Includes 2024 IAU lunar reference/time resolutions as current standards context. Research only; no runtime implementation, tests, audits or validation claimed.


### Planetary gravity, geopotential, interior mass distribution and gravitational environments — 2026-12-02

Research document: `docs/SEEDRIFT_PLANETARY_GRAVITY_GEOPOTENTIAL_INTERIOR_MASS_DISTRIBUTION_AND_GRAVITATIONAL_ENVIRONMENTS_RESEARCH_2026-12-02.md`

Comprehensive research covering Newtonian gravitation, potential and sign conventions, mass superposition and ownership; planetary mass/radius/density, radial and layered interior gravity, hydrostatic equilibrium and rotating planetary figures; gravitational versus effective gravity, centrifugal/Coriolis terms, reference ellipsoids and geopotential; latitude/altitude/topographic effects, anomalies, free-air/Bouguer/isostatic concepts; spherical harmonic fields, degree/order and resolution, GRAIL lunar gravity, mascons, regional residuals and time-variable gravity; gravity gradients/tidal tensors, tidal deformation, Roche limits, escape velocity, atmospheric retention and exospheres; Newtonian/relativistic limits, equivalence principle, microgravity and low-gravity environments; creature biomechanics, plant gravitropism, fluid hydrostatics, ocean circulation, geological loading, cryosphere, sediment and habitability; analytic, harmonic, grid, tree, fast-multipole, particle-mesh and N-body methods; numerical stability, streaming, deterministic field composition and conservation. Proposes PlanetaryGravityService, PlanetaryMassModel, RotatingFrameService, GravityAnomalyRegistry, TidalForcingService and GravitySamplingCache contracts. Explicitly separates known ISOVYRA foundations from proposed shared gravity systems. Research only; no runtime implementation, tests, audits or validation claimed.


### Planetary magnetism, dynamos, magnetospheres, plasma and space weather — 2026-12-02

Research document: `docs/SEEDRIFT_PLANETARY_MAGNETISM_DYNAMOS_MAGNETOSPHERES_PLASMA_AND_SPACE_WEATHER_RESEARCH_2026-12-02.md`

Comprehensive research covering Maxwell's equations, Lorentz force, conductivity, magnetic diffusion and induction; planetary core dynamo mechanisms, thermal/compositional energy sources, rotation and dimensionless scaling, multipolar field geometry, secular variation, reversals and paleomagnetic archives; remanent crustal magnetism and material histories; induced fields in conductive oceans and ionospheres; stellar wind and interplanetary magnetic fields; magnetosphere boundaries, bow shocks, magnetopause standoff, magnetotails, reconnection, currents and plasma waves; radiation belts, charged-particle transport, precipitation and aurora; ionosphere/thermosphere coupling, atmospheric escape and the non-binary role of intrinsic fields; Mars/Venus, giant planets, embedded moons and ocean worlds; biological magnetoreception, magnetic minerals, space-weather event classes; analytic dipoles, multipoles, induction, reduced MHD/kinetic methods and deterministic multiscale architecture. Proposes PlanetaryMagneticFieldService, PlanetaryDynamoModel, CrustalMagnetizationRegistry, ElectromagneticInductionService, StellarWindService, MagnetosphereInteractionService, RadiationEnvironmentService and IonosphereCouplingService contracts. Explicitly distinguishes existing ISOVYRA foundations from unimplemented plasma/magnetosphere systems. Research only; no runtime implementation, tests, audits or validation claimed.


### Planetary tectonics, mantle convection, geodynamics and long-term planetary evolution — 2026-12-02

Research document: `docs/SEEDRIFT_PLANETARY_TECTONICS_MANTLE_CONVECTION_GEODYNAMICS_AND_LONG_TERM_PLANETARY_EVOLUTION_RESEARCH_2026-12-02.md`

Comprehensive research covering planetary formation, magma-ocean differentiation, thermal budgets, radiogenic heating and secular cooling; mantle convection, boundary layers, rheology and volatile weakening; mobile-lid plate tectonics, sluggish/stagnant/episodic/squishy lids, volcanic heat-pipe regimes, transitions and hysteresis; plate kinematics, spreading, subduction, transform faults, continental crust, oceanic lithosphere and rifting; plumes, hotspots, large igneous provinces, delamination, lithospheric flexure and isostasy; core–mantle boundary heat flow and dynamo coupling; geochemical differentiation, magmatism, degassing, hydrothermal systems and long-term carbon-cycle/climate feedbacks; comparative planetary tectonics, numerical methods, fidelity tiers and deterministic multiscale architecture. Proposes PlanetaryThermalEvolutionService, MantleConvectionModel, TectonicRegimeController, LithosphereCrustModel, TectonicStructureRegistry, MagmatismVolcanismService, GeochemicalReservoirLedger and GeodynamicSurfaceResponse contracts. Explicitly distinguishes known ISOVYRA foundations from unimplemented runtime mechanisms. Research only; no runtime implementation, tests, audits or validation claimed.


### Planetary impacts, bombardment, cratering and impact-generated environments — 2026-12-02

Research document: `docs/SEEDRIFT_PLANETARY_IMPACTS_BOMBARDMENT_CRATERING_AND_IMPACT_GENERATED_ENVIRONMENTS_RESEARCH_2026-12-02.md`

Comprehensive research covering asteroid/comet and planetesimal populations, time-varying bombardment, encounter geometry and gravitational focusing; atmospheric entry, fragmentation and airbursts; impact energy/momentum, shock propagation, equations of state and energy partition; crater scaling, simple/complex craters and giant basins; ejecta provenance, ballistic transport, secondary cratering and dust; impact melt, vapor plumes, glass and shocked minerals; giant impacts, magma oceans, differentiation, atmospheric erosion and volatile delivery; ocean impacts, tsunamis, ice-shell disturbance and hydrospheric chemistry; atmospheric blast, aerosol/climate forcing, photochemistry and fire; biosphere exposure, refugia, extinction and recovery; impact-generated hydrothermal systems, habitability and biosignature preservation; crater degradation, gravity/magnetic archives and crater chronology; planetary defense, orbit uncertainty and mitigation; statistical, scaling-law, reduced-field, hydrocode and coupled-model fidelity tiers. Proposes deterministic ImpactPopulationModel, ImpactEventRegistry, AtmosphericEntryModel, ImpactPhysicsResolver, CraterStructureRegistry, EjectaTransportService, ImpactThermalAndMeltService, ImpactHydrothermalCoordinator, ImpactRiskAndObservationService and ImpactArchive contracts, with mass/energy/momentum conservation, event lineage, idempotency, streaming and multiscale scheduling. Includes 10 integrated future scenarios, implementation dependency order, further research gaps and a cross-domain integration map. Explicitly distinguishes ISOVYRA's existing planetary and regional foundations from unimplemented impact simulation. Research only; no runtime implementation, tests, audits or validation claimed.


### Impact-generated plasma, electrical discharges and electromagnetic disturbances — 2026-12-02

Research document: `docs/SEEDRIFT_IMPACT_GENERATED_PLASMA_ELECTRICAL_DISCHARGES_AND_ELECTROMAGNETIC_DISTURBANCES_RESEARCH_2026-12-02.md`

Comprehensive research covering hypervelocity impact ionization and plasma source physics; species-resolved plasma state, Debye shielding, plasma frequency and collisional/kinetic regimes; charge separation, ambipolar expansion, target charging and charge memory; electromagnetic pulse mechanisms, frequency content, near/far-field distinctions and laboratory evidence; impact-generated dusty plasma, charged ejecta, adhesion, electrostatic sorting and grain transport; airless-body surface sheaths, photoemission, solar-wind charging and terminator transitions; atmospheric entry plasma versus surface impact plasma; conditional impact-plume electrification, volcanic-lightning analogues, global electric circuits and transient luminous events; ionospheric/magnetospheric coupling; impact optical flashes and spectral diagnostics; sensor response, false positives and inverse-problem uncertainty; atmospheric ion chemistry, aerosol charging, geochemical and biological effects; planetary diversity across airless, dense-atmosphere, icy and giant-planet environments. Proposes ImpactPlasmaSourceModel, ChargeSeparationModel, SurfaceChargingRegistry, ChargedEjectaTransportModel, DischargeAndEMPResolver, AtmosphericElectricalCoupler, IonosphereMagnetosphereTransientCoupler, ElectromagneticObservationService and ImpactElectricalArchive. Includes charge/current/energy conservation, deterministic multiscale scheduling, 10 integrated scenarios, implementation dependency order, further research topics and cross-domain ownership map. Explicitly distinguishes laboratory evidence from uncertain natural-planet extrapolation and known ISOVYRA foundations from unimplemented systems. Research only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — Planetary impact-induced seismicity, global oscillations and acoustic phenomena

Research document: `docs/SEEDRIFT_PLANETARY_IMPACT_INDUCED_SEISMICITY_GLOBAL_OSCILLATIONS_ACOUSTIC_PHENOMENA_AND_WAVE_PROPAGATION_RESEARCH_2026-12-02.md`

Comprehensive research into impact source mechanics and seismic energy coupling; P/S/surface/guided/converted waves; crust, mantle, core, regolith and layered ice-shell propagation; global normal modes; attenuation, scattering, dispersion and anisotropy; impact-triggered faulting, aftershocks, landslides and basin collapse; atmospheric infrasound, ocean acoustics and seismo-acoustic coupling; airless bodies, Mars-like planets and icy ocean worlds; sensor networks, waveform processing, source inversion, tomography and geological archives. Includes 12 integrated design scenarios, ownership boundaries, energy/material conservation contracts, deterministic multiscale architecture, implementation dependency order and further research pipeline.

Core recommendation: separate impact source, near-field damage, regional wave propagation, global modal response, triggered geological consequences, acoustic propagation and sensor observation. Use body-specific seismic structure and bounded deterministic reduced-order models; preserve energy, event lineage, uncertainty and observation provenance. Research/design guidance only; no runtime implementation claimed.


### 2026-12-02 — Planetary seismic noise, instrument self-noise and observatory network design

Research document: `docs/SEEDRIFT_PLANETARY_SEISMIC_NOISE_INSTRUMENT_SELF_NOISE_ENVIRONMENTAL_NOISE_CLIMATOLOGY_AND_OBSERVATORY_NETWORK_DESIGN_RESEARCH_2026-12-02.md`

Comprehensive research into frequency-dependent seismic noise, PSD/ASD and probabilistic noise models; mechanical/electronic self-noise; wind, pressure, thermal, tilt, granular, platform and deployment interference; Mars InSight SEIS environmental lessons; lunar thermal moonquakes and Apollo noise-floor limitations; terrestrial/ocean-bottom microseisms, infragravity compliance, currents and tilt; icy-world tidal/thermal cryoseismic noise; sensor installation, burial, shielding, coupling and calibration; multi-sensor environmental context; station siting, network geometry, redundancy and information gain; signal detection, false alarms, polarization, noise decorrelation and ambient-noise methods; diurnal/seasonal noise climatology; autonomous operation, data quality, archive provenance and long-term health. Includes 15 integrated scenarios, proposed service boundaries, deterministic scheduling, uncertainty contracts, validation strategy, implementation dependency order and further research pipeline.

Core recommendation: model the measurement as planetary ground motion filtered by local geology, installation coupling, platform dynamics and instrument response, then combined with environmental interference and instrument self-noise. Preserve raw data, contextual sensors, calibration and processing provenance; make detectability frequency-, time- and site-dependent. Research/design guidance only; no runtime implementation claimed.


### 2026-12-02 — Active-source planetary geophysics, controlled seismic calibration and subsurface exploration

Research document: `docs/SEEDRIFT_ACTIVE_SOURCE_PLANETARY_GEOPHYSICS_CONTROLLED_SEISMIC_CALIBRATION_IMPACTOR_SURVEYS_AND_SUBSURFACE_EXPLORATION_RESEARCH_2026-12-02.md`

Comprehensive research into Apollo active seismic precedents; instrumented hammers, weight drops, vibratory sources, piezoelectric/electromagnetic actuators, artificial impactors and opportunistic robotic sources; source signature, force-time history, source-ground coupling and energy partition; elastic P/S/surface waves, reflection/transmission, attenuation and anisotropy; linear, triangular, 2D/3D, sparse and borehole arrays; refraction tomography, reflection imaging, MASW, shear-wave and converted-wave methods; icy-world elastic-acoustic coupling; calibration, acquisition planning, processing, inversion and resolution; subsurface targets including regolith, bedrock, fractures, voids, ice, fluids and magma; radar/gravity/electrical/thermal integration; robotic deployment, mission operations, conservation and deterministic multiscale simulation. Includes 16 integrated scenarios, proposed service boundaries, future validation strategy and further research pipeline.

Core recommendation: treat each survey as a fully specified experiment. Characterize delivered source signature and coupling, preserve timing and geometry, model the planetary wavefield, and report inversion resolution and non-uniqueness. Reuse impact physics for impactor experiments and keep radar sounding distinct from seismic sounding. Research/design guidance only; no runtime implementation claimed.


### 2026-12-02 — Planetary ambient-noise interferometry, passive seismic imaging and subsurface model updating

Research document: `docs/SEEDRIFT_PLANETARY_AMBIENT_NOISE_INTERFEROMETRY_PASSIVE_SEISMIC_IMAGING_DATA_ASSIMILATION_AND_SUBSURFACE_MODEL_UPDATING_RESEARCH_2026-12-02.md`

Comprehensive research covering natural seismic source taxonomy; station observations and instrument response; PSD and preprocessing; seismic interferometry, autocorrelation and empirical Green's functions; source directionality and non-diffuse wavefields; array processing, SPAC, beamforming and DAS; multimode surface-wave dispersion and difficult body-wave retrieval; coda interferometry and time-lapse monitoring; lunar lava-tube imaging constraints; comparative Earth, Moon, Mars, Venus, Titan, Europa, Enceladus and small-body regimes; joint seismic/radar/gravity/magnetic/electrical/thermal inference; Bayesian inversion, uncertainty, sequential data assimilation and geological memory; resolution and non-uniqueness; deterministic multiscale architecture, data contracts, 18 integrated scenarios, failure safeguards, performance budgets, validation strategy, implementation dependency order and future research pipeline.

Core recommendation: treat ambient noise as a structured, directional and time-varying wavefield. Correlations approximate empirical Green's functions only under qualified illumination and diffuseness conditions. Separate source variability, station response and environmental interference from geological state; retain posterior uncertainty, resolution masks and complete provenance. The 2026 lunar lava-tube study demonstrates that passive source spectra can impose hard depth-resolution limits, motivating hybrid active/passive and multi-geophysical surveys. Proposes AmbientSeismicSourceRegistry, PlanetaryAmbientWavefieldService, SeismicStationObservationService, SeismicArrayProcessingService, SeismicInterferometryService, AmbientNoiseQualityController, PassiveSeismicDispersionService, PassiveSubsurfaceInversionService, SubsurfaceStateEstimator, GeophysicalDataAssimilationCoordinator, SeismicChangeDetectionService and PlanetaryGeophysicalArchive. Research/design guidance only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — Planetary seismic array geometry, adaptive observatory placement, rotational seismology and six-component sensing

Research document: `docs/SEEDRIFT_PLANETARY_SEISMIC_ARRAY_GEOMETRY_ADAPTIVE_OBSERVATORY_PLACEMENT_ROTATIONAL_SEISMOLOGY_AND_SIX_COMPONENT_SENSING_RESEARCH_2026-12-02.md`

Comprehensive research covering target-driven seismic network design; azimuthal coverage, source localization, array aperture, spacing, aliasing and nested topologies; global anchors, regional/local arrays, mobile/reference/multi-phenomenology nodes; Bayesian optimal experimental design, expected information gain, greedy/global/robust optimizers and prior/model uncertainty; operational science-cost trade-offs; translational and rotational seismology; direct rotational sensors, array-derived rotation and spatial gradients; six-degree-of-freedom sensing, calibration and PIONEERS planetary development; tidal deformation; comparative Moon, Mars, Venus, Europa, Enceladus, Titan and small-body network strategies; adaptive robotic deployment, clocks, communication, reliability, health and multi-sensor fusion. Includes 18 integrated scenarios, proposed architecture, data contracts, failure safeguards, deterministic scheduling, validation strategy, implementation dependency order and future research pipeline.

Core recommendation: optimize observatory geometry and sensor diversity against explicit geological quantities rather than uniform station spacing or station count. Expected information gain should account for source priors, velocity-model uncertainty, attenuation, correlated errors, sensor fidelity and mission cost. Direct six-component sensing adds rotational information but is not a replacement for conventional arrays; array-derived rotations require explicit geometry, wavefield and coupling assumptions. PIONEERS is a planetary sensor development effort, not proof of flight-qualified hardware. Research/design guidance only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — Planetary seismic source localization, catalogues, moment-tensor inversion, fault mechanisms and seismicity forecasting

Research document: `docs/SEEDRIFT_PLANETARY_SEISMIC_SOURCE_LOCALIZATION_CATALOGUES_MOMENT_TENSOR_INVERSION_FAULT_MECHANISMS_AND_FORECASTING_RESEARCH_2026-12-02.md`

Comprehensive research into the inference chain from waveform detection, quality control, probabilistic phase picking and event association through planetary source location/origin time, magnitude and seismic moment calibration, moment-tensor inversion, nodal-plane ambiguity, fault/stress interpretation, catalogue completeness, event lineage, declustering, Omori-Utsu/ETAS limits, probabilistic forecasting and prospective evaluation. Covers single-station lunar localization, Mars InSight catalogue practice and orbital impact association, comparative Moon/Mars/Venus/icy-world/Titan/small-body constraints, cross-phenomenology evidence, immutable data contracts, deterministic scheduling, failure safeguards, 16 integrated scenarios, future validation and implementation dependency order.

Core recommendation: distinguish hidden physical source truth from sensor-facing observations and scientific reconstruction. Treat detection, association, location, mechanism, catalogue and forecast as separate uncertain products. Preserve unresolved candidates, alternate picks, posterior locations, nodal-plane ambiguity, catalogue revisions and completeness metadata. Moment-tensor complexity requires adequate geometry/bandwidth and synthetic recovery; declustering is a derived view; forecasts are calibrated probabilities, not deterministic predictions. Research/design guidance only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — Planetary seismic tomography, full-waveform inversion, anisotropy, attenuation and 3D interior reconstruction

Research document: `docs/SEEDRIFT_PLANETARY_SEISMIC_TOMOGRAPHY_FULL_WAVEFORM_INVERSION_ANISOTROPY_ATTENUATION_AND_3D_INTERIOR_RECONSTRUCTION_RESEARCH_2026-12-02.md`

Comprehensive research into travel-time and finite-frequency tomography, receiver functions, surface-wave dispersion/ellipticity, ambient-noise and coda imaging, adjoint-state and full-waveform inversion, cycle skipping/non-convexity, model parameterization, spatial resolution and nonlinear uncertainty, radial/azimuthal anisotropy, intrinsic versus scattering attenuation, frequency-dependent Q and dispersion, planetary interfaces and topography, source/receiver/model-error coupling, joint gravity/tidal/thermal/magnetic/radar/geodetic/petrological constraints, and comparative Moon/Mars/Venus/Europa/Enceladus/Titan/small-body reconstruction. Includes a four-tier computational strategy, 20 proposed service boundaries, provenance/data contracts, 12 failure safeguards, 16 integrated scenarios, future validation and implementation dependencies.

Core recommendation: treat every reconstructed interior as a versioned, observation-derived model with spatially varying resolution and uncertainty, never as authoritative planet truth. Start with identifiable coarse parameterizations; apply 3D FWI only where source calibration, bandwidth, geometry and forward-model quality justify it. Separate anisotropy, intrinsic attenuation, scattering and site response; preserve competing models and prior sensitivity; integrate seismic inference with independent geophysical constraints. Research/design guidance only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — Planetary seismic wave propagation in heterogeneous, fractured, porous and fluid-coupled media

Research document: `docs/SEEDRIFT_PLANETARY_SEISMIC_WAVE_PROPAGATION_HETEROGENEOUS_FRACTURED_POROUS_AND_FLUID_COUPLED_MEDIA_RESEARCH_2026-12-02.md`

Comprehensive research into elastic/acoustic/anelastic propagation through heterogeneous planetary interiors; fracture networks, compliant interfaces and stress-dependent contacts; porous and partially saturated media, Biot coupling and mesoscopic fluid-flow attenuation; granular regolith and rubble-pile limits; scattering, coda, intrinsic versus scattering attenuation, dispersion and anisotropy; layered interfaces, topography, crater/basin structure, fluid-solid and ice-ocean boundaries; atmospheric seismo-acoustic coupling; rotational/strain observations; numerical methods (FD, FE, SEM, DG, boundary, discrete-element and hybrid solvers); multiscale homogenization, reduced-order execution, data contracts, provenance, conservation, 18 failure safeguards, 16 integrated scenarios, resource tiers and implementation dependencies.

Core recommendation: treat propagation as a coupled, scale-dependent response of a versioned physical medium, not as a ray through a static velocity map. Keep source physics, medium state, forward propagation, sensor/platform observation and inversion separate. Distinguish intrinsic dissipation from scattering and geometrical/site effects; use poroelastic, fracture, granular and viscoelastic complexity only where the target observables and calibration support it. Apply hierarchical solver tiers rather than full high-frequency coupled simulation in interactive loops. Research/design guidance only; no runtime implementation, tests, audits or validation claimed.


### 2026-12-02 — Planetary seismic source–medium interaction, near-source damage and event-driven material evolution

Research document: `docs/SEEDRIFT_PLANETARY_SEISMIC_SOURCE_MEDIUM_INTERACTION_NEAR_SOURCE_DAMAGE_AND_EVENT_DRIVEN_MATERIAL_EVOLUTION_RESEARCH_2026-12-02.md`

Comprehensive research into impact shock/cratering and seismic energy coupling, granular and porous target response, tectonic rupture nucleation/propagation/arrest, off-fault damage and fracture energy, damage-breakage and solid-to-granular transitions, fault-zone memory, volcanic/hydrothermal fluid-driven sources, pore-pressure/effective-stress transients, thermal cracking, tidal icequakes, near-field/far-field solver handoff, source bandwidth and uncertainty, post-event healing, planetary comparative regimes, numerical coupling, energy/mass/momentum contracts, 18 failure safeguards, 16 integrated scenarios and proposed verification/dependency plans. Incorporates recent 2026 coupled impact-shock/seismic modeling and sand-target SPH work, 2025 3D damage-rupture and soft-sediment damage studies, volcanic VLP source review and Titan tidal-icequake detectability research.

Core recommendation: treat source generation and near-source material alteration as one causal event with explicit energy partition and versioned damage state, then hand off the radiating wavefield to regional propagation only when the constitutive regime is valid. Preserve residual stress, fractures, pore pressure, thermal state and healing as geological memory. Keep physical source truth, propagation, sensor observation and inference separate; do not double-count impact energy or make source magnitude a substitute for mechanism and bandwidth. Research/design guidance only; no runtime implementation, tests, audits or validation claimed.

## Planetary Seismo-Acoustic Systems and Coupled Observatory Science (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_SEISMO_ACOUSTIC_SYSTEMS_AND_COUPLED_OBSERVATORY_SCIENCE_RESEARCH_2026-12-02.md`

Research covers cross-medium seismic/acoustic generation and propagation; atmosphere-to-ground and ground-to-atmosphere coupling; impact airblasts and guided infrasound; volcanic and hydrothermal acoustics; atmospheric waveguides, wind refraction and gravity-wave modulation; ocean acoustics and ocean-bottom coupling; ice-shell/ice-ocean transmission; comparative regimes for Earth, Mars, Venus, Titan, Moon, Europa and Enceladus; sensor families and calibration; array geometry, timing and synchronization; lander/rover/platform contamination; multimodal event association; coupled solver interfaces; tiered numerical fidelity; observation provenance, uncertainty and non-detection; 20 safeguards; 16 integrated scenarios; proposed services, data contracts and implementation dependencies. Connects the prior seismic source, damage, propagation, noise, array, tomography, atmosphere, ocean and cryosphere research.

Core recommendation: model one causal event as multiple coupled wavefields and distinct sensor observations, with explicit conservative interface transfers and a single provenance graph. Keep source truth, propagation, interface/platform response, observation and inference separate. Treat Mars InSight as direct evidence for atmospheric pressure/ground coupling and guided infrasound; treat Venus and ocean-world observatory concepts as modeling/mission-design research rather than deployed systems. Use tiered propagation fidelity and preserve non-detections, calibration, timing and uncertainty. Research/design guidance only; no runtime implementation, tests, audits or validation claimed.

## Planetary Seismic Observability, Autonomous Networks and Geophysical Mission Operations (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_SEISMIC_OBSERVABILITY_AUTONOMOUS_NETWORKS_AND_MISSION_OPERATIONS_RESEARCH_2026-12-02.md`

Research covers planetary observatory mission phases and deployment; site selection and commissioning; sensor calibration lifecycle; power and energy budgets; thermal survival; onboard storage, ring buffers and event preservation; science autonomy and knowledge compression; event-triggered adaptive sampling; distributed node coordination; delay-tolerant communications and orbiter relays; time synchronization; fault detection/isolation/recovery; redundancy and graceful degradation; health monitoring; data integrity, provenance and command safety; lunar, Martian, Venusian, Titan, icy-world and small-body operational regimes; science/engineering metrics; proposed services and data contracts; 24 safeguards; 16 integrated scenarios; implementation dependencies. Connects prior seismic noise, array, seismo-acoustic, instrument response, timekeeping, geodesy and planetary environmental research.

Core recommendation: treat observatory operations as a first-class cyber-physical domain with independent local safety and evidence preservation, hierarchical coordination, explicit power/thermal/storage/clock/communication state, bounded auditable autonomy and delay-tolerant data movement. InSight demonstrates selective high-rate event retrieval under severe bandwidth constraints; distributed planetary autonomy and lunar network designs remain research/concept directions rather than deployed global systems. Preserve raw evidence, decision logs, calibration epochs, timing uncertainty and degraded science capability. Research/design guidance only; no runtime implementation, tests, audits or validation claimed.

## Planetary Geophysical Data Infrastructure, Scientific Archives, Provenance and Reproducible Simulation (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_GEOPHYSICAL_DATA_INFRASTRUCTURE_ARCHIVES_PROVENANCE_AND_REPRODUCIBLE_SIMULATION_RESEARCH_2026-12-02.md`

Research covers scientific data lifecycles; FAIR principles and limitations; NASA PDS4 planetary archive design; logical/product/version/content/run identity; metadata requirements; planetary time, space and units; instrument/station/platform metadata; FDSN miniSEED 3 and StationXML; processing levels; W3C PROV-O provenance; RO-Crate research-object packaging; reproducible workflows and simulation runs; geological-time snapshots; model/parameter registries; uncertainty and quality metadata; hot/warm/cold archive tiers; BagIt integrity packaging and fixity; preservation and format migration; interoperability and cross-mission mappings; discovery, citation, licensing and access; archive security; proposed services and data contracts; layered validation; five reproducibility classes; 28 safeguards; 16 scenarios; implementation dependencies.

Core recommendation: treat scientific data as versioned research products with immutable raw evidence, machine-readable metadata, complete provenance, explicit uncertainty and reproducible run context. Use standards by purpose—PDS4 for planetary archive structures, FDSN for seismic waveform/station exchange, PROV-O for lineage, RO-Crate for research objects and BagIt for package integrity—connected by stable identifiers and documented crosswalks. FAIR is not a substitute for scientific quality, validation or long-term preservation. Research/design guidance only; no runtime implementation, tests, audits or validation claimed.

## Planetary Scientific Visualization, 4D Geospatial Rendering and Uncertainty-Aware Exploration (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_SCIENTIFIC_VISUALIZATION_4D_GEOSPATIAL_RENDERING_AND_UNCERTAINTY_EXPLORATION_RESEARCH_2026-12-02.md`

Research covers the scientific visualization pipeline; separation of physical truth, observations, inference and rendering; global-to-local planetary spatial hierarchy; coordinate systems and map projections; terrain-integrated overlays; subsurface sections; scalar, vector, tensor and volumetric fields; 4D time-dependent visualization; temporal comparison; seismic/seismo-acoustic wavefields; ambient-noise, array and tomography views; uncertainty and ensemble exploration; quality/missingness; multivariate cross-domain views; OGC 3D Tiles and 3D+ streaming; independent visual/scientific LOD; interactions, accessibility, renderer performance and Godot Compatibility integration. Includes 30 safeguards, 16 scenarios, 20 proposed services, data contracts and implementation dependencies.

Core recommendation: maintain a distinct scientific visualization layer that consumes versioned products and physical snapshots while preserving coordinate/time semantics, units, quality, uncertainty and provenance. Render surface, volume, vector, waveform and inferred products using representations appropriate to their data; do not confuse visual detail with scientific resolution or inferred models with authoritative physical truth. Research/design guidance only; no runtime implementation, tests, audits or validation claimed.


## Planetary Remote Sensing, Multispectral and Hyperspectral Imaging, Radar and Geophysical Sensor Fusion (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_REMOTE_SENSING_MULTISPECTRAL_HYPERSPECTRAL_RADAR_AND_GEOPHYSICAL_SENSOR_FUSION_RESEARCH_2026-12-02.md`

Comprehensive research into passive optical/multispectral/hyperspectral imaging; thermal infrared and passive microwave; SAR/backscatter/polarimetry/interferometry; radar sounding and dielectric interfaces; lidar/laser altimetry; stereo photogrammetry; gravity/radio science; magnetometry/electromagnetic induction; in situ instruments; calibration, geometry and atmospheric correction; spatial/temporal support; registration and fusion levels; geological, volatile, buried-structure and change inference; comparative Moon/Mars/Venus/Titan/Europa/Ganymede/Enceladus regimes; uncertainty, non-detection and correlated errors; versioned processing graphs and archives; adaptive observation planning; persistent evidence and discovery gameplay; 22 proposed logical services; data contracts; 30 safeguards; 16 integrated scenarios; resource/fidelity tiers; proposed evaluation and implementation dependency order.

Core recommendation: treat remote sensing as a versioned observation-and-inference subsystem layered over authoritative planetary physical state. Preserve the chain from platform/sensor geometry and calibration through raw observable, calibrated measurement, derived product and uncertain interpretation. Fuse modalities only with explicit acquisition time, spatial support, calibration, covariance, registration residuals and provenance. A radar reflector, spectral absorption, thermal anomaly or gravity residual is not unique geological truth. Use tiered forward models and preserve alternative hypotheses, negative evidence and detection limits. Research/design guidance only; no runtime implementation, tests, audits or validation claimed.


## Planetary Geophysical Field Modeling, Gravity, Magnetic Anomalies, Electromagnetic Induction and Interior Constraints (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_GEOPHYSICAL_FIELD_MODELING_GRAVITY_MAGNETIC_ANOMALIES_ELECTROMAGNETIC_INDUCTION_AND_INTERIOR_CONSTRAINTS_RESEARCH_2026-12-02.md`

Comprehensive research into gravity potential/acceleration/gradients and spherical harmonics; rotation, reference figures and moments of inertia; radio tracking/orbit determination and non-gravitational forces; gravity anomalies, terrain corrections, admittance, isostasy, flexure, crustal thickness, density inversions and mascons; irregular small-body gravity; time-variable mass fields; tides, Love numbers, libration and rheology; magnetic source decomposition, core dynamos, remanent crustal magnetization and paleomagnetic memory; electromagnetic induction, conductivity, skin depth and ocean-world sounding; external plasma/ionosphere forcing; joint gravity/magnetic/seismic/tidal/thermal inversion; persistent truth versus observation/analysis state; planetary regimes; 22 proposed logical services; data contracts; 30 safeguards; 20 integrated scenarios; resource tiers; proposed evaluation and implementation dependencies.

Core recommendation: derive gravity and magnetic fields from authoritative mass/material state using tiered field solvers. Keep internal, crustal, induced and external magnetic sources distinct; treat orbit tracking as coupled orbit/force estimation; preserve harmonic conventions, coordinate frames, covariance and model provenance. Gravity/topography, induction and tidal inversions are non-unique and must retain alternative interior models. Research/design guidance only; no runtime implementation, tests, audits or validation claimed.


## Planetary Interior Seismology, Core–Mantle Boundary Dynamics, Inner-Core Evolution and Deep Interior Coupling (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_INTERIOR_SEISMOLOGY_CORE_MANTLE_BOUNDARY_DYNAMICS_INNER_CORE_EVOLUTION_AND_DEEP_INTERIOR_COUPLING_RESEARCH_2026-12-02.md`

Comprehensive research into accretion and differentiation; core composition, equations of state and mineral physics; inner-core nucleation, supercooling, crystallization and light-element partitioning; outer-core convection and dynamo energy/entropy budgets; CMB heat flux, topography and chemical exchange; mantle basal structures and plumes; seismic body waves, core phases, normal modes, attenuation, scattering and anisotropy; differential rotation and torsional oscillations; electromagnetic, topographic, gravitational, viscous and tidal coupling; deep thermal evolution; joint seismic/gravity/magnetic/tidal inversion; sparse-network observability; comparative Earth, Moon, Mars, Mercury, Venus, giant-planet, ocean-world and small-body regimes; high-pressure ice and ocean-rock exchange; paleomagnetic archives; 24 proposed logical services; data contracts; 35 safeguards; 20 scenarios; solver tiers; persistence and dependency order.

Core recommendation: model interiors as multi-timescale thermochemical and mechanical systems with explicit mass, energy, species and angular-momentum ledgers. Keep authoritative physical state separate from seismic observations and inferred interior models; preserve uncertainty, alternative hypotheses, body-specific phase structure and solver provenance. Build a deterministic reduced-order foundation before optional full-wave, 3D convection or MHD research tiers. Research/design guidance only; no runtime implementation, tests, audits, benchmarks or validation claimed.


## Planetary Geophysical Data Assimilation, Coupled Digital Twins, Scientific Uncertainty Propagation and Reproducible Multi-Physics Simulation (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_GEOPHYSICAL_DATA_ASSIMILATION_COUPLED_DIGITAL_TWINS_UNCERTAINTY_AND_REPRODUCIBLE_MULTIPHYSICS_RESEARCH_2026-12-02.md`

Comprehensive research into digital-twin maturity and lifecycle; physical truth versus observation, forward prediction, inference and decision; state-space modeling; state and parameter estimation; observation operators; correlated errors and representativeness; sequential Kalman/ensemble/particle filters; variational and adjoint assimilation; smoothing and reanalysis; multi-physics coupling graphs; conservation and analysis increments; model discrepancy; identifiability, observability and Bayesian uncertainty; cross-domain uncertainty propagation; multi-resolution and multi-rate synchronization; data quality and conflicting evidence; event sourcing; reproducible workflows; PDS4-inspired planetary archives; FAIR principles; model registries and versioning; scenario branches; AI/ML hybrid models; 28 proposed logical services; data contracts; 48 safeguards; 24 integrated scenarios; resource tiers; future evaluation and dependency order.

Core recommendation: strictly separate authoritative physical state, observations, forward predictions, inference products, decisions and provenance. Build a small reproducible assimilation loop first; keep analysis increments outside physical conservation ledgers; propagate uncertainty across typed domain boundaries; preserve immutable raw evidence, model versions and workflow lineage. Research/design guidance only; no runtime implementation, tests, audits, benchmarks or validation claimed.


## Planetary Computational Fluid Dynamics, Turbulence, Multiphase Flow and Multiscale Transport (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_COMPUTATIONAL_FLUID_DYNAMICS_TURBULENCE_MULTIPHASE_FLOW_AND_MULTISCALE_TRANSPORT_RESEARCH_2026-12-02.md`

Comprehensive research into governing conservation laws, equations of state and constitutive models; dimensionless regime diagnostics; compressible/incompressible/low-Mach/anelastic formulations; rotating and stratified planetary flows; convection, turbulence and boundary layers; atmospheric GCMs, storms and waves; oceans, tides and sea ice; shallow-water rivers and floods; Darcy/Richards/Brinkman and fracture flow; multiphase interfaces, bubbles, droplets and particle populations; magma, lava and hydrothermal systems; ocean-world ice/brine exchange; mantle/core convection and MHD; reactive transport; biological fluids; sediment/dust/ash; numerical discretization, pressure-velocity coupling, adaptive resolution, moving interfaces, fluid-solid coupling, verification and validation; 30 proposed logical services; data contracts; 48 safeguards; 24 integrated scenarios; resource tiers and dependency order.

Core recommendation: use a multi-model, multi-resolution hierarchy rather than one universal CFD solver. Keep reduced-order deterministic regional transport in routine runtime, use physically appropriate bounded solvers for selected domains, and reserve high-fidelity CFD for offline research. Connect domains through explicit mass, momentum, energy and species fluxes; declare equations of state, turbulence closures, phase models and validity ranges. Research/design guidance only; no runtime implementation, tests, audits, benchmarks or validation claimed.


## Planetary Electromagnetism, Magnetohydrodynamics, Plasma Physics and Electrodynamic Coupling (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_ELECTROMAGNETISM_MAGNETOHYDRODYNAMICS_PLASMA_PHYSICS_AND_ELECTRODYNAMIC_COUPLING_RESEARCH_2026-12-02.md`

Comprehensive research into Maxwell equations and electromagnetic approximations; conductivity tensors and material properties; planetary dynamos, magnetic morphology and remanent crustal fields; induction in layered interiors, subsurface oceans and moving conductive fluids; magnetospheres, stellar-wind interaction, shocks, current sheets and reconnection; ideal/resistive/Hall/extended MHD and kinetic/PIC plasma; waves, instabilities, charged-particle transport and radiation environments; ionospheric electrodynamics, atmospheric escape and auroras; lightning, atmospheric breakdown, dust charging and surface electrostatics; electrochemistry, bioelectricity and electromagnetic material/geophysical effects; sensors, inverse problems and uncertainty; divergence-free numerical methods and multi-rate coupling; 32 proposed logical services; data contracts; 52 safeguards; 26 integrated scenarios; resource tiers and dependency order.

Core recommendation: use source-aware, multi-regime models; preserve intrinsic, remanent, induced and external field components; choose quasi-static, MHD or kinetic approaches according to physical regime; connect domains through explicit charge/current and energy budgets. Ocean-world induction must account for time-variable plasma forcing and ionospheric alternatives. Research/design guidance only; no runtime implementation, tests, audits, benchmarks or validation claimed.


## Planetary Radiation Physics, Nuclear Processes, Isotopes, Radiolysis and Radiation-Driven Environmental Evolution (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_RADIATION_PHYSICS_NUCLEAR_PROCESSES_ISOTOPES_RADIOLYSIS_AND_RADIATION_DRIVEN_EVOLUTION_RESEARCH_2026-12-02.md`

Comprehensive research into galactic cosmic rays, solar energetic particles, stellar radiation and trapped belts; atmospheric/magnetic access and material shielding; primary/secondary nuclear cascades; fluence, dose, LET and dose-rate distinctions; radiation damage, sputtering and implantation; water-ice and mixed-material radiolysis; oxygen, ozone, peroxide and hydrogen chemistry; organic preservation; atmospheric ion chemistry and escape; short-/long-lived radionuclides, decay chains and radiogenic heating; isotope chronology, fractionation and cosmogenic nuclides; biological damage, repair, radioresistance and ecological adaptation; instrument radiation effects; transport, chemistry and multi-rate numerical methods; 30 proposed logical services; data contracts; 45 safeguards; 24 integrated scenarios; resource tiers and dependency order.

Core recommendation: model radiation as a spectral, material-, depth- and time-dependent transport system. Couple deposited energy to chemical, thermal, isotope, material, atmospheric and biological responses through explicit ledgers. Separate transient radiation exposure from long-term radionuclide decay and radiogenic heat. Ocean-world radiolytic oxidants require explicit transport and consumption before they can contribute to ocean redox disequilibrium. Research/design guidance only; no runtime implementation, tests, audits, benchmarks or validation claimed.


## Planetary Impact Physics, Cratering, Shock Metamorphism, Ejecta Transport, Impact Hydrothermal Systems and Long-Term Impact Ecology (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_IMPACT_PHYSICS_CRATERING_SHOCK_METAMORPHISM_EJECTA_HYDROTHERMAL_SYSTEMS_AND_IMPACT_ECOLOGY_RESEARCH_2026-12-02.md`

Comprehensive research into impactor populations and chronology; atmospheric entry, fragmentation and airbursts; hypervelocity shock compression, equations of state, porosity compaction, strength and damage; crater scaling, transient/final crater morphology and modification; ejecta excavation, provenance, ballistic transport, emplacement and secondary impacts; impact gardening and regolith evolution; impact seismicity, shock metamorphism, melt and vapor; atmospheric climate forcing, ocean impacts and tsunamis, cryosphere response; impact-generated hydrothermal circulation, permeability evolution and water-rock chemistry; ecological disturbance, refugia, succession and evolutionary recovery; volatile delivery and early planetary differentiation; numerical methods, model hierarchy and uncertainty; 34 proposed logical services; data contracts; 45 safeguards; 24 integrated scenarios; resource tiers and dependency order.

Core recommendation: represent impacts as causal multi-stage planetary events with explicit mass, momentum, energy and material-provenance ledgers. Preserve the distinction between transient and final crater states, primary and secondary impacts, and immediate shock conditions versus long-term hydrothermal and ecological evolution. The 2026 literature addendum covers reduced-gravity ejecta emplacement, lunar polar volatile gardening, Toro crater alteration provenance, crater degradation/geophysical persistence, long-lived Martian hydrothermal systems, lunar ejecta-fragment provenance, unusual shallow-angle impact scaling and laboratory impact-breccia microbial enrichment. Research/design guidance only; no runtime implementation, tests, audits, benchmarks or validation claimed.


## Planetary Mineral Physics, Petrology, Phase Equilibria, Metamorphism and Crustal Evolution (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_MINERAL_PHYSICS_PETROLOGY_PHASE_EQUILIBRIA_METAMORPHISM_AND_CRUSTAL_EVOLUTION_RESEARCH_2026-12-02.md`

Comprehensive research into planetary material-state representation; mineral crystal chemistry and solid solutions; Gibbs-energy equilibrium and metastability; phase diagrams, Clapeyron slopes and high-pressure mineral physics; EOS, elasticity, seismic anisotropy and rheology; solidus/liquidus, partial melting, melt segregation and viscosity; fractional crystallization, magma mixing, assimilation and magma-ocean differentiation; cumulates and mantle reservoirs; redox, oxygen fugacity and volatile solubility; metamorphism, reaction kinetics, metasomatism and impact mineralogy; crust generation and comparative planetary mineralogy; high-pressure ice, mineral surfaces, trace-element partitioning, isotopes, experimental constraints and uncertainty; 32 proposed logical services; data contracts; 45 safeguards; 24 scenarios; resource tiers and dependency order.

Core recommendation: represent rocks as evolving, thermodynamically and kinetically constrained material states rather than fixed labels. Preserve bulk-component and energy ledgers, versioned phase/EOS data, metastable states, uncertainty and the distinction between equilibrium predictions, actual geological paths, observations and inferred histories. Research/design guidance only; no runtime implementation, tests, audits, benchmarks or validation claimed.


## Planetary Geochemical Reservoirs, Fluid–Rock Reactive Transport, Deep Volatile Cycling and Chemical Evolution (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_GEOCHEMICAL_RESERVOIRS_FLUID_ROCK_REACTIVE_TRANSPORT_DEEP_VOLATILE_CYCLING_AND_CHEMICAL_EVOLUTION_RESEARCH_2026-12-02.md`

Comprehensive research into planetary reservoir networks and elemental ledgers; aqueous speciation, activities, acid-base and redox chemistry; fluid properties and mineral-fluid interfaces; dissolution, precipitation, nucleation and reactive fronts; advection-diffusion-dispersion and pore/fracture transport; porosity-permeability feedback; serpentinization, abiotic hydrogen/methane and deep carbon cycling; carbonate, sulfur, nitrogen, phosphorus, iron, Mg/Si, halogen and noble gas reservoirs; ocean-world hydrothermal chemistry, cryobrines, atmosphere-ocean exchange, sediments, biological mediation, isotope tracers, uncertainty and observation operators; 36 proposed logical services; data contracts; 56 safeguards; 28 scenarios; resource tiers and dependency order.

Core recommendation: represent geochemical evolution as mass-, charge- and energy-balanced fluxes among finite reservoirs. Reactions must be finite-rate and coupled to evolving surface area, porosity, permeability and fractures. Preserve the distinction between thermodynamic equilibrium, actual reaction progress, measured observations and inferred histories. Research/design guidance only; no runtime implementation, tests, audits, benchmarks or validation claimed.


## Planetary Volcanology, Magma Plumbing, Eruption Dynamics, Lava Emplacement and Volcanic Climate Coupling (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_VOLCANOLOGY_MAGMA_PLUMBING_ERUPTION_DYNAMICS_LAVA_EMPLACEMENT_AND_VOLCANIC_CLIMATE_COUPLING_RESEARCH_2026-12-02.md`

Comprehensive research into comparative planetary volcanic regimes; mantle melting and melt segregation; porous transport, dikes, sills and intrusions; magma batch identity, reservoir recharge/mixing/crystallization and mush systems; composition- and phase-dependent rheology; volatile solubility, bubble nucleation/growth, degassing and fragmentation; conduit ascent and eruption triggering; effusive lava flow, cooling, crust formation and lava tubes; explosive columns, tephra, pyroclastic density currents and ballistic emplacement; volcanic gases, aerosols, climate and plume electrification; magma-water/ice interaction, cryovolcanism and hydrothermal circulation; volcanic landforms, calderas, seismicity, deformation and recurrence; planetary observation geometry, inversion and uncertainty; 32 proposed logical services; typed data contracts; mass/component/energy/momentum/water/provenance ledgers; 45 safeguards; 28 integrated scenarios; resource tiers and implementation dependencies.

Core recommendation: represent volcanism as a causal, multi-stage planetary process with immutable magma-batch lineage and explicit conservation across melting, storage, intrusion, eruption and emplacement. Use body-specific gravity, atmosphere, volatile chemistry, rheology and external-fluid conditions. Separate silicate volcanism from cryovolcanism, intrusion from eruption, gas flux from magma flux, and physical state from observation/inference. Use deterministic reduced-order event models in routine runtime and reserve multiphase conduit/plume/thermomechanical solvers for selected specialist or offline research. Research/design guidance only; no runtime implementation, tests, audits, benchmarks or validation claimed.


## Planetary Geothermal Systems, Subsurface Heat Networks, Hydrothermal Circulation and Reservoir Evolution (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_GEOTHERMAL_SYSTEMS_SUBSURFACE_HEAT_NETWORKS_HYDROTHERMAL_CIRCULATION_AND_RESERVOIR_EVOLUTION_RESEARCH_2026-12-02.md`

Comprehensive research into planetary heat sources and thermal history; conductive, advective and convective transport; porous and fracture flow; fluid provenance and reservoir state; dynamic fracture permeability; thermo-hydro-mechanical-chemical coupling; water/brine/supercritical phase behavior; boiling, flashing and geyser transients; hydrothermal circulation and rock-fluid heat exchange; vent chemistry, serpentinization, mineral dissolution/precipitation and alteration memory; hot springs, fumaroles, mud pots and hazards; geothermal energy budgets, drawdown, thermal breakthrough and recovery; engineered geothermal analogues and their transfer limits; ocean-world seafloor circulation, stratification and plume delivery; Mars, Io and cryobrine regimes; deep biosphere energy gradients; observations and inverse problems; 32 proposed logical services; data contracts; conservation ledgers; 48 safeguards; 28 integrated scenarios; resource tiers and implementation dependencies.

Core recommendation: use a conservative, deterministic thermal-fluid network with persistent reservoirs, conduits, fluid provenance, body-specific heat sources and chemistry, and explicit mass/enthalpy/species ledgers. Treat permeability as dynamic and distinguish fracture activation from hydraulic connectivity and heat exchange. Couple ocean-world vents to ocean/ice transport rather than assuming vent products reach plumes. Research/design guidance only; no runtime implementation, tests, audits, benchmarks or validation claimed.


## Planetary Geochemistry, Mineral Systems, Ore Formation, Elemental Cycling, Weathering and Geological Archives (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_GEOCHEMISTRY_MINERAL_SYSTEMS_ORE_FORMATION_ELEMENTAL_CYCLING_WEATHERING_AND_GEOLOGICAL_ARCHIVES_RESEARCH_2026-12-02.md`

Comprehensive study of planetary elemental abundance and cosmochemical starting conditions; element/isotope inventory conservation; mineral crystal chemistry, solid solutions and phase equilibria; reaction kinetics and reactive surface area; aqueous speciation, activity, pH, alkalinity and redox/electron balance; water-rock ratios; silicate weathering and carbon cycle; carbonate, sulfur, iron/manganese and nutrient cycles; halogens, brines and trace-element partitioning; magmatic differentiation and ore concentration; hydrothermal ore genesis and 17 deposit families; weathering profiles, critical-zone architecture and planetary surface alteration; Mars clay/sulfate/carbonate archives; ocean-world and atmospheric geochemistry; sedimentary diagenesis, evaporites, sorption and nanoparticle transport; biomineralization; stable/radiogenic isotope tracers and fractionation; geochemical chronology and paragenesis; exploration and observation operators; 42 proposed logical services; data contracts; conservation/coupling ledgers; 50 safeguards; 30 integrated scenarios; resource tiers and implementation dependencies.

Core recommendation: use a conservative, provenance-aware network of elemental reservoirs, mineral phases, fluid parcels and balanced reactions. Treat ore deposits as causal concentration outcomes requiring source, mobilization, transport, deposition and preservation. Couple weathering to hydrology, erosion and sediment transport; preserve non-unique planetary alteration histories and isotope/inversion uncertainty. Research/design guidance only; no runtime implementation, tests, audits, benchmarks or validation claimed.


## Planetary Atmospheric Geochemistry, Aerosol Microphysics, Cloud Chemistry, Mineral Dust and Volatile Exchange (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_ATMOSPHERIC_GEOCHEMISTRY_AEROSOL_MICROPHYSICS_CLOUD_CHEMISTRY_DUST_AND_VOLATILE_EXCHANGE_RESEARCH_2026-12-02.md`

Comprehensive research covering atmospheric reservoirs and composition; gas reaction networks, photolysis, radical/catalytic cycles, carbon/sulfur/nitrogen/halogen chemistry, ion-neutral chemistry and escape; molecular nucleation, aerosol modal/sectional representations, growth, coagulation, aging, hygroscopicity and mixing state; mineral dust emission, transport, deposition and radiative feedback; cloud saturation, CCN/INP activation, liquid/ice/acid/hydrocarbon/CO2 cloud microphysics, multiphase chemistry and precipitation scavenging; dry deposition, aerosol optics, climate coupling and atmospheric circulation; volcanic, oceanic, cryospheric and biological exchange; Titan, Venus, Mars, giant-planet and exoplanet regimes; observation/retrieval; 46 proposed logical services; data contracts; conservation requirements; 50 safeguards; 34 integrated scenarios; implementation tiers and open questions.

Core recommendation: construct a conservative multi-timescale network that keeps gas, aerosol, cloud and surface reservoirs distinct. Couple chemical reactions, aerosol number/mass, cloud condensate, radiation, dynamics and volatile exchange through explicit bounded contracts. Use reduced mechanisms and modal microphysics for runtime; reserve detailed photochemistry, molecular nucleation and high-resolution chemistry-climate models for specialist/offline tiers. Research/design guidance only; no runtime changes or validation claimed.


## Planetary Atmospheric Electricity, Lightning, Dust Charging, Electrical Discharges and Electrostatic Transport (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_ATMOSPHERIC_ELECTRICITY_LIGHTNING_DUST_CHARGING_DISCHARGES_AND_ELECTROSTATIC_TRANSPORT_RESEARCH_2026-12-02.md`

Comprehensive study of charge conservation and continuity; electric fields/potentials; atmospheric conductivity and ionization sources; ion attachment, recombination and aerosol scavenging; triboelectric material-pair charging; granular collision charging, saltation, dust devils and storms; electrostatic particle transport; gas-specific breakdown and Paschen behavior; corona, streamers, leaders and discharge morphology; thunderstorm/cloud electrification; volcanic, ice and cryovolcanic plume charging; Mars in-situ discharge detections and modeled dust-storm electrodynamics; discharge-driven radical/oxychlorine chemistry; Venus observational ambiguity and meteor false positives; Jupiter/Saturn, Titan, icy moons and exoplanets; global electric circuits, ionosphere/magnetosphere coupling and Schumann resonances; chemical energy partition; acoustic/EM observations and mission hazards; 45 proposed logical services; data contracts; charge/energy ledgers; 45 safeguards; 34 scenarios; implementation tiers and open questions.

Core recommendation: implement a conservative causal chain from ionization/particle charging through charge separation, conductivity/leakage, breakdown, discharge, energy/chemical effects and observations. Keep charge and energy explicit; distinguish dust-associated discharge from terrestrial lightning; preserve uncertainty in planetary cases and sensor inference. Research/design guidance only; no runtime changes or validation claimed.


## Planetary Atmospheric Optics, Cloud Radiative Transfer, Polarization, Refraction and Optical Phenomena (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_ATMOSPHERIC_OPTICS_CLOUD_RADIATIVE_TRANSFER_POLARIZATION_REFRACTION_AND_OPTICAL_PHENOMENA_RESEARCH_2026-12-02.md`

Comprehensive research covering radiative transfer and optical depth; molecular spectroscopy and line-by-line/correlated-k methods; Rayleigh, Mie, non-spherical and aggregate scattering; particle-size distributions and complex refractive indices; extinction, absorption, scattering, phase functions and multiple scattering; Stokes polarization; cloud optical properties and overlap; shortwave/longwave budgets and radiative-convective coupling; surface BRDF and thermal emission; atmospheric refraction, curved ray tracing, mirages and ducting; halos, coronas, glories, rainbows and twilight; Earth, Mars, Titan, Venus, giant planets and exoplanets; airglow, aurora and transient emission; volcanic plume optics, visibility, cameras, remote sensing and occultation; 46 proposed logical services; data contracts; energy conservation; 56 safeguards; 36 scenarios; implementation tiers and open questions.

Core recommendation: establish shared wavelength-aware optical properties consumed by real-time rendering, reduced climate forcing and sensor simulation, with line-by-line, polarized Monte Carlo and shape-resolved scattering retained for specialist/offline reference. Keep physical radiance/flux distinct from rendered color and instrument counts. Research/design guidance only; no runtime changes or validation claimed.


## Planetary Atmospheric Acoustics, Sound Propagation, Infrasound, Waveguides and Multiphysics Acoustic Phenomena (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_ATMOSPHERIC_ACOUSTICS_SOUND_PROPAGATION_INFRASOUND_WAVEGUIDES_AND_MULTIPHYSICS_RESEARCH_2026-12-02.md`

Comprehensive study of compressible acoustics and thermodynamic closure; planetary gas mixtures and acoustic impedance; frequency-dependent sound speed and dispersion; molecular relaxation, viscothermal absorption and rarefied-gas validity; geometric spreading, directivity, wind advection, stratification, turbulence, refraction and acoustic ducts; Martian seasonal/diurnal attenuation and parabolic-equation propagation; infrasound, dust-devil vortices, saltation and granular impacts; electrical-discharge shock waves; volcanic infrasound and impact airblasts; atmosphere-ground/ocean/ice coupling; biological sound; source-time functions; microphones, wind noise, platform coupling, sampling, localization and uncertainty; Mars, Venus, Titan, giant planets and exospheres; 45 proposed logical services; data contracts; conservation requirements; 56 safeguards; 38 scenarios; implementation tiers and open questions.

Core recommendation: add a medium-aware, frequency-dependent acoustic propagation layer consuming the existing atmosphere authority, with bounded runtime approximations and specialist parabolic-equation/kinetic/nonlinear solvers offline. Keep source events, atmospheric propagation, receiver observations and rendered audio separate; conserve acoustic energy and preserve cross-domain event lineage. Research/design guidance only; no runtime changes or validation claimed.


## Planetary Chemical Thermodynamics, Extreme-Pressure Fluids, Exotic Solvents and Reaction-Network Physics (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_CHEMICAL_THERMODYNAMICS_EXTREME_PRESSURE_FLUIDS_EXOTIC_SOLVENTS_AND_REACTION_NETWORK_PHYSICS_RESEARCH_2026-12-02.md`

Comprehensive research into thermodynamic state functions, chemical potentials, activities and fugacities; non-ideal mixtures and fluid equations of state; aqueous speciation and complexation; concentrated electrolytes, salinity and water activity; solvent-specific acid-base chemistry; ordinary, compressed, hot and supercritical water; ammonia-water, methane-ethane-nitrogen, sulfuric-acid, liquid/supercritical CO2 and hydrogen-rich fluids; phase equilibria, hydrates, clathrates and metastability; mineral-fluid and melt-fluid thermodynamics; thermodynamically consistent reaction networks, detailed balance and stiff solvers; thermodynamic database provenance and calibration limits; Mars brines, Titan lakes, Venus clouds, ocean worlds, magma oceans and sub-Neptune core-envelope miscibility; observation operators, inverse problems and uncertainty; 36 proposed logical services; typed data contracts; 56 safeguards; 32 integrated scenarios; runtime fidelity tiers and dependency order.

Core recommendation: build a solvent-independent thermodynamic foundation with solvent-specific constitutive models. Represent chemistry through chemical potentials, activities/fugacities, phase stability and finite reaction kinetics; enforce elemental, charge, mass and energy conservation; and expose database validity and uncertainty. Do not apply dilute aqueous assumptions or pH conventions to concentrated brines, non-aqueous solvents, supercritical fluids or high-pressure planetary interiors. Research/design guidance only; no runtime implementation, tests, audits, benchmarks or validation claimed.


## Planetary Molecular Spectroscopy, Chemical Sensing, Laboratory Measurement Physics and Observation Models (2026-12-02)

Research document: `docs/SEEDRIFT_PLANETARY_MOLECULAR_SPECTROSCOPY_CHEMICAL_SENSING_LABORATORY_MEASUREMENT_PHYSICS_AND_OBSERVATION_MODELS_RESEARCH_2026-12-02.md`

Comprehensive research into the instrument-to-chemistry measurement chain; Raman spectroscopy, LIBS, photoluminescence and fluorescence; infrared absorption, reflectance and thermal emission; UV-visible spectroscopy and atmospheric radiative transfer; X-ray diffraction and fluorescence; mass spectrometry, ionization, fragmentation and mass analyzers; gas chromatography, pyrolysis and evolved-gas analysis; tunable laser spectroscopy and isotope measurements; neutron/gamma-ray spectroscopy; electrochemical and dielectric sensors; sampling, sample preparation, contamination and calibration; detector noise, signal processing, spectral libraries, forward models and inverse retrieval; multi-instrument fusion; Mars, Titan, Europa, Venus, Mercury and exoplanet measurement challenges; 40 proposed logical services; typed observation/calibration/retrieval data contracts; 62 safeguards; 36 integrated scenarios; runtime fidelity tiers and dependency order.

Core recommendation: never equate simulated chemistry with observed data. Build a forward observation layer that models target interactions, propagation, instrument transfer, detector response, calibration, noise and data processing; then infer chemistry through a separate uncertainty-aware retrieval layer. Preserve raw observations, calibration lineage, sample history, contamination budgets, detection limits, alternative hypotheses and domain validity. The document distinguishes current ISOVYRA simplified atmospheric simulation from proposed spectroscopy and instrument models. Research/design guidance only; no runtime implementation, tests, audits, benchmarks or validation claimed.

### Update 2026-12-02 — planetary sensing, geological history and voxelless editable terrain

Research document: `docs/SEEDRIFT_PLANETARY_SENSING_GEOLOGICAL_HISTORY_AND_IMPLICIT_TERRAIN_RESEARCH_2026-12-02.md`

Consolidates radar/subsurface sounding, lidar terrain observation, photogrammetry and uncertainty-aware multi-sensor fusion; geological-history-driven terrain; reduced-order mantle/thermal state; spherical plate kinematics, tectonic regimes, boundary zones, sparse fault networks and event chronology; and a low-end-oriented sparse hierarchical implicit terrain proposal.

Key decisions: sensor outputs are observations, not world truth; radar echoes are ambiguous dielectric/geometry-dependent returns; lidar provides incomplete range constraints; photogrammetry retains calibration, pose and reconstruction uncertainty; modalities fuse only through registered frames and explicit covariance. Geological relief should derive from causal, versioned history rather than disconnected noise. The current seeded `PlanetaryGeology` remains the deterministic tectonic baseline; time-evolving mantle/thermal fields, fault/event archives and full geological history are proposed extensions.

For editable terrain, the preferred direction is a sparse hierarchical implicit SDF authority: analytic planetary baseline, sparse localized edit patches, hierarchy/empty-space rejection, adaptive derived surface caches and independent near-player collision. This rejects triangle-primary and dense-voxel-primary authority while retaining triangles as disposable render/collision proxies. Avoid full-screen ray marching, dense planet-wide voxels, mandatory compute shaders and synchronous large rebuilds.

Provisional low-end envelope: 4-core x86-64, 8 GB RAM, integrated GPU, 720p, adaptive 30–60 FPS; terrain working-set planning range 320–544 MB; 1–2 workers; main-thread terrain work <=2 ms average and investigate >4 ms spikes; active-region updates 5–10 Hz. These are unmeasured targets, not guarantees. Full contracts, equations, failure cases, persistence, integration boundaries, staged implementation and validation gates are in the research document.

Research/design guidance only; no runtime implementation, tests, audits, benchmarks or representative hardware validation are claimed.



## Voxelless Geometry Representation Decision and Low-End Rendering Architecture (2026-12-07)

Research document: `docs/SEEDRIFT_VOXELLESS_GEOMETRY_REPRESENTATION_DECISION_AND_LOW_END_RENDERING_ARCHITECTURE_2026-12-07.md`

Establishes a sparse, continuous implicit level-set field plus deterministic analytic edit journal as the terrain authority. It explicitly distinguishes an implicit surface function from a mathematically validated signed-distance field, rejects dense planet-wide voxel storage and triangle-primary edit state, and compares implicit fields with triangle meshes, dense voxels, direct ray marching, surfels/point clouds, spline patches and learned fields. It defines deterministic operation semantics, sparse edit-bound hierarchy, revision-keyed local caches, independent collision publication, Compatibility-first CPU worker extraction, optional future compute acceleration and a staged prototype/acceptance sequence.

Important renderer constraint: the current Godot 4.7.2 GL Compatibility baseline uses OpenGL and cannot assume RenderingDevice/compute support. Triangles may remain disposable raster output for the first compatible extractor; they are not the authoritative geometry or edit format. Full-screen ray marching and GPU compute are not baseline dependencies. Prototype budgets are explicitly provisional and must be reconciled with the existing 320–544 MB terrain working-set envelope after memory instrumentation. Research/design guidance only; no runtime implementation, benchmark or physical-device validation is claimed.


## Portability, Platform Independence and Scalable Runtime Architecture (2026-12-02)

Research document: `docs/SEEDRIFT_PORTABILITY_PLATFORM_INDEPENDENCE_AND_SCALABLE_RUNTIME_RESEARCH_2026-12-02.md`

Establishes portability as an end-to-end requirement across operating systems, CPU architectures, renderers/GPUs, memory and storage tiers, display/input/audio devices, asset pipelines, save formats, scientific observations, networking/replay, tooling/modding and future platform classes. Preserves the GL Compatibility renderer as the current baseline; the project engine baseline has since moved to Godot 4.7.2-stable. This does not imply unverified platform support. Defines capability-based profiles, a simulation/presentation boundary, deterministic fixed-step scheduling and cross-platform reproducibility levels, portable logical IDs and versioned save/content contracts, transactional recovery, renderer fallbacks, bounded worker/cache/streaming policies, and a platform/renderer/hardware acceptance matrix.

Initial desktop evaluation targets are Windows/Linux x86-64, with macOS explicitly unverified; ARM64, handheld, cloud/remote play, mobile and consoles remain future evaluation categories rather than support promises. Provisional low-end planning envelope remains 4-core x86-64, 8 GB RAM, integrated GPU, 720p, adaptive 30–60 FPS, 320–544 MB terrain working-set planning range, 1–2 workers, <=2 ms average main-thread terrain work and 5–10 Hz active-region updates. These values are targets, not measurements. Research/design guidance only; no new runtime implementation, platform export, device benchmark, certification or hardware validation is claimed.


## Player-Centered Residency, Multi-Fidelity Simulation and Actor Proxy Architecture (2026-12-02)

Research document: `docs/SEEDRIFT_PLAYER_CENTERED_RESIDENCY_MULTIFIDELITY_SIMULATION_AND_ACTOR_PROXY_RESEARCH_2026-12-02.md`

Audits the PR #97 head's actual creature residency path and formalizes the complete player-centered world-bubble architecture. The current creature manager uses bounded event-registered rate scheduling, wrapped distance, hysteresis, collision-layer/mask and shape suppression for distant CharacterBody3D actors, plus visibility/process suppression for non-CharacterBody3D fauna. CharacterBody3D callbacks are intentionally retained; this is collision/presentation dormancy, not full physics suspension. The document defines multi-source relevance (player, camera, trajectory, scan/interaction, event, sound and destination), independent simulation/AI/physics/collision/navigation/render/animation/audio/sensing/persistence domains, transactional actor/proxy/aggregate transitions, species-aware physics handoff, deterministic time debt, identity retention classes, ecological conservation ledgers, bounded scheduler contracts, telemetry, failure handling, tests and staged implementation.

Key unresolved work: complete shared relevance/residency manager; safe proxy handoff for ordinary fauna; individual-vs-aggregate retention policy; physics callback cost reduction without CharacterBody3D floor/collision regressions; regional cohort/genetic/energy accounting; multiple relevance sources and destination prefetch; and representative low-end hardware validation. Research/source audit only; no runtime implementation or benchmark is claimed.


## Integrated Real-World Simulation Architecture, Fidelity Hierarchy and Engineering Budgets (2026-12-02)

Research document: `docs/SEEDRIFT_INTEGRATED_REAL_WORLD_SIMULATION_ARCHITECTURE_FIDELITY_AND_ENGINEERING_BUDGETS_RESEARCH_2026-12-02.md`

Cross-domain synthesis for ISOVYRA as a low-end open-world survival/real-world simulator. Establishes causal coupling across planetary forcing/interior/geology, atmosphere/ocean/cryosphere, hydrology/soil/biogeochemistry, ecology/evolution, physics/hazards and scientific observation. Defines local/nearby/regional/planetary/scientific-reference fidelity tiers, state ownership and numerical contracts, storage-first procedural baseline plus sparse modifications, bounded scheduling/streaming, adaptive quality policy, research priorities and validation evidence levels. Reaffirms the voxelless editable terrain direction: sparse hierarchical implicit authority with procedural baseline and sparse edits; triangles are disposable render/collision proxies, not authority; dense planet-wide voxel storage and mandatory full-screen ray marching are rejected.

Planning envelope: low-end 4-core x86-64, 8 GB RAM, integrated GPU, 720p, adaptive 30–60 FPS, balanced CPU/RAM/GPU/disk priorities. Existing project frame/physics/script and terrain budgets remain provisional until measured on representative hardware. Explicit unresolved decisions include minimum release hardware, 30 FPS guarantee versus 60 FPS stretch target, full spherical traversal scope, fidelity required per science domain, cross-platform tolerances and final implicit terrain basis. Synthesis only; does not claim implementation or benchmark completion.


## Previously unindexed PR #97 research and supporting records — 2026-12-02

A filename-to-master-plan audit found that the following documents were already included in PR #97 but were not referenced by this master plan. They are now part of the master research index. This closes the discovered **31-document index gap**; it does not claim that every historical chat message has been recovered.

### Physics, mechanics and planetary energy

- `docs/SEEDRIFT_PHYSICAL_SIMULATION_AND_COLLISION_RESEARCH_2026-12-01.md` — conservation-aware multiscale physics, contact/collision, state ownership, numerical stability and fidelity contracts.
- `docs/SEEDRIFT_ADVANCED_PHYSICS_RESEARCH_2026-12-01.md` — irreversible thermodynamics, entropy production, elastic/seismic waves, reactive transport, radiation, magnetosphere/plasma, tides, phase fields, fracture/fatigue and uncertainty.
- `docs/SEEDRIFT_COUPLED_THMC_PHYSICS_RESEARCH_2026-12-01.md` — coupled thermo-hydro-mechanical-chemical feedbacks in fractured porous media, including effective stress, flow, heat, reaction and permeability.
- `docs/SEEDRIFT_FRACTURE_SEISMICITY_MULTIPHASE_PHYSICS_RESEARCH_2026-12-01.md` — fracture initiation/propagation, fault slip, induced seismicity, multiphase flow, capillarity, cavitation and damage.
- `docs/SEEDRIFT_GRANULAR_FLUID_CATASTROPHE_PHYSICS_RESEARCH_2026-12-01.md` — granular-fluid mixtures, non-Newtonian debris rheology, entrainment, segregation, dam-break/flash-flood bores, shock waves, fluid-structure interaction and scour.
- `docs/SEEDRIFT_EXTREME_ENERGY_PHYSICS_RESEARCH_2026-12-01.md` — detonation/deflagration distinctions, blast waves, electrical breakdown/plasma, radiation/ablation and hypervelocity impacts; research only.
- `docs/SEEDRIFT_COSMIC_RADIATION_RADIOLYSIS_ISOTOPE_RESEARCH_2026-12-01.md` — galactic/stellar energetic particles, particle cascades, shielding, radiolysis, sputtering, cosmogenic isotopes and exposure history.
- `docs/SEEDRIFT_MAGNETOSPHERE_SPACE_WEATHER_ATMOSPHERIC_ESCAPE_RESEARCH_2026-12-01.md` — dynamo evolution, stellar-wind interaction, reconnection, energetic-particle transport, auroras, atmospheric escape and habitability feedback.
- `docs/SEEDRIFT_PLANETARY_INTERIOR_MANTLE_VOLCANIC_PHYSICS_RESEARCH_2026-12-01.md` — planetary heat budgets, mantle convection, lithosphere rheology, isostasy, magma generation/transport, volcanic reservoirs and eruption regimes.
- `docs/SEEDRIFT_PLANETARY_IMPACT_AFTERMATH_RESEARCH_2026-12-01.md` — post-impact shock metamorphism, crater collapse, impact melt/vapor, ejecta-atmosphere coupling, volatile exchange and delayed ecological/geological aftermath.
- `docs/SEEDRIFT_PLANETARY_ELECTROCHEMISTRY_PREBIOTIC_CHEMISTRY_BIOENERGETICS_RESEARCH_2026-12-01.md` — geochemical redox disequilibria, serpentinization, hydrothermal gradients, mineral catalysis, prebiotic reaction networks and origin-of-life uncertainty.

### Cellular, organismal and evolutionary systems

- `docs/SEEDRIFT_ACTIVE_MATTER_MECHANOCHEMISTRY_CELLULAR_FLUIDS_RESEARCH_2026-12-01.md` — active gels, viscoelastic/poroelastic cell mechanics, mechanotransduction, collective migration, active nematics, cilia/flagella and energy-aware self-assembly.
- `docs/SEEDRIFT_BIOENERGETICS_METABOLIC_DIVERSITY_AND_ENERGY_ALLOCATION_RESEARCH_2026-12-02.md` — photosynthesis, chemosynthesis, redox pathways, membrane gradients, metabolism and allocation to maintenance, movement, growth, repair, defense and reproduction.
- `docs/SEEDRIFT_BIOLOGICAL_COMMUNICATION_AND_ECOLOGICAL_INFORMATION_NETWORKS_RESEARCH_2026-12-02.md` — chemical, electrical, hydraulic, volatile, contact, microbial, plant, animal and symbiotic signals with physical transport, receiver and cost constraints.
- `docs/SEEDRIFT_BIOMATERIALS_ARMOR_STRUCTURAL_COLOR_AND_REPAIR_RESEARCH_2026-12-02.md` — hierarchical biological materials, armor/toughness, biomineralization, structural color, camouflage, tissue repair and evolutionary trade-offs.
- `docs/SEEDRIFT_COOPERATION_COMPETITION_SYMBIOSIS_AND_EVOLUTIONARY_INDIVIDUALITY_RESEARCH_2026-12-02.md` — cooperation mechanisms, conflict, partner choice, symbiosis, group selection and transitions in biological individuality.
- `docs/SEEDRIFT_ECOLOGICAL_MEMORY_ENVIRONMENTAL_DNA_AND_BIOLOGICAL_ARCHIVES_RESEARCH_2026-12-02.md` — seed/microbial banks, dormancy, eDNA/sedaDNA, sedimentary archives, epigenetic/behavioral memory, hysteresis and reconstruction limits.
- `docs/SEEDRIFT_EVOLUTIONARY_BIOMECHANICS_LOCOMOTION_AND_SENSORIMOTOR_COEVOLUTION_RESEARCH_2026-12-02.md` — muscle/tendon mechanics, skeletal leverage, ground contact, gait transitions, sensory feedback, energy cost and locomotor adaptation.
- `docs/SEEDRIFT_EVOLUTIONARY_DEVELOPMENT_EMBODIED_LEARNING_AND_ADAPTIVE_COMPLEXITY_RESEARCH_2026-12-02.md` — developmental bias, genotype-to-phenotype regulation, morphogenesis, embodied learning, selection and multilevel evolution.
- `docs/SEEDRIFT_EVOLUTIONARY_TRANSITIONS_INDIVIDUALITY_ENDOSYMBIOSIS_MORPHOGENESIS_RESEARCH_2026-12-01.md` — evolutionary game theory, adaptive dynamics, endosymbiosis, gene-regulatory networks, multicellularity and morphogenesis.
- `docs/SEEDRIFT_GEOLOGICAL_BIOLOGICAL_COEVOLUTION_OXYGENATION_NUTRIENT_CYCLES_RESEARCH_2026-12-01.md` — mineral evolution, planetary redox transitions, microbial metabolism, oxygenation and coupled C/N/P/S/Fe cycles.
- `docs/SEEDRIFT_HOST_PARASITE_COEVOLUTION_IMMUNE_ECOLOGY_AND_DISEASE_DYNAMICS_RESEARCH_2026-12-02.md` — host resistance/tolerance, immune ecology, pathogen evolution, microbiome effects, transmission networks and disease-driven selection.
- `docs/SEEDRIFT_INFORMATION_ECOLOGY_COMMUNICATION_SOCIAL_LEARNING_AND_CULTURAL_EVOLUTION_RESEARCH_2026-12-02.md` — ecological information, signal detection, social learning, memory, traditions, culture and distributed information networks.
- `docs/SEEDRIFT_MICROBIAL_COMMUNITY_COMPLEXITY_BIOFILMS_QUORUM_EVOLUTION_RESEARCH_2026-12-01.md` — microbial mats/biofilms, EPS, microscale gradients, cross-feeding, quorum sensing, phage, horizontal gene transfer and succession.
- `docs/SEEDRIFT_MOVEMENT_ECOLOGY_MIGRATION_NAVIGATION_FORAGING_AND_COLLECTIVE_SPATIAL_BEHAVIOR_RESEARCH_2026-12-02.md` — individual movement decisions, locomotor capacity, navigation, foraging, migration, collective movement and landscape connectivity.
- `docs/SEEDRIFT_NEURAL_DYNAMICS_SENSORY_INTELLIGENCE_EMBODIED_BEHAVIOR_RESEARCH_2026-12-02.md` — sensory transduction, neural dynamics, embodied control, learning, active sensing and distributed intelligence.
- `docs/SEEDRIFT_NEURAL_INFORMATION_PREDICTIVE_PERCEPTION_COGNITIVE_NAVIGATION_RESEARCH_2026-12-02.md` — neural coding, attention, predictive perception, uncertainty, memory consolidation and spatial cognition.
- `docs/SEEDRIFT_SENSORY_EVOLUTION_NEURAL_DEVELOPMENT_AND_COMPARATIVE_INTELLIGENCE_RESEARCH_2026-12-02.md` — sensory receptor evolution, neural development, distributed versus centralized control and comparative intelligence.

### Implementation and content provenance records

- `docs/SEEDRIFT_IMPLEMENTATION_GAP_ASSESSMENT_2026-11-30.md` — source-level implementation map distinguishing integrated, partial, scaffold and missing systems; updated with the 2026-12-02 exact distant-fauna dormancy audit.
- `docs/SEEDRIFT_ASSET_INTAKE_2026-11-29.md` — compatibility, engine-version, renderer, performance and license review of the supplied asset archive; records why some Godot 4.6 assets were not suitable for the then-current Godot 4.3 baseline; re-evaluate those constraints against Godot 4.7.2 before asset adoption.
- `docs/THIRD_PARTY_NOTICES_REVIEWED_ASSETS.md` — third-party license and attribution notices for reviewed asset candidates; not a claim that every candidate ships in the game.

All listed research documents remain proposals unless the implementation map and source audit establish an active runtime path. Domain-specific research does not automatically imply that its equations, datasets, or high-fidelity solvers should run continuously in the low-end game.


## Voxelless Editable Terrain Authority — Source Audit and Migration Gate (2026-12-02)

Research/audit document: `docs/SEEDRIFT_VOXELLESS_TERRAIN_AUTHORITY_SOURCE_AUDIT_AND_MIGRATION_GATE_2026-12-02.md`

A direct PR #97 source audit of `planet_sampler.gd`, `cube_sphere_terrain.gd` and `planetary_clipmap.gd` found that the current terrain is still a deterministic procedural sampler feeding indexed triangle meshes; clipmap collision is derived from the generated ring meshes. The requested voxelless editable-geometry architecture is **not implemented**: no authoritative implicit field, sparse edit journal, edit hierarchy, adaptive error-bounded extraction, or independent edit-aware collision path was found in those inspected sources. The target remains a sparse hierarchical implicit field composed from the procedural baseline and localized edits, with triangles retained only as derived render/collision products. The audit documents the actual code path, required field semantics (including why arbitrary elevation must not be mislabeled as an SDF), low-end architecture constraints, staged migration, regression gates and rollback requirements. This is a source-level audit of the named files, not a repository-wide proof of absence. No runtime implementation, tests, benchmarks or hardware validation are claimed.


## Trophic Transfer, Biomass Conservation and Cross-Species Evolution Audit (2026-12-03)

Research/source-audit document: `docs/SEEDRIFT_TROPHIC_TRANSFER_BIOMASS_CONSERVATION_AND_CROSS_SPECIES_EVOLUTION_AUDIT_2026-12-03.md`

Audits the existing grazer resource-consumption, predator damage/energy reward, carcass-to-detritus, scavenging, regional decomposition and four-locus diploid inheritance paths. The project has functional ecological gameplay loops and regional aggregate systems, but these do not yet establish a dimensionally consistent closed trophic mass/energy model. Health damage is currently converted into predator energy; carcass detritus is a fixed amount; scavenging consumes a generic detritus pool; decomposer allocation uses separate normalized state variables; and the shared genome is an early climate-trait foundation rather than a complete species-specific evolutionary system. The document defines distinct energy/biomass/elemental/population ledgers, atomic feeding transactions, carcass substrate states, species-specific trait modules, cohort-level selection, fidelity tiers, staged implementation and conservation tests. Source audit only; no runtime changes, tests or benchmarks are claimed.


## Plant-resource and pollination source audit — 2026-12-03

Added `docs/SEEDRIFT_PLANT_RESOURCE_POLLINATION_REPRODUCTION_AND_REGIONAL_ACTIVE_ECOLOGY_AUDIT_2026-12-03.md`. This source audit covers finite authored resource charges, local nectar reserves, active Lumen Moth feeding and species-memory pollen carryover, regional flora growth and seed banks, active deterministic reproduction, and aggregate regional fauna reproduction. It identifies the key cross-scale risks: gameplay charges are not biomass units; local and regional nectar are parallel stores without an explicit reconciliation contract; pollination is species-memory/seed-bank deposition rather than recipient-flower fertilization; seed-bank units lack a declared viable-seed meaning; authored flora registration and autonomous regional growth need an explicit total-population partition; and active births versus aggregate births need identity/genetic promotion-demotion transactions. It proposes a bounded regional/patch/active fidelity hierarchy and idempotent typed ecological transactions. No runtime code, tests or benchmarks were changed or claimed.


### Engine baseline migration — Godot 4.7.2-stable — 2026-12-06

The project engine baseline is now Godot 4.7.2-stable. `project.godot` declares feature version `4.7` and retains `GL Compatibility`; all Godot-installing CI workflows and the standalone art-pipeline validator are pinned to 4.7.2. Local setup, agent instructions, README and workflow documentation use the same version. The version bump itself did not change the renderer, project-wide resource serialization, input map, physics backend or save schema. The compatibility regression then produced targeted safety fixes for collision RID access, detached regional lookups, atmosphere fungal-biomass aggregation, resource-search fallback, JSON-decoded integral world seeds, repeated actor restoration, stale audio voice references and species-specific offspring spacing.

**Final validation:** commit `fd0b8427791dda7447a72fb5b879c26569f2aa52` passed the Godot 4.7.2 import, full playable-slice suite, genome/inheritance, life-history, resource/pollination, fungal ecology, terrain grounding, GL Compatibility rendered captures and visual-artifact upload. Linux export/build and art-pipeline checks passed on `06eca334b5d359123c1943852cab6d37a38cb43b`, which contains the same runtime source; later commits changed only tests and documentation. The detailed run evidence and remaining diagnostics are recorded in the migration audit.

Godot 4.7 review areas included AnimationTree blend-space sync-mode migration, RichTextLabel image enum/API changes, keyboard/mouse input device IDs, inherited typed-return overrides and audio area-mask behavior. Historical Godot 4.3 audit results elsewhere in this plan remain historical evidence and are not re-labelled as 4.7 validation. CI headless timing and llvmpipe output do not establish low-end hardware performance. ObjectDB/resource-leak warnings remain diagnostic debt and are not marked resolved.


The Godot 4.7.2 baseline migration and the resource/pollination regression coverage are documented in [`docs/GODOT_4_7_2_MIGRATION_AND_REGRESSION_AUDIT_2026-12-06.md`](GODOT_4_7_2_MIGRATION_AND_REGRESSION_AUDIT_2026-12-06.md). The dedicated `tests/resource_pollination_test.gd` is wired into the PR-triggered terrain/ecology validation workflow. Migration certification remains pending until all checks pass on the final head.


### Voxelless terrain source-boundary audit and CARVE gate — 2026-12-12

A runtime source audit confirmed that the planetary clipmap still samples `ISOVYRAPlanetSampler` directly and derives visible rings plus trimesh collision from that sampled surface. The implicit radial-field adapter and canonical edit journal remain a parallel prototype: only DISPLACE currently affects its field evaluation; CARVE/FILL/FLATTEN/FRACTURE/MATERIAL_OVERRIDE are stored but geometrically inert. The radial residual is not a Euclidean SDF, so standard smooth-CSG carve formulas cannot be assumed valid. The source audit records the missing provider/revision integration seam and the required local-metric, topology, render/collision revision and low-end profiling gates before CARVE activation. No runtime behavior was changed or claimed. See [Voxelless terrain authority source audit](SEEDRIFT_VOXELLESS_TERRAIN_AUTHORITY_SOURCE_AUDIT_AND_MIGRATION_GATE_2026-12-02.md).


### Planetary surface provider boundary — 2026-12-12

The live planetary clipmap now routes its wrapped X/Z surface samples through `ISOVYRAPlanetarySurfaceProvider`, preserving the previous angular mapping and sampler results. Deterministic regressions cover sampler parity, seams, extent and generation changes, invalid inputs, and live clipmap delegation. This is a provider seam only: the planar clipmap and radial implicit field remain distinct coordinate representations, and terrain edit operations are not yet consumed by rendering or collision. See [terrain authority source audit](SEEDRIFT_VOXELLESS_TERRAIN_AUTHORITY_SOURCE_AUDIT_AND_MIGRATION_GATE_2026-12-02.md).


### Planetary direction-map Jacobian — 2026-12-12

`ISOVYRAPlanetarySurfaceProvider` now exposes analytic derivatives of its unit-sphere direction mapping with respect to wrapped planar X/Z coordinates. With longitude `λ = πx/E` and latitude `φ = πz/(2E)`, the direction is `d = (cosφ cosλ, sinφ, cosφ sinλ)`. The coordinate derivatives are `∂d/∂x = (π/E)(-cosφ sinλ, 0, cosφ cosλ)` and `∂d/∂z = (π/(2E))(-sinφ cosλ, cosφ, -sinφ sinλ)`. Regression tests compare both analytic derivatives with central finite differences at deterministic interior points and verify tangent orthogonality. These are derivatives of the coordinate map only: they do not include sampler elevation gradients, radial surface-radius variation, or a complete terrain metric. They do not authorize replacing the planar clipmap mesh or collision yet.


### Radial terrain metric diagnostic — 2026-12-12

`ISOVYRAPlanetarySurfaceProvider.radial_surface_metric_from_world_xz()` is an opt-in diagnostic that estimates sampler elevation partials with symmetric planar finite differences, then constructs radial surface tangents `p_x = r_x d + r d_x` and `p_z = r_z d + r d_z`. It returns the local first fundamental form (`g_xx`, `g_xz`, `g_zz`) and area scale `sqrt(g_xx*g_zz - g_xz^2)`, plus the radial point and tangent vectors. Deterministic tests compare those tangents against independent central differences of fully sampled radial points.

This is a local finite-difference estimate, not an exact global metric and not an SDF. It rejects stencils crossing the wrapped latitude boundary; longitude wrapping remains valid for the current angular sampler, while latitude wrapping is not spherical adjacency. The diagnostic is not wired into brush distances, terrain extraction, gameplay movement, rendering, or collision. Sample cost and error under varying step sizes still require profiling and convergence tests before runtime use.

### Spherical coordinate topology gate — 2026-12-12

The current compatibility provider wraps both X and Z, but only X wrapping corresponds to spherical longitude periodicity. Wrapped Z crosses from the north-pole limit to the south pole and is discontinuous; latitude must be bounded rather than wrapped. The provider regression now records this known discontinuity and verifies longitude collapse at a pole. A focused migration gate documents the canonical-domain requirements, including pole-safe tangent frames and patch-neighbor topology. No runtime mapping or planar gameplay behavior changed. See [spherical coordinate topology gate](SEEDRIFT_SPHERICAL_COORDINATE_TOPOLOGY_GATE_2026-12-12.md).

### Cube-sphere terrain prototype audit — 2026-12-12

The existing six-face cube-sphere script is an isolated geometry prototype, not the playable terrain path. The main scene continues to reference the planar clipmap. Source inspection found no 2:1 neighbor LOD balancing, edge stitching/geomorphing, screen-space error policy, collision product, relief-aware normals, edit-journal authority, or bounded asynchronous tile-build pipeline. The face basis and triangle index order also require a six-face rendered winding/culling gate before reuse. The audit keeps the cube-sphere as a candidate for square adaptive patches, not a selected final architecture; icosphere hierarchy remains a comparison if face transitions prove costly. See [cube-sphere prototype source audit](SEEDRIFT_CUBE_SPHERE_TERRAIN_PROTOTYPE_SOURCE_AUDIT_2026-12-12.md).


## Natural-world generation, causal simulation and compact content architecture (2026-12-12)

Architecture document: [ISOVYRA Natural-World Generation, Causal Simulation and Compact Content Architecture](SEEDRIFT_NATURAL_WORLD_GENERATION_CAUSAL_SIMULATION_AND_COMPACT_CONTENT_ARCHITECTURE_2026-12-12.md).

Defines the intended experience as a believable world that exists independently of the player, with world intelligence, presentation and persistence kept separate. Domain-owned physical, geological, atmospheric, hydrological, biological and ecological models exchange typed quantities and causal effects; the engine does not attempt brute-force microscopic simulation or use one generic scalar cause/effect graph. Each model must declare state ownership, units, stocks/transfers, assumptions, scale, uncertainty, conservation/stability tolerances and CPU/memory/storage/update budgets.

The architecture combines adaptive simulation fidelity with consistent authoritative rules, compact causal provenance for meaningful changes, procedural baselines plus sparse persistent deviations, reusable and selectively authored assets, bounded procedural geometry/material/audio generation, and independent accounting for installed content, save data, RAM, CPU, I/O and GPU. It explicitly treats procedural generation as a trade between storage and runtime cost, not a free optimization. Player-facing presentation should communicate natural outcomes rather than expose internal simulation machinery by default.

This is an architecture target, not a claim of Rust implementation or hardware validation. Existing Godot-side procedural placement, material/audio integration, regional ecology and sparse persistence are identified as foundations to audit and reuse. The Rust core remains foundational and does not yet run the game.


## Rendering and procedural content pipeline research (2026-12-12)

Research document: [ISOVYRA Rendering and Procedural Content Pipeline Research](SEEDRIFT_RENDERING_AND_PROCEDURAL_CONTENT_PIPELINE_RESEARCH_2026-12-12.md).

The research separates compact texture distribution from GPU-native runtime representation, reviews GPU-generated indirect draw submission and frustum culling, and treats mesh/amplification shaders as optional high-end paths rather than baseline requirements. It proposes a renderer-independent presentation boundary, deterministic and bounded geometry generation, screen-space-driven LOD, reusable material and vegetation archetypes, mip-aware texture residency, CPU fallback rendering, and GPU acceleration where capability and profiling justify it.

The recommended first implementation is a repeatable benchmark scene and renderer-independent presentation records—not an immediate production renderer or a mandatory graphics API choice. Measure source/install bytes, generated output, CPU/RAM, upload cost, GPU/VRAM, generation latency and frame time independently. The document is research guidance only; no Rust renderer, asset pipeline or performance improvement is claimed.


## Planetary geometry, topology and streaming research (2026-12-12)

Research document: [ISOVYRA Planetary Geometry, Topology and Streaming Research](SEEDRIFT_PLANETARY_GEOMETRY_TOPOLOGY_AND_STREAMING_RESEARCH_2026-12-12.md).

Compares six-face cube-sphere quadtree, planetary/ellipsoidal clipmaps, icosphere hierarchy and a possible global-patch/local-clipmap hybrid. It records the current prototype gaps: face-neighbor topology, 2:1 LOD balancing, crack-free transitions, screen-space error, displaced-surface normals, collision parity and bounded asynchronous builds. It also specifies canonical spherical coordinates, stable patch keys, local tangent frames, camera-relative rendering, origin-shift invariants, and a comparative benchmark across polar, equatorial, seam, corner, high-relief and edited terrain.

No planetary topology is selected. The research recommends a comparative prototype with common surface inputs and measured position/normal error, patch seams, CPU time, RAM, GPU cost, collision deviation, persistence size and deterministic rebuild behavior. The current playable planar clipmap remains unchanged; the Rust core has no production planetary geometry implementation yet.


## Emergent Biospheres, Planetary History and Non-Predefined Life (2026-12-12)

Research document: `docs/SEEDRIFT_EMERGENT_BIOSPHERES_PLANETARY_HISTORY_AND_NON_PREDEFINED_LIFE_RESEARCH_2026-12-12.md`

Establishes a history-dependent biological world-generation direction: stellar/system history and planetary evolution constrain environmental and geochemical histories; habitat opportunities do not guarantee life; candidate prebiotic chemistry must remain hypothesis-based; lineages require defensible inheritance, variation, development and selection; organisms must emerge from lineage-specific functional constraints rather than generic creature templates; and biome names should be derived descriptions of continuous environmental and ecological state rather than primary species-placement switches. Covers lineage/phenotype/plasticity separation, evolutionary contingency, community assembly, ecosystem engineering, observation uncertainty, deterministic streams, compact persistence, validation scenarios and a staged implementation sequence.

Current Grazer, Rift Stalker and Lumen Moth systems remain useful authored prototypes and regression fixtures, not universal species templates or mandatory inhabitants of every generated world. Existing ecology is not a complete origin-of-life, alien body-plan generation, or cosmological-to-biosphere pipeline. Research/design proposal only; no runtime behavior changed and no abiogenesis or extraterrestrial biology is claimed solved.


## Origin of Life and Prebiotic Chemistry Research (2026-12-12)

Research document: [ISOVYRA Origin of Life, Prebiotic Chemistry and Abiogenesis Research](SEEDRIFT_ORIGIN_OF_LIFE_PREBIOTIC_CHEMISTRY_AND_ABIOGENESIS_RESEARCH_2026-12-12.md).

Reviews the unresolved transition from non-living chemistry to evolving life. It separates organic synthesis, self-assembly, catalysis, replication, protocells and integrated Darwinian evolution; summarizes early-Earth geological context and candidate environments; compares RNA-world/genetics-first, metabolism-first, compartment-first and hybrid/co-evolutionary models; and distinguishes established experimental results from incomplete hypotheses and unknown historical steps. It emphasizes that LUCA is not the first life and that Earth remains the only confirmed inhabited world.

For ISOVYRA, proposes bounded, versioned prebiotic reaction networks, planetary chemistry/energy boundary conditions, spatial concentration and compartment models, competing pathway hypotheses, explicit uncertainty, and a contingent transition to persistent lineages. A habitable or chemically rich world must not automatically become inhabited, and no universal abiogenesis probability is justified by current evidence. Research only: no runtime abiogenesis simulator or new gameplay behavior is implemented.


### Research update — chemical tracing of life's origins (2026-12-12)

The origin-of-life study now includes a reaction-provenance graph methodology: balanced stoichiometry, thermodynamics, kinetics, side reactions, environmental continuity, geological plausibility, isotope/molecular fingerprints, and comparisons among candidate microenvironments. It distinguishes historical inference about what happened on Earth from mechanistic exploration of what could happen on other planets. The recommended first prototype is a small, evidence-graded, experimentally anchored reaction network with explicit transport, degradation, conservation and uncertainty—not an attempt to generate life. Experimental sources show multiple abiotic synthesis, protometabolic, polymerization and non-enzymatic copying capabilities, but no complete demonstrated transition to Darwinian life.


### Research update — biological origins and early evolution (2026-12-12)

The origin-of-life research now extends beyond prebiotic chemistry into the first evolving populations, minimal cellular organization, LUCA uncertainty, microbial ecology, endosymbiosis, eukaryogenesis, multicellularity and evolutionary development. It explicitly rejects a complexity ladder: lineages may remain simple, specialize, simplify, diversify, become symbiotic or go extinct. ISOVYRA's candidate biology architecture separates inheritance, population dynamics, physiology, community ecology, development, morphology, sensing and ecosystem feedback. This remains research/design guidance; no new biological simulation is implemented.


### Research update — early cellular machinery (2026-12-12)

The origin-of-life research now examines how early evolving lineages could acquire and integrate information storage and translation, selective membranes, energy conservation, metabolic pathways, transport, sensing and movement. It emphasizes unresolved pre-LUCA history, bacterial/archaeal membrane differences, metabolic gene exchange, energetic and material constraints, and dependency contracts between cellular subsystems. A proposed abstract cellular prototype is documented; no runtime biology implementation is claimed.


### Research update — evolutionary development and morphogenesis (2026-12-12)

The origin-of-life research now covers evo-devo: gene regulatory networks, positional signaling, cell behaviors, tissue mechanics, morphogenesis, body axes, organ integration, convergence and developmental constraints. The ISOVYRA direction is a physically and physiologically constrained developmental model with hierarchical fidelity, not random assembly of creature parts or a universal Earth-animal body plan. A small cell-like developmental prototype is proposed for future validation; no runtime biology implementation is claimed.


### Research correction — unresolved origin-of-life transition (2026-12-12)

The origin-of-life research now explicitly separates abiogenesis, pre-LUCA cellular evolution and later biological diversification. It identifies the missing transitions from geochemical feedstocks through organized reaction networks, compartments, heredity, cumulative Darwinian evolution and integrated cellular systems. It also documents competing RNA-world, metabolism-first, compartment-first and hybrid scenarios, plus evidence requirements and uncertainty. The Master Plan must not imply that research on modern cellular machinery or evo-devo has solved life's origin. A transition-map research artifact is the next priority. No runtime life-generation implementation is claimed.


### Research update — autocatalysis, molecular heredity and protocell reproduction (2026-12-12)

The origin-of-life research now compares three distinct candidate mechanisms and identifies their integration as the central unresolved bridge. Autocatalytic networks can amplify chemistry but have not demonstrated spontaneous emergence and canonical Darwinian evolvability under prebiotic conditions; template replication has important experimental sub-processes but lacks a complete autonomous prebiotic system; model fatty-acid vesicles can grow and divide while distributing encapsulated RNA, but this does not demonstrate replication of that RNA or a complete living protocell. The research defines a coupled-system experimental test matrix and explicitly distinguishes demonstrated sub-processes from a historically validated origin pathway. No runtime abiogenesis implementation is claimed.


### Research update — energy, polymerization, minerals and planetary chemistry (2026-12-12)

The abiogenesis research now includes additional requirements beyond autocatalysis, heredity and protocells: prebiotic energy coupling, the water-versus-condensation problem, mineral microenvironments, phosphorus and other element availability, homochirality, ancient planetary redox conditions, and the later emergence of genetic translation. It records wet-dry nucleotide polymerization experiments while distinguishing polymer formation from replication and life. It also includes a critical reassessment of alkaline hydrothermal-vent assumptions. The next research priority is to compare complete environmental pathways and their geochemical continuity, rather than selecting an origin setting based on one favorable property.


### Research update — comparative abiogenesis environments and connected pathways (2026-12-12)

The origin-of-life research now compares alkaline hydrothermal systems, terrestrial hot-spring fields, volcanic lakes, shallow coastal settings, glacial/ice-associated deposits, mineral pores and impact-generated hydrothermal systems. It adds the possibility of connected chemical landscapes in which feedstocks or intermediates move between environments, while requiring explicit transport, stability, concentration and reaction-continuity evidence. New sources include 2026 early-Earth redox and atmosphere/hydrosphere reviews, a 2026 hot-spring-field geochemical study, and a 2024 cosmic-dust/glacial-feedstock model. No environment is selected as the proven birthplace of life. ISOVYRA's proposed model treats environments as linked local chemical reactors and requires mass/charge accounting, chemical speciation, rates, yields, degradation, transport and falsifiability.


### Research update — prebiotic geochemical reactors, mineral interfaces and chemical continuity (2026-12-13)

Added `docs/SEEDRIFT_PREBIOTIC_GEOCHEMICAL_REACTORS_MINERAL_INTERFACES_CHEMICAL_CONTINUITY_AND_EMERGENCE_OF_EVOLUTION_RESEARCH_2026-12-13.md`.

This research extends the existing abiogenesis, electrochemistry, geochemical-reservoir and chemical-thermodynamics studies rather than duplicating them. It focuses on the continuity problem between individually plausible prebiotic reactions: feedstock provenance, thermodynamic driving force, finite kinetics, product selectivity, degradation, concentration, retention, transport and compatibility with the next reaction.

New findings include laboratory chemical-garden analogues producing glycine under selected conditions; recent observations of molecular functionalization in abyssal hydrothermal systems; mineral-interface roles in adsorption, concentration, catalysis and intermediate stabilization; the aqueous condensation-polymer problem; shallow-vent wet–dry and mixing heterogeneity; and impact-generated hydrothermal persistence. These are component-level findings, not proof of a complete origin pathway. Engineered protocell evolution experiments and proposed staged RNA-world transitions are explicitly distinguished from historical abiogenesis evidence.

The proposed ISOVYRA architecture treats planetary prebiotic chemistry as a spatial graph of open, non-equilibrium reactors connected by transport. It defines species and elemental inventories, mineral surface states, reaction and transport fluxes, charge/element/energy accounting, stiff deterministic chemistry, stochastic low-copy-number compartments, adaptive fidelity, provenance and uncertainty. It requires validation against the exact experimental conditions used and forbids a guaranteed life-emergence rule. No runtime abiogenesis or chemistry solver implementation is claimed.


### Research update — molecular heredity, replicator ecology and emergence of translation (2026-12-13)

Added `docs/SEEDRIFT_MOLECULAR_HEREDITY_REPLICATOR_ECOLOGY_PROtocell_SELECTION_AND_EMERGENCE_OF_TRANSLATION_RESEARCH_2026-12-13.md`.

This research extends the geochemical reactor and abiogenesis work into the transition from molecular chemistry to evolvable systems. It distinguishes abiotic chemistry from candidate protobiotic processes; reviews the RNA-world hypothesis and its unresolved replication bottlenecks; documents a proposed three-stage transition from autocatalytic oligomer reproduction through hybrid templating to template-based replication; and formalizes copying fidelity, error thresholds, molecular parasites, cooperative networks, compartments, multilevel selection and the evolutionary emergence of translation.

The proposed ISOVYRA model couples sequence-level copying and mutation to finite substrate inventories, degradation, energy use, transport, compartments and population dynamics. It requires explicit inheritance, differential reproduction, repeated generations and measurable selection rather than a life score. It treats LUCA as an already evolved ancestor, not the first living system. All pathways remain hypotheses with explicit evidence status; no runtime RNA replication, translation, protocell or abiogenesis implementation is claimed.

### Research update — metabolism-first, RNA–peptide co-evolution, energy coupling and genetic-code emergence (2026-12-13)

Added `docs/SEEDRIFT_METABOLISM_FIRST_RNA_PEPTIDE_COEVOLUTION_ENERGY_COUPLING_AND_GENETIC_CODE_RESEARCH_2026-12-13.md`.

This research compares metabolism-first, RNA-first, compartment-first and co-evolutionary origin models. It distinguishes partial non-enzymatic reaction sequences from self-maintaining metabolism; reviews experimental protometabolic chemistry using hydrogen, nickel/meteorite material, iron-rich water and aqueous microdroplets; and examines geochemical energy gradients, proton/ion coupling, activated precursors, RNA–peptide coacervates and competing hypotheses for genetic-code emergence.

The proposed ISOVYRA model couples environmental free-energy sources to explicit reaction networks, finite inventories, transport, mineral-site states, polymer chemistry, compartment dynamics and multilevel selection. It requires elemental/charge/energy accounting, kinetic validation, stochastic treatment at low copy number, and evidence grading for every pathway step. Modern ATP coupling, translation and the standard genetic code must not be assumed as initial conditions. No complete abiogenesis pathway is claimed, and no runtime metabolism, genetic-code, or origin-of-life implementation is claimed.


### Research update — statistical mechanics, non-equilibrium thermodynamics and multiscale physics (2026-12-13)

Added `docs/SEEDRIFT_STATISTICAL_MECHANICS_NON_EQUILIBRIUM_THERMODYNAMICS_AND_MULTISCALE_PHYSICS_RESEARCH_2026-12-13.md`.

This research establishes the statistical and thermodynamic bridge between microscopic particle behavior and macroscopic simulation. It covers statistical ensembles and partition functions, thermodynamic potentials, equilibrium versus non-equilibrium steady states, transport and kinetic theory, chemical reaction-network detailed balance, stochastic finite-population chemistry, phase transitions, nucleation and metastability, coarse-graining, closure, and conservation-aware multiscale modeling.

The architectural conclusion is that ISOVYRA needs a hierarchy of compatible models rather than one universal solver or brute-force particle simulation. Every subsystem must declare its governing equations, units, conservation contracts, boundary conditions, constitutive assumptions, validity range, numerical method, uncertainty, and representation-transition losses. Entropy production and energy dissipation are not life-generation rules; they can sustain non-equilibrium chemistry but do not establish heredity or evolution.

The document defines standalone benchmark ladders for statistical mechanics, transport, chemical thermodynamics, stochastic chemistry and phase transitions, plus a proposed implementation order. This is research/design guidance only: no runtime statistical-mechanics, transport, phase-transition, or abiogenesis implementation is claimed.


### Research update — fluid dynamics, heat transfer, turbulence, multiphase flow and MHD (2026-12-13)

Added `docs/SEEDRIFT_FLUID_DYNAMICS_HEAT_TRANSFER_TURBULENCE_MULTIPHASE_FLOW_AND_MHD_RESEARCH_2026-12-13.md`.

This research covers continuum conservation laws, Navier–Stokes/Euler regimes, dimensionless analysis, turbulence (DNS/LES/RANS), conduction/convection/radiation, ideal and non-ideal MHD, multiphase and porous-media flow, finite-volume and alternative numerical methods, and domain-specific validation. The architectural conclusion is a shared conservation-oriented interface with specialized solvers for compressible flows, MHD, radiation hydrodynamics, convection, multiphase transport, and reactive porous systems. Scientific, numerical, and visual resolution must remain distinct. The document provides a staged implementation order and benchmark plan. Research only; no runtime solver is claimed.


### Research update — protoplanetary disk physics, dust evolution, and planetary-system emergence (2026-12-13)

Added `docs/SEEDRIFT_PROTOPLANETARY_DISK_PHYSICS_DUST_EVOLUTION_AND_PLANETARY_SYSTEM_EMERGENCE_RESEARCH_2026-12-13.md`.

This research connects star formation and disk fluid/MHD physics to planetary-system emergence. It covers gas–solid aerodynamic coupling and Stokes number, drag-regime selection, radial drift, vertical settling and turbulent diffusion, grain sticking/bouncing/fragmentation/porosity, pressure traps, streaming instability, planetesimal populations, pebble accretion, orbital migration and resonances, volatile transport and snow surfaces, and disk dispersal.

The architectural conclusion is that dust growth, transport, chemistry, gas dynamics, and gravitational assembly must be coupled through conservative interfaces. A hierarchical representation is proposed: disk-scale gas fields, dust size/composition populations, local high-fidelity instability patches, statistical planetesimals, and individually integrated consequential bodies. Synthetic observations must include radiative transfer and instrument effects; meteorites provide complementary but incomplete historical constraints.

The research preserves uncertainty and competing models. Streaming instability is not guaranteed; observed rings are not automatically planets; pebble accretion is not universally dominant; and Solar System terrestrial-planet formation remains debated. The document defines verification benchmarks, conservation contracts, uncertainty categories, and a staged implementation order. Research only: no runtime disk, dust, planetesimal, pebble-accretion, or migration solver is claimed.


### Research update — planetary accretion, giant impacts, differentiation, and early evolution (2026-12-13)

Added docs/SEEDRIFT_PLANETARY_ACCRETION_GIANT_IMPACTS_DIFFERENTIATION_AND_EARLY_EVOLUTION_RESEARCH_2026-12-13.md.

This research connects planetesimal/embryo growth to complete planetary bodies. It covers gravitational focusing and non-merging collision outcomes, impact energetics, late accretion, metal–silicate segregation, element partitioning, magma-ocean crystallization, crust production, volatile partitioning and degassing, impact-driven atmospheric loss, Moon-formation uncertainty, and long-term thermal evolution.

The architecture treats accretion, impact, thermal, chemical, and atmospheric reservoirs as coupled systems with explicit mass, elemental/isotopic, momentum, angular-momentum, and energy ledgers. It preserves material provenance and competing impact/differentiation models. The document defines validation benchmarks and a staged implementation order. Research only: no runtime collision, impact, magma-ocean, differentiation, or atmosphere solver is claimed.


### Research update — planetary geodynamics, tectonic regimes, dynamo evolution, and surface–interior cycling (2026-12-13)

Added docs/SEEDRIFT_PLANETARY_GEODYNAMICS_TECTONIC_REGIMES_DYNAMO_EVOLUTION_AND_SURFACE_INTERIOR_CYCLING_RESEARCH_2026-12-13.md.

This research treats rocky planets as coupled heat engines. It covers mantle convection and nonlinear rheology, mobile/stagnant/sluggish/episodic/plutonic-squishy/heat-pipe regimes, intrusion versus extrusion, crustal growth and recycling, core cooling and dynamo conditions, atmosphere–interior volatile exchange, hydrology, water-rock weathering, climate feedbacks, and spatially connected geochemical environments.

The architecture requires energy and species ledgers, material provenance, adaptive fidelity, and VVUQ benchmarks. It explicitly avoids assuming Earth-like tectonics, magnetic fields, oceans, continents, or life. Research only: no geodynamics, dynamo, climate, hydrology, or weathering runtime solver is claimed.


### Research update — prebiotic bioenergetics, ion gradients, membrane evolution and energy coupling (2026-12-13)

Added `docs/SEEDRIFT_PREBIOTIC_BIOENERGETICS_ION_GRADIENTS_MEMBRANE_EVOLUTION_AND_ENERGY_COUPLING_RESEARCH_2026-12-13.md`.

This research investigates how early chemical systems could capture and couple environmental free energy before modern cellular bioenergetics. It examines geochemical pH and redox gradients, electrochemical potential, fatty-acid membrane permeability, the 2025 minimal-protocell experiment demonstrating ATP synthesis by reconstituted ATP synthase in selected fatty-acid vesicles, and competing hypotheses for the evolutionary order of ion gradients, membranes, ATP synthase, sodium/proton coupling, and pre-ATP energy intermediates.

A central caveat is preserved: the experiment used an existing ATP synthase and therefore does not demonstrate the prebiotic origin of the enzyme or a complete living protocell. The research also includes a 2026 reassessment challenging assumptions about hydrothermal-vent gradients and ancient geochemistry. The proposed ISOVYRA architecture couples environmental fields, membrane state, ion flux, reaction energetics, finite inventories, energy ledgers, and uncertainty; it requires experimental calibration and conservation tests before any integration with heredity or life. Research only: no runtime bioenergetics, membrane, ATP-synthase, or abiogenesis implementation is claimed.


### Research update — early electron transport, iron–sulfur cofactors and the origin of bioenergetics (2026-12-13)

Added `docs/SEEDRIFT_EARLY_ELECTRON_TRANSPORT_IRON_SULFUR_COFACORS_AND_ORIGIN_OF_BIOENERGETICS_RESEARCH_2026-12-13.md`.

This research examines the transition from geochemical redox reactions to biological energy-conserving machinery. It covers mineral-mediated NAD+ reduction, iron–sulfur peptide catalysts generating pH gradients across model protocell membranes, prebiotic heme and iron–sulfur cluster chemistry, evolutionary diversification of cluster-assembly systems, and phylogenetic evidence for ancient ATP synthase and electron-transport components. It also incorporates a 2026 report of palladium-awaruite-catalyzed phosphite phosphorylation producing phosphate-containing compounds relevant to metabolism.

The proposed ISOVYRA architecture separates geological electron donors/acceptors, mineral catalysis, soluble cofactors, peptide/protein catalysts, membrane transport, ion-gradient storage, phosphorylation, and metabolic integration. It requires balanced stoichiometry, electron/proton/charge/element accounting, explicit mineral surface state, membrane leakage, uncertainty, and experimental benchmark reproduction. A complete prebiotic electron transport chain has not been demonstrated; ancestral protein homology does not uniquely establish ancestral function. Research only: no runtime ETC, cofactor, membrane-energy, or origin-of-life implementation is claimed.


### Research governance update — scientific dependency and completion ledger (2026-12-13)

Added `docs/SEEDRIFT_SCIENTIFIC_RESEARCH_DEPENDENCY_AND_COMPLETION_LEDGER_2026-12-13.md` as the governing order for scientific research. The repository contains a broad research library, but the previous research review covered only a limited tranche and explicitly did not validate the full inventory. Research documents are not considered completed scientific systems merely because they exist.

The ledger establishes sequential gates from scientific modeling/numerical foundations and fundamental physics through cosmology, stellar evolution, planetary-system formation, planetary evolution, abiogenesis, and biological evolution. It records the current gap between conversational cosmology/star-formation research and dedicated consolidated repository documents, preserves the existing origin-of-life research without expanding it as the next milestone, and defines separate states for inventory, research, cross-review, integration, specification, prototyping, validation, and implementation.

The next research milestone is Gate 0: integrate the existing statistical mechanics, thermodynamics, continuum physics, numerical methods, determinism, conservation, uncertainty, and VVUQ work into one consistent foundations specification. This update is documentation and research governance only; it does not claim new runtime physics or scientific validation.


### Research artifact-integrity correction — statistical mechanics reference (2026-12-13)

A current branch inventory found that the Master Plan's dated statistical-mechanics research update names `docs/SEEDRIFT_STATISTICAL_MECHANICS_NON_EQUILIBRIUM_THERMODYNAMICS_AND_MULTISCALE_PHYSICS_RESEARCH_2026-12-13.md`, but that path is absent from the `docs/` directory and direct file lookup returns not found. Do not count this as an available research document. Gate 0 must first recover the artifact from history if it exists, or reconstruct and validate it, then reconcile the Master Plan reference.


### Gate 0 research completion increment — statistical mechanics and the microscopic-to-continuum bridge (2026-12-13)

Added `docs/SEEDRIFT_STATISTICAL_MECHANICS_NON_EQUILIBRIUM_THERMODYNAMICS_AND_MULTISCALE_PHYSICS_RESEARCH_2026-12-13.md`. This reconstructs the missing statistical-mechanics artifact as a new, source-backed synthesis; it was not recovered from historical Git objects. The earlier artifact-integrity note remains accurate as to the prior missing file, and this entry records its reconstruction.

The document connects statistical ensembles and partition functions to kinetic theory, the Boltzmann equation, hydrodynamic limits, Knudsen-regime assessment, local-equilibrium limits, nonequilibrium flux/force relations, fluctuations, continuum conservation laws, constitutive closure, and conservative representation transitions. It defines research-level model-selection, conservation, admissibility, provenance, uncertainty, and verification requirements for ISOVYRA. It explicitly does not claim a universal closure, a validated solver, or completion of Gate 0.

**Next Gate 0 work:** reconcile mechanics, fields, thermodynamics, statistical/kinetic theory, constitutive data, numerical methods, deterministic/stochastic semantics, and verification/validation/uncertainty contracts across the existing research documents.


### Gate 0 research increment — Hamiltonian mechanics, Noether symmetries, field momentum and conservation contracts (2026-12-13)

Added `docs/SEEDRIFT_HAMILTONIAN_MECHANICS_NOETHER_SYMMETRIES_FIELD_MOMENTUM_AND_CONSERVATION_CONTRACTS_RESEARCH_2026-12-13.md`. This synthesis cross-reviews the existing collision/physical simulation, advanced physics, planetary gravity, electromagnetism/MHD, fluid dynamics, THMC, and statistical-mechanics research. It connects Hamiltonian phase-space evolution and symplectic structure to Noether's theorem, Newtonian gravitational energy ownership, electromagnetic Poynting and momentum exchange, and continuum mass/momentum/angular-momentum/energy balances.

The key architectural result is a shared Conservation and Exchange Contract: domain systems retain ownership of their physical state, while typed transfers record source/destination, quantity and units, reference frame, time interval, carrier/mechanism, provenance, uncertainty, and numerical residual. Internal transfers must debit and credit equal-and-opposite quantities exactly once; conversions such as collision loss to heat must name the receiving reservoir; open systems must expose boundary fluxes; and numerical residuals must not be disguised as physical sources or sinks. The document also specifies benchmark ladders for mechanics, continuum flow, electromagnetism, and cross-domain interfaces.

This closes a research-level conceptual connection between mechanics, fields, and continuum accounting, but does not close Gate 0: numerical error contracts, deterministic/stochastic semantics, constitutive-model provenance, and integrated VVUQ remain open. Research/specification only; no runtime solver or conservation API is claimed.


### Gate 0 research increment — numerical error budgets, stability, convergence and multiphysics solver control (2026-12-13)

Added \`docs/SEEDRIFT_NUMERICAL_ERROR_BUDGETS_STABILITY_CONVERGENCE_AND_MULTIPHYSICS_SOLVER_CONTROL_RESEARCH_2026-12-13.md\`. This work cross-reviews the existing real-world simulation/fidelity/engineering-budget architecture, geophysical uncertainty and reproducibility research, statistical-mechanics hierarchy, and the newly added Hamiltonian/conservation contracts.

The synthesis separates model-form and input uncertainty from spatial, temporal, algebraic, coupling, stochastic, roundoff, conservation, and admissibility errors. It connects local and global time-integration error, component-scaled tolerances, adaptive step rejection, stiffness, CFL restrictions, mesh/time refinement, Richardson extrapolation/GCI, positivity and entropy stability, operator-splitting error, multirate coupling, and reproducibility in chaotic systems.

The key ISOVYRA rule is that numerical acceptance is conjunctive: error estimates, stability limits, nonlinear/linear convergence, physical admissibility, conservation residuals, event resolution, and coupling constraints must all pass. Scheduler work limits cannot silently discard physical time; the system must preserve debt, use a validated reduced representation with an error envelope, or stop authoritative advancement. A failed step must roll back without duplicating transfers or stochastic events.

This closes the research-level numerical error taxonomy and solver-control specification, but Gate 0 remains open pending deterministic/stochastic semantics, constitutive-model provenance and validity ranges, cross-domain closure review, integrated benchmark acceptance thresholds, and eventual prototype/validation. Research/specification only; no solver or numerical benchmark was implemented or validated by this documentation commit.


### Gate 0 research increment — deterministic/stochastic execution, event ordering, RNG streams and reproducible replay (2026-12-13)

Added \`docs/SEEDRIFT_DETERMINISTIC_STOCHASTIC_EXECUTION_EVENT_ORDERING_RANDOM_STREAMS_AND_REPRODUCIBLE_REPLAY_RESEARCH_2026-12-13.md\`. The research cross-reviews the existing simulation/fidelity architecture, geophysical reproducibility and event-sourcing work, numerical error-control specification, and the current Rust core implementation.

The inspected Rust baseline already has versioned SplitMix64 (algorithm v1), save/restore of its state, deterministic stream derivation from world/entity/stream ID, stable 128-bit world/entity identities, a fixed-step runtime, and retained simulation debt. These are useful compatibility foundations but mutable per-entity streams remain call-order-sensitive. No general event queue, rollback engine, counter-based RNG, stochastic chemistry solver, or distributed PDES implementation was found in the inspected core modules.

The new synthesis distinguishes physical stochasticity, numerical/Monte Carlo randomness, procedural variation, and randomized tie-breaking. It proposes stable semantic RNG addresses and counter-based RNG as a parallel-friendly candidate while retaining RNG v1 for compatibility. It defines stable event identity/lineage, the distinction between event identity and causal ordering, simultaneous non-commuting event handling, conservative versus optimistic PDES, method-specific stochastic retry semantics (SSA, tau-leaping, SDE Brownian bridges), transaction-safe rollback, consistent checkpoints, canonical state hashes, and R0–R4 reproducibility scopes.

Research-level conclusion: task scheduling and worker assignment must never define physical random outcomes. The event model must resolve physical simultaneity; deterministic serialization tie-breaks alone cannot replace a simultaneous physical solve. Failed attempts must not mutate accepted state or duplicate event effects. Counter-based generation and event-addressing remain proposals pending algorithm selection and tests.

This closes the conceptual deterministic/stochastic execution and replay specification at research level only. Gate 0 remains open pending constitutive-model provenance/validity, integrated VVUQ, event-specific stochastic coupling, RNG selection/validation, checkpoint schema, and prototype benchmarks. No runtime implementation or tests were changed/performed by this research commit.


### Cosmological origins research increment — quantum cosmology, initial conditions and the emergence of spacetime (2026-12-13)

Added `docs/SEEDRIFT_COSMIC_ORIGINS_QUANTUM_COSMOLOGY_INITIAL_CONDITIONS_AND_EMERGENCE_OF_SPACETIME_RESEARCH_2026-12-13.md`.

This closes a major narrative and scientific dependency: ISOVYRA's downstream cosmology, stars, planets, chemistry and possible life cannot begin with prepopulated game objects or an unexplained star field. The new research distinguishes the evidence-backed hot Big Bang history from the still-unknown quantum-gravity regime and from speculative proposals for cosmic origins.

The synthesis reviews the classical singularity as a limit of classical spacetime description; the distinction between absolute nothingness and a quantum vacuum/state; no-boundary and tunneling proposals; bounce, cyclic and emergent-universe families; inflation and reheating; and observational constraints from the CMB, primordial nucleosynthesis and large-scale structure. None of the quantum-cosmology proposals is presented as established fact, and the Big Bang is not claimed to demonstrate creation from metaphysical nothing.

The ISOVYRA proposal now separates an evidence-constrained forward-cosmology mode from a quarantined quantum-cosmology research sandbox. It defines a versioned cosmological model manifest, uncertainty-aware initial conditions, a causal generation pipeline, relativistic conservation/constraint caveats, scale-appropriate numerical representations, and a validation ladder using analytic solutions and trusted external comparison codes. It explicitly prohibits treating a renderer's star field as cosmological simulation or inserting stars, planets or organisms for visual effect.

Research/specification only: no Rust cosmology solver, quantum-gravity model, universe-origin mechanism, or 3D cosmological renderer has been implemented or validated. The next dependency remains Gate 0 closure (constitutive-model provenance, integrated VVUQ and cross-domain constraint review), followed by a minimal Rust cosmological-background prototype with independent benchmarks. Quantum-cosmology experiments remain a separate, assumption-explicit research module.


### Reverse-engineering research increment — Bayesian reconstruction of the observable universe and cosmic archaeology (2026-12-13)

Added `docs/SEEDRIFT_REVERSE_ENGINEERING_OBSERVABLE_UNIVERSE_BAYESIAN_RECONSTRUCTION_COSMIC_ARCHAEOLOGY_AND_IDENTIFIABILITY_RESEARCH_2026-12-13.md`.

This establishes inverse reconstruction as a core scientific method for ISOVYRA: begin with actual observations, infer distributions over possible latent states and histories, evolve those candidate histories forward through physical models, synthesize the observations an instrument would measure, and test them against real data. It explicitly rejects naive reverse-time integration and single-history certainty.

The research covers the Bayesian forward-model structure; observation operators and light-cone effects; identifiability, degeneracy, instability, cosmic variance and model discrepancy; multi-probe cosmological inference; BORG's Bayesian reconstruction of earlier density fields from galaxy observations; galaxy/stellar/planetary/geochemical archaeology; simulation-based inference, emulators and multifidelity methods; and posterior predictive/falsification diagnostics. It also records the DESI DR2 data-release sequence through July 2026 and the latest Lyman-alpha full-shape result as a concrete example of versioned evidence and evolving constraints.

The proposed architecture separates Observation Catalog, Physical Model Registry, Forward Simulator, Observation Operator, Inference Engine, Diagnostics/Falsification, Reconstruction Ensemble, Provenance Graph and Visualization. Every result must distinguish direct measurement, model-derived quantity, probabilistic inference, prior-dominated result, unidentifiable parameter and unknown.

**Important scientific limit:** the result is an ensemble/posterior conditional on observations, priors, physical models and instrument models—not a guaranteed exact reconstruction of every event, the unobservable universe, or the absolute origin of spacetime. BORG is an established methodological precedent for constrained initial-field reconstruction, not a complete reverse-engineering solution for the entire universe.

This is research/specification only. No inverse solver, Bayesian inference engine, cosmological solver, BORG implementation, SBI model, or observational data pipeline has been implemented or validated. Gate 0 remains open; constitutive-model provenance and integrated VVUQ still precede the first ISOVYRA inference prototype.


### Gate 0 research increment — constitutive models, physical parameter provenance, calibration domains, and uncertainty contracts (2026-12-13)

Added `docs/SEEDRIFT_CONSTITUTIVE_MODELS_PHYSICAL_PARAMETER_PROVENANCE_CALIBRATION_DOMAINS_AND_UNCERTAINTY_CONTRACTS_RESEARCH_2026-12-13.md`.

This defines a versioned provenance contract for every physical parameter, evaluated dataset, constitutive closure, calibration, validity domain, uncertainty model, and derived result. It separates exact-by-definition constants, measured quantities, evaluated reference data, inferred parameters, constitutive closures, numerical controls, and scenario assumptions. It requires domain checks, explicit correlated uncertainty, model-form discrepancy, calibration/validation separation, model-family ensembles, immutable run manifests, and fail-closed behavior for unsupported regimes.

Evidence examples span Planck cosmological parameter inference, NIST critically evaluated thermophysical data, the versioned ENDF/B-VIII.1 nuclear library, dense-matter EOS model dependence, and NASA's Planetary Data System. The document proposes a small immutable Rust registry contract and ten Gate 0 acceptance tests.

Research/specification only: no registry, constants database, solver, scientific data import, or Gate 0 closure is claimed. The next step is a narrow Rust provenance/validity prototype with tests, followed by integrated VVUQ acceptance criteria.

## 10. Gate 0 status correction — statistical-mechanics artifact and provenance prototype verified (2026-12-13)

A fresh inspection of `main` confirms that the previously reported missing statistical-mechanics document is present at:

`docs/SEEDRIFT_STATISTICAL_MECHANICS_NON_EQUILIBRIUM_THERMODYNAMICS_AND_MULTISCALE_PHYSICS_RESEARCH_2026-12-13.md`

It contains the statistical-ensemble, kinetic-to-continuum, Knudsen-regime, nonequilibrium entropy, fluctuation, constitutive-closure, representation-transition, and verification/validation synthesis. The earlier artifact-integrity warning in Section 8 is therefore superseded; it must not be used to justify recreating the document.

The planned narrow Rust provenance/validity prototype is also already present in `engine/crates/seedrift-core/src/provenance.rs`, exported from the core crate. The inspected implementation includes evidence classification and source references, uncertainty representations, covariance validation and first-order linear propagation, one- and multi-axis validity domains, and physical-parameter metadata. Do not create a duplicate registry or repeat this prototype as a new feature.

**Revised Gate 0 implementation priority:** integrate the existing provenance/validity contract with a versioned physical-model manifest and the cross-domain conservation/exchange contract. The next implementation must define how a solver pins model/evidence versions, declares governing equations and validity requirements, and records conservative transfers with units, frames, time intervals, provenance, uncertainty, and residuals. It must fail closed for unknown/out-of-domain inputs. Keep this a narrow, testable contract; do not create a universal solver or a laboratory UI.

This correction is based on source inspection only. No tests, benchmarks, or runtime validation were executed as part of this documentation update.


## 11. Gate 0 implementation increment — conservative physical exchange ledger (2026-12-13)

Added `engine/crates/seedrift-core/src/exchange.rs` and exported its public API from the core crate.

The initial contract provides:
- typed transfer quantities for mass (kg), energy (J), electric charge (C), species amount (mol), linear momentum (kg m/s), and angular momentum (kg m²/s);
- stable transfer and reservoir identifiers;
- source/destination accounting with positive incoming and negative outgoing net changes;
- model/version provenance and integer simulation-tick intervals;
- explicit coordinate-frame identity for vector transfers, with frame-mismatch rejection during vector audits;
- duplicate transfer-ID rejection to prevent replayed events from being recorded twice;
- validation for invalid identities, same-reservoir transfers, non-finite/negative scalar amounts, mismatched scalar/vector representations, invalid intervals, and non-finite accumulation;
- tests for internal cancellation, duplicate-event rejection, invalid metadata/amounts, frame-tagged momentum transfer, and species identity separation.

The ledger remains an in-memory accounting primitive, not a completed conservation framework. It does not derive physically correct transfer amounts; domain solvers remain responsible for that derivation. Do not claim global conservation merely because transfers can be recorded.

### 2026-12-14 correction — explicit boundary accounting

The initial implementation above has since been extended with explicit endpoint scope:
- `ReservoirScope::Internal` and `ReservoirScope::ExternalBoundary`;
- `ReservoirId::external_boundary` for a named external boundary reservoir;
- `net_change_for_scope` so internal and boundary exchange can be audited separately;
- tests for boundary flux, empty/duplicate reservoir selections, and scope-level accounting.

The Newtonian pair-force test also records the equal-and-opposite `F Δt` impulse as an internal momentum exchange. This is a focused accounting integration test, not general solver coupling.

Still absent: persistent event storage, transactional rollback/checkpoint semantics, transfer uncertainty/covariance, reservoir inventories, and automated global mass/energy/charge/elemental acceptance. The ledger does not by itself establish conservation for any physical model.

### Validation state — 2026-12-14

The latest Rust Core run on `5f381e75557014bdc3a287c9b9f65a829453cadc` (`49170301048`) passed formatting, workspace tests, Clippy with warnings denied, scientific CLI smoke tests, release CLI build, NIST benchmark execution, NUBASE2026 source audit, AME2026 reaction-table audit, covariance archive audit, and the rounded covariance matrix PSD check. The workflow intentionally failed at its final NIST acceptance gate: the `ρ*=0.900` pressure comparison remains outside the `0.20` screening tolerance (previously measured residual `-0.2823`). No tolerance was widened. The covariance archive check passed with numerical tolerance; it does not reconstruct the pre-rounding fitted covariance.

Rendered Visual Review and Build/Release completed successfully for the current main line. The exchange ledger remains an infrastructure prototype.

### Next Gate 0 work

1. Add uncertainty metadata appropriate to scalar and vector transfers; preserve correlation and source provenance.
2. Define transaction/checkpoint semantics so failed solver steps cannot leave partial transfers or consume event IDs irreversibly.
3. Introduce a versioned physical-model manifest that pins governing equations, assumptions, units, evidence, validity predicates, required invariants, and solver compatibility.
4. Integrate exchange accounting with solver steps using explicit commit/rollback boundaries, then validate closed-system and open-system balance independently.

Gate 0 remains open; no new universe-generation or measurement-laboratory stage is authorized by this increment.


## 12. First executable classical-gravity kernel (2026-12-13)

Added `engine/crates/seedrift-core/src/gravity.rs` and exported the Newtonian two-body API.

The kernel accepts two positive SI masses, frame-tagged SI positions, and a provenance-bearing physical parameter for Newton's gravitational constant. It returns both accelerations, the force on the first body, pair potential energy, and separation. It rejects frame mismatch, coincident points, non-positive masses, incorrect G identity/unit metadata, and non-finite results.

Analytic tests cover the inverse-square force and potential, acceleration, equal-and-opposite force under argument reversal, frame safety, coincident-body rejection, invalid metadata and overflow. The CODATA 2022 G value and uncertainty are represented in the test fixture as measured parameter metadata. The current calculation uses its nominal value; uncertainty is not yet propagated.

Research/validation record:
`docs/ISOVYRA_NEWTONIAN_POINT_MASS_GRAVITY_IMPLEMENTATION_AND_VALIDATION_2026-12-13.md`

**Critical boundary:** this is a local Newtonian point-mass interaction kernel, not an orbital integrator, N-body solver, relativistic gravity implementation, or cosmological gravity solver. Its caller must establish weak-field and non-relativistic applicability. Gate 0 remains open. The Rust Core workflow for the export/format correction commit `c51bc0d53e8e5ce7db833cc3bd9214620953ba74` is running; no test-pass claim is made in this note.


## 13. Fixed-step Newtonian two-body velocity-Verlet propagator (2026-12-13)

Added engine/crates/seedrift-core/src/gravity_integrator.rs as a separate numerical layer consuming the Newtonian pair-force kernel. A frame-tagged Velocity3d quantity now complements frame-tagged SI positions. The immutable two-body state requires positive masses and one shared frame for both positions and velocities.

velocity_verlet_two_body_step implements the kick-drift-kick velocity-Verlet update with force evaluations at both endpoints. It accepts a positive timestep in seconds and a provenance-bearing G. Successful results include initial/final kinetic, potential, and total mechanical energy, linear momentum, centre-of-mass angular momentum, separation, and the new state/time. A failed step does not mutate its borrowed input state.

The verification suite adds an analytic circular binary benchmark with three timestep resolutions (64, 128, and 256 steps per orbit), three-orbit invariant-drift measurements, one-orbit closure refinement, frame mismatch rejection, invalid timestep rejection, and endpoint singularity rejection. The test emits measured energy, angular-momentum, linear-momentum, and closure errors; no measured CI result is claimed until the new workflow completes.

**Limits:** this is fixed-step Newtonian propagation in a caller-selected inertial Cartesian frame. The coordinate-frame ID only enforces identity consistency; it does not prove inertiality. No adaptive timestep controller, continuous collision detection, close-encounter regularization, N-body solver, post-Newtonian correction, or cosmological gravity method is included.

### Validation status — run 49126471362

The corrected pre-integrator commit edb2687404c7404ae031c6db9ee6fdde1408a367 passed formatting, workspace tests, Clippy with warnings denied, CLI smoke tests, release CLI build, Linux game export, GitHub release publication, and rendered visual review. The NIST Lennard-Jones release benchmark **failed** at reduced density \(0.900\): pressure \(2.2617\) versus reference \(2.544\), a deviation larger than the configured \(0.20\) screening tolerance. NUBASE2026, AME2026 reaction-table, and AME2026 covariance audits passed. The NIST discrepancy is a separate seedrift-particles matter-model issue and remains open; it must not be attributed to the gravity kernel.

The new integrator remains pending CI validation. Gate 0 and the gravity dependency remain open.


## 14. Classical osculating Keplerian elements and long-horizon Verlet checks (2026-12-14)

Added engine/crates/seedrift-core/src/orbital_elements.rs, exported as osculating_orbital_elements. It derives the nominal Newtonian gravitational parameter, specific orbital energy, semi-major axis, eccentricity vector and magnitude, specific angular momentum, inclination, ascending-node longitude, periapsis argument, true anomaly, semi-latus rectum, periapsis and apoapsis distances, and elliptic period from an instantaneous immutable two-body state.

Elliptic, parabolic, and hyperbolic conics are distinguished by specific orbital energy with an explicitly bounded floating-point parabolic tolerance. Semi-major axis is absent for parabolic motion; apoapsis and orbital period are absent for non-elliptic conics. Undefined orientation angles in circular/equatorial degeneracies are represented as absent option values. A radial state with zero angular momentum is rejected. The routine reuses the existing force kernel's mass, G metadata, frame, and separation validation; the nominal G value is used without uncertainty propagation.

Analytic tests construct inclined eccentric conics at periapsis using the closed-form speed and centre-of-mass mass weighting. They check elliptic element recovery, circular/equatorial degeneracy, hyperbolic/parabolic classification, radial degeneracy, and invalid G metadata.

The velocity-Verlet test suite is also extended with a forward/reverse trajectory check and a 100-orbit invariant-drift measurement at 128 fixed steps per orbit. The thresholds are declared in code and are not tuned from CI results.

### Validation status from run 49128698160

On commit 86b268a2d6ca589b962acf378081f7dd73408ccc, the workflow passed formatting, all 171 workspace tests, Clippy with warnings denied, scientific CLI smoke tests, release CLI build, and artifact staging. The three-seed NIST Lennard-Jones benchmark still failed at reduced density 0.900: pressure 2.2617 versus 2.544, while temperature and potential energy passed their screens. The later official NUBASE2026, AME2026 reaction-table, and covariance audits all passed. The final workflow gate failed because the unchanged NIST pressure criterion was not met. The separate Linux export/release, rendered visual review, and Pages deployment all succeeded. This particle-fluid discrepancy does not invalidate the gravity-specific fast tests but remains an open scientific validation issue.

The new osculating-element, time-reversal, and 100-orbit tests remain pending CI validation on this commit. Gate 0, the gravity dependency, and universe-generation authorization remain open.


### Update 2026-12-14 — constant-rate decay-network propagation

The constant-rate expected-population decay network now has a uniformization propagator in `engine/crates/seedrift-core/src/decay_integrator.rs`. It evaluates the matrix exponential through a non-negative transition operator and a truncated Poisson series, subdividing intervals to keep each uniformization parameter at or below one. A geometric tail bound controls each local truncation; the reported global 1-norm bound accounts for amplification over subsequent substeps. The implementation preserves the generator's explicit untracked sinks and does not assume tracked nuclear population is conserved when branches create multiple tracked products.

A deterministic one-parent/one-daughter comparison checks the analytic exponential solution against the reported truncation bound. Rust Core run `49282373177` has passed formatting, workspace tests, Clippy with warnings denied, CLI smoke tests, release CLI build, and Linux artifact staging; artifact upload has passed; the independent long NIST benchmark is still running, and the downstream nuclear-data/covariance audits remain pending. The implementation remains limited to constant-rate expected populations. Time-varying decay rates, stochastic event sampling, reaction-network kinetics, transport, uncertainty propagation, and coupling to solver transactions/conservation ledgers remain unfinished. Do not mark the full radioactive-decay system complete.


### Validation update 2026-12-14 — constant-rate decay propagator

Rust Core workflow `49282373177` completed. The decay-propagator implementation passed formatting, the full workspace test suite (227 passed, zero failed; one pre-existing ignored test), Clippy with warnings denied, scientific CLI smoke checks, release CLI build, and Linux artifact upload. The one-parent/one-daughter analytic comparison passed against the reported Poisson-series truncation bound.

The same workflow completed the official NUBASE2026 whole-file audit using the AMDC mirror after the Argonne endpoint returned HTTP 403, plus the AME2026 reaction-table audits, covariance archive inspection, and rounded covariance-spectrum audit. The spectrum result was `PASS_WITH_NUMERICAL_TOLERANCE`; it is not a claim about the unrounded fitted covariance.

The overall Rust Core workflow correctly ended **failed** at the independent Lennard–Jones/NIST pressure acceptance gate. The decay propagator's fast validation chain passed; the high-density pressure discrepancy remains open and its acceptance threshold is unchanged. The decay implementation remains limited to constant-rate expected populations. Stochastic event sampling, uncertainty propagation, time-varying rates, transport, reaction kinetics, and integration with solver transactions/conservation ledgers remain unfinished. Gate 0 remains open.


### Implementation update 2026-12-14 — NUBASE half-life conversion

Added `NubaseHalfLife::decay_constant` and the public `NubaseDecayConstant` value type. Explicit stable entries map to zero; finite half-lives use \(\lambda=\ln 2/t_{1/2}\), with a first-order transformation of any reported absolute uncertainty magnitude. Estimated and approximate qualifiers are retained. Unparsed or limit-valued half-lives do not produce a numeric rate. The uncertainty is not assigned a Gaussian interpretation or confidence level.

This connects the evaluated NUBASE parser to the constant-rate decay-network input convention, but does not yet propagate half-life uncertainty through the network or attach provenance to each node rate. Rust Core workflow `49284604483` is pending; validation is not yet claimed. The new conversion must pass before it is used as a validated data path.


### Universe-generation foundation update 2026-12-14 — FLRW constraint primitive

Added a provenance-aware instantaneous FLRW Friedmann-constraint evaluator in `engine/crates/seedrift-core/src/cosmology_background.rs`. It accepts explicitly unit-tagged energy density, spatial curvature, cosmological constant, G, and c; computes the density, curvature, and cosmological-constant contributions; and reports the signed-Hubble constraint residual. The curvature convention is pinned as `-K c^2 / a^2`, with K in m^-2 and dimensionless scale factor. This is an algebraic consistency primitive, not an FLRW time integrator or cosmological generator.

The implementation deliberately does not yet model separate matter/radiation/neutrino components, equation-of-state evolution, parameter posterior covariance, redshift-time mapping, perturbations, transfer functions, primordial random fields, N-body gravity, or baryonic hydrodynamics. The observational posterior and exact data combination must be pinned before selecting a baseline cosmology. No generated universe is claimed. Implementation note: `docs/ISOVYRA_FLRW_BACKGROUND_CONSTRAINT_IMPLEMENTATION_2026-12-14.md`.


### Universe-generation foundation update 2026-12-15 — deterministic Zel'dovich initial conditions

Added `engine/crates/seedrift-core/src/cosmological_initial_conditions.rs`, a manifest-bound first-order Lagrangian reference generator. It creates a periodic particle lattice, applies explicitly supplied dimensionless Fourier-mode amplitudes, derives comoving displacements and peculiar velocities from the manifest's starting scale factor and Hubble rate, wraps positions periodically, and preserves particle mass exactly. Density-mode phases and optional particle-load jitter use distinct versioned SplitMix64 stream domains (`DensityModes` and `ParticleLoad`). The module is exported through `seedrift-core`.

The implementation has a deliberately narrow scientific contract. It requires a `Zel'dovich` manifest, rejects empty/zero modes and invalid inputs, and refuses a `SecondOrderLagrangian` manifest rather than presenting 2LPT as implemented. It does not yet derive a transfer function, normalize a Gaussian random field to a measured power spectrum, model multiple fluids, solve the displacement field from a density grid, generate nested zoom initial conditions, or validate power spectra and halo statistics against an external code. The dated implementation note records the equations, references, tests, and limitations: `docs/ISOVYRA_ZELDOVICH_INITIAL_CONDITIONS_IMPLEMENTATION_AND_REFERENCES_2026-12-15.md`.

Validation of this slice passed 248 `seedrift-core` tests, 17 `seedrift-particles` tests, the integration tests, formatting, Clippy with warnings denied, and `git diff --check`. The test suite covers exact replay, seed sensitivity, periodic bounds, finite phase-space values, mass conservation, method rejection, and invalid-mode rejection. The repository website landing page links to the implementation note; the research-index builder will copy and classify the dated document into the website research library. This is a deterministic synthetic initial-condition reference, not a scientifically validated universe realization. The next cosmology gates are a declared power-spectrum/transfer-function input contract, Fourier-space density/displacement diagnostics, resolution convergence, and later 2LPT.

### Universe-generation foundation update 2026-12-15 — linear power-spectrum input contract

Added `engine/crates/seedrift-core/src/cosmological_spectrum.rs`, exporting `LinearPowerSpectrumSpec` with source revision, pivot wavenumber, dimensionless amplitude, scalar spectral index, closed domain checks, a bounded power-law reference evaluator, and canonical serialization. This is the provenance-bearing input boundary needed before a primordial spectrum or transfer-function result can feed the initial-condition generator.

The contract intentionally does not implement CLASS/CAMB, a transfer function, Gaussian random-field realization, FFT, multi-fluid evolution, gauge conversion, or power-spectrum validation. The dated roadmap `docs/ISOVYRA_LINEAR_POWER_SPECTRUM_CONTRACT_AND_FOURIER_ROADMAP_2026-12-15.md` records the equations, references, normalization boundary, Fourier validation ladder, and remaining scientific gaps. The website landing page links this roadmap alongside the Zel'dovich implementation note. The next implementation should add periodic Fourier-mode enumeration and diagnostics with explicit Hermitian symmetry, zero-mean and mass checks, Nyquist/domain rejection, resolution studies, and only then connect sampled spectrum modes to displacements.

### Universe-generation foundation update 2026-12-15 — periodic Fourier-mode validation

Added `engine/crates/seedrift-core/src/cosmological_fourier.rs`, exporting `PeriodicFourierField` and `FourierCoefficient`. The contract validates a real periodic density-contrast mode set with signed integer modes, canonical negative-Nyquist handling, duplicate rejection, zero mean density contrast, Hermitian conjugate pairing, real self-conjugate modes, finite coefficients, and canonical serialization. It validates Fourier inputs but deliberately does not implement an FFT, inverse FFT, transfer function, power-spectrum estimator, deconvolution, or displacement solve.

The implementation note `docs/ISOVYRA_PERIODIC_FOURIER_MODE_VALIDATION_AND_DIAGNOSTICS_2026-12-15.md` records the numerical rationale, references, explicit limitations, and next acceptance gates. The website cosmology laboratory links the note. The next implementation should generate deterministic complex modes from the declared spectrum, measure the discrete power spectrum, and run finite-box, aliasing, Nyquist, and resolution-convergence checks before connecting modes to particle displacements.

### Universe-generation foundation update 2026-12-15 — deterministic 3D reference Fourier realization

Extended `LinearPowerSpectrumSpec` with `realize_reference_modes`, which enumerates the full three-dimensional periodic mode lattice, converts integer modes to physical wavenumbers, filters against the declared domain, draws deterministic Gaussian complex amplitudes, and inserts Hermitian partners. Self-conjugate Nyquist modes are constrained to real coefficients, and the result is validated by `PeriodicFourierField`. The test suite confirms deterministic replay and nontrivial variation along all three spatial axes.

This is explicitly a reference realization with a simple dimensionless-power variance convention. It is not a precision finite-volume normalization, transfer-function realization, FFT implementation, or scientifically validated matter field. The next gate is a discrete power-spectrum estimator with finite-box, aliasing, window, and resolution-convergence diagnostics.

### Universe-generation foundation update 2026-12-15 — discrete 3D coefficient-power diagnostic

Added `PeriodicFourierField::estimate_isotropic_power`, which groups non-zero three-dimensional integer modes by the shell index `kx² + ky² + kz²` and reports deterministic shell wavenumber, mean coefficient power, and mode count. This makes the generated field measurable before physical Fourier normalization is selected.

The diagnostic deliberately does not claim a cosmological `P(k)`: it does not divide by box volume, apply FFT conventions, deconvolve mesh-assignment windows, correct aliasing, or include transfer-function physics. Finite-volume normalization, resolution convergence, and external-spectrum comparison remain the next gates.

### Universe-generation foundation update 2026-12-15 — explicit finite-box reference scaling

Added `DiscretePowerBin::reference_box_scaled_power`, which applies the declared comparison convention `V * <|delta_k|²>` with `V = L³`. This makes box-size scaling explicit instead of silently presenting raw coefficient power as a physical `P(k)`.

The helper is intentionally labeled reference-only. Fourier normalization, particle-mesh assignment windows, aliasing, transfer functions, and external cosmological validation remain unresolved. It supports controlled box-size experiments but does not make the generator Planck-matched or observationally calibrated.

### Universe-generation foundation update 2026-12-15 — overlapping-shell convergence report

Added `compare_overlapping_shells`, which compares two 3D shell-power reports by integer shell index and returns matched-shell count, mean relative difference, and maximum relative difference. This supports controlled resolution and box-size experiments without pretending that convergence alone validates cosmological normalization.

The report does not correct mesh-assignment windows, aliasing, transfer functions, or finite-volume conventions. It is an evidence-producing diagnostic, not a tuned acceptance threshold.

### Universe-generation foundation update 2026-12-15 — mode-keyed resolution replay

Changed deterministic reference Fourier realization streams from traversal-order consumption to canonical-mode-keyed streams. Identical integer modes therefore receive identical reference draws when represented in both lower- and higher-resolution 3D grids. A controlled odd-grid 3³-versus-7³ test confirms zero difference across their shared non-Nyquist shell reports.

This isolates one experimental variable for convergence studies; it does not establish physical convergence. Mesh windows, aliasing, finite-volume normalization, transfer functions, and external validation remain required.

### Universe-generation foundation update 2026-12-16 — explicit Nyquist comparison policy

Added `estimate_isotropic_power_with_nyquist`, allowing convergence reports to exclude modes touching an even grid's Nyquist surface. This avoids comparing a coarse-grid self-conjugate Nyquist mode with an ordinary conjugate pair on a finer grid. The default estimator still includes Nyquist modes; exclusion is an explicit comparison policy rather than a physical correction.

Production Fourier solves must still handle Nyquist modes explicitly. FFT normalization, assignment windows, aliasing, transfer functions, and external cosmological validation remain unfinished.

### Universe-generation foundation update 2026-12-16 — reference Fourier displacement solve

Added `PeriodicFourierField::solve_reference_displacement`, applying the first-order relation `Psi(k) = i k delta(k) / |k|²` to non-zero validated 3D modes. It returns typed three-component complex displacement modes, excludes the arbitrary mean displacement, and tests longitudinal structure plus Hermitian pairing.

This is a mode-by-mode reference solve, not an inverse FFT or a complete Zel'dovich initializer. Growth factors, physical units, transfer functions, particle interpolation, 2LPT, and external displacement validation remain unfinished.

## 2026-12-16 — Reference displacement application bridge

The periodic Fourier reference layer now includes `apply_reference_displacement_to_lattice`. This deterministic bridge evaluates typed complex displacement modes directly on an `N^3` periodic lattice, applies an explicit dimensionless amplitude, converts lattice coordinates into a declared physical box, and wraps positions with periodic remainder arithmetic. It rejects invalid cell counts, box geometry, amplitudes, and non-finite positions, and a regression test verifies deterministic replay, periodic bounds, and the expected particle count.

This remains a reference calculation rather than a production FFT/inverse-FFT initializer. The amplitude does not silently encode a scale factor, growth factor, transfer function, or physical cosmological normalization. The next scientific gate is to connect the bridge to explicit particle mass/count diagnostics and then define the transfer-function and finite-volume normalization boundary before claiming calibrated initial conditions.

## 2026-12-16 — Periodic lattice count and mass diagnostics

Added `diagnose_periodic_lattice_mass` beside the reference displacement bridge. It validates that all displaced particle coordinates remain in the half-open periodic box interval, counts particles, multiplies by an explicitly supplied particle mass, and reports the signed residual against an explicitly supplied expected total mass. This is a conservation ledger and boundary check, not an inferred cosmological normalization or a shell-crossing diagnostic.

## 2026-12-16 — Typed transfer-function input boundary

Added `TransferFunctionInputContract` with explicit source revision, species selection, normalization convention, output scale factor, and bounded wavenumber domain. Canonical bytes bind these choices into deterministic run identity, while domain checks fail closed outside the declared range.

This is an input boundary only. It does not evaluate CLASS/CAMB transfer functions, select a gauge, evolve multiple fluids, convert primordial curvature into matter contrast, or provide physical normalization. A future transfer backend must supply units, interpolation/error policy, cosmological parameter provenance, and independent validation before its output feeds displacement generation.

## 2026-12-16 — Bounded sampled transfer-function evaluator

Added `SampledTransferFunction`, which accepts at least two finite, strictly increasing `(k, T)` samples inside a previously declared transfer contract. It evaluates by linear interpolation in `ln(k)` and rejects all out-of-domain queries rather than extrapolating. This creates a deterministic adapter boundary for future CLASS/CAMB or imported-table integrations.

The evaluator does not smooth samples, estimate interpolation uncertainty, select a gauge, infer normalization, or validate the source physics. It is appropriate for controlled engine tests and contract integration, not yet for precision cosmological initialization.

## 2026-12-16 — Reference transfer-to-density amplitude adapter

Added `SampledTransferFunction::reference_density_amplitude_at`. For a table declared relative to primordial curvature, it combines the sampled transfer value with the square root of the declared primordial reference power; for a table declared relative to reference matter contrast, it returns the sampled amplitude unchanged. The normalization branch is explicit and tested.

This is a named reference convention, not a gauge transformation, growth-factor calculation, matter-power normalization, or validated cosmological initial-condition pipeline. Physical transfer evolution and calibrated density-mode construction remain future work.

## 2026-12-16 — Transfer-aware deterministic Fourier realization

Added `LinearPowerSpectrumSpec::realize_reference_modes_with_transfer`. It evaluates the bounded sampled transfer table at each 3D lattice wavenumber, converts the declared reference amplitude into coefficient variance, preserves mode-keyed Gaussian streams, handles self-conjugate Nyquist modes, and rebuilds Hermitian partners before validation.

This is the first generator path connecting transfer-table data to Fourier density coefficients. It remains a reference realization: finite-volume normalization, gauge conversion, species evolution, FFT synthesis, 2LPT, and external spectrum validation are still unfinished.

## 2026-12-16 — Direct periodic density-field reconstruction

Added `PeriodicFourierField::reconstruct_reference_density_lattice`, a deterministic direct inverse-series evaluation over the validated 3D periodic lattice with explicit `N^3` normalization. The regression test checks finite values, replay determinism, and zero mean.

This creates a reconstructed field state for later natural evolution; it does not force structure or life. It remains a reference sum rather than an FFT, particle-mesh assignment scheme, or calibrated physical density solver. The engine's intended long-term behavior remains rule-and-initial-condition driven: later stages must let chemistry, ecology, and evolution produce or fail to produce life rather than injecting an outcome.

## 2026-12-16 — Field-to-particle periodic load diagnostics

Added `diagnose_reference_density_particle_load`. It bins supplied periodic particle positions into the reconstructed field's cubic cells and reports particle count, occupied-cell count, occupancy range, mean occupancy, and density-field summary values. The diagnostic deliberately does not claim density matching: assignment kernels, displacement amplitude, and normalization must be declared before such a comparison is scientifically meaningful.
