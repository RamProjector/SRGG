# Runtime Feasibility and Simulation Budgets

**Status:** Proposed workload model; all costs below are illustrative until measured in Seedrift release builds.  
**Engine baseline:** Godot 4.3  
**Date:** 2026-11-12

## 1. Executive conclusion

A large living world is feasible only if simulation fidelity and update frequency vary with relevance. It is not feasible to run every organism, cell, molecule, and environmental interaction as a continuously updated object.

The design target is a bounded interactive region surrounded by progressively cheaper proxy, aggregate, and persistent representations. Rendering and simulation budgets must be measured independently: a scene can be CPU-simulation-bound, main-thread-bound, GPU-bound, or limited by memory/streaming.

## 2. Frame-time arithmetic

| Target | Frame interval |
|---|---:|
| 30 FPS | 33.33 ms |
| 60 FPS | 16.67 ms |
| 90 FPS | 11.11 ms |
| 120 FPS | 8.33 ms |

These are total frame intervals, not budgets available to simulation alone. CPU and GPU work can overlap, but synchronization, submission, and frame pacing create dependencies. Never add CPU and GPU milliseconds as if they were always serial; measure the actual frame critical path.

### Proposed 60 FPS CPU-side planning envelope

This is a starting allocation for profiling, not a benchmark result or a promise that the current project meets it.

| CPU-side area | Initial target per frame |
|---|---:|
| Player/gameplay and input | 1.50 ms |
| Physics and collision coordination | 1.75 ms |
| Simulation scheduling and near-field AI | 1.25 ms |
| Streaming and main-thread commits | 0.75 ms |
| Rendering submission/scene orchestration | 1.50 ms |
| Audio, UI, and miscellaneous | 0.50 ms |
| Contingency/headroom | 2.75 ms |
| **Planned CPU-side total** | **10.00 ms** |

The remaining 6.67 ms in the 16.67 ms frame interval is not a guaranteed free CPU allowance. It is margin for OS scheduling, driver work, synchronization, spikes, and overlap with GPU execution. GPU frame time needs its own budget and measurement.

## 3. Simulation workload arithmetic

For a class of entities with:
- N = number of entities,
- f = updates per second per entity,
- c = measured CPU milliseconds per update,

the approximate CPU work per second is:

**W = N × f × c milliseconds per second.**

Example only: 50,000 entities × 10 updates/s × 0.05 ms/update = 25,000 ms of CPU work per second. That is 25 CPU-seconds of work for every wall-clock second, equivalent to saturating 25 logical CPU cores before accounting for scheduling, rendering, physics, or other systems. This hypothetical workload is not viable on a modest machine.

### Example tiered workload

| Tier | Count | Update rate | Assumed cost/update | CPU work per second |
|---|---:|---:|---:|---:|
| Full individuals | 20 | 10 Hz | 0.05 ms | 10 ms/s |
| Proxy groups | 300 | 1 Hz | 0.02 ms | 6 ms/s |
| Habitat patches | 2,000 | 0.1 Hz | 0.01 ms | 2 ms/s |
| **Total** | | | | **18 ms/s** |

18 ms/s is 1.8% of one CPU-second on average. It does not mean the work costs only 0.018 ms per rendered frame: scheduling, data movement, burstiness, synchronization, and actual costs are excluded. The assumed per-update costs are placeholders that must be replaced with measured values.

## 4. Why all-pairs interaction fails

A naive pairwise check among N entities performs N(N−1)/2 candidate pairs:

| N | Pair checks |
|---:|---:|
| 100 | 4,950 |
| 1,000 | 499,500 |
| 10,000 | 49,995,000 |
| 50,000 | 1,249,975,000 |

Use spatial partitioning (uniform grids, spatial hashes, region buckets, or an appropriate tree) to restrict candidate checks to nearby cells. Expected work can approach O(N + K), where K is the number of nearby candidate pairs actually examined, but dense clustering can still produce quadratic behavior. Choose cell size from interaction radius and benchmark real density distributions.

## 5. Simulation fidelity tiers

| Tier | Representation | Typical work |
|---|---|---|
| A — Interactive | Full actor, local perception, movement, collision, needs, animation | High-frequency, only near player or mission-critical |
| B — Local proxy | Compact individual state and coarse movement/goal | Lower-frequency decisions, limited sensory detail |
| C — Population cohort | Counts, age/condition distribution, reproduction/mortality rates | Scheduled aggregate transitions |
| D — Habitat patch | Resource pools, suitability, environmental fields | Infrequent field updates |
| E — Regional state | Summary statistics and long-term trends | Very low-frequency or event-triggered |
| F — Dormant/persistent | Generator identity plus sparse saved mutations | No continuous update while unloaded |

Do not make distance the only promotion rule. A distant organism can be promoted because it is quest-critical, visible, being tracked, or causally connected to a player action. Conversely, a nearby background organism may remain a proxy if it is occluded and irrelevant.

## 6. Scheduling and time slicing

Separate:
- Player physics and input.
- Nearby organism movement and collision.
- AI decision making.
- Perception/sensory sampling.
- Navigation requests and map synchronization.
- Animation and visual effects.
- Population/ecology transitions.
- Climate, water, and nutrient fields.
- Persistence and streaming.

Stagger low-priority updates across frames. Use fixed simulation steps for state transitions that require stable integration, and elapsed-time/event-based updates for slower processes. Clamp catch-up work after a hitch; do not let an unloaded region trigger an unbounded burst of historical ticks.

## 7. Data movement and memory

Measure memory per representation, not just entity count. A Node-backed actor includes object, script, resource references, transforms, signals, and potentially physics/navigation state. A compact record can store only the fields needed by that fidelity tier.

Avoid allocating temporary arrays/dictionaries every update. Prefer reusable buffers and packed arrays for homogeneous numeric data where profiling confirms a benefit. Keep presentation objects separate from authoritative simulation records.

## 8. Rendering is a separate budget

Repeated visual props may use MultiMesh, but Godot 4.3 documents an important tradeoff: a MultiMesh is culled as a group, not per individual instance. Partition batches spatially so one distant instance does not keep an enormous region visible. Keep unique, interactive, or individually culled objects separate.

Track:
- Visible draw calls and material changes.
- Visible triangles and overdraw.
- Shadow-casting lights and shadow map cost.
- Transparent surface coverage.
- Texture and mesh memory.
- GPU frame time at native and scaled resolutions.
- Instance batch bounds and visible instance count.

A simulation optimization cannot compensate for a GPU-bound frame, and a graphics preset should not silently reduce authoritative ecological simulation.

## 9. Measurement requirements

Record p50, p95, p99, and maximum frame time; simulation CPU time by tier; main-thread commit time; physics time; job queue depth; active nodes/bodies/agents; allocations; resident memory; save size; and streaming latency.

Benchmark debug and release builds separately. Warm up the scene, run repeated fixed-duration trials, record hardware/driver/OS/renderer/resolution, and compare identical seeds and workloads. Use Godot's profiler plus external CPU/GPU tools where needed. Godot's 4.3 guidance explicitly recommends measuring bottlenecks before optimizing and warns that CPU profiling alone may not expose GPU or OS/driver limitations.

## 10. Acceptance gates

Proposed initial 60 FPS gate on a declared target device:
- p95 frame time ≤16.67 ms over the specified benchmark window.
- p99 and maximum spikes reported; recurring >33.33 ms spikes require investigation.
- No unbounded growth in memory, nodes, physics bodies, job queues, or streaming backlog.
- Promotion/demotion conserves population counts and persistent state.
- Distant population growth does not cause a proportional increase in active SceneTree nodes.
- Results are reproducible from a recorded seed and simulation version.

These gates are not yet achieved or measured. Hardware-specific target classes and final thresholds belong in the hardware test plan.

## References

- Godot 4.3, [Performance overview](https://docs.godotengine.org/en/4.3/tutorials/performance/index.html).
- Godot 4.3, [CPU optimization and profiling](https://docs.godotengine.org/en/4.3/tutorials/performance/cpu_optimization.html).
- Godot 4.3, [General optimization tips](https://docs.godotengine.org/en/4.3/tutorials/performance/general_optimization.html).
- Godot 4.3, [Optimization using Servers](https://docs.godotengine.org/en/4.3/tutorials/performance/using_servers.html).
- Godot 4.3, [Optimization using MultiMeshes](https://docs.godotengine.org/en/4.3/tutorials/performance/using_multimesh.html).
- Godot 4.3, [MultiMesh class](https://docs.godotengine.org/en/4.3/classes/class_multimesh.html).


## Patent-landscape cross-check

The patent review in [36](36_PATENT_LANDSCAPE_AND_ENGINEERING_INSPIRATION.md) identifies rule-based terrain generation, dynamic per-object LOD and GPU particle-to-grid simulation as useful architecture leads. These disclosures are not performance evidence. For runtime budgeting, preserve the separation between authoritative simulation state and the cheaper visual representation; use individual, cohort and aggregate tiers where correctness permits. Any GPU MPM path is a bounded optional experiment, not the default world solver. See US8115765B2, US11941747B2 and US11966999B2 in doc 36.


## Modder implementation evidence cross-check

Doc [37](37_MODDER_ENGINEERING_FIELD_NOTES.md) studies Sodium's asynchronous chunk-build pipeline and frame-budgeted publication, OpenMW's paging/merge-cost heuristics, Distant Horizons' far-terrain representation reduction, Lithium's stable-fact caches, and Folia's region ownership. These are architecture patterns from different engines, not Godot performance results. For Seedrift, budget simulation updates, worker tasks and GPU/resource publication separately. A bounded worker queue is not sufficient if completed work creates a main-thread upload spike. See the prototype and instrumentation requirements in doc 37.


## Runtime source mapping cross-check

Doc [38](38_RUNTIME_CODEBASE_MAPPING_AND_MODDER_TECHNIQUE_FIT.md) maps the current Godot 4.3 source to the proposed workload model. It distinguishes the active player-following clipmap, HUD cube-sphere map, and currently unwired longitude/latitude streamer; it also records that the ecosystem and weather scripts are not wired by the inspected main scene/autoload configuration. Use those source facts before assigning simulation or streaming budgets. The clipmap's one-ring-per-frame replacement is frame-sliced synchronous work, not a measured millisecond budget or worker-thread build pipeline.
