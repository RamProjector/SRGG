# Godot 4.3 Engineering Architecture

**Status:** RESEARCH + PROPOSED technical guidance. Verify APIs against Godot 4.3; do not silently upgrade.

## 1. Existing protected contracts
- PlanetSampler is the shared deterministic source for terrain/biome signals.
- PlanetaryWorld owns wraparound and shared coordinate conversion.
- PlanetaryClipmap owns local playable terrain and stable inner collision.
- HUD globe markers use shared coordinate helpers.
- Visual scripts remain separate from gameplay bodies and scan targets.
- Scan targets use the dedicated scan layer and scan mask.
- Save/load values are normalized before typed GDScript assignment.
- Preserve spawn safety and fall recovery.
- Read AGENTS.md and docs/SEEDRIFT_MASTER_PLAN.md before any code edit.

## 2. Proposed ownership boundaries
| Responsibility | Proposed owner | Must not own |
|---|---|---|
| Planet fields | PlanetSampler | UI state or actor AI |
| Coordinates/wrap | PlanetaryWorld | Duplicate HUD projection |
| Local terrain/collision | PlanetaryClipmap | Species population truth |
| Biome profiles | BiomeAssetRegistry | Canonical taxonomy |
| Habitat suitability | Habitat/HabitatZones or future service | Rendering |
| Population director | Ecosystem/future service | Mesh construction |
| Individual behavior | Creature components/scripts | Global population accounting |
| Discovery | Scannable/ExpeditionController/ResearchLedger | Planet generation |
| Persistence | GameState/SaveManager | Visual animation |
| Presentation | HUD/visual/audio/VFX | Authoritative gameplay rules |

This is an ownership proposal, not a mandate to create every manager.

## 3. Data-driven definitions
Prefer read-only definitions for species, biome, habitat, resource, behavior, hazard, and discovery. Runtime instances hold mutable state. Do not store per-individual health/hunger in a shared Resource used by multiple actors. Include stable IDs and schema versions.

## 4. Scene tree and rendering
Godot nodes have per-node overhead and process callbacks. Evaluate MultiMesh for repeated simple visuals. MultiMesh reduces draw submission but uses group-level visibility bounds; split batches by spatial region. Keep interactive/collidable/scannable objects individually managed.

## 5. Navigation
Godot 4.3 documentation identifies costs in geometry parsing, baking, path queries, path search, and map synchronization. Avoid path resets every frame, synchronized mass queries, detailed visual meshes as nav source, unnecessary SceneTree parsing, and forced immediate map synchronization. Use simplified collision geometry where suitable.

## 6. Threading
The active SceneTree is not thread-safe. Worker threads may prepare pure data, but scene-tree mutation and unsafe resource operations must be marshalled to the main thread. Protect shared mutable containers and do not concurrently mutate shared Resources. Do not enable multithreaded rendering as a speculative fix.

## 7. Performance telemetry
Measure frame, physics, and navigation time; active nodes by category; physics bodies; navigation agents/regions; mesh/resource creation/deletion; cell generation latency; main-thread commit/upload time; and memory. Record median, p95, and worst-case under repeatable scenarios. Averages alone hide spikes.

## 8. Persistence
Never use transient NodePaths as entity identity. Use stable IDs. Validate save versions/types/defaults and test malformed/older saves. Preserve current save normalization protections.

## 9. Godot 4.3 references
- [Performance overview](https://docs.godotengine.org/en/4.3/tutorials/performance/index.html)
- [MultiMesh optimization](https://docs.godotengine.org/en/4.3/tutorials/performance/using_multimesh.html)
- [MultiMesh class](https://docs.godotengine.org/en/4.3/classes/class_multimesh.html)
- [Navigation performance](https://docs.godotengine.org/en/4.3/tutorials/navigation/navigation_optimizing_performance.html)
- [Navigation mesh usage](https://docs.godotengine.org/en/4.3/tutorials/navigation/navigation_using_navigationmeshes.html)
- [NavigationServer synchronization](https://docs.godotengine.org/en/4.3/tutorials/navigation/navigation_using_navigationservers.html)
- [Thread-safe APIs](https://docs.godotengine.org/en/4.3/tutorials/performance/thread_safe_apis.html)
- [CPU optimization](https://docs.godotengine.org/en/4.3/tutorials/performance/cpu_optimization.html)

## 10. Implementation gate
Before a new manager/optimization: measure the bottleneck, identify existing owner/data contract, propose smallest change, define regression tests, preserve invariants, and compare before/after under the same scenario.
