# World-Scale Data Model and Spatial Hierarchy

**Status:** Proposed architecture; must be reconciled with existing cube-sphere and wraparound implementation before coding.  
**Date:** 2026-11-12

## 1. Purpose

Seedrift needs persistent world identity without keeping the entire planet loaded as scene objects. The world model must support deterministic regeneration, local high-fidelity simulation, distant aggregate ecology, streaming, save/load, and seam-safe spatial queries.

This document does not authorize a second coordinate system. The existing PlanetSampler, PlanetaryWorld, and PlanetaryClipmap contracts remain authoritative until source inspection proves otherwise.

## 2. Spatial hierarchy

Proposed conceptual hierarchy:

| Level | Role | Typical data |
|---|---|---|
| Planet | Global seed, physical constants, generator version | Planet parameters, global progression |
| Region | Large streaming and ecology unit | Biome composition, climate regime, population summaries |
| Habitat cell | Stable simulation and save partition | Suitability, resources, population cohorts |
| Microhabitat patch | Local environmental variation | Moisture, temperature, substrate, microbial/resource pools |
| Individual | Unique organism or mission actor | Health, condition, goals, persistent identity |

A habitat cell is a logical simulation unit, not necessarily a terrain mesh tile or a Godot Node. Keep rendering tiles, collision chunks, navigation regions, and ecological cells independently sized where their workloads differ.

## 3. Stable identity

Do not use NodePath, current array index, load order, or world-space floating-point position as persistent identity.

A deterministic generated feature key should derive from:
- Planet seed.
- Generator/schema version.
- Canonical spatial cell identifier.
- Feature category.
- Stable feature index within that cell.

Use a stable hash or explicit tuple encoding with collision detection. Do not assume a short hash can never collide. Persist the full identity fields or enough information to validate a hash collision.

The exact cell identifier must map to the existing cube-sphere face/coordinate and wraparound rules. Seam neighbors need canonicalization so one physical location cannot receive two IDs because it was reached from different faces.

## 4. Deterministic random streams

Avoid one global random stream whose output depends on which region loads first or which worker finishes first.

Derive independent deterministic streams for:
- Terrain/biome generation.
- Flora placement.
- Fauna placement.
- Each organism's behavior or life-history variation.
- Environmental events.
- Loot/research sampling where applicable.

A region must regenerate the same base state regardless of load order, thread scheduling, or unrelated random calls elsewhere. Store the generator version and migration rules with saves.

## 5. Base state versus mutations

Separate:
1. **Static definitions:** species, biome, habitat, resource and behavior definitions.
2. **Generated base state:** reproducible from seed, generator version and stable spatial identity.
3. **Runtime transient state:** active movement, current target, animation, temporary sensory data.
4. **Persistent mutations:** harvested resources, discovered sites, unique deaths/births, altered structures, quest state, and other player-caused changes.
5. **Derived caches:** values that can be recalculated and should not be treated as canonical save truth.

Persist only data that cannot safely be regenerated or reconstructed. Use sparse deltas against generated base state rather than serializing every untouched object.

## 6. Promotion and demotion contract

When an aggregate population becomes a proxy or individual:
- Allocate deterministic stable identities where individual identity is needed.
- Choose spawn positions deterministically within valid habitat.
- Derive condition and life-stage values from the aggregate distribution.
- Subtract promoted members from aggregate counts exactly once.
- Prevent duplicate live representations for the same identity.

When individuals demote:
- Commit persistent changes and event outcomes.
- Return eligible state to the correct cohort/aggregate.
- Preserve unique or mission-critical actors as individual persistent records.
- Release temporary Node, physics, navigation, audio, and visual resources.
- Ensure re-entry does not duplicate births, deaths, resources, or discoveries.

Promotion/demotion must be a tested transaction, not a loose sequence of callbacks.

## 7. Conservation ledgers

For each habitat and population, track totals and flows:
- Population count by species and life stage.
- Births, deaths, immigration, emigration.
- Biomass or energy pools where modeled.
- Water and nutrient pools where modeled.
- Resource production, consumption, decay, and transfer.

A region transition must preserve totals except for explicitly modeled fluxes. Keep event IDs or transaction IDs to prevent replaying a birth/death event twice after save/load.

## 8. Streaming and asynchronous generation

Worker jobs should operate on immutable snapshots or owned buffers. Each job carries:
- Region/cell identity.
- Generation version.
- Request generation token.
- Cancellation state.
- Input snapshot version.

When a job completes, the main thread checks that the region is still requested and the result is not stale before committing. A player moving away must not allow an old result to overwrite a newer region state.

Do not perform unbounded catch-up simulation for a region unloaded for a long time. Use elapsed-time transitions or bounded aggregate steps with documented maximum work per load.

## 9. Save schema

Every persistent record should include:
- Schema version.
- Generator version where relevant.
- Stable entity/cell ID.
- Canonical units and typed values.
- Validation rules and defaults.
- Migration path for older versions.
- Integrity checks for impossible totals or duplicate IDs.

Treat malformed or out-of-range data as a recoverable load error, not a reason to crash or silently corrupt state.

## 10. Validation matrix

| Test | Required invariant |
|---|---|
| Same seed, same version, different load order | Same generated base state |
| Cube-sphere seam traversal | One canonical spatial identity |
| Promote then demote | No population or resource drift |
| Save/load during transition | No duplicated event or actor |
| Cancelled/stale generation job | Cannot commit over newer request |
| Generator version change | Explicit migration or regeneration policy |
| Long unloaded interval | Bounded load-time work and plausible aggregate result |
| Region unload/reload loop | No unbounded Node/resource accumulation |

## References

- Godot 4.3, [Thread-safe APIs](https://docs.godotengine.org/en/4.3/tutorials/performance/thread_safe_apis.html).
- Godot 4.3, [Using multiple threads](https://docs.godotengine.org/en/4.3/tutorials/performance/using_multiple_threads.html).
- Godot 4.3, [Optimization using Servers](https://docs.godotengine.org/en/4.3/tutorials/performance/using_servers.html).
- Seedrift, [World Simulation](12_WORLD_SIMULATION.md) and [Godot 4.3 Engineering Architecture](13_GODOT_ARCHITECTURE.md).

## Implementation gate

Before introducing a new spatial manager or save format, inspect and map the existing cube-sphere IDs, sampler, world wraparound, clipmap, save manager, and ecosystem director. Reuse current ownership where possible; do not create parallel authorities.


## Patent-informed hierarchy review

Doc [36](36_PATENT_LANDSCAPE_AND_ENGINEERING_INSPIRATION.md) adds a sparse ecological connectivity graph as a possible layer over the existing planetary spatial authority. This graph must not replace cube-sphere coordinates, PlanetSampler or PlanetaryClipmap. It should represent habitat/resource connectivity and migration links only. Patent disclosure WO2024028252A1 provides a digital-twin plus virtual-population design lead; peer-reviewed spatial ecology literature is the scientific basis for evaluating whether spatially explicit modeling is warranted. Preserve individual/cohort/aggregate state transitions and conservation checks.


## Modder-derived spatial ownership and representation tiers

Doc [37](37_MODDER_ENGINEERING_FIELD_NOTES.md) adds a concrete region-ownership proposal inspired by Folia: each region owns mutable local state, while cross-region movement uses deterministic transfer records rather than unsynchronized mutation. This is a candidate concurrency contract, not an existing Seedrift implementation. The same document proposes active-individual, regional-cohort and far-field aggregate tiers. These must preserve population, biomass and modeled energy within declared tolerances, and must not replace the existing planetary coordinate authority.


## Existing runtime mapping gate

Doc [38](38_RUNTIME_CODEBASE_MAPPING_AND_MODDER_TECHNIQUE_FIT.md) records the source-level roles of PlanetSampler, PlanetaryWorld, PlanetaryClipmap, CubeSphereTerrain and PlanetTerrainStreamer. Keep the current coordinate authority; do not add a parallel region or terrain identity scheme until the dormant/alternate paths and their ownership are reconciled. The ecosystem director's despawn distance must use the world's wrapped-distance contract before the director is activated.
