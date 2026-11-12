# Seedrift Scientific, Ecological, Gameplay, and Technical Validation Matrix

**Status:** PROPOSED acceptance framework; this document does not report tests as passed.

## 1. Validation dimensions
| Dimension | Verifies | Evidence |
|---|---|---|
| Scientific plausibility | Claims fit stated assumptions | Cited research/review |
| Canon consistency | Fictional rules agree | Cross-document review |
| Ecological consistency | Resources/interactions/populations connect | Food-web/habitat checks |
| Gameplay clarity | Player can perceive cause/effect | Manual playtest |
| Technical correctness | Ownership/data contracts hold | Code review/tests |
| Performance | Runtime cost is bounded | Repeatable profiling |
| Persistence | State survives unload/reload/save | Round-trip tests |
| Determinism | Same seed/version/cell reproduces | Golden-seed tests |

## 2. Planet/climate
Explicit units and plausible ranges; coherent climate fields; explained drivers; lethal constraints respected; seam/pole behavior stable; water inputs/outputs not double-counted; deterministic generation.

## 3. Biome/habitat
Every biome has climate/substrate profile; species have viable envelopes; microhabitats support life stages; ecotones are coherent; connectivity/barriers affect movement; resources/refuges affect suitability; disturbance/recovery are testable.

## 4. Species
Anatomy supports locomotion/feeding; sensory range supports detection; energy acquisition covers maintenance under viable conditions; tolerance is life-stage aware; reproduction/dispersal defined; adaptations have trade-offs; behavior matches biology; scan/sample IDs match catalog.

## 5. Ecology
Consumers have viable resource pathways; primary energy base exists; decomposition/detrital pathways exist; population changes are bounded; interactions are contextual; promotion/demotion does not duplicate accounting; extinction/recolonization are intentional; player interventions have observable consequences.

## 6. Gameplay
Scan resolves intended target; sampling/inventory costs are accurate; research retains evidence/confidence; hazards warn and permit mitigation; ecology effects are communicated; restoration targets a limiting factor; progression persists; existing movement/camera/map/seam/collision contracts remain intact.

## 7. Technical
Definitions are not mutated as shared instance state; stable IDs survive reload; worker threads do not mutate SceneTree unsafely; paths are not reset every frame; MultiMesh batches are spatially bounded; physics/visual terrain ownership remains separate; saves migrate/normalize; active actors/bodies/navigation remain bounded.

## 8. Evidence record
Record date, commit SHA, Godot version/renderer, target profile, exact command/scenario, seed/route, expected/actual result, median/p95/max metrics, artifact/log, pass/fail, and unresolved issue.

## 9. No false-green rule
Never remove a failing assertion to pass; widen budgets without evidence; treat import as runtime proof; treat headless as visual proof; treat screenshots as AI/persistence proof; or report an unrun test as passed. Follow repository manual audit and visual-review instructions.
