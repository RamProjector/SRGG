# Seedrift Integrated Real-World Simulation Architecture, Fidelity Hierarchy and Engineering Budgets

**Date:** 2026-12-02  
**Project:** Seedrift / SRGG  
**Repository:** `RamProjector/SRGG`  
**Engine baseline:** Godot 4.3, GL Compatibility  
**Status:** Cross-domain research synthesis and engineering specification. This document is not evidence that all proposed systems are implemented, measured or validated.

## 1. Product and engineering objective

Seedrift is an open-world survival and real-world simulator. The target is a coherent, causally connected environment whose physical, geological, atmospheric, hydrological and biological systems can produce plausible outcomes over multiple spatial and temporal scales while remaining playable on low-end hardware and efficient in storage.

The design goal is not to run the highest-fidelity solver everywhere. It is to preserve the world's important state and causal relationships while adapting the representation, resolution and update frequency to relevance and available resources.

User-established constraints:
- Low-end PC is the baseline hardware class.
- Adaptive FPS target; 30–60 FPS is the current planning range.
- Priority is balanced rather than maximizing one resource at the expense of all others.
- Storage efficiency matters alongside CPU, RAM and GPU efficiency.
- The terrain direction is voxelless editable geometry, explicitly not triangle-primary and not dense-voxel-primary.
- Existing PR #97 work and the Godot 4.3 baseline must be preserved; new research belongs in the existing draft PR rather than a new PR.

## 2. Engineering principles

1. **Causal continuity over uniform detail.** A low-fidelity region must still exchange water, energy, biomass, sediment, nutrients and events with neighboring regions.
2. **One authoritative owner per state.** Avoid multiple systems independently owning the same physical quantity or actor identity.
3. **Procedural baseline plus sparse modifications.** Store deterministic generation inputs and only the durable deviations needed to reconstruct the world.
4. **Hierarchical fidelity.** Local, nearby, regional and planetary models have explicit responsibilities and bounded costs.
5. **Separate truth from observation and presentation.** Simulated chemistry is not a sensor reading; physical radiance is not pixel color; a mesh is not terrain authority.
6. **Conservation and provenance.** Stocks, fluxes, external sources/sinks, uncertainty and causal lineage are first-class.
7. **Bounded work everywhere.** Every cache, queue, traversal, solver, history and active population has a limit and observable overflow policy.
8. **Deterministic reconstruction.** Same seed, model version and saved deltas reproduce the same baseline and durable world facts.
9. **Graceful capability adaptation.** Reduce rendering and solver detail before changing authoritative rules or silently dropping simulation time.
10. **Evidence before claims.** A research proposal, source-level code path, headless test and representative hardware benchmark are different evidence classes.

## 3. Integrated world-system dependency graph

The systems are not independent feature silos. The core causal chain is:

`stellar/orbital forcing → planetary energy budget → interior/tectonics/volcanism → terrain/materials → atmosphere/ocean/cryosphere → weather/hydrology → soils/nutrients → organisms/ecology → behavior/biomechanics → traces/biological archives`

Cross-cutting links:
- Radiation and magnetosphere influence atmospheric escape, surface chemistry, radiolysis and biological stress.
- Gravity, geodesy, rotation and chronometry define coordinate frames, tides, circulation and observation geometry.
- Impacts and tectonic events drive seismicity, fractures, heat, ejecta, hydrology, aerosols, ecological succession and hazards.
- Mineral chemistry and weathering control nutrient availability, soil formation, water chemistry and organismal constraints.
- Plants and microbes alter carbon, oxygen, water, aerosols, soil structure, albedo and habitat.
- Organisms alter each other through predation, disease, cooperation, communication, migration, competition and ecosystem engineering.
- Acoustics, optics, radar, lidar, spectroscopy, seismic and electromagnetic instruments observe these processes through separate forward models and uncertainty-aware retrieval.
- Player actions, structures, sampling and terrain edits become sparse durable modifications with causal provenance.

Every integration must declare: state owner, inputs, outputs, units, coordinate/time frame, update cadence, conservation quantities, uncertainty, persistence needs, fidelity tiers and failure behavior.

## 4. Simulation fidelity hierarchy

| Scale | Primary purpose | Candidate representation | Update policy |
|---|---|---|---|
| Immediate interaction | Movement, survival, combat, sampling, construction | Full scene actors and collision | Fixed gameplay/physics cadence |
| Local environment | Nearby terrain, water, weather, flora/fauna | Detailed bounded local fields | High frequency where relevant |
| Nearby region | Ecology, hydrology, soil, resource exchange | Reduced-order spatial state | Scheduled, event-driven and bounded |
| Distant region | Population, weather and material trends | Aggregates, cohorts and causal event queues | Low-frequency updates |
| Planetary baseline | Climate zones, geology, circulation and long-term evolution | Procedural fields, low-order global models and sparse event archives | Coarse and selective |
| Scientific reference | Detailed chemistry, multiphysics, inverse problems and high-resolution solvers | Offline/reference models and archived datasets | Explicit user/system request, not always-on runtime |

A fidelity transition may change representation, resolution and update rate, but it must not silently change the conserved world facts. When a model cannot preserve a detail, record the approximation and its uncertainty.

## 5. Terrain authority: voxelless editable geometry

The preferred research direction is a sparse hierarchical implicit terrain authority rather than triangle-primary or dense-voxel-primary terrain.

### 5.1 Authority and derived representations

- Analytic/procedural planetary baseline defines unmodified terrain.
- Sparse localized edit patches represent excavation, deposition, construction and deformation.
- A hierarchical spatial index rejects empty regions and limits query work.
- Adaptive surface caches generate render geometry only where visible or needed.
- Collision surfaces are separately derived at gameplay-required resolution.
- Sensor queries and geology read the authoritative field, not the rendered triangle mesh.
- Persistence stores generation seed/version plus sparse edits, not a dense planet-wide volume or complete mesh copy.

A signed-distance field is one suitable implicit representation, but the architecture should not assume a single dense global SDF grid. Use sparse local functions/patches and bounded hierarchy; evaluate alternative implicit bases only where they improve editability, memory, numerical stability or query cost.

### 5.2 Required safeguards

- Do not require full-screen ray marching.
- Do not store a dense voxel volume for the entire planet.
- Do not make triangle meshes the authoritative editable representation.
- Do not rebuild large terrain regions synchronously on the main thread.
- Do not let visual mesh resolution define collision or sensor truth.
- Version edit operations and maintain deterministic replay/compaction.
- Define edit conflict, ordering, undo/redo, material provenance and save migration.
- Validate seam continuity, wrapped coordinates, normals, collision placement and repeated edits.

Triangles remain acceptable as disposable render/collision proxies. That does not make the terrain triangle-primary.

## 6. Core simulation domains and their coupling contracts

### 6.1 Planet and geology
Planetary radius, gravity, rotation, coordinate reference, orbital forcing, interior heat, mantle/crust state, tectonics, faults, volcanism, impacts, mineral phases, weathering, sediment and geological chronology must have explicit model versions and spatial/time domains.

The current seeded `PlanetaryGeology` is a deterministic tectonic baseline, not a time-evolving mantle/plate solver. Treat mantle convection, evolving plates, isostasy, seismic cycles, mineral phase kinetics and deep geological archives as proposed extensions.

### 6.2 Atmosphere, climate and weather
Separate global energy/circulation, regional weather, local wind/exposure and visual weather. Couple temperature, pressure, humidity/species, clouds/aerosols, radiation, precipitation, surface exchange and hazards through explicit fluxes. The current timed weather-state controller is a gameplay approximation, not a spatially continuous climate model.

### 6.3 Hydrology and cryosphere
Use distinct stores for soil water, surface water, groundwater, snow, ice, lakes/rivers and ocean exchange. Fluxes include precipitation, infiltration, percolation, runoff, baseflow, evaporation, transpiration, sublimation, freezing/melting and inter-region routing. Track source and receiver ledgers; a storage total alone is not a conservation proof.

### 6.4 Soil, minerals and biogeochemistry
Track mineral substrate, organic matter, nutrients, water, microbial biomass, decomposition, redox/chemical conditions and material transfers. Ore formation, weathering and nutrient cycling require source, mobilization, transport, deposition and preservation rather than arbitrary resource spawning.

### 6.5 Ecology and evolution
Separate individual organisms, persistent individual proxies, population cohorts and ecosystem stocks. Couple energy, metabolism, reproduction, age/life stage, movement, predation, disease, competition, mutualism, communication, migration, plant hydraulics, pollination, soil networks and succession. Genetic diversity must not be collapsed into a single average trait vector where selection or local adaptation matters.

### 6.6 Physics and multiphysics
Prioritize a connected progression: rigid-body/contact mechanics, terrain collision, fluid and granular interaction, hydrology, thermal/chemical transport, fracture/seismicity, fluid-structure interaction, biomechanics and selected FEM/MPM/SPH-style reference models. Runtime implementations should be reduced-order and budgeted; specialist solvers remain optional/offline unless gameplay directly requires them.

### 6.7 Sensing and scientific discovery
Radar, lidar, photogrammetry, spectroscopy, seismic, acoustic, optical, electromagnetic and chemical sensors need forward observation models: target interaction → propagation → instrument transfer → detector response → calibration/noise → processed observation → uncertain retrieval. Keep raw observation and calibration lineage separate from inferred world truth.

### 6.8 Hazards and recovery
Impacts, earthquakes, eruptions, landslides, floods, storms, fires, disease outbreaks and ecological regime shifts should be causal events with cascading effects, recovery trajectories and persistent records. Hazard risk must depend on exposure, vulnerability and resilience, not just event magnitude.

## 7. Numerical and physical contracts

Every numerical subsystem must define:
- SI or explicit domain units; never silently mix normalized game units and physical units.
- Coordinate frame, handedness, origin, wrapping and planetary body reference.
- Time scale, integration method, solver tolerances and stability limits.
- Conserved quantities and allowed external sources/sinks.
- Validity ranges and constitutive-model provenance.
- Finite-value, positivity and boundedness checks.
- Boundary conditions and coupling order.
- Uncertainty and approximation error.
- Deterministic event ordering and migration/version rules.

Do not couple systems by directly mutating another system's private dictionaries. Use narrow APIs or typed state-transfer contracts with explicit ownership.

## 8. Performance and storage budget framework

The current planning baseline is low-end PC: 4-core x86-64, 8 GB RAM, integrated GPU, 720p, adaptive 30–60 FPS, balanced priorities. These are provisional assumptions; they require representative hardware measurements.

Use a total budget ledger rather than assigning every subsystem its own uncoordinated target:
- Main thread: scene orchestration, input, critical state commits and presentation.
- Physics: player, nearby fauna, collision queries and terrain.
- Simulation workers: bounded region/actor/model updates.
- Rendering: draw calls, overdraw, shadows, resolution and material complexity.
- Memory: live actors, terrain working set, resources, caches, buffers and history.
- Storage: world deltas, saves, observation archives, content and generated caches.
- I/O: streaming, compression, checkpoints and import work.

Keep the existing research envelopes visible but provisional:
- 30 FPS frame budget: 33.33 ms; 60 FPS: 16.67 ms.
- Existing project vertical-slice references: frame <16.7 ms, physics <8 ms, script <4 ms under the documented test scene.
- Terrain research planning range: 320–544 MB working set, 1–2 workers, <=2 ms average main-thread terrain work and investigate >4 ms spikes.
- Active region update: 5–10 Hz provisional, with event-driven exceptions.

Do not sum overlapping budgets as if they were independent. Measure end-to-end frame time and subsystem slices. Headless timing is not a substitute for packaged low-end hardware.

### 8.1 Storage-first world representation

- Procedural seed + generator/model versions reconstruct unmodified world state.
- Persist only sparse terrain edits, player actions, discovered/collected state, named actor records and region deltas.
- Store aggregates for interchangeable populations and durable event summaries for far regions.
- Use compact versioned binary/chunked formats where measurements justify them; retain schema definitions and migration tools.
- Compress independently addressable chunks to support streaming and partial recovery.
- Separate authoritative save data from rebuildable derived caches.
- Add checksums, bounded lengths, transactional generations, backup retention and corruption diagnostics.
- Avoid storing generated meshes, duplicated procedural fields, full inactive scene trees or unbounded event histories.

## 9. Scheduler, streaming and resource architecture

A central scheduler assigns priority P0–P5 (or equivalent explicit ordered bands) based on interaction criticality, player relevance, event importance and persistence risk. Each subsystem declares a work estimate and maximum batch size. The scheduler enforces per-frame and per-simulation-tick budgets.

Foundational services:
- World identity/generation authority.
- World/region streaming coordinator.
- Simulation scheduler and time-debt ledger.
- Actor residency/proxy manager.
- Terrain implicit authority and derived-cache manager.
- Resource and memory governor.
- Persistence coordinator.
- Observation/sensor pipeline.
- Profiling and diagnostics.
- Capability/adaptive-quality manager.

Use Godot-native tools already justified by the project: MultiMesh for repeated instances, LOD/visibility ranges, bounded threaded loading, cached resources and existing scene lifecycle. Do not introduce an ECS framework, broad pooling infrastructure or speculative multithreading without a measured bottleneck. Investigate origin shifting only if the world-scale coordinate precision actually requires it.

## 10. Adaptive quality policy

Quality should adapt independently across:
- render resolution and effects;
- terrain surface cache detail;
- foliage and prop density;
- distant animation;
- actor AI cadence;
- physics residency;
- sensor visualization and analysis;
- audio voice count and spatialization;
- regional solver fidelity and update cadence.

Priority order:
1. Preserve input, player movement, collision safety and authoritative state.
2. Preserve nearby gameplay and interaction.
3. Preserve regional conservation and persistent events.
4. Reduce nonessential visual and presentation cost.
5. Reduce far-field solver fidelity with documented bounded approximations.
6. If authoritative simulation still cannot keep up, expose time debt or pause simulation progression rather than silently skipping state.

A low FPS profile must not quietly make creatures immortal, erase weather events, duplicate resources, change a saved world seed or alter terrain edit results.

## 11. Research priority map

### Critical foundations
- Voxelless editable terrain authority and collision/query derivation.
- Planetary coordinate/world identity and deterministic generation.
- Rigid-body physics and collision correctness.
- Atmosphere/weather, hydrology and terrain coupling.
- Ecology, energy/resource accounting and individual/proxy/aggregate residency.
- Numerical stability, conservation and multiphysics contracts.
- Streaming, persistence, profiling and bounded scheduling.

### High priority
- Biomechanics and organism physiology.
- Thermodynamics, reactive transport and soil processes.
- CFD/SPH-style fluid approximations and granular materials.
- Plant physiology, soil microbiology, evolution/genetics and trophic networks.
- Acoustics, sensory ecology and environmental observation.
- Hazard cascades and recovery.

### Medium-high / specialist
- FEM/MPM and detailed fracture/material mechanics.
- High-fidelity spectroscopy, radar/lidar inversion, photogrammetry and seismic tomography.
- Plasma, extreme-energy and quantum-biological specialist models.
- High-resolution planetary climate/interior solvers.
- Detailed 4D scientific visualization and offline inverse problems.

This priority map controls implementation order, not research importance. Specialist domains may remain documented and observable without being always-on runtime systems.

## 12. Validation and definition of credible progress

Every feature must state which evidence exists:
- Research synthesis only.
- Source-level design/code audit.
- Static validation/import.
- Automated deterministic test.
- Headless integration/performance test.
- Packaged build on a named device/OS/GPU/renderer.
- Long-session representative hardware benchmark.

Minimum integrated validation:
- Same seed and generator version reproduce the same unmodified world.
- Sparse edits survive save/load and repeated migration.
- No resource or ecological population duplication across region transitions.
- Water/energy/biomass/material ledgers close for controlled test scenarios.
- Residency changes preserve individual identity and critical events.
- Collision and terrain queries remain consistent after edits and streaming.
- All queues, caches, active actors and history have bounded capacity.
- Long-session tests show no unbounded memory growth or save corruption.
- 720p low-end profiles meet adaptive frame goals without changing authoritative rules.
- Build manifest records commit, engine, renderer, platform, device and test evidence.

## 13. Open questions that must remain visible

- What exact minimum CPU/GPU/RAM/storage device defines "low-end" for release acceptance?
- Is 30 FPS the minimum guaranteed target and 60 FPS the stretch target, or should the support matrix vary by device class?
- What is the intended world extent and when is true continuous spherical traversal required beyond the current cyclic X/Z playable slice?
- Which scientific systems need real-time gameplay fidelity versus offline/reference fidelity?
- What numerical tolerances are acceptable for cross-platform simulation replay?
- Which organisms require persistent individual identity, and which can be represented by cohorts?
- What is the final sparse implicit terrain basis and edit-compaction strategy?
- Which save/archive data needs long-term retention versus regenerable cache?
- When, if ever, are co-op/network, mobile, handheld ARM, cloud streaming or console targets product requirements?

Do not invent answers. Record decisions when the user establishes them or when measured prototypes justify them.

## 14. Related research documents

This synthesis is intended to sit above, not replace, the domain research already indexed in `docs/SEEDRIFT_MASTER_PLAN.md`, including:
- Advanced/physical/THMC, granular-fluid and extreme-energy physics.
- Planetary interior, geophysics, tectonics, impacts, seismology, mineral physics, volcanology and geothermal systems.
- Planetary atmosphere, circulation, chemistry, aerosols, optics, electricity, acoustics and radiation.
- Hydrospheres, ocean worlds, cryosphere, hydrology, geomorphology, soil and biogeochemical cycles.
- Biological origins, evolution, genetics, ecology, physiology, biomechanics, neural/sensory systems, communication, disease, symbiosis, morphogenesis and ecosystem engineering.
- Radar, lidar, spectroscopy, photogrammetry, geodesy, timekeeping, scientific visualization, data assimilation and scientific archives.
- Player-view simulation, actor residency, portability, persistence and implementation-gap assessments.

This document is a cross-domain synthesis and priority/contract layer. It does not replace the detailed domain studies or claim that their proposed models are implemented.
