# Custom Engine vs. Godot: Architecture Decision

**Status:** Proposed architectural decision; not an implementation claim  
**Date:** 2026-11-12  
**Project baseline:** Godot 4.3, Compatibility renderer

## Decision

Do not replace Godot with a fully custom engine for the current Seedrift development phase. Build a game-specific simulation runtime as a modular subsystem inside the Godot project. Preserve the option to move narrowly defined, measured bottlenecks into C++ GDExtension modules later.

This is a decision to specialize the simulation architecture, not to accept every high-level engine abstraction as mandatory.

## What Seedrift actually needs

Seedrift's difficult workload is a combination of:
- Persistent world and habitat state across a large planetary surface.
- Population-level ecology and resource cycling.
- A small number of fully interactive, physically grounded nearby organisms.
- Many distant organisms represented by aggregate or proxy state.
- Deterministic world generation, save deltas, and promotion/demotion between simulation fidelity levels.
- High visual quality on modest hardware.

These requirements do not inherently require a new renderer, editor, animation system, audio engine, import pipeline, or platform abstraction. They require an efficient domain-specific simulation architecture.

## Options considered

| Option | Advantages | Costs and risks | Decision |
|---|---|---|---|
| Use Godot Nodes for everything | Fast iteration, simple debugging, editor integration | Per-entity object overhead; poor fit for huge populations and frequent global updates | Reject as the universal simulation model |
| Godot plus data-oriented simulation | Reuses engine tooling; compact arrays and batched updates; can tier simulation; lower migration risk | Requires deliberate architecture and profiling; some low-level API complexity | **Choose** |
| Godot plus C++ GDExtension | Native performance for hot loops; can expose a clean domain API to GDScript | Native build/export matrix, debugging and memory-safety burden; cross-platform binaries | Introduce only when profiling justifies it |
| Fork Godot or add custom engine modules | Deep engine integration and control | Engine fork maintenance, rebuilds, merge conflicts, export-template burden | Defer unless an unavoidable engine limitation is proven |
| Build a complete custom engine | Maximum control over runtime and rendering architecture | Rebuild editor, renderer, physics, animation, audio, import, tooling, platform support, debugging and deployment; very high schedule and maintenance risk | Reject for current project |

## Recommended layered architecture

### Layer 1 — Godot presentation and interaction

Keep Godot responsible for:
- Main game loop and application lifecycle.
- Player-facing scene composition and interaction.
- Camera, animation, audio, UI, input, and accessibility.
- Asset import, resource management, and editor workflows.
- Rendering and the selected physics backend.
- Export and platform integration.

Use Nodes for the player, a limited set of nearby high-fidelity creatures, interactive props, UI, and scene orchestration.

### Layer 2 — Seedrift simulation core

Create a domain layer that does not require one Node per simulated entity:
- Organism records stored in packed arrays or compact structures.
- Habitat and environmental fields stored in chunked grids or sparse data.
- Population cohorts and ecological aggregates for distant regions.
- Spatial partitioning for local-neighbor queries.
- Fixed-step or scheduled simulation with explicit time scales.
- Deterministic random streams scoped by world, region, system, and entity.
- Event queues for births, deaths, migration, predation, reproduction, and environmental transitions.
- Versioned save records and sparse persistent deltas.

The simulation core should produce state snapshots and events. Godot presentation systems consume those outputs and decide what needs a visible Node, a MultiMesh instance, an impostor, or no representation at all.

### Layer 3 — Performance-critical native kernels (optional)

Only after profiling, move isolated CPU-heavy kernels into C++ GDExtension:
- Spatial indexing and neighborhood queries.
- Large population cohort updates.
- Reaction/field updates and numerical integration.
- Batch transforms and instance-buffer construction.
- Deterministic procedural generation kernels.

Keep gameplay policy and orchestration readable at the higher level where possible. Native code should receive batches of plain data and return results; avoid thousands of fine-grained calls across the language boundary.

Godot 4.3's documentation states that C++ through GDExtension is generally faster than GDScript or C#, but also harder to develop and deploy. It distinguishes GDExtension from custom engine modules: extensions compile separately, while modules require rebuilding the engine/export templates. This supports the staged approach rather than an immediate engine fork.

## Threading model

Use worker threads for independent calculations over owned data buffers:
1. Main thread captures a stable input snapshot and work ranges.
2. Workers calculate results without touching the active SceneTree or shared mutable Godot resources.
3. Results are joined or queued.
4. Main thread validates and commits state transitions and presentation updates.

Do not assume the entire Godot API is thread-safe. Godot 4.3 documentation explicitly warns that the active SceneTree is not thread-safe. It documents supported server access under the relevant thread-safety settings, but those settings and APIs must be validated against the project's actual renderer and runtime.

Avoid making every simulation update a thread job. Job scheduling, synchronization, copying, and contention also cost time. Batch enough work to amortize those costs.

## Why a custom engine would not automatically simulate more

A custom engine can remove general-purpose overhead, but it cannot remove the underlying cost of:
- Updating too many state variables too frequently.
- Performing all-pairs interactions.
- Running expensive behavior for entities that cannot affect the player.
- Simulating atomistic detail where a field or reduced-order model is sufficient.
- Rendering excessive geometry, transparent layers, shadows, or dynamic lights.
- Loading and saving too much state.

The largest gains are likely to come from choosing the right model and update frequency, not from replacing the engine. A poor simulation algorithm written in C++ remains a poor simulation algorithm.

## Migration gates: when to use native code or reconsider the engine

Do not migrate based on intuition or a single crowded test scene. Require all of the following:
1. A representative benchmark reproduces the bottleneck on target hardware.
2. Profiling identifies a specific hot loop or engine limitation, not merely a generally slow frame.
3. Algorithmic improvements, update throttling, batching, spatial partitioning, and fidelity tiers have been evaluated.
4. A small native prototype demonstrates a repeatable improvement under the same workload.
5. The improvement survives release builds and does not create unacceptable memory, synchronization, portability, or debugging costs.
6. Automated correctness tests prove the native path matches the reference implementation within defined tolerances.

Consider a custom engine or engine fork only if multiple critical requirements cannot be met through Godot's public APIs or GDExtension, and a measured prototype proves that the missing capability is essential. The decision must include an ongoing maintenance owner and a platform/export plan.

## Proposed proof-of-concept sequence

1. Implement a headless simulation benchmark that updates synthetic organism cohorts and habitat fields without creating a Node per entity.
2. Compare a Node-per-entity baseline against packed-array and batched implementations.
3. Add spatial partitioning and compare neighborhood-query cost at increasing population sizes.
4. Add tiered simulation and verify aggregate conservation during promotion/demotion.
5. Connect a small visible sample to Godot using batched presentation (Nodes for hero entities, MultiMesh for repeated visuals).
6. Profile the same benchmark in debug and release exports on low-, mid-, and high-tier hardware.
7. Only then decide whether any hot kernel needs C++ GDExtension.

## Acceptance criteria

- Simulation results are deterministic for a fixed seed, input sequence, and simulation version where deterministic behavior is required.
- Population, energy, water, and material ledgers remain within documented tolerances.
- Increasing distant population does not linearly increase per-frame SceneTree node count.
- Worker-thread execution does not mutate the active SceneTree.
- The benchmark reports simulation CPU time, frame time, memory, active entities by fidelity tier, job queue depth, and save size.
- Native acceleration is optional and has a tested fallback or a clearly documented platform requirement.
- Graphics quality and simulation fidelity can be configured independently.

## Risks and mitigations

| Risk | Mitigation |
|---|---|
| Simulation becomes an untestable subsystem | Pure data inputs/outputs, deterministic tests, explicit versioned schemas |
| GDExtension increases deployment complexity | Keep it optional; build per target platform; maintain a reference path |
| Threading introduces race conditions | Immutable snapshots, ownership boundaries, batched commits, stress tests |
| Godot presentation leaks into simulation logic | Simulation core has no dependency on scene Nodes |
| Premature optimization delays gameplay | Build the smallest representative benchmark first; profile before native work |
| Engine updates break custom integration | Minimize engine internals and use documented public APIs |

## Evidence and source references

- Godot 4.3, [Optimization using Servers](https://docs.godotengine.org/en/4.3/tutorials/performance/using_servers.html): high-level scene-system tradeoffs and lower-level Rendering/Physics/Audio servers.
- Godot 4.3, [Optimization using MultiMeshes](https://docs.godotengine.org/en/4.3/tutorials/performance/using_multimesh.html): batching large numbers of repeated visual instances and visibility tradeoffs.
- Godot 4.3, [Thread-safe APIs](https://docs.godotengine.org/en/4.3/tutorials/performance/thread_safe_apis.html): SceneTree thread-safety limitations and supported server access.
- Godot 4.3, [Frequently asked questions](https://docs.godotengine.org/en/4.3/about/faq.html): language performance tradeoffs.
- Godot 4.3, [What is GDExtension?](https://docs.godotengine.org/en/4.3/tutorials/scripting/gdextension/what_is_gdextension.html): extension versus custom module build/deployment tradeoffs.
- Godot 4.3, [CPU optimization](https://docs.godotengine.org/en/4.3/tutorials/performance/cpu_optimization.html): native code and threading considerations.

## Final position

Godot should remain Seedrift's host engine. Seedrift should own its simulation architecture. Native extensions are a targeted optimization path, not a second engine project. A full custom engine is a future option only if measured requirements prove Godot cannot meet them.
