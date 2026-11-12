# Performance Risk Register and Architecture Decisions

**Status:** Proposed risk register based on Godot 4.3 guidance and Seedrift's documented goals. Validate each risk against source and benchmark evidence.  
**Date:** 2026-11-12

## 1. Highest-risk patterns

| Risk | Why it scales poorly | Preferred mitigation | Verification |
|---|---|---|---|
| One Node per organism at planetary scale | Per-node memory, lifecycle and process propagation | Data records for proxies/aggregates; Nodes only for relevant actors | Node count vs. total population |
| One physics body per distant organism | Broadphase, collision and solver overhead | Physics only for nearby interactive actors | Active body count and physics time |
| All-pairs ecology/AI checks | N(N−1)/2 growth | Spatial partitioning and interaction-specific candidate filters | Candidate pair count vs. N |
| Global scans every frame | Repeated work even when state has not changed | Event-driven invalidation, dirty regions, scheduled updates | Scan time and frequency |
| Atom/cell objects for every biological unit | Astronomical entity counts and bookkeeping overhead | Concentration fields, cohorts, reduced-order physiology | State count and equation validation |
| Every plant as a unique mesh submission | CPU/driver submission overhead | Spatially partitioned MultiMesh for repeated visuals | Draw calls and culling behavior |
| One huge MultiMesh for the whole planet | Group-level visibility can keep off-screen instances rendered | Region-sized batches and explicit visibility bounds | Visible instance and GPU time |
| Unbounded dynamic/shadow lights | Shadow maps and lighting cost rise quickly | Emissive-first art direction, selective hero lights | GPU pass timing and shadow count |
| Excessive transparency | Overdraw and sorting costs | Opaque/cutout where possible; limit layered translucent effects | GPU timing and overdraw inspection |
| Per-frame navigation queries or map synchronization | Expensive pathfinding/sync work and stalls | Throttled requests, staggered updates, simplified nav geometry | Navigation profiler and queue |
| Creating threads/jobs every frame | Scheduling and synchronization overhead | Persistent workers/job batches and bounded queues | Queue depth and scheduling cost |
| Worker writes to SceneTree/resources | Race conditions and crashes | Immutable inputs, owned buffers, main-thread commit | Thread stress tests |
| Global random stream | Load order/thread timing changes generated outcomes | Seeded independent streams by stable identity | Determinism tests |
| Full catch-up for long-unloaded regions | Load-time spikes | Aggregate elapsed-time transitions and bounded catch-up | Region load p95/max |
| Saving all generated world objects | Huge saves and slow serialization | Deterministic regeneration plus sparse mutations | Save size and load time |
| Premature C++/engine fork | Build matrix, debugging and maintenance burden | Profile first; optional GDExtension only for proven kernels | Same-workload benchmark and correctness parity |

## 2. Engine-specific constraints

Godot 4.3 documentation supports several important decisions:
- Nodes have overhead; the performance guide notes that per-node costs can become relevant at thousands to tens of thousands depending on target hardware. This is not a universal hard cap.
- Server APIs can avoid some high-level SceneTree overhead, but server calls that synchronously request data may stall asynchronous server work.
- MultiMesh reduces draw submissions for repeated geometry, but culls as one object; split it by spatial region.
- The active SceneTree is not thread-safe. Server access has specific thread-safety requirements and must be verified for the project's settings.
- The built-in profiler is useful, but CPU profiling alone does not identify all GPU, driver, or OS bottlenecks.

## 3. Architecture decisions

### ADR-01 — Simulation truth is data, not scene nodes
Authoritative organism/population state lives in a simulation data model. Nodes are presentation/interaction objects for a bounded subset.

### ADR-02 — Tier simulation by causal relevance
Use individual, proxy, cohort, habitat, regional, and dormant representations. Promotion/demotion must conserve population and persistent mutations.

### ADR-03 — Separate simulation and presentation budgets
Graphics presets may change LOD, resolution, shadows, effects, and material complexity. They must not silently change authoritative ecological outcomes.

### ADR-04 — Use spatial partitioning before native optimization
Reduce candidate interactions algorithmically before moving loops into C++. Spatial partitioning does not guarantee linear work in pathological dense clusters; track candidate counts and worst-case hotspots.

### ADR-05 — Parallelize pure calculations, commit on the main thread
Workers operate on stable snapshots/owned data. The main thread validates job versions and applies SceneTree/presentation changes.

### ADR-06 — Native code is a measured escalation
C++ GDExtension is considered only after release-build profiling demonstrates a hot kernel that remains expensive after algorithmic and scheduling improvements. Keep a reference implementation for correctness comparison where feasible.

### ADR-07 — Preserve existing world-coordinate authority
PlanetSampler, PlanetaryWorld, PlanetaryClipmap, and current wraparound contracts must be inspected before adding new spatial systems. No parallel projection or identity authority.

### ADR-08 — Saves store persistent differences, not transient runtime machinery
Stable IDs and versioned schemas are required. Do not persist NodePaths, array indices, transient navigation state, or derived caches as canonical world truth.

## 4. Workload-specific failure modes

### CPU-bound
Symptoms: high main-thread/script/physics time, low GPU utilization, frame time increases with active actors.
Response: profile, reduce per-actor callbacks, batch data, stagger decisions, partition queries, and remove unnecessary work.

### GPU-bound
Symptoms: high GPU frame time, resolution-sensitive performance, expensive shadows/transparency/post effects.
Response: lower render scale, reduce overdraw/shadow passes, simplify shaders, improve LOD and spatial batching. Do not rewrite simulation code to solve a GPU bottleneck.

### Memory-bound
Symptoms: growing resident memory, allocation spikes, paging, long resource loads.
Response: bound caches/queues, reuse buffers, stream resources, unload unused scene resources, and keep saves sparse.

### Synchronization-bound
Symptoms: worker threads idle or blocked, main-thread stalls, server query stalls, frame spikes at region commits.
Response: reduce synchronous reads, batch commands, minimize shared mutable state, use bounded main-thread commit budgets.

## 5. Protected project invariants

Before any implementation change, inspect current source and preserve:
- PlanetSampler as shared deterministic terrain/biome signal source.
- PlanetaryWorld as shared coordinate/wraparound authority.
- PlanetaryClipmap local terrain and stable inner collision behavior.
- HUD globe markers using shared coordinate helpers.
- Separation between visual scripts and gameplay bodies/scan targets.
- Dedicated scan collision layer and mask.
- Save/load normalization before typed assignment.
- Spawn safety and fall recovery.
- Existing project renderer baseline unless a separate benchmark proves a renderer change is appropriate.

These are documented contracts and must be verified against the current branch before edits; this register does not prove every contract is currently healthy.

## 6. Prioritization formula

Use a transparent prioritization score:

**Priority = Impact × Likelihood × Exposure × Uncertainty**

Score each factor from 1–5, with uncertainty higher when no benchmark exists. This is a triage heuristic, not a statistical risk probability. Re-score after measurements. Fix correctness and data-loss risks before cosmetic performance wins.

## 7. Required telemetry

- Frame p50/p95/p99/max.
- CPU script, physics, navigation, streaming, and simulation tier timings.
- GPU time and rendering workload.
- Node/body/agent counts.
- Spatial candidate pair counts and maximum cell occupancy.
- Job queue depth, age, cancellation and stale-result counts.
- Resident/peak memory, allocations, save size and load time.
- Population/resource conservation error and determinism hashes.

## 8. References

- Godot 4.3, [CPU optimization](https://docs.godotengine.org/en/4.3/tutorials/performance/cpu_optimization.html).
- Godot 4.3, [General optimization tips](https://docs.godotengine.org/en/4.3/tutorials/performance/general_optimization.html).
- Godot 4.3, [Optimization using Servers](https://docs.godotengine.org/en/4.3/tutorials/performance/using_servers.html).
- Godot 4.3, [Optimization using MultiMeshes](https://docs.godotengine.org/en/4.3/tutorials/performance/using_multimesh.html).
- Godot 4.3, [Thread-safe APIs](https://docs.godotengine.org/en/4.3/tutorials/performance/thread_safe_apis.html).
- Godot 4.3, [Using multiple threads](https://docs.godotengine.org/en/4.3/tutorials/performance/using_multiple_threads.html).

## 9. Review rule

A risk is not resolved because it appears in a document. Mark it mitigated only after the implementation exists, a reproducible test exercises it, and the resulting evidence is attached to the relevant commit or benchmark report.


## Patent-landscape risks

The patent review in [36](36_PATENT_LANDSCAPE_AND_ENGINEERING_INSPIRATION.md) adds legal/provenance risk alongside technical risk. Patent abstracts are not scientific validation; claim scope and territorial status require official-register review. Do not copy patent code, figures or claim language. Keep an implementation provenance record, check relevant patent families and claims before commercial release, and seek qualified FTO advice if a credible overlap is found. Patent-inspired architecture is not considered mitigated or implemented until code, tests and benchmarks exist.


## Modder research additions

Doc [37](37_MODDER_ENGINEERING_FIELD_NOTES.md) adds risks that deserve explicit tracking: worker completion causing upload spikes, stale asynchronous results replacing newer region data, cache invalidation errors, object merging changing lighting/interaction behavior, cross-region races, and mod-inspired multithreading being incompatible with Godot scene/resource thread-affinity. Do not parallelize mutable ecosystem state until region ownership, transfer ordering, replay determinism and race tests are designed. Keep Compatibility renderer fallbacks mandatory.


## Codebase reconciliation findings

Doc [38](38_RUNTIME_CODEBASE_MAPPING_AND_MODDER_TECHNIQUE_FIT.md) maps the inspected main-scene and autoload wiring. It flags dormant ecosystem/weather scripts, the seam-distance mismatch in ecosystem despawning, the sampler's second-best-biome versus cyclic-color-neighbor mismatch, and documentation claims that need reconciliation against runtime wiring. Treat these as source-review findings pending focused tests; do not mark them fixed until a runtime change and audit prove it.
