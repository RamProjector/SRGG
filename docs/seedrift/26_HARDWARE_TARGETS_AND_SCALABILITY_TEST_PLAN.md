# Hardware Targets and Scalability Test Plan

**Status:** Proposed test protocol. No hardware minimum or performance target is verified by this document.  
**Date:** 2026-11-12

## 1. Objective

Establish reproducible evidence for whether Seedrift can deliver its visual and simulation goals on accessible hardware. Do not publish a minimum specification from engine documentation alone: Godot's minimum requirements describe engine compatibility, not this project's content, world scale, or target frame rate.

## 2. Hardware classes to test

Select actual representative machines and record exact CPU, GPU/iGPU, RAM, storage, OS, driver, display resolution, and power profile.

| Class | Representative target | Purpose |
|---|---|---|
| Entry | Older 4-core CPU, integrated graphics, 8 GB RAM | Establish lowest viable quality/performance |
| Mainstream | Modern 6-core CPU, entry/mid discrete GPU or strong iGPU, 16 GB RAM | Primary development target |
| High | 8+ core CPU and mid/high discrete GPU, 32 GB RAM | Determine scalability ceiling and visual headroom |

These are test categories, not finalized minimum/recommended specifications. Include Linux x86_64 systems and test Mesa Intel/AMD and supported NVIDIA driver paths where available. Test Wayland and X11 where practical.

## 3. Test build controls

For each run record:
- Git commit and content/asset revision.
- Godot exact version and export template.
- Renderer and graphics preset.
- OS/kernel, graphics driver, CPU/GPU model.
- Resolution, render scale, VSync, frame cap, window mode.
- Seed, region, active organism counts by fidelity tier.
- Test duration, warm-up duration, and background process conditions.

Run release exports for user-facing performance. Debug/editor runs are useful for diagnosis but are not comparable to release results.

## 4. Scalability ladder

Use a deterministic benchmark scene and increase one workload dimension at a time.

| Stage | Workload | Primary question |
|---|---|---|
| 0 | Empty scene and baseline world | What is engine/project overhead? |
| 1 | Terrain only, no fauna | Is terrain, clipmap, or material rendering the bottleneck? |
| 2 | Vegetation/props at increasing density | Are draw calls, overdraw, shadows, or instance visibility expensive? |
| 3 | 1 / 10 / 50 / 100 / 250 / 500 visible creature proxies | What is presentation and animation cost? |
| 4 | Same counts as data-only simulated organisms | What is simulation CPU/memory cost without Nodes? |
| 5 | Nearby full actors plus proxy populations | Does fidelity-tier scheduling scale? |
| 6 | Habitat fields and ecological interactions | What is field-update and neighbor-query cost? |
| 7 | Streaming, save/load, and region transitions | Are there stalls, leaks, or stale job commits? |
| 8 | Long ecosystem soak (at least 30 minutes initially) | Does memory, queue depth, population, or resource state drift? |

Counts are workload steps, not claims about current content or final design capacity. Extend the ladder after a baseline reveals the useful range.

## 5. Measurements

### Frame and CPU
- Frame time p50/p95/p99/max.
- Main thread, script, physics, navigation, streaming, and simulation time.
- Worker utilization, job queue depth, wait time, and synchronization stalls.

### GPU and rendering
- GPU frame time.
- Draw calls, visible instances, visible triangles, material/shader variants.
- Shadow pass cost, active shadow-casting lights, transparent overdraw.
- Texture/mesh memory, render resolution, scaling factor.

### Memory and stability
- Process resident memory and peak memory.
- Resource counts, active Nodes, physics bodies, navigation agents/regions.
- Allocation rate and garbage collection/refcount churn where observable.
- Save size, load time, region generation time, and streaming backlog.

### Simulation correctness
- Population totals by species and life stage.
- Birth/death/migration event counts.
- Water/nutrient/energy ledger error.
- Deterministic output hashes for fixed seeds and inputs.
- Promotion/demotion and save/load round-trip consistency.

## 6. Test method

1. Use the same seed and scenario across versions.
2. Warm up shaders, resources, and caches before timed samples; separately record cold-start and first-visit stutter.
3. Run each scenario multiple times and report median plus spread, not one best run.
4. Capture p50/p95/p99/max; averages alone hide spikes.
5. Profile CPU and GPU separately. A CPU profiler cannot establish GPU cost.
6. Compare debug and release exports but do not use debug numbers as shipping claims.
7. Change one variable at a time.
8. Repeat on each hardware class and renderer configuration being considered.
9. Preserve raw logs and benchmark instructions with the commit hash.
10. Treat a result as a regression if it worsens correctness, memory stability, or tail latency even when average FPS improves.

## 7. Proposed acceptance gates

Initial project goals to validate, not measured achievements:
- Mainstream target: p95 frame time ≤16.67 ms in the representative gameplay scene.
- Entry target: establish a realistic 30 FPS or 60 FPS goal after measuring; do not promise 60 FPS before evidence.
- No recurring p99 stalls above 33.33 ms during steady-state gameplay without an understood and accepted cause.
- No monotonic unbounded growth in memory, active Nodes, physics bodies, queue depth, or streaming backlog during soak.
- Save/load and region transitions preserve stable IDs and conservation invariants.
- Simulation quality remains consistent when graphics quality is lowered.
- Graphics presets have explicit visual differences and measured frame/memory effects.

## 8. Linux validation

Test:
- Clean native Linux export from a clean checkout.
- Case-sensitive resource paths.
- Mesa Intel and AMD where available.
- Supported NVIDIA proprietary driver.
- Wayland and X11 input/window behavior.
- Audio devices, controller/keyboard input, save paths, permissions, suspend/resume.
- Shader cache warm-up and first-run stutter.
- Long session, suspend/resume, and crash-log collection.

Do not claim ARM/Linux support until a target architecture is actually built and tested.

## 9. Reporting template

Each benchmark report must contain:
- Commit, Godot version, renderer, hardware and driver.
- Scenario and exact workload counts.
- Graphics and simulation settings.
- Warm-up and measurement duration.
- p50/p95/p99/max frame time.
- CPU/GPU timings and memory.
- Correctness/conservation results.
- Known anomalies and raw log location.
- Pass/fail against the stated target.

## References

- Godot 4.3, [General optimization tips](https://docs.godotengine.org/en/4.3/tutorials/performance/general_optimization.html).
- Godot 4.3, [CPU optimization](https://docs.godotengine.org/en/4.3/tutorials/performance/cpu_optimization.html).
- Godot 4.3, [GPU optimization](https://docs.godotengine.org/en/4.3/tutorials/performance/gpu_optimization.html).
- Godot 4.3, [Optimizing 3D performance](https://docs.godotengine.org/en/4.3/tutorials/performance/optimizing_3d_performance.html).
- Godot 4.3, [Thread-safe APIs](https://docs.godotengine.org/en/4.3/tutorials/performance/thread_safe_apis.html).

## Status

No hardware benchmark was run for this documentation update. The first implementation task is to create a deterministic benchmark scene/harness and collect baseline measurements.


## Patent-derived scalability hypotheses

Doc [36](36_PATENT_LANDSCAPE_AND_ENGINEERING_INSPIRATION.md) adds importance-based per-object LOD, region-scoped procedural generation, and particle/grid locality as candidates. These are hypotheses to benchmark, not guaranteed optimizations. Add measurements for LOD transition churn, cache hit rate, region invalidation scope, particle sorting/mapping cost and simulation error. GPU-heavy MPM and voxel-lighting candidates require a renderer/API feasibility spike because the project currently uses Godot 4.3 Compatibility.


## Modder-derived benchmark scenarios

Doc [37](37_MODDER_ENGINEERING_FIELD_NOTES.md) adds benchmarkable cases inspired by Sodium, OpenMW, Distant Horizons and Angelica: asynchronous region/mesh preparation, bounded main-thread publication, cost-aware object paging, repeated-mesh caching, and CPU-only versus optional advanced culling. Add queue depth, stale-result count, upload latency, merge overdraw, cache memory, p95/p99 frame time and deterministic replay to the test record. These projects do not establish performance targets for Godot 4.3 Compatibility.


## Source-grounded benchmark targets

Doc [38](38_RUNTIME_CODEBASE_MAPPING_AND_MODDER_TECHNIQUE_FIT.md) identifies the actual synchronous mesh-build paths and provides source-derived clipmap geometry counts. Extend the benchmark harness to record sampler calls, ring build p50/p95/p99/max, time from rebuild request to final ring publication, tile creation/retirement, warning counts, and memory plateau. Do not infer worker-thread gains from modder projects or claim that the current frame-sliced clipmap has a true elapsed-time budget.
