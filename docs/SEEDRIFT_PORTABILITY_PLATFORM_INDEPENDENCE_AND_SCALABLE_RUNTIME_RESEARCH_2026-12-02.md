# Seedrift Research: Portability, Platform Independence and Scalable Runtime Architecture

**Date:** 2026-12-02  
**Project:** Seedrift / SRGG  
**Engine baseline:** Godot 4.7.2-stable, GL Compatibility renderer  
**Branch:** `feature/biome-ground-cover-instancing`  
**Status:** Research and architecture proposal. This document does not claim platform ports, runtime implementation, representative-device tests, benchmarks, or certification.

## Executive decisions

Portability is a first-class architecture requirement, not a final export checkbox. Seedrift should preserve the same world definition, simulation meaning, save data, and gameplay rules across supported hardware and operating systems while allowing presentation quality and simulation throughput to adapt to available resources.

1. **Separate simulation from presentation.** The authoritative world model must not depend on a particular renderer, display resolution, frame rate, GPU feature, audio device, input device, or window system.
2. **Treat Godot 4.7.2-stable + GL Compatibility as the current verified design baseline, not proof of universal support.** Other renderers, engine versions, platforms and architectures require explicit capability checks and validation.
3. **Use capability-based feature selection, not OS-name guesses.** Detect available graphics features, memory pressure, worker capacity, storage behavior, input devices and audio capabilities; select a supported profile with graceful fallback.
4. **Keep deterministic simulation independent of frame pacing.** Use fixed-step, bounded, ordered simulation with explicit time debt. Rendering and UI may interpolate, throttle or reduce fidelity without changing authoritative outcomes.
5. **Make world and save formats portable.** Persist versioned, endian-independent, typed logical data; avoid raw engine object dumps, machine paths, pointer values, native struct layouts and platform-specific assumptions.
6. **Make assets and content portable by construction.** Use documented source formats, reproducible import settings, explicit licenses, stable IDs, platform-neutral paths and generated artifacts with manifests.
7. **Support constrained hardware first.** The provisional low-end profile remains 4-core x86-64, 8 GB RAM, integrated GPU, 720p, adaptive 30–60 FPS and balanced CPU/GPU/storage priorities. These are planning assumptions, not measured compatibility claims.
8. **Portability includes future platform classes.** Desktop Windows/Linux/macOS are the initial planning targets; handheld/low-power PCs, ARM systems, cloud/remote streaming and console-class targets are future evaluation categories, not promised support.

## 1. Portability dimensions and support policy

Portability must be tracked as separate dimensions because passing one does not imply passing the others.

| Dimension | Required invariant | Adaptable behavior |
|---|---|---|
| Operating system | Same world/save semantics and gameplay rules | Packaging, filesystem adapter, window integration |
| CPU architecture | Defined numeric and serialization behavior | Worker count, SIMD path, job batch size |
| GPU and renderer | Same authoritative terrain and simulation state | Shader variant, effects, shadows, render distance |
| Memory capacity | No unbounded allocations or required high-memory path | Cache size, active entities, texture residency |
| Storage | Recoverable, versioned, validated saves | Compression level, cache retention, async I/O |
| Display | World scale and interaction remain usable | Resolution, aspect layout, UI scale, quality |
| Input | Core actions remain reachable | Keyboard/mouse, controller, touch or remapping |
| Audio | Gameplay remains understandable | Voice count, sample rate, spatialization quality |
| Network/remote play | No platform-dependent simulation authority | Transport, interpolation, bandwidth and streaming |
| Content pipeline | Stable IDs and reproducible asset meaning | Platform texture/audio/mesh encodings |
| Modding/tools | Versioned content contracts | Editor integrations and optional authoring tools |
| Accessibility | Core information/actions remain available | Captions, scalable UI, alternate control schemes |

Maintain a support matrix with four explicit states: **verified**, **expected but unverified**, **unsupported**, and **future evaluation**. Never infer support from a successful editor launch or a successful headless build.

## 2. Platform targets and staged support

### 2.1 Initial desktop targets

- **Windows x86-64:** validate packaged export, user-data paths, long-path behavior, antivirus/file-lock interactions, controller discovery, audio-device changes and graphics-driver diversity.
- **Linux x86-64:** validate distribution-independent export assumptions, case-sensitive paths, permissions, sandboxed package locations, audio backends, window systems and integrated-GPU drivers.
- **macOS:** evaluate Godot 4.7.2 export availability, signing/notarization requirements, Apple Silicon architecture, sandbox/container paths, Metal translation/backend behavior and asset import compatibility. Do not claim support until a real packaged build is tested on representative hardware.

### 2.2 Future target categories

- **ARM64 desktop/handheld:** avoid assuming x86 instructions, alignment, atomic behavior or identical floating-point execution. Test native ARM builds and memory pressure.
- **Low-power handheld PCs:** test thermal throttling, battery mode, variable refresh, controller-first UX, suspend/resume and limited memory bandwidth.
- **Cloud/remote play:** separate authoritative simulation from streamed presentation; account for latency, packet loss, encoder load and dynamic resolution. Do not make cloud infrastructure a prerequisite for local play.
- **Consoles:** treat as a separate platform program requiring SDK access, certification, input/platform-service integration, memory budgets and content compliance. No console support is implied by desktop portability.
- **Mobile:** not an initial commitment. The current third-person/first-person 3D experience and low-end PC target do not establish mobile viability; evaluate thermals, touch UX, memory and renderer constraints before adding it to the support promise.

## 3. Platform-neutral simulation core

The authoritative simulation should expose narrow data contracts rather than leaking engine presentation objects across subsystem boundaries.

- World definition: planet seed, generation version, radius, wrap extent/margin, coordinate convention and simulation schema.
- Region state: stable region identity, simulation epoch, bounded stores, ecology, climate, hydrology and geology state.
- Entity state: stable identity, species/type ID, transform/velocity in canonical coordinates, genome/physiology, behavior RNG state and persistence ownership.
- Event state: deterministic event ID, causal parent IDs, simulation tick, source subsystem and payload version.
- Observation state: instrument configuration, coordinate frame, raw samples, calibration and retrieval provenance.
- Presentation state: disposable scene nodes, meshes, materials, animation, audio voices, particles and UI caches.

Avoid using Node instance IDs, scene-tree order, resource memory addresses or transient node paths as authoritative world identity. Existing scene-path save compatibility may remain as a migration adapter, but new persistent identities should use stable logical IDs.

A future engine migration should be possible by replacing adapters for scene lifecycle, physics queries, rendering resources, audio playback, input and filesystem access while preserving the simulation contracts. This is an architectural goal, not a claim that Godot-specific code can be removed without work.

## 4. Determinism across machines and frame rates

Cross-platform determinism is a spectrum. Do not promise bit-identical floating-point results across all CPUs and compilers without a demonstrated fixed-point or controlled numerical design.

Define three reproducibility levels:

1. **Same-build replay:** identical build, seed, inputs and tick sequence reproduce the same authoritative state within the declared tolerance; exact equality is required for integer/discrete ledgers and RNG streams.
2. **Cross-platform semantic replay:** supported platforms preserve event ordering, population/resource conservation, save meaning and bounded numerical tolerances, even if floating-point trajectories differ slightly.
3. **Scientific reference replay:** offline high-fidelity solvers and observations retain solver/model versions, precision, calibration and provenance; they are not required to match the low-end real-time approximation bit-for-bit.

Rules:
- Use fixed simulation ticks and explicit ordering for authoritative state transitions.
- Keep gameplay RNG streams isolated by subsystem/entity identity; never seed authoritative behavior from wall-clock time, thread scheduling, render frame count or audio variation.
- Use stable sorting/tie-breaking for events, region queues, spatial queries and entity updates.
- Define tolerances and conservation invariants for floating-point quantities; reject NaN/Inf and invalid units at boundaries.
- Avoid nondeterministic parallel reductions for authoritative ledgers unless a deterministic reduction order is provided.
- Treat SIMD, fused multiply-add, compiler optimization and platform math libraries as possible sources of small numeric divergence.
- Store generation/model versions and RNG state needed to replay or migrate saves.
- Do not make gameplay depend on visual frame cadence, visibility callbacks, render occlusion or audio callback timing.

## 5. Renderer and GPU portability

Current project baseline is Godot 4.7.2-stable with the GL Compatibility renderer. Keep a renderer capability layer and validate each shader/resource path against the actual backend.

- Prefer portable shader constructs and vertex-stage work where it avoids expensive fragment operations.
- Avoid making compute shaders, bindless resources, geometry/tessellation stages, ray tracing, mesh shaders or vendor extensions mandatory.
- Provide explicit fallbacks for unsupported shader features, texture formats, depth behavior, transparency modes and shadow paths.
- Separate physical/material parameters from shader uniform packing. A renderer may encode the same logical material differently.
- Keep SDF terrain authoritative and render surfaces disposable derived caches. Do not make ray marching the mandatory full-screen renderer; do not regress to triangle-primary or dense-voxel-primary editable storage.
- Use adaptive derived surface resolution, chunk/patch visibility, frustum/occlusion rejection and bounded rebuild work.
- Ensure terrain edits, geology and collision are not silently limited by a renderer's mesh format.
- Keep color-space, HDR, tonemapping, gamma, normal-map convention, texture compression and precision assumptions explicit.
- Validate startup, wrap, movement, night, weather, water, foliage, scan effects and UI on every supported renderer/device profile.

A successful GL Compatibility import/export does not establish Forward+/Mobile compatibility, GPU performance, driver stability or visual parity.

## 6. CPU architecture, threading and scheduling

- Keep a single authoritative scheduler for regional simulation, actor updates, terrain derivation, sensing, persistence and background jobs.
- Select worker count from measured available cores and memory pressure; do not assume that logical core count equals useful parallel capacity.
- Use bounded queues, explicit cancellation, job priorities, deterministic commit points and back-pressure.
- Worker jobs should consume immutable snapshots or owned buffers; scene-tree mutation and engine-object lifetime remain on permitted main-thread paths.
- Never let completion order determine simulation results. Jobs may compute candidates in parallel, but authoritative commits must be ordered by deterministic keys/ticks.
- Keep a one-worker fallback and a synchronous small-work fallback for environments where threading is unavailable or overhead dominates.
- Avoid oversubscription between Godot, physics, audio, import workers and application jobs.
- Profile cold start, steady state, world wrap, save/load, region activation, mass ecological transitions and background import separately.

## 7. Memory, storage and streaming portability

### 7.1 Memory tiers

Use runtime telemetry and explicit capacity budgets rather than assuming a fixed RAM amount. Track:
- resident textures, meshes, shaders and audio;
- active scene entities and collision bodies;
- regional simulation records and dormant identity capacity;
- terrain SDF edit data and derived caches;
- sensor observations and analysis products;
- save/load staging buffers and compression scratch;
- temporary job queues and import/streaming buffers.

Apply high/medium/low memory profiles by reducing cache residency, active visual actors, derived terrain resolution, sensor history retention and nonessential effects. Do not discard authoritative world state to satisfy a visual cache budget.

### 7.2 Storage model

- Keep deterministic procedural baseline plus sparse changed-state deltas wherever possible.
- Separate authoritative save data from rebuildable caches, screenshots, sensor previews and derived meshes.
- Use versioned logical schemas, checksums, bounded lengths, explicit units and migration functions.
- Make writes transactional: write a new temporary generation, flush/close, validate, then atomically promote where the platform supports it; retain a known-good previous generation.
- Detect partial writes, truncated files, corrupt JSON/binary payloads, unsupported versions, invalid IDs and resource exhaustion.
- Never overwrite the only known-good save before a new save has passed validation.
- Use streaming/chunked reads and writes for large world data; avoid loading the entire planet or every observation into RAM.
- Compression must be selected by measured CPU/storage trade-offs. Keep an uncompressed or independently decodable chunk structure where recovery and random access matter.
- Treat file names and paths as platform-specific presentation details; logical IDs are the portable keys.

### 7.3 Save portability and migration

A save must carry the world-generation version, simulation schema, content manifest/version, canonical units, coordinate convention, RNG state, and optional feature payload versions. Migration must be deterministic, testable, idempotent where practical, and non-destructive. Unknown optional fields may be preserved or safely ignored; unknown required semantics must fail closed with a recoverable explanation.

Test forward/backward compatibility policy explicitly. Do not promise arbitrary downgrade support: newer authoritative fields may not be representable in older builds. Provide export/import diagnostics that identify the incompatible schema and preserve the source save.

## 8. Asset, content and build portability

- Store source assets in documented, reproducible formats; treat platform-imported textures/audio/meshes as generated outputs.
- Pin Godot version and import settings for reproducibility; record asset hashes and import-tool versions in build manifests.
- Avoid case-only path differences, illegal filename characters, absolute paths, locale-dependent sorting and platform-reserved names.
- Use stable content IDs independent of filenames and folder layout.
- Keep asset licenses, attribution, source provenance and redistribution rights in the asset manifest.
- Validate missing resources, case sensitivity, animation-library references, shader compilation, audio imports, font glyph coverage and export presets.
- Build cleanly from a fresh checkout with no local editor cache or machine-specific generated file.
- Produce a manifest containing commit SHA, engine version, export preset, platform/architecture, renderer, content manifest hash and validation results.
- Keep mod/user content separate from signed or shipped base content; validate schema, size, path traversal, resource references and version compatibility before loading.

## 9. Input, UI, display and accessibility portability

- Bind actions to semantic commands, not hard-coded key codes.
- Support rebinding and device hot-plugging; preserve separate keyboard/mouse and controller navigation paths.
- Keep gameplay functions reachable without a mouse and without relying on tiny precision targets.
- Handle ultrawide, 16:9, 16:10, 4:3, windowed, borderless, fullscreen, high-DPI and variable refresh layouts.
- Scale typography and interaction targets independently from 3D resolution.
- Provide safe-area and overscan-aware layout behavior where applicable.
- Avoid assuming a specific refresh rate, frame pacing model or VSync behavior.
- Provide captions/subtitles for meaningful audio cues, adjustable text/UI scale, color-independent status indicators, remappable controls and reduced-motion options.
- Ensure important scan/analysis results are available in text and not conveyed only through color, sound or animation.

## 10. Audio portability

The shared physical-material-to-footstep/audio path should remain logically portable while backend playback varies by device.

- Keep source event, material response, synthesized signal and playback voice separate.
- Use bounded voice counts, voice stealing priorities, cached generated streams and graceful spatial-audio fallback.
- Validate sample-rate conversion, channel layouts, device loss/reselection, latency and output clipping.
- Use mono/stereo fallback when advanced spatialization is unavailable.
- Keep audio variation RNG separate from authoritative creature decisions.
- Never let audio callback timing alter simulation state.

## 11. Network, replay and cloud portability

Networking is not a prerequisite for the current single-player experience, but the architecture should avoid blocking future co-op, replay or remote observation.

- Define canonical state snapshots and versioned event messages before choosing a transport.
- Separate authoritative world simulation from client presentation and remote interpolation.
- Include tick, sequence, entity/world IDs, schema version and provenance in messages.
- Bound bandwidth, queues, retransmission and history retention.
- Make duplicate, late and out-of-order events idempotent or explicitly reject them.
- Do not use wall-clock arrival order as authoritative simulation order.
- Keep local single-player saves valid without a network service.
- Remote/cloud rendering must be an optional presentation transport, not a cloud-only dependency.

## 12. Portability of advanced scientific systems

All research domains should use the same portability contracts:
- **Geology/geophysics:** canonical planetary coordinates, body-specific units, versioned material models, event chronology and uncertainty.
- **Radar/lidar/photogrammetry/spectroscopy:** instrument-independent observation schemas with calibration and coordinate-frame metadata; raw observations remain portable even when analysis software changes.
- **Hydrology/atmosphere/climate:** explicit units, conservation ledgers, solver version, time step and boundary conditions.
- **Ecology/genetics/physiology:** stable species/locus IDs, isolated deterministic RNG, bounded state and migration-safe persistence.
- **Implicit terrain:** portable analytic baseline and sparse edit representation; renderer-specific surface caches can be rebuilt.
- **Mechanochemistry/cellular/fluid systems:** reduced-order runtime contracts separated from offline reference solvers and specialist datasets.
- **Scientific visualization:** data exports preserve physical units, uncertainty, provenance and coordinate frames rather than exporting only rendered pixels.

## 13. Provisional low-end and adaptive budgets

The following are planning envelopes to test, not measured guarantees. Preserve the project's current 8 ms physics and 16.7 ms frame-time gates as strict reference targets where applicable, but recognize that recent headless measurements have exceeded them and are not representative hardware verdicts.

| Resource | Provisional policy |
|---|---|
| Baseline test machine | 4-core x86-64, 8 GB RAM, integrated GPU, 720p |
| Frame pacing | Adaptive 30–60 FPS; stable frame pacing before peak FPS |
| Physics | Existing 8 ms target; profile worst-case and percentile latency |
| Render | Existing 16.7 ms 60-FPS reference; scale resolution/effects before simulation truth |
| Terrain working set | 320–544 MB planning envelope from current terrain research; validate actual RSS |
| Terrain workers | 1–2 workers initially; increase only with measured headroom |
| Main-thread terrain work | <=2 ms average target; investigate >4 ms spikes |
| Active-region update | 5–10 Hz provisional target, with event-driven exceptions |
| Memory pressure | Hard caps and telemetry for every cache/queue; no unbounded retention |
| Save/load | Chunked/async staging; no ordinary-operation hitch beyond the stated UX budget |
| Rendering fallback | GL Compatibility baseline; no mandatory advanced GPU feature |

Adaptive quality must be multi-dimensional. Reduce visual resolution, shadow quality, foliage density, VFX, distant animation and sensor visualization before reducing authoritative ecological, geological or survival outcomes. If simulation cannot keep up, preserve deterministic time debt and report reduced simulation throughput rather than silently skipping state transitions.

## 14. Validation matrix and acceptance gates

Every supported combination should be tested by platform, architecture, renderer, memory tier and input class. Minimum test matrix:

- clean install and first launch;
- fresh world generation with fixed seed;
- deterministic replay at multiple frame caps;
- planetary wrap and coordinate conversion;
- terrain edit, cache invalidation and collision regeneration;
- save/load, interrupted save, corrupt primary, valid backup and schema migration;
- region activation/dormancy and actor residency;
- weather, hydrology and ecological conservation;
- sensor acquisition, calibration metadata and observation export/import;
- audio device change and controller hot-plug;
- window resize, DPI, ultrawide and display reconnect;
- suspend/resume and low-memory pressure where supported;
- long-session soak, repeated world travel and repeated save cycles;
- build from clean checkout and artifact-manifest verification.

Acceptance requires:
1. no data loss or world-rule change caused solely by platform/profile changes;
2. bounded memory, queues, worker activity and save size;
3. deterministic same-build replay and documented cross-platform tolerances;
4. no unsupported renderer feature required for core gameplay;
5. no missing critical input or accessibility path;
6. successful migration or safe rejection with original save preserved;
7. performance measurements from representative physical hardware, not headless timing alone;
8. exact commit/build/engine/device/renderer metadata attached to every result.

## 15. Risks and unresolved decisions

- Godot 4.7.2's actual export/backend coverage and current platform support must be checked against the pinned engine build before promising any target.
- Cross-architecture floating-point divergence may affect long-running coupled simulations; define which ledgers require exact equality and which use tolerances.
- SDF editing, cache generation and collision extraction may dominate low-end CPU time; prototype sparse hierarchy choices and measure memory fragmentation.
- Storage compression can trade CPU for disk space and random-access cost; benchmark representative world/save workloads.
- macOS signing/notarization, Linux packaging and Windows driver variation need real target-machine validation.
- ARM64, handheld, cloud and console support remain future evaluation targets.
- Network/co-op architecture should not be implemented speculatively before a product requirement exists.
- Modding requires a security and compatibility boundary; arbitrary scripts or native extensions should not be trusted by default.
- Research fidelity must not become a mandatory runtime cost: detailed geophysical, chemical, biological and sensor solvers should have reduced-order runtime representations and optional offline/reference paths.

## 16. Staged implementation order

**Stage A — portability foundations**
- Audit platform-specific paths, resource assumptions, numeric types, file access and input bindings.
- Define canonical world/save/content metadata and stable logical IDs.
- Add build manifests and a platform/renderer capability report.
- Establish clean-checkout export validation for the current Windows/Linux targets, then evaluate macOS.

**Stage B — runtime resilience**
- Add capability-based quality profiles and bounded memory/cache telemetry.
- Validate one-worker fallback, job cancellation and deterministic commit ordering.
- Separate simulation cadence from render cadence and make time debt visible.

**Stage C — data and asset portability**
- Add save migration fixtures and interrupted-write recovery tests.
- Add content manifest/hash checks and case-sensitive path validation.
- Define portable observation export/import and SDF edit serialization.

**Stage D — hardware validation**
- Profile representative integrated-GPU and low-end machines at 720p.
- Test CPU, memory, storage, thermal and frame-pacing behavior over long sessions.
- Tune profiles only from measured results; retain raw measurements and build metadata.

**Stage E — future platform evaluation**
- Evaluate ARM64 and handhelds using the same acceptance matrix.
- Assess remote streaming only if requested by product direction.
- Treat console/mobile as separate feasibility and certification projects.

## 17. Research status and evidence discipline

### Engine-baseline correction — 2026-12-06

The original 2026-12-02 research draft was written against the then-current Godot 4.3 baseline. The project has since migrated to **Godot 4.7.2-stable** while retaining **GL Compatibility**. This addendum corrects the engine references in this document; it does not retroactively validate any platform, renderer, or hardware combination.

Current evidence on PR #97 establishes:

- Godot 4.7.2 project import and the configured headless regression suites passed on the recorded PR head.
- GL Compatibility startup, planetary-wrap, and movement captures passed in the CI visual-review environment.
- Linux export/build and the art-pipeline validation passed on the same runtime source before the final documentation/test-cleanup commits.
- These results verify the CI pipeline and its specific environment only. They do not establish interactive runtime support on physical Linux hardware, Windows/macOS export readiness, ARM64 support, renderer parity, or the low-end performance envelope.

| Target | Current evidence | Support classification |
|---|---|---|
| Godot 4.7.2 project/import baseline | CI import and regression pass | Verified in CI only |
| GL Compatibility renderer | CI rendered captures pass | Verified in CI only; physical GPU coverage unverified |
| Linux x86-64 export | CI export/build pass | Build verified; physical-device runtime unverified |
| Windows x86-64 | No packaged export/runtime evidence recorded here | Expected but unverified |
| macOS / Apple Silicon | No packaged export/runtime evidence recorded here | Future evaluation |
| ARM64, handheld, mobile, cloud, consoles | No target-specific build/runtime evidence recorded here | Future evaluation |
| Forward+ and Mobile renderers | Project remains on GL Compatibility; no parity evidence | Unverified; not a support promise |

The project’s low-end planning envelope remains provisional: 4-core x86-64, 8 GB RAM, integrated GPU, 720p, adaptive 30–60 FPS, 320–544 MB terrain working-set planning range, 1–2 workers, <=2 ms average main-thread terrain work, and 5–10 Hz active-region updates. None of these are certified by headless CI or virtual-display captures. Representative physical-device profiling is still required.


This document consolidates architectural requirements and proposed acceptance criteria. It does not assert that Seedrift currently exports or runs correctly on all listed platforms. Current repository evidence establishes a Godot 4.7.2-stable GL Compatibility baseline and existing deterministic, bounded, persistence-aware systems; CI import, regression, visual capture and Linux export evidence is limited to those CI environments. Each additional platform/renderer combination remains unverified until tested on a representative real target.

Keep research facts, existing implementation, proposed architecture, provisional budgets and measured results in separate labels. Do not turn a target into a benchmark result, a theoretical portability path into a supported platform, or a headless import/export pass into a hardware compatibility claim.
