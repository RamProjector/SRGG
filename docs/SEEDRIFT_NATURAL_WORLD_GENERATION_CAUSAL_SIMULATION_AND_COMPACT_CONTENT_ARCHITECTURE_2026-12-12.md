# Seedrift Natural-World Generation, Causal Simulation and Compact Content Architecture

**Date:** 2026-12-12  
**Status:** Architecture proposal for the Rust engine and the existing game  
**Repository scope:** Existing PR #97 only  
**Purpose:** Define how Seedrift can produce a believable, logically consistent living world without depending on enormous pre-authored asset libraries or brute-force simulation.

## 1. Design objective

Seedrift should feel like a place that exists independently of the player. The player should encounter coherent landscapes, weather, materials, organisms, sounds and ecological change without being confronted by simulation dashboards or obvious repetitive procedural patterns.

The goal is not to calculate every microscopic process. It is also not to fake the world with disconnected scripts. The goal is to use the least expensive model that preserves the causes, constraints and consequences that matter to the world and to the player's experience.

The governing objective is:

> Maximize believable, causally consistent world behavior and perceptual naturalness per byte of installed content, per byte of persistent state, per unit of memory, and per unit of processing time.

This is a design target, not a claim that every scientific process can be represented cheaply or exactly.

## 2. Three separate architectural concerns

The engine must not collapse world logic, presentation and persistence into one system.

### 2.1 World intelligence

World intelligence owns authoritative state and determines what happens. It consists of domain-owned models for physical, geological, atmospheric, hydrological, biological and ecological processes.

A model may use an equation, numerical approximation, state transition, constrained rule, stochastic process or a combination. The choice must be justified by the process being represented and by its error tolerance.

### 2.2 World presentation

Presentation turns authoritative state into visible and audible evidence: geometry, materials, lighting inputs, animation, particles, environmental effects and sound.

Presentation is not the source of physical truth. A visual shader can show wetness, but the hydrology/material state owns whether a surface is wet. An animation can suggest an animal is tired, but the organism's physiological state owns its energy and condition.

### 2.3 World persistence

Persistence stores the minimum authoritative information needed to reconstruct the same meaningful world state. It should not store disposable render meshes, transient particles, regenerated material instances or every intermediate solver iteration.

These boundaries allow visual quality to change without changing world facts, and allow a region to be unloaded without erasing its important history.

## 3. Causal realism without brute-force simulation

### 3.1 Do not build one universal simulator

A universal graph that treats every relationship as an arbitrary scalar multiplier would hide important differences between physical domains. Water, energy, mass, nutrients, organisms, pressure, temperature and chemical species have different units, conservation rules, time scales and numerical stability requirements.

Instead, each domain owns its state and model. Cross-domain coupling happens through explicit, typed exchanges.

For example:

1. Atmospheric precipitation supplies water to a surface or soil reservoir.
2. Hydrology partitions it into infiltration, runoff, storage and evaporation.
3. Soil water availability affects plant water stress and growth.
4. Plant growth changes biomass and food availability.
5. Herbivore energy balance and reproduction respond to available forage.
6. Predator feeding opportunities respond to prey availability.

Each step uses an appropriate reduced model. The engine does not need to simulate every raindrop, soil pore, plant cell or animal muscle fibre to preserve this causal chain.

### 3.2 Every model declares a contract

Before a domain model is implemented, document:

- authoritative state and ownership;
- input and output quantities with units;
- stocks, transfers, sources and sinks;
- governing equations or state-transition assumptions;
- spatial and temporal scale;
- valid operating range and known failure conditions;
- numerical stability and conservation tolerances;
- uncertainty and approximation introduced;
- CPU, memory, persistent-storage and update-frequency budgets;
- promotion/demotion behavior when fidelity changes;
- tests for isolated behavior and cross-domain coupling.

A cheaper model is acceptable when it preserves the required outcomes within a declared tolerance. It is not acceptable merely because it is cheaper.

### 3.3 Causal explanation is a retained record, not a fake cause

For important world changes, retain compact causal provenance: what changed, the responsible process or event, the relevant inputs, the affected state, time/region, and confidence or uncertainty where applicable.

Do not record every internal arithmetic operation. A causal record should be emitted at meaningful state transitions, threshold crossings, transfers, disturbances or other explainable events.

The record must distinguish:
- direct model output from inferred explanation;
- known cause from correlated factor;
- deterministic event from stochastic outcome;
- observed evidence from hidden authoritative state.

This supports natural scientific discovery: a player may investigate a changed habitat and infer the chain of causes from samples and observations. The game should not automatically expose internal truth to the player.

## 4. Adaptive fidelity with consistent world rules

Use several representations of the same authoritative world, not unrelated simulations.

- **Close interaction:** individual entities, detailed collision, local environmental fields and high-frequency behavior where required.
- **Nearby world:** simplified individual or cohort behavior with less frequent updates.
- **Regional world:** population, biomass, water, energy and material reservoirs advanced with reduced-order models.
- **Remote world:** scheduled, deterministic regional transitions and long-timescale summaries.
- **Unloaded world:** persisted authoritative state plus versioned reconstruction and bounded catch-up.

The appropriate level depends on relevance and on the domain. A named organism, discovered specimen, player-altered object or event-bearing entity must retain identity and history when those facts matter. It cannot be silently replaced by an anonymous count.

Fidelity transitions require explicit aggregation and disaggregation rules. They must preserve relevant totals, identities, uncertainty and event history. If an aggregate cannot reconstruct a required individual, the engine must retain that individual as a compact proxy.

Simulation fidelity is independent of rendering fidelity. Lower graphics settings may reduce geometry, shadows, effects, material complexity and animation detail. They must not silently change authoritative ecological or physical facts.

## 5. Compact content generation

Procedural generation is a content strategy, not a requirement to synthesize every asset at runtime.

### 5.1 Prefer reusable source descriptions

Store compact seeds, parameters, species/material definitions, geometry recipes, placement rules and versioned generation algorithms. Reuse meshes and materials through instancing and shared resources. Generate variation from stable identifiers and local environmental conditions.

Examples:
- plant shape and distribution from species traits, age, moisture, light and competition;
- terrain detail from a deterministic base field plus sparse edits;
- surface appearance from material properties, weathering, moisture and local conditions;
- environmental ambience from weather, biome, time and nearby sources.

### 5.2 Use authored assets where they earn their cost

Important creature silhouettes, player-facing equipment, distinctive landmarks, signature sounds and other high-value content may justify authored assets. Procedural systems should provide variation and contextual behavior around them.

Do not replace a compact authored asset with a more expensive procedural pipeline unless the result improves storage, quality, flexibility or runtime cost overall.

### 5.3 Procedural audio should be hybrid

Use reusable authored source samples for distinctive events where fidelity matters. Use synthesis or layered reusable components for continuous or highly variable sounds such as wind, rain, foliage, surface contact and environmental ambience when profiling shows it is efficient.

Cache generated streams by stable parameter keys, bound voice counts and cache size, and never let audio randomness alter authoritative simulation randomness.

### 5.4 Avoid hidden runtime cost

Procedural generation can trade disk usage for CPU time, memory and startup latency. Every generator therefore needs:
- deterministic inputs and a version;
- bounded output size and work;
- cache policy and eviction;
- asynchronous generation where safe;
- fallback behavior;
- profiling on representative low-end hardware.

A smaller installation is not an optimization if it causes frame stalls, excessive memory or long waits.

## 6. Persistence and reconstruction

Use a versioned procedural baseline plus sparse authoritative deviations.

A world definition should contain the world seed, generation/model versions and compact initial parameters. Saves should contain only meaningful changes that cannot safely be reconstructed from that definition and current rules.

Candidate persisted data:
- terrain edits and persistent disturbances;
- changed resource reserves and depletion/regrowth state;
- player changes, discoveries and important objects;
- stable identities and life-history state for consequential organisms;
- regional reservoir/population deltas;
- causal event summaries needed for continuity and discovery;
- versioned random-stream state for authoritative stochastic processes.

Regenerate when safe:
- unchanged procedural terrain and placement;
- derived render meshes and collision proxies;
- transient particles and temporary effects;
- shader/material instances;
- non-authoritative animation and audio variation;
- other deterministic presentation caches.

Use hierarchical checkpoints and sparse event/delta records where measurements show they reduce save size and load cost. Avoid storing a full event log forever. Periodically fold old events into a validated checkpoint while retaining important causal summaries.

Generation-version changes require explicit migration or compatibility policy. A new algorithm must not silently regenerate an old saved world into a different planet.

## 7. Resource accounting

Measure separate budgets; do not use installed size as a proxy for runtime efficiency.

| Budget | Primary controls |
|---|---|
| Installed content | Procedural recipes, shared assets, compression, selective authored content |
| Save data | Sparse deltas, compact IDs, checkpoints, event summarization |
| RAM | Streaming, bounded caches, compact data layouts, residency limits |
| CPU | Reduced-order models, multirate updates, batching, parallel jobs, event-driven work |
| I/O | Region-sized reads/writes, asynchronous streaming, bounded checkpoint work |
| GPU | Instancing, material reuse, scalable geometry/effects, optional acceleration |

Each subsystem must report measured usage or explicitly mark its budget as provisional. Do not invent heap-byte estimates from entity counts. Count-based pressure metrics are useful, but they are not memory measurements.

## 8. Naturalness validation

A world can be procedurally varied yet still feel artificial. Validation must cover three separate qualities:

### Physical and causal coherence
- conservation and bounded transfer checks;
- plausible responses to environmental changes;
- no unexplained creation or loss of water, energy, biomass or materials;
- stable behavior under time-step and fidelity changes;
- reproducible authoritative outcomes under the declared determinism level.

### Behavioral coherence
- creatures respond to needs, threats, habitat and opportunities;
- behavior changes are continuous enough to avoid visible state popping;
- population-level and individual-level outcomes agree at promotion/demotion;
- species traits have observable but bounded consequences.

### Perceptual naturalness
- spatial and temporal variation avoids obvious repetition;
- animation and motion remain coherent;
- materials respond consistently to environmental state;
- sound follows source, distance, occlusion and environment as supported;
- transitions between generated and detailed content are not noticeable as system boundaries.

Use scenario tests and recorded reference cases, not only unit tests. A passing model test does not prove the result looks or feels natural.

## 9. Player-facing philosophy

The simulation is infrastructure, not the interface.

The player should normally experience:
- changing weather rather than weather equations;
- animal behavior rather than AI state labels;
- ecological consequences rather than population dashboards;
- material response rather than friction coefficients;
- discoveries and clues rather than automatic causal explanations.

Scientific tools may reveal measurements, uncertainty and causal evidence when the player chooses to investigate. Internal telemetry, model tiers and optimization details should not intrude into ordinary play.

## 10. Rust engine implementation sequence

The Rust core should grow in validated layers:

1. **Deterministic foundations:** versioned random streams, stable IDs, numeric contracts, explicit coordinate frames and tick overflow behavior.
2. **World-definition and persistence primitives:** generation version, compact world definition, schema/version policy, stable IDs and safe reconstruction.
3. **Domain contract layer:** typed quantities, state ownership, stocks/transfers, validation and explicit cross-domain exchange interfaces.
4. **Bounded scheduler:** system dependencies, read/write ownership, work budgets, time-debt policy, deterministic ordering and telemetry.
5. **Causal provenance:** compact records for meaningful state changes, lineage and uncertainty; no per-operation logging.
6. **First integrated reduced model:** select one measurable vertical chain, such as precipitation → soil water → vegetation → forage → grazer condition, and test conservation, causality, fidelity transitions, persistence and resource use.
7. **Procedural presentation pipeline:** reusable geometry/material/audio generation with bounded caches and visual/audio quality review.
8. **Expansion:** add further domain models only through the same contracts and integration gates.

Do not implement an ECS, universal graph executor, general-purpose scripting language, full physics solver or renderer merely because other engines have them. Add architecture only when a demonstrated Seedrift requirement needs it.

## 11. Current implementation boundaries

This document is a target architecture, not a claim that the Rust engine already implements these systems.

The existing Godot project already contains foundations such as deterministic procedural environment placement, shared physical-material profiles, a material-to-physics/audio path, regional ecological aggregates, sparse resource-save deltas and versioned world saves. Those are existing game-side foundations and must be audited before duplicating them.

The Rust engine currently provides foundational primitives and deterministic random/coordinate types. It does not yet run the game or implement the domain models, persistence system, causal provenance layer, renderer or asset pipeline. Migration from Godot must be incremental and justified by validated parity, not assumed.

## 12. Acceptance criteria for the architecture

This direction is considered successfully established only when:
- one integrated causal chain produces coherent results at close, regional and unloaded levels;
- required stocks and transfers meet declared conservation tolerances;
- identity-bearing entities retain required history through residency changes and save/load;
- the same world definition and generation version reconstruct unchanged content;
- sparse changes survive save/load without altering unaffected regions;
- procedural content generation has bounded work and cache behavior;
- installed size, save size, RAM, CPU, I/O and GPU usage are measured separately;
- representative low-end hardware is profiled;
- players experience coherent natural outcomes without needing to see simulation machinery.

No FPS, storage-size or hardware-support guarantee is implied until measured.
