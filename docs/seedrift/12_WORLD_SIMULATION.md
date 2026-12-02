# World Simulation and Simulation Fidelity

**Status:** PROPOSED architecture specification informed by existing Seedrift research.

## 1. Core principle
Represent a rich persistent world without full-fidelity simulation everywhere. Keep world identity and persistent facts separate from loaded scene nodes and transient physics/visual state.

## 2. Data layers
- Static definitions: species, biome, habitat, resource, behavior configuration, world parameters.
- Generated base state: deterministic from seed, generator version, canonical spatial ID, feature class, and feature index.
- Runtime state: actor health, target, movement, animation, local weather visuals.
- Persistent mutation: discoveries, harvested resources, altered structures, population changes, story/progression flags.

Regenerate deterministic base content; persist changes and exceptions.

## 3. Spatial identity
Every cell/patch needs a stable ID from the canonical spherical hierarchy. Do not use transient NodePaths or array indices as permanent identity. New ecology cells must map to the current cube-sphere/cyclic-world architecture, not create a second projection model.

## 4. Fidelity tiers
| Tier | Representation | Use |
|---|---|---|
| Individual | Full actor, behavior, collision, interaction | Nearby/relevant organisms |
| Proxy | Compact actor/group state and goal | Mid-distance |
| Aggregate | Population/resource/habitat summary | Distant regions |
| Dormant/persistent | Stable facts and sparse mutations | Unloaded regions |

These are proposed tiers, not confirmed existing features.

## 5. Promotion/demotion contract
On promotion: derive stable IDs, choose deterministic suitable spawn locations, reconstruct condition and goals, avoid duplicate actors, preserve population accounting.
On demotion: convert relevant state to proxy/aggregate, persist unique mission actors, update totals exactly once, release node/physics/navigation/audio resources, prevent duplicate re-entry.

## 6. Scheduling
Separate physics, AI decisions, sensory sampling, navigation refresh, animation, VFX, population/ecology, climate/weather, and persistence schedules. Do not place all work in physics callbacks. Use event-driven changes and staggered groups; measure update rates on target hardware.

## 7. Determinism
Recommended key: planet seed + generator version + spatial cell ID + feature type + feature index. Avoid global RNG streams whose output depends on load order or thread timing. Save generator version for migration.

## 8. Persistence
Classify fields as regenerated, transient, persistent per actor, persistent per cell, global progression, or derived cache. Normalize and validate save values before assigning typed GDScript fields.

## 9. Failure handling
Define missing cell data, cancelled generation, actor removal during async work, invalid save record, generator mismatch, stale navigation, resource depletion while unloaded, and long unloaded time intervals.

## 10. Validation
Test deterministic regeneration, actor promotion/demotion round-trip, no duplication/population drift, save migration, seam continuity, cancellation, and bounded active actors/bodies/navigation regions.
