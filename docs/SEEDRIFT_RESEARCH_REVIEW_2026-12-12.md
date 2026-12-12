# Seedrift Research Review — Engine Architecture Tranche 1

**Review date:** 2026-12-12  
**Repository:** `RamProjector/SRGG`  
**Working branch:** `feature/biome-ground-cover-instancing`  
**Target:** Existing PR #97 only  
**Review type:** Cross-document consistency, implementation readiness, scope and risk review

This is an engineering review of the cited Seedrift research documents and their fit with the new Rust core. It is not a claim that every research document in the repository has been reviewed, nor a substitute for checking every scientific reference against its primary source. Proposed systems remain proposals until separately implemented and validated.

## 1. Documents reviewed in this tranche

1. `SEEDRIFT_INTEGRATED_REAL_WORLD_SIMULATION_ARCHITECTURE_FIDELITY_AND_ENGINEERING_BUDGETS_RESEARCH_2026-12-02.md`
2. `SEEDRIFT_PORTABILITY_PLATFORM_INDEPENDENCE_AND_SCALABLE_RUNTIME_RESEARCH_2026-12-02.md`
3. `SEEDRIFT_PLAYER_CENTERED_RESIDENCY_MULTIFIDELITY_SIMULATION_AND_ACTOR_PROXY_RESEARCH_2026-12-02.md`
4. `SEEDRIFT_PLANETARY_GRAVITY_GEOPOTENTIAL_INTERIOR_MASS_DISTRIBUTION_AND_GRAVITATIONAL_ENVIRONMENTS_RESEARCH_2026-12-02.md`
5. `SEEDRIFT_RUST_ENGINE_CORE_ARCHITECTURE.md`
6. `SEEDRIFT_MASTER_PLAN.md` (for project-state and baseline consistency)

## 2. Findings and required corrections

### R1 — Engine baseline is inconsistent across research documents

**Severity: High — documentation correction required before using these documents as a single specification.**

- The integrated real-world simulation document declares Godot 4.3 / GL Compatibility.
- The player-centered residency document also declares Godot 4.3.
- The portability document and current Rust engine README identify Godot 4.7.2-stable as the existing project baseline.
- The Master Plan identifies Godot 4.7.2-stable.

**Disposition:** Treat Godot 4.7.2-stable as the current repository baseline. The 4.3 statements are historical context for the earlier audits and must be labeled as such, not silently read as current runtime facts. This does not make the old 4.3 observations invalid; it changes their scope and requires revalidation on 4.7.2 before they are used as current behavior claims.

### R2 — Low-end hardware budgets are planning envelopes, not compatibility evidence

**Severity: High — preserve the qualification in every downstream decision.**

The integrated simulation and portability research use a low-end planning class around 4-core x86-64, 8 GB RAM, integrated graphics and 720p, with adaptive 30–60 FPS. The documents explicitly describe these as provisional/unmeasured. They must not become minimum specifications, guaranteed frame rates, or claims that every proposed solver fits.

**Disposition:** Keep the low-end class as a design constraint for architecture and profiling plans. Every subsystem needs a declared CPU-time, memory, storage, bandwidth and update-rate budget. Measure on representative machines before making support or performance claims. Graphics quality may scale down; authoritative world facts and simulation rules must not be silently altered to meet a frame target.

### R3 — Fidelity transitions need domain-specific conservation contracts

**Severity: High — architecture requirement.**

The integrated simulation research correctly prioritizes causal continuity across local, regional and planetary scales. However, a generic promise that low-fidelity regions preserve all important facts is not implementable without domain-specific quantities and transfer rules.

**Disposition:** Every subsystem must declare:
- authoritative state owner and units;
- stocks, fluxes, external sources/sinks and conservation tolerance;
- spatial and temporal frame;
- update cadence and work budget;
- detail lost during aggregation and how uncertainty is recorded;
- promotion/demotion rules and failure/rollback behavior.

Do not build one universal "world simulation" abstraction that hides these differences. Water, energy, biomass, sediment, gases, nutrients and population counts require different accounting rules.

### R4 — Actor proxies and regional aggregates are not interchangeable

**Severity: High — persistence and identity constraint.**

The residency research explicitly distinguishes persistent facts, regional aggregates, individual proxies, gameplay-active actors and presentation residency. It also records that current Godot dormancy is partial: some callbacks continue, and transient node references are not durable proxy data.

A named organism, player-built object, discovery-bearing entity or otherwise consequential actor cannot always be replaced by a population aggregate without losing identity or history.

**Disposition:** Keep identity-bearing proxy state separate from anonymous population aggregates. Residency dimensions (simulation, AI, physics, collision, navigation, rendering, animation, audio, sensing, persistence and networking) must be independently controlled. Use precise terms such as rate-throttled, collision-dormant, proxy-resident and aggregate-resident. Do not label a partially active actor as fully dormant.

### R5 — Gravity should be a field service, not an all-purpose physics owner

**Severity: Medium — good architectural boundary; retain it.**

The gravity research correctly separates gravitation, rotating-frame terms, effective gravity, potential, anomalies and tidal forcing. It also warns against double-counting mass between planetary background fields, local anomalies and explicit bodies.

**Disposition:** A future gravity service should expose documented acceleration, potential and optional gradients in a declared frame and sign convention. Geology, hydrology, atmosphere, organisms and rigid-body dynamics consume that forcing while retaining ownership of their own state. Start with an analytic planetary monopole and rotation-aware terms only when the relevant frame is explicitly modeled. Add harmonics or local residual fields only with a mass-ownership and non-duplication rule. No gravity solver is part of the current core milestone.

### R6 — Portability means semantic consistency, not identical performance

**Severity: Medium — retain and make testable.**

The portability research separates OS, CPU architecture, GPU, memory, storage, display, input, audio, network and content portability. It correctly avoids inferring support from an editor launch or headless build.

**Disposition:** Maintain explicit support states: verified, expected-but-unverified, unsupported and future evaluation. The Rust simulation core should not depend on renderer cadence, window system, GPU feature level or audio device. Platform APIs belong behind narrow adapters; this is compatible with owning the engine's core source and does not mean reimplementing drivers or operating systems.

## 3. Current Rust core assessment

The initial core has the right narrow scope: typed IDs, SI wrappers, double-precision vector math, bounded fixed-step time and a minimal tick coordinator. It does not yet implement systems, a scheduler, ECS, persistence, planetary coordinates, physics or rendering.

### Added in this tranche: deterministic random streams

The core now adds a Seedrift-owned, standard-library-only SplitMix64 stream and frame-tagged spatial primitives with:
- explicit algorithm version;
- explicit state read/restore;
- deterministic entity stream derivation from world ID, entity ID and caller-defined stream ID;
- half-open `[0, 1)` floating samples;
- unbiased bounded integer sampling using rejection;
- reference-vector and replay tests.

**Important limitations:**
- This generator is not cryptographic and must never be used for secrets or security tokens.
- The stream algorithm and identity derivation are part of the reproducibility contract. Persist the algorithm version and state for every stream that can affect durable world outcomes.
- Keep separate streams for world generation, organism behavior, reproduction and presentation/audio variation. A cosmetic draw must not shift an authoritative ecological sequence.
- This does not yet guarantee bit-identical simulation across CPU architectures or compiler versions. Floating-point solvers, iteration order and parallel scheduling need their own determinism policy and tests.

### Existing core risks still open

1. The fixed-step clock retains simulation debt, but there is no debt-service policy yet. Debt can grow indefinitely during sustained overload. A future scheduler must expose backlog age/size and define bounded recovery without silently skipping authoritative time.
2. The runtime tick index currently saturates at `u64::MAX`; the engine should eventually report exhaustion rather than permit repeated tick identity.
3. `Vec3d` is a math primitive, not a planetary coordinate frame. Coordinate frame, origin, units and conversion rules must be explicit in later types.
4. SI wrappers validate values but do not yet provide dimensional arithmetic or compile-time prevention of every unit mismatch.
5. IDs are typed values, not an allocator, collision-resistance guarantee or save-identity policy.
6. The core has no system execution, task graph, memory/resource budgets or persistence contract yet.

## 4. Implementation order derived from the research

The recommended order for the Rust core is:

1. **Deterministic foundations:** keep RNG versioned and independently streamed; add numeric and tick-boundary regression tests.
2. **Coordinate contracts (partially implemented):** frame-tagged positions, displacements and directions now reject non-finite values and mismatched frames. Explicit frame transforms, local-origin rebasing and planetary coordinate systems remain unimplemented; do not overload `Vec3d` with planetary semantics.
3. **World identity and persistence primitives:** define stable ID allocation, schema/version policy and canonical serialization before storing long-lived random streams or simulation state.
4. **Bounded scheduler contracts:** declare system read/write sets, deterministic ordering, work budgets, backlog telemetry and overload behavior before adding parallel execution.
5. **Resource accounting:** bounded arenas/pools/queues and observable capacity/overflow policy before large populations or terrain caches.
6. **Domain services:** gravity and other physical fields only after coordinate, units, ownership and persistence contracts exist.
7. **Platform adapters and renderer:** keep them outside the authoritative core and capability-driven.

Do not jump directly to a complete ECS, full planetary physics suite, GPU compute system or all-domain solver. The research itself argues for explicit ownership, bounded work and evidence at each fidelity tier.

## 5. Research backlog not covered by this tranche

The repository contains many additional domain studies (geophysics, fluids, atmospheric chemistry, cryosphere, biology, evolution, sensing, ecology, and others). They need a staged review against the same checklist rather than being treated as one already-validated specification.

For each document, the next review should check:
1. primary-source traceability and whether citations support the specific claims;
2. physical/biological assumptions and stated validity limits;
3. units, coordinate frames, time scales and numerical stability;
4. authoritative state owner and cross-domain coupling;
5. conserved stocks/fluxes and mass/energy accounting;
6. fidelity tiers, uncertainty and aggregation loss;
7. low-end CPU/RAM/GPU/storage budget and bounded-work policy;
8. persistence, determinism and migration implications;
9. what is research-only versus currently implemented;
10. a small falsifiable prototype or regression test before production adoption.

## 6. Evidence status

- This review is a source-document and architecture consistency pass.
- It does not claim independent scientific peer review of all citations.
- The new RNG implementation has authored regression tests, but those tests have not been executed in this environment.
- No benchmark, cross-platform determinism test, save compatibility test or representative hardware profile is claimed.
- Frame-tagged positions/displacements/directions have regression tests for finite values, frame mismatch and normalized direction.\n- Existing Godot gameplay remains untouched by this Rust core update.
