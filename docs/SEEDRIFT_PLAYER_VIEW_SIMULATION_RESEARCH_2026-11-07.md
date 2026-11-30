# Seedrift Player-View Simulation Research

**Date:** 2026-11-07  
**Question:** How do large open-world games simulate the world around the player's viewpoint, and what can Seedrift learn from GTA 6?

## Direct answer

A large open-world game does not simulate the entire world at the same fidelity. It maintains a player-centered set of high-priority regions and degrades, proxies, pauses, or unloads work outside them. The active set is influenced by the player's position, camera/view, velocity, expected route, mission state, and teleport destinations.

The practical model is:

```text
persistent world facts
        ↓
priority and relevance evaluation
        ↓
near-player active bubble
        ↓
mid-distance proxy simulation
        ↓
far-distance aggregate state or unloaded cells
```

This is a real and documented family of techniques. The exact Rockstar implementation is proprietary, so claims about GTA VI's internal cell sizes, AI tick rates, memory layout, or engine algorithms should not be presented as confirmed.

## What is publicly confirmed or observable about GTA VI

Rockstar's official announcement confirms the game and its release information, but does not publish engine architecture or player-bubble internals. [1] Rockstar's official extended-look announcement confirms the public gameplay presentation but likewise does not document simulation implementation. [2]

Digital Foundry's analysis of the extended-look footage observes a target around a carefully paced 30 FPS presentation and a high density of crowds, vehicles, environmental detail, and apparent per-character agency. The analysis explicitly warns that curated footage does not prove the full extent of emergent behavior or how far persistence reaches away from the player. [3]

Bloomberg's reported making-of article provides useful production evidence rather than engine documentation. It describes Rockstar building individual patrons, drinks, music, lighting, and other layers for club scenes; it also describes NPC interactions that can produce unscripted-feeling chains such as arguments, robberies, police pursuit, vehicle changes, and discovering new activities. The article says the game required complicated traditional AI systems, not ChatGPT. [4]

Digital Foundry's GTA V analysis observes that the newer console version increased traffic and NPC density, added more wildlife, improved foliage response, and retained higher-detail objects farther into the distance. Those are externally observable results, not proof of a particular streaming algorithm. [5]

## What the evidence supports

### 1. The viewpoint is a priority source, not the only source

The player position is the primary streaming and simulation source, but a useful production system also considers:

- Camera frustum and view direction.
- Player speed and predicted movement direction.
- Current mission or objective.
- Nearby sound or combat events.
- Vehicles and NPCs approaching the active area.
- Fast-travel or teleport destination.
- Cutscene cameras and scripted staging areas.

This is why a simple spherical radius is not sufficient. A forward cone and a small behind-player grace radius usually make a streamed world feel more continuous without doubling active work.

### 2. The active bubble has multiple tiers

Seedrift should use at least these tiers:

- **Visible tier:** terrain LOD, visible flora, atmosphere, audio, shadows, and simplified distant actors.
- **Gameplay tier:** collision, scan targets, nearby fauna AI, resources, navigation, hazards, and mission objects.
- **Proxy tier:** low-frequency NPC/ecology state, traffic or migration goals, resource regeneration, and event timers.
- **Persistent tier:** stable cell facts, discovered landmarks, player edits, and aggregate population state.

Only the gameplay tier should consume the full physics and navigation budget. The visible tier can use MultiMesh and lower-detail meshes. The proxy tier should not create a full `CharacterBody3D` for every animal or pedestrian.

### 3. Actors need relevance, not just distance

A relevance score should combine distance with:

```text
score = distance_weight
      + view_weight
      + velocity_prediction
      + mission_weight
      + interaction_weight
      + sound_or_event_weight
      + persistence_weight
```

An actor directly in front of the player, a scan target, or a mission NPC should outrank a nearer but irrelevant decorative creature. Hysteresis prevents actors from constantly entering and leaving active state at a boundary.

### 4. Simulation frequency should degrade with relevance

A practical Seedrift schedule is:

```text
0–25 m:       full AI and physics at the gameplay tick
25–70 m:      proxy movement and decisions at 5–10 Hz
70–160 m:     aggregate state updates at 0.5–2 Hz
beyond:       event timers and persistent facts only
```

These distances are starting parameters for Seedrift, not claims about GTA VI. They must be tuned against the audit and target hardware. The important point is the tiering, not the exact numbers.

### 5. State must survive unloading

When an NPC or creature leaves the active bubble, do not simply destroy its meaning. Convert it to a compact record:

```text
stable_actor_id
species_or_role
cell_id
home_or_habitat_id
position_seed_or_route_id
state
health_or_condition
inventory_or_resource_state
last_update_time
```

On re-entry, reconstruct the actor from its stable ID and the elapsed proxy simulation. For ordinary wildlife, aggregate population state is sufficient. For named characters, mission actors, landmarks, and player-modified objects, use individual persistent records.

### 6. The camera changes what matters visually

Rendering and simulation are related but not identical. A player can see a distant landmark that needs a visual representation without needing its collision or AI. Conversely, a creature behind a wall may need gameplay state but not a high-detail render.

Seedrift should therefore maintain separate decisions for:

- Render residency.
- Collision residency.
- AI residency.
- Navigation residency.
- Audio residency.
- Persistence residency.

This avoids making every visible thing physically active.

## Translation into Seedrift systems

### View-Relevance Manager

Add a central manager responsible for:

- Tracking the player and active camera.
- Maintaining forward, rear, and radial streaming shapes.
- Accepting temporary sources for fast travel, missions, map previews, and cutscenes.
- Computing cell and actor priority.
- Applying activation/deactivation hysteresis.
- Publishing budget telemetry.

This manager should coordinate the terrain clipmap, environment field, fauna director, navigation regions, audio, and landmark registry. Individual systems should not independently decide whether a cell is loaded.

### Cell state machine

Use explicit states:

```text
UNREQUESTED
→ QUEUED
→ GENERATING_DATA
→ DATA_READY
→ VISUAL_RESIDENT
→ GAMEPLAY_RESIDENT
→ PROXY_ONLY
→ EVICTED
```

A fast-moving player should prefetch cells in the velocity direction. A teleport should temporarily add a high-priority streaming source, wait for the gameplay tier, then deactivate the old source.

### Fauna director

The fauna director should not spawn one species per biome everywhere. It should:

1. Read the biome ecology contract.
2. Query the active cell's habitat capacity.
3. Spawn only within a strict active-actor budget.
4. Promote proxy populations to individual actors near the player.
5. Demote or serialize individuals leaving the bubble.
6. Keep scan targets and mission creatures pinned when required.

The current Grazer and Lumen Moth can become the first individual tier. New variants should share behavior components and differ through data, not duplicate scripts.

### Environment and MultiMesh

Repeated flora, reeds, crystals, and distant rocks should be batched with MultiMesh. Interactive resources, scan targets, and landmarks remain separate nodes. This follows Godot's documented distinction between many individual MeshInstance3D nodes and GPU-instanced MultiMesh rendering. [6]

### Physics and navigation budgets

Godot's fixed physics loop should contain only collision-relevant work. Navigation changes should be queued and synchronized rather than forcing immediate full-map updates. Terrain collision, fauna bodies, and navigation regions must be activated only for the gameplay tier. [7] [8]

The current Seedrift audit's physics worst-case failure makes this priority concrete. The simulation bubble is not merely an optimization feature; it is necessary to keep the richer biome ecology from destabilizing the playable loop.

## Recommended Seedrift implementation order

1. Fix and instrument the existing physics worst-case spike.
2. Add a `ViewRelevanceManager` with camera, velocity, and temporary streaming sources.
3. Split current environment content into visual, gameplay, proxy, and persistent residency.
4. Add fauna proxy records and promote the existing Grazer/Moth near the player.
5. Add forward prefetch and hysteresis to terrain and ecology cells.
6. Convert repeated flora and small formations to MultiMesh where they are not interactive.
7. Add mission/scan pinning so important actors cannot unload unexpectedly.
8. Add telemetry for active nodes, collision bodies, navigation regions, actor counts, generation latency, and frame/physics budgets.
9. Add save/load tests for actors and resources crossing the active-bubble boundary.
10. Add a fast-travel test that loads the destination gameplay tier before moving the player.

## Evidence boundary

The player-bubble architecture is supported by the general open-world streaming and simulation evidence, including Epic's documented distance-based streaming cells and the observed density/LOD tradeoffs in GTA V and GTA VI analyses. Rockstar has not publicly released a complete GTA VI streaming or NPC-simulation design document. Therefore, this report treats GTA VI observations as evidence of goals and visible outcomes, not as proof of private implementation details.

## References

[1]: https://www.rockstargames.com/newswire/article/258aa538o412ok/grand-theft-auto-vi-is-now-coming-may-26-2026 "Rockstar Games GTA VI announcement"
[2]: https://www.rockstargames.com/newswire/article/9k2kaa1o3297k9/grand-theft-auto-vi-an-extended-look "Rockstar Games GTA VI extended look announcement"
[3]: https://www.digitalfoundry.net/features/gta-6-an-extended-look-analysis-perhaps-the-most-impressive-showcase-weve-ever-seen-in-real-time-rendering "Digital Foundry GTA VI extended-look analysis"
[4]: https://www.bloomberg.com/features/2026-grand-theft-auto-6-making-of/ "Bloomberg The Making of Grand Theft Auto VI"
[5]: https://www.digitalfoundry.net/articles/digitalfoundry-2014-grand-theft-auto-5-trailer-ps4-tech-analysis "Digital Foundry GTA V PS4 technical analysis"
[6]: https://docs.godotengine.org/en/stable/classes/class_multimesh.html "Godot MultiMesh documentation"
[7]: https://docs.godotengine.org/en/stable/tutorials/scripting/idle_and_physics_processing.html "Godot idle and physics processing"
[8]: https://docs.godotengine.org/en/stable/classes/class_navigationserver3d.html "Godot NavigationServer3D documentation"
[9]: https://dev.epicgames.com/documentation/en-us/unreal-engine/world-partition-in-unreal-engine "Unreal Engine World Partition documentation"


## Implementation addendum — 2026-12-01

The active branch now has bounded round-robin AI/visual scheduling, event-driven creature/resource spatial indexes, dormant-identity and region spatial indexes, and a finite player-following terrain collision clipmap. These are incremental building blocks, not a complete player-view residency system: creature physics/collision still run while distant AI and decorative updates are throttled; LOD remains visual-only; navigation and audio residency are not independently streamed. Do not disable distant CharacterBody3D actors wholesale without a state handoff for velocity, gravity/floor contact, collision participation, and safe reactivation.

Regional hydrology now records routed runoff at both ends of an accepted transfer: source-side `hydrology_routed_mm` and receiver-side `hydrology_routed_in_mm`. The regional metrics expose both totals separately. They are diagnostic transfer ledgers, not independent water inputs: summing source and receiver values together double-counts the same transferred water. The system remains coarse regional routing with bounded surface-water storage, not a continuous river network or hydrodynamic solver.

The next implementation gate remains a deliberate residency manager with separate visual, AI, physics/collision, navigation, and persistence policies, plus boundary-crossing save/reactivation coverage and representative hardware profiling. Existing scheduler budgets must remain bounded; a residency transition must not silently delete an actor when dormant persistence capacity is exhausted.


### Dormant population bucket maintenance — 2026-12-01

Dormant identity membership buckets now use dictionaries as sets keyed by stable entity ID instead of arrays. Insert, membership checks, and removal therefore avoid scanning and shifting a potentially large per-region/species array. Operations that need a deterministic bounded promotion/migration order materialize the keys and sort them before processing. This reduces mutation cost but does not eliminate the cost of sorting a bucket when a full ordered traversal is required; those traversals must remain bounded by their caller's work budget.


The data-structure choice follows Godot's documented container guidance: `Dictionary` is a key-value associative container implemented as a hash map, while `Array` is a sequential container. Dictionary key enumeration returns an array, so the implementation explicitly sorts copied keys at deterministic traversal boundaries rather than relying on insertion order. See the [Godot Dictionary reference](https://docs.godotengine.org/en/4.3/classes/class_dictionary.html) and [Godot data-structure performance guidance](https://docs.godotengine.org/en/stable/tutorials/best_practices/data_preferences.html). This is a source-level complexity improvement; it has not yet been measured in a running Seedrift workload.


### Regional water-stock and transfer observability — 2026-12-01

The regional simulation metrics now expose `hydrology_storage_total_mm`, the sum of current soil, surface, and groundwater stores across tracked regions, and `hydrology_net_routed_mm`, calculated as recorded receiver-side routed inflow minus source-side routed outflow. The latter is a boundary-transfer diagnostic for the currently tracked region set; transfers between two tracked regions should cancel in the aggregate, while transfers into newly created or otherwise tracked downstream regions change the net according to which regions are included. These metrics improve observability but do not constitute a proven water-balance residual: precipitation, evapotranspiration, exported runoff, initial stores, terrain-capacity changes, and regional-set changes still need a controlled accounting baseline before claiming conservation.


### Surface-water infiltration ledger correction — 2026-12-01

Regional hydrology now records infiltration from standing surface water separately as `hydrology_surface_infiltration_mm`. The existing `hydrology_infiltration_mm` total now includes both accepted precipitation infiltration and surface-water infiltration, reflecting all water transferred into the soil store through infiltration. The new component is initialized for new regions, restored with finite non-negative ledger sanitization, and aggregated in regional metrics. Older snapshots remain compatible because the new field defaults to zero. This corrects a telemetry omission; it does not by itself establish a complete conservation residual.


### Dormant aggregate promotion rollback — 2026-12-01

When promotion of an anonymous regional population proxy fails to spawn an active creature, the rollback now increments the population in the claim's original `region_key`. Previously the generic dormant-store path derived a region again from the fallback spawn position, which can differ from the source region when a nearby proxy is promoted near a region boundary. The reactivation query also prefers the proxy's stored region key and only derives one from position for legacy candidates without that field. Persistent-identity rollback continues to restore the saved individual record. This preserves regional population ownership across a failed promotion attempt.


### Live hydrology input sanitization — 2026-12-01

The live regional hydrology step now rejects non-finite or non-positive elapsed time and sanitizes precipitation rate, sunlight, temperature, biomass, soil porosity, slope proxy, and all three water stores before calculations. This protects cumulative flux ledgers and downstream region stores from malformed runtime values, not just malformed save snapshots. Elapsed time is not silently truncated by this guard; normal simulation time-debt and update-budget controls remain responsible for scheduling. No runtime validation or performance measurement is implied by this source change.


### Persistent dormant-identity rollback ownership — 2026-12-01

A failed reactivation spawn now returns a persistent dormant identity to the exact region recorded in its claimed record. `store_dormant_entity` accepts an optional validated region-key override for transactional rollback; ordinary despawn/storage calls continue deriving ownership from the actor's current position. This prevents a temporary fallback spawn position at a region boundary from silently moving the population count and identity bucket during rollback. Invalid explicit region overrides are rejected rather than trusted. This is a source-level correction; no runtime validation is implied.


### Restored fauna regional ownership — 2026-12-01

Fauna registration now prefers the region key carried by a supplied dormant/restoration record instead of deriving ownership from the temporary scene-construction position. When the registration path claims a dormant record itself, it adopts that claim's region key as well. This keeps the actor's regional metadata and genome accounting aligned with the persisted owner even when reactivation constructs the node at a nearby fallback coordinate before restoring its saved position. Ordinary new spawns without a restoration record continue deriving their region from their spawn position.
