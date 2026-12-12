# Seedrift Player-Centered World Residency, Multi-Fidelity Simulation and Actor Proxy Architecture

**Date:** 2026-12-02  
**Repository:** `RamProjector/SRGG`  
**Branch reviewed:** `feature/biome-ground-cover-instancing`  
**Engine:** Godot 4.3  
**Status:** Research, source audit and implementation specification. This document does not claim the proposed residency architecture is complete or validated on representative hardware.

## Executive decision

Seedrift should simulate a persistent world at multiple fidelities around a set of relevance sources, not keep every world object fully instantiated and not simply despawn everything outside a radius.

The authoritative model is a hierarchy:

1. **Persistent world facts** — planet seed and generation version, region state, ecological stocks, geological/hydrological state, player edits, discoveries and durable actor identity.
2. **Regional aggregate simulation** — populations, biomass, resource fluxes, weather/hydrology summaries, migration pressure, succession and causal event queues.
3. **Individual proxy simulation** — compact identity/state records for named or otherwise important organisms and objects, updated at a lower frequency without full scene nodes or collision bodies.
4. **Gameplay-active individuals** — fully instantiated actors with AI, collision, navigation, interaction, sensing and appropriate audio.
5. **Presentation-resident entities** — visible meshes, animation and audio that may be active independently of gameplay physics.

The player is the primary relevance source, not the only one. Camera direction, velocity, scan target, mission/event importance, sound stimuli, beacon/objective context, teleport destinations and world events can add temporary priority sources.

**Core invariant:** reducing simulation fidelity must not erase persistent meaning, silently violate conservation, change deterministic ordering, or make an actor re-enter with invalid position/velocity/collision state.

## 1. Source audit: what the current branch actually does

The following observations are source-level findings from the PR #97 head, not runtime benchmark claims.

### 1.1 Existing foundations

- `SeedriftCreatureSimulationManager` maintains an event-registered creature cache and processes a bounded number of actor rate updates per rendered frame.
- Creature update intervals are tiered by player distance; visual cadence has a separate interval hook.
- The manager uses wrapped world distance, a player fallback cadence, and hysteresis radii for proxy dormancy/wake transitions.
- Distant `CharacterBody3D` fauna have collision layers/masks set to zero, descendant collision shapes disabled, and a known visual node hidden. Their scheduled AI/physics callbacks are intentionally retained.
- Non-`CharacterBody3D` fauna have collision shapes disabled, visibility hidden and idle processing disabled.
- The regional simulation already stores population aggregates, dormant individual records, seed banks, fungal state, nutrients, detritus, water stocks, time debt and bounded scheduling state.
- Ecosystem code supports active creature registration, spatial indexing, dormant population records and promotion/reactivation paths.
- Dormant identity buckets use set-like dictionaries with deterministic sorting at ordered traversal boundaries.
- Regional restore and failed-promotion rollback have ownership/transaction safeguards documented in the existing player-view research and implementation-gap assessment.

### 1.2 Confirmed remaining limitations

- The current manager is a **distance-tier rate controller plus partial dormancy**, not a complete world residency manager.
- For `CharacterBody3D`, disabling collision participation and hiding visuals does not stop the actor's `_physics_process` callback. This is intentional in the current code and means it is inaccurate to describe those actors as fully physics-suspended.
- The actor's behavior code may still call `move_and_slide()`, perform AI decisions, query the ecosystem, update physiology, or schedule audio at its reduced interval. The exact cost depends on each species implementation.
- Current dormancy metadata stores live node references to collision shapes and visuals. It is transient runtime metadata, not a portable durable proxy representation.
- Render, AI, physics, collision, navigation, audio, sensing and persistence are not yet governed by one explicit residency contract.
- Region aggregates are simplified species/ecology models; not every individual can be losslessly replaced by an aggregate.
- Current finite cyclic X/Z world and local clipmap remain a bounded playable slice, not a fully streamed globe with planet-wide continuous simulation.
- The manager's bounded actor-rate update batch is not proof that every subsystem's work is bounded. Tree walks, spatial queries, promotion, save/load and aggregate traversal require their own budgets and telemetry.

### 1.3 Required terminology correction

Use these labels precisely:
- **Rate-throttled:** actor callback still runs but executes meaningful work less frequently.
- **Collision-dormant:** actor is excluded from collision participation but remains instantiated.
- **Presentation-dormant:** visuals/animation/audio presentation is suppressed.
- **Proxy-resident:** authoritative compact state exists without a full active scene actor.
- **Aggregate-resident:** only population/resource/region statistics and causal flows remain.
- **Unloaded:** no live actor or local cache remains; persistent facts are still retained elsewhere.

Do not call an actor "fully physics dormant" if its physics callback still runs.

## 2. Relevance sources and world bubble geometry

A single spherical radius is insufficient. Use a central relevance service that receives sources with stable IDs, priority, lifetime, shape, desired fidelity and optional gameplay reason.

Source classes:
- Player body and current camera.
- Predicted player trajectory based on velocity and bounded look-ahead.
- Current scan target, interaction candidate and active objective.
- Temporary destination for teleport/fast travel.
- Mission/scripted staging volume.
- High-priority environmental event (impact, eruption, collapse, fire, flood, predator encounter).
- Sound/acoustic stimulus with propagation/attenuation result.
- Beacon or player-built structure only when a gameplay rule explicitly grants local relevance.
- Remote observer or replay camera, if introduced later.

Use a union of shapes, not one giant radius:
- Near-player gameplay core: radial/ellipsoidal volume with a small grace region behind the player.
- Forward prefetch cone/sector: oriented by velocity/camera direction, bounded by prediction horizon.
- Interaction/scan envelope: target-specific region with priority boost.
- Event bubbles: temporary bounded spheres/volumes around consequential events.
- Destination bubble: short-lived prewarm region that is ready before control is transferred.

The relevance score should be a deterministic integer/fixed-point or explicitly quantized score when it affects authoritative scheduling:

`priority = base + distance + view + trajectory + interaction + mission + event + persistence`

The score selects fidelity and work order; it must not change the underlying world laws. Apply entry/exit hysteresis and minimum residency duration to avoid churn. Priority ties must use stable IDs.

## 3. Independent residency dimensions

A world object must not have one monolithic loaded/unloaded boolean. Track independent domains:

| Domain | High fidelity | Reduced fidelity | Dormant/absent representation |
|---|---|---|---|
| Simulation | Full behavior and physiology | Coarse state transition/event update | Regional aggregate or persistent record |
| AI | Full perception/planning | Cached intent/goal update | No individual AI; aggregate movement pressure |
| Physics | CharacterBody/RigidBody integration | Proxy kinematics or event-resolved movement | No body; stored transform/velocity/constraints |
| Collision | Full gameplay collision | Query proxy or simplified obstacle | No local collision object |
| Navigation | Local path queries/avoidance | Route corridor/waypoint graph | Habitat/region connectivity |
| Rendering | Full mesh/material/animation | LOD/impostor/instanced representation | Not rendered |
| Animation | Full skeleton/IK | Reduced pose cadence or baked state | No animation state beyond durable posture if needed |
| Audio | Spatial voice and propagation | Event-level acoustic source | No voice; persistent event only if consequential |
| Sensing | Full target interaction and sensor detail | Coarse observation proxy | No active sensor target; observation archive retained |
| Persistence | Dirty authoritative actor state | Periodic compact checkpoint | Durable record/aggregate |
| Networking | Full replicated actor if multiplayer exists | Snapshot/event proxy | Region aggregate or no client replica |

A distant animal can be visible but not collidable; an animal behind the player can remain gameplay-active because it is attacking; a named organism can be persistent without being instantiated. Each domain has its own budget and policy.

## 4. Actor state model and transitions

Suggested lifecycle:

`UNREGISTERED → QUEUED → PROXY_RESIDENT → GAMEPLAY_RESIDENT → PRESENTATION_RESIDENT`

The states are not a simple linear chain; presentation and gameplay are independent flags/domains. A practical state record includes:

- Stable actor ID, species/content ID, generation/schema version.
- Region/cell ownership and habitat/home reference.
- Canonical world position, orientation, velocity and movement mode.
- Physiology: health, energy, age, life stage, hydration/temperature stress and reproduction timers as applicable.
- Behavior state, target/goal, state timer, deterministic RNG state and last committed simulation tick.
- Inventory/resource ownership, wounds, learned traits and social relationships only when the species/system requires them.
- Current event/causal references and persistence revision.
- Last proxy update tick and accumulated bounded time debt.
- Provenance: whether state came from live actor checkpoint, regional promotion, migration or generation.

Do not persist scene-tree node references, object instance IDs, cached resource handles or transient callback state.

Transitions must be transactional:
1. Validate the source actor and destination representation.
2. Snapshot all authoritative state into a bounded record.
3. Confirm target proxy/aggregate capacity and ownership.
4. Commit the new representation.
5. Release obsolete local components only after commit.
6. On failure, retain or restore the source actor; do not decrement populations or lose identity.
7. Re-entry validates schema, world bounds, region ownership, finite values, collision space and elapsed time before creating an actor.

## 5. CharacterBody3D and physics-safe dormancy

The current code intentionally keeps CharacterBody3D callbacks while disabling collision participation. Do not simply call `set_physics_process(false)` as a blanket optimization.

Godot 4.3's CharacterBody3D movement is script-driven: grounded fauna commonly rely on `_physics_process`, velocity integration and `move_and_slide()`. CollisionObject3D process-disable modes can remove an object from physics, make a physics body static, or leave it active depending on configuration. A naive toggle can produce stale floor state, tunneling, gravity accumulation, teleporting, invalid velocity, stuck bodies or re-entry overlap.

Three safe implementation choices should be evaluated:

### A. Lightweight body retained

- Keep the CharacterBody3D and only remove expensive perception, navigation, animation and nonessential AI.
- Preserve low-cost fixed-step gravity/floor handling if grounded stability requires it.
- Use collision layers/masks and shape disabling only with explicit save/restore of original values.
- Do not call expensive `move_and_slide()` when there is no movement and no required floor/contact response.
- Add a strict per-frame budget and measure actual physics callback cost.
- Best for moderately distant, potentially interacting individuals.

### B. Deterministic proxy handoff

- Capture canonical transform, velocity, movement mode, behavior goal and relevant physics state.
- Remove the live body from physics only after the proxy record is committed.
- Advance proxy movement using bounded terrain/habitat constraints and event-driven encounters, not a full rigid-body solver.
- On wake, find a collision-safe placement, restore velocity with a bounded clamp, resolve ground contact, and only then restore gameplay collision.
- Best for ordinary fauna that do not need continuous body-to-body contact while distant.

### C. Aggregate conversion

- Convert ordinary unnamed population members into regional counts/trait distributions and resource flows.
- Preserve named, injured, player-modified, quest/scan-relevant or socially consequential individuals as persistent individual records.
- Use deterministic promotion with population/identity ownership rollback.
- Best for far-field ecology and very large populations.

The selection must be species- and context-aware. Burrowing, flying, swimming, climbing, attached/sessile and rigid-body organisms need different proxy constraints. No generic one-size-fits-all physics suspension.

## 6. Multi-fidelity simulation and time accounting

Use fixed simulation time and explicit accumulated time debt. A suggested initial schedule is:

| Relevance | Candidate update cadence | Representation |
|---|---:|---|
| Immediate interaction | Fixed physics tick / gameplay cadence | Full individual |
| Near | 10–30 Hz AI decision, fixed movement integration as needed | Full or lightweight body |
| Mid | 2–10 Hz | Simplified individual/proxy |
| Far | 0.1–2 Hz | Proxy and regional event updates |
| Very far | Event-driven / bounded coarse interval | Aggregate and persistent facts |

These are design starting ranges, not measured targets. Species physiology may advance with coarse elapsed time even when AI does not. Movement and collision cannot be integrated by blindly applying one large delta. Use bounded substeps or analytical/event-resolved approximations for each domain.

Time-debt policy:
- Preserve elapsed authoritative time; do not silently discard it to catch up.
- Bound work per frame and expose backlog.
- If the backlog exceeds a safe maximum, use validated analytical aggregation for eligible systems or pause world-time advancement with an explicit status.
- Never apply a huge one-frame movement step to a CharacterBody3D.
- Keep event ordering stable and define how simultaneous predation, reproduction, death, resource depletion and migration are resolved.
- Distinguish wall-clock time, simulation time, render time and actor-local accumulated time.

## 7. Regional aggregates and individual identity rules

Aggregates are not interchangeable with individuals. Define retention classes:

- **Class A — always individual:** player-linked, named, unique, scanned/collected with persistent record, quest-critical, injured by player, carries unique inventory, or has causal/social importance.
- **Class B — individual proxy:** ordinary fauna whose identity/traits matter for later re-entry, migration, reproduction, or local interactions.
- **Class C — anonymous population:** interchangeable members represented by count and trait/age/condition distributions.
- **Class D — ecological stock:** plants, microbes, seeds, fungal biomass, detritus, nutrients and other resource pools represented as regional state where individual identity has no gameplay value.

Aggregation must preserve, at minimum:
- population count by species and relevant life stage;
- biomass/energy and nutrient transfers;
- births, deaths, predation and migration fluxes;
- trait/genotype distributions where selection matters;
- seed/spore/egg/larval banks and dormant fractions;
- habitat capacity and resource limitations;
- uncertainty and model version.

Do not collapse genetic diversity to a single average genome. Store bounded histograms, representative cohorts, allele-frequency summaries or sparse identity records appropriate to the fidelity tier. Promotion must sample deterministically from the regional distribution and decrement the exact source cohort only after successful actor creation.

## 8. Ecological and physical event continuity

Distant events must remain causally connected:
- Predation transfers biomass/energy from prey to predator and eventually detritus/nutrients.
- Death, decomposition, scavenging and disease alter regional stocks.
- Reproduction consumes energy/resources and produces offspring or cohort growth.
- Migration transfers individuals/population counts between source and destination regions with paired ledgers.
- Plant growth, grazing, seed production, germination and mortality must reconcile.
- Water, sediment, nutrients, spores and organisms crossing region boundaries need source and receiver accounting.
- Fires, floods, eruptions, impacts and storms create bounded event queues whose downstream effects survive unloading.
- Acoustic/electromagnetic/sensor observations should be generated only when an observation operator is active or an explicitly modeled passive record is retained; don't simulate every detector everywhere by default.

For each conserved quantity, record stocks, internal transfers, external inputs/outputs and overflow. A metric that reports only totals is not a conservation proof; tests must close the budget for controlled scenarios.

## 9. Streaming and residency manager architecture

Recommended logical services (not a requirement to create one script per name):

- **RelevanceSourceRegistry:** source IDs, shape, priority, expiry, stable ordering.
- **WorldResidencyDirector:** selects target tiers across regions/actors.
- **RegionStreamingCoordinator:** request/cancel/prefetch/evict region data.
- **ActorResidencyController:** individual/proxy/aggregate transitions.
- **SimulationScheduler:** deterministic fixed-step queues and time debt.
- **PhysicsResidencyAdapter:** engine-safe body suspension/reactivation.
- **PresentationResidencyAdapter:** LOD, animation, visibility and audio policies.
- **PersistenceCoordinator:** durable actor/region checkpoints and atomic transitions.
- **BudgetGovernor:** CPU, memory, cache, queue, draw, collision and storage limits.
- **ResidencyTelemetry:** per-tier counts, transitions, work time, queue depth, debt and failures.

Avoid each subsystem inventing its own player-distance radius. Services should consume shared relevance results but retain domain-specific policies. Use typed contracts and stable IDs; keep engine Node references only in short-lived runtime maps.

## 10. Work scheduling and bounded complexity

Every queue and traversal needs an explicit limit:
- maximum actor residency decisions per frame;
- maximum region activation/deactivation jobs;
- maximum proxy promotions/demotions;
- maximum save bytes/records staged per frame;
- maximum physics queries and collision placements;
- maximum navigation rebuild work;
- maximum sensor observations/analysis jobs;
- maximum event propagation depth/records;
- maximum audio source checks and occlusion rays;
- maximum pending events and queue age.

Use round-robin or priority queues with stable tie-breaks and starvation protection. Coalesce redundant region requests. Cancellation must be safe and idempotent. Jobs read immutable snapshots; authoritative state commits occur at deterministic scheduler boundaries. Back-pressure must prevent queues from growing without bound.

## 11. Low-end hardware budgets and telemetry

Keep the current project envelope as a planning target: 4-core x86-64, 8 GB RAM, integrated GPU, 720p, adaptive 30–60 FPS. Do not assign the entire CPU budget to fauna.

Suggested budget accounting (initial planning only; measure before locking):
- Main-thread residency decision work: <=0.5–1.0 ms average, with bounded worst-case batches.
- Actor/proxy simulation: explicit slice budget, initially <=1–2 ms per simulation frame for the starter population.
- Physics/collision: preserve the existing <=8 ms total physics reference budget; fauna is only one contributor.
- Terrain work: retain the current separate <=2 ms average main-thread terrain target and investigate >4 ms spikes.
- Memory: every residency tier and queue has a hard capacity; actor proxy records must be materially smaller than a live scene actor.
- Persistence: incremental writes and bounded staging; avoid synchronous full-world serialization.
- Active population: enforce caps by species and total actor count; aggregate populations remain in regional records.

Telemetry must include:
- live actors by species and tier;
- CharacterBody3D count, active collision body/shape count;
- physics callback count/time by species;
- AI decision count/time;
- navigation query count/time;
- animation and audio voice counts;
- region/proxy/aggregate population counts;
- promotions/demotions and failure/rollback count;
- queue lengths, oldest job age, time debt and discarded debt;
- cache bytes, save bytes, resident resources and peak memory;
- residency transition churn and repeated wake/sleep count.

## 12. Failure modes and safeguards

- Player reference disappears: keep a bounded fallback cadence and avoid leaving actors permanently at near-player rates.
- Player teleports: prewarm destination; keep old bubble until destination gameplay residency is ready.
- Actor crosses a region seam: preserve canonical wrapped coordinates and source-region ownership through handoff.
- Dormant store is full: refuse demotion or retain a compact fallback; never silently delete the actor or population.
- Promotion fails: restore exact source record/cohort and all counts.
- Save interrupted: retain previous known-good generation and replay/rollback incomplete transition journal.
- Actor re-enters inside geometry: collision-safe placement before collision restoration.
- NaN/Inf or invalid position/velocity: reject transition and preserve recoverable source state.
- Long time debt: bounded catch-up/analytical model or explicit paused simulation; no unbounded single-frame work.
- Rapid boundary oscillation: hysteresis, minimum residency time and transition cooldown.
- Event queue overflow: coalesce only events whose causal meaning is provably equivalent; otherwise record a bounded overflow policy and diagnostics.
- Missing subsystem or invalid world reference: fail safely to a less ambitious fidelity tier.
- Scene reload: invalidate runtime node handles, retain stable IDs and rebuild indexes from durable records.

## 13. Validation plan

Required automated tests:
1. Actor promoted/demoted repeatedly without changing identity, health, energy, age, genotype or RNG state.
2. Failed promotion restores exact source region/cohort and population count.
3. Dormant-capacity exhaustion never deletes an actor or decrements a population.
4. Player crossing wrapped-world seam does not cause false far-distance demotion.
5. Hysteresis prevents transition oscillation at boundaries.
6. CharacterBody3D dormancy produces no unintended movement, tunneling, gravity debt or collision ghost on wake.
7. Collision layer/mask/shape original states restore exactly, including disabled shapes and missing optional Visual nodes.
8. A named/quest/scan/player-modified individual is never converted to anonymous aggregate.
9. Aggregate birth/death/predation/migration/resource ledgers close in controlled deterministic scenarios.
10. Time debt remains bounded and no large delta is passed to unsafe physics integration.
11. Job cancellation, scene reload and stale node removal do not leak residency registrations.
12. Save interruption and migration preserve the last known-good world.
13. Fixed seed and identical input sequence produce same-build deterministic replay.
14. Load stress verifies per-frame budgets, queue caps, memory caps and starvation behavior.
15. Visual residency changes do not alter collision, sensor results or authoritative ecology.

Hardware validation:
- Run packaged builds on representative low-end integrated-GPU hardware, not headless-only.
- Capture 30-minute idle, movement, high-population, weather, scan and save/load profiles.
- Report p50/p95/p99 frame, physics, script and scheduler times; peak RSS; queue backlog; transition counts; and save/load latency.
- Repeat at 720p and adaptive quality tiers, including thermal-throttled operation where available.

## 14. Implementation order

**P0 — correctness and observability**
- Add exact counters distinguishing rate-throttled, collision-dormant, proxy-resident and aggregate-resident actors.
- Add tests for current CharacterBody3D state capture/restore and callback cost.
- Audit each species' `_physics_process`, `set_simulation_interval`, movement and physiology semantics.
- Correct terminology in metrics and comments so retained physics callbacks are not described as full physics suspension.

**P1 — shared relevance and residency contracts**
- Define stable source/actor/region IDs and typed residency snapshots.
- Centralize relevance sources, hysteresis and deterministic priority ordering.
- Separate simulation, AI, physics, collision, navigation, presentation and persistence policy flags.

**P2 — safe proxy handoff**
- Implement a proxy record for one ordinary species first.
- Add transactional demotion/promotion, collision-safe re-entry and exact rollback.
- Preserve named/unique/modified actors as individual persistent records.

**P3 — regional aggregate continuity**
- Expand species/cohort distributions and migration/predation/reproduction/death ledgers.
- Validate elemental/energy/biomass transfers across regions.
- Keep aggregate model versions and uncertainty explicit.

**P4 — scalable world streaming**
- Add multiple relevance sources, forward prefetch, destination staging and event bubbles.
- Integrate terrain, props, hydrology, weather, sensors, navigation, audio and ecology through shared residency decisions.
- Keep the current bounded playable slice functional during migration.

**P5 — representative hardware tuning**
- Measure actual bottlenecks, tune tier thresholds and budgets, and publish verified support profiles.

## 15. Evidence and confidence

- **High confidence:** current code uses bounded rate scheduling, distance-based collision/presentation dormancy, regional aggregate state and dormant identity records; the source code directly demonstrates these behaviors.
- **High confidence:** CharacterBody3D callback execution is not disabled by the current dormancy path; the manager explicitly documents retained callbacks and does not call `set_physics_process(false)` in that path.
- **High confidence:** the current player-view research already recommends separate render/gameplay/proxy/persistent tiers and independent residency domains.
- **Medium confidence:** the proposed multi-source relevance model and staged proxy conversion are appropriate architecture for Seedrift's low-end open-world goal; exact thresholds need profiling.
- **Unverified:** performance gains, proxy fidelity, cross-species correctness, long-session stability and low-end hardware acceptance.
- **Not claimed:** a complete player-centered bubble, planet-scale streaming, fully suspended distant CharacterBody3D actors, or a validated performance win.

## 16. Related research and implementation documents

- `docs/SEEDRIFT_PLAYER_VIEW_SIMULATION_RESEARCH_2026-11-07.md`
- `docs/SEEDRIFT_IMPLEMENTATION_GAP_ASSESSMENT_2026-11-30.md`
- `docs/SEEDRIFT_MASTER_PLAN.md`
- `scripts/systems/creature_simulation_manager.gd`
- `scripts/systems/ecosystem.gd`
- `scripts/systems/region_simulation.gd`
- `scripts/creatures/grazer.gd`
- `scripts/creatures/predator.gd`
- `scripts/creatures/lumen_moth.gd`

Research and source-audit specification only. Implementation and validation must be tracked separately from this document.
