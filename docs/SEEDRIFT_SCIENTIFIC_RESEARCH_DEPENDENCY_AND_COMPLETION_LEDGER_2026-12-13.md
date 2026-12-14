# Seedrift Scientific Research Dependency and Completion Ledger

**Review date:** 2026-12-13  
**Repository:** `RamProjector/SRGG`  
**Working branch:** `main` (direct commits; no PR workflow)  
**Purpose:** Stop topic-hopping, reconcile the existing research inventory, and define what must be finished before Seedrift advances to dependent scientific domains.

## 1. Executive finding

Seedrift has accumulated a broad research library, but breadth is not the same as a completed scientific model. The repository contains substantial domain studies across physics, planetary science, chemistry, abiogenesis, biology, ecology, sensing, and rendering. Several documents already describe sophisticated mechanisms and proposed architectures. However, the existing research review dated 2026-12-12 explicitly covered only a small tranche of documents and stated that it was not a review of the complete library.

The recent conversation sequence has also advanced into detailed prebiotic chemistry, molecular heredity, bioenergetics, and electron transport while the upstream physics-to-cosmology-to-stellar-formation chain remains incompletely consolidated. The user identified this as a process failure: research has been moving from one subject to another without closing the dependencies that make the subjects coherent.

**Decision:** Do not begin another independent origin-of-life subtopic as the next research milestone. Preserve all completed research, but return to the earliest incomplete dependency: the integrated foundations of physical law, statistical mechanics, and numerical modeling. Subsequent research must follow the causal dependency order in this ledger.

This ledger is an inventory and sequencing correction. It does not claim that all listed documents have been independently source-audited or scientifically validated.

## 2. What was inspected

The review checked the current PR #97 metadata and branch head, the Master Plan, the 2026-12-12 research review, the Rust core architecture document, the spherical-coordinate topology gate, the existing physics research documents, and the repository's `docs/` inventory.

The prior `SEEDRIFT_RESEARCH_REVIEW_2026-12-12.md` says directly that its first tranche reviewed five named documents and did not review every research document. It also identified material consistency and implementation risks:
- Godot 4.3 references in older research conflict with the current Godot 4.7.2-stable baseline.
- Low-end hardware budgets are provisional planning envelopes, not measured compatibility guarantees.
- Fidelity transitions need domain-specific conservation contracts.
- Identity-bearing actor proxies cannot be replaced indiscriminately by anonymous population aggregates.
- Gravity should be a field service with explicit frame, sign, units, and mass ownership, not an all-purpose physics owner.
- Portability must be evaluated by semantic consistency and platform-specific evidence, not assumed from a successful build.

The repository contains a large collection of focused research files. The inventory includes foundational and applied physics, fluid dynamics and MHD, thermodynamics, planetary gravity, radiation, planetary accretion, protoplanetary disks, geodynamics, chemistry, origin-of-life studies, organismal biology, evolution, ecology, sensing, and rendering. The existence of a file is evidence that a topic was documented, not evidence that the topic is complete. The statistical-mechanics synthesis named by the Master Plan is present in the current `docs/` inventory; its source history and research-only status are reconciled in Section 8 below.

The current research library includes:
- `SEEDRIFT_PHYSICAL_SIMULATION_AND_COLLISION_RESEARCH_2026-12-01.md`
- `SEEDRIFT_ADVANCED_PHYSICS_RESEARCH_2026-12-01.md`
- `SEEDRIFT_EXTREME_ENERGY_PHYSICS_RESEARCH_2026-12-01.md`
- `SEEDRIFT_NONEQUILIBRIUM_THERMODYNAMICS_DISSIPATIVE_STRUCTURES_AND_BIOLOGICAL_SELF_ORGANIZATION_RESEARCH_2026-12-02.md`
- `SEEDRIFT_INTEGRATED_REAL_WORLD_SIMULATION_ARCHITECTURE_FIDELITY_AND_ENGINEERING_BUDGETS_RESEARCH_2026-12-02.md`
- `SEEDRIFT_PLANETARY_RADIATION_PHYSICS_NUCLEAR_PROCESSES_ISOTOPES_RADIOLYSIS_AND_RADIATION_DRIVEN_EVOLUTION_RESEARCH_2026-12-02.md`
- `SEEDRIFT_FLUID_DYNAMICS_HEAT_TRANSFER_TURBULENCE_MULTIPHASE_FLOW_AND_MHD_RESEARCH_2026-12-13.md`
- `SEEDRIFT_PROTOPLANETARY_DISK_PHYSICS_DUST_EVOLUTION_AND_PLANETARY_SYSTEM_EMERGENCE_RESEARCH_2026-12-13.md`
- `SEEDRIFT_PLANETARY_ACCRETION_GIANT_IMPACTS_DIFFERENTIATION_AND_EARLY_EVOLUTION_RESEARCH_2026-12-13.md`
- `SEEDRIFT_PLANETARY_GEODYNAMICS_TECTONIC_REGIMES_DYNAMO_EVOLUTION_AND_SURFACE_INTERIOR_CYCLING_RESEARCH_2026-12-13.md`
- the existing prebiotic geochemistry, molecular heredity, metabolism-first, bioenergetics, and early electron-transport studies.

Conversation research on cosmology and star formation exists, including discussion of Planck constraints, CLASS/CAMB, molecular-cloud collapse, magnetic fields, and stellar initial-mass functions. However, this inspection did not identify dedicated, end-to-end cosmology/structure-formation or stellar-formation-and-evolution research documents in the current `docs/` root inventory. Those discussions therefore need consolidation and completion before the planetary-disk study can be treated as a fully connected upstream model.

## 3. Dependency order: the scientific model must be built as one chain

The following is the governing research order. It is not a list of unrelated topics; each stage must produce validated boundary conditions and state for the next.

### Gate 0 — Scientific modeling and numerical foundations

Complete before treating any domain solver as implementation-ready:
- dimensional analysis, SI units, quantity semantics, coordinate frames, reference frames, and time conventions;
- state variables, governing equations, boundary/initial conditions, constitutive relations, and validity ranges;
- mass, momentum, angular momentum, energy, charge, and elemental/species accounting where applicable;
- uncertainty, sensitivity, parameter provenance, calibration, verification, and validation;
- numerical error, stability, convergence, positivity/admissibility, and solver selection;
- deterministic reproducibility policy, event ordering, stochastic streams, and cross-platform floating-point limitations;
- multirate scheduling and conservative transitions between particle, individual, population, field, and aggregate representations.

**Existing support:** physical-simulation research, advanced physics, nonequilibrium thermodynamics, fluid dynamics/MHD, the statistical-mechanics/kinetic/continuum synthesis, and the integrated simulation architecture. These documents provide research and specification support; their presence does not mean the corresponding solver families are implemented or validated.

**Implementation progress — 2026-12-14:** the Rust core now has a versioned physical-model manifest that binds equation revisions, assumptions, exact parameter IDs and SI units, caller-declared multidimensional validity domains, solver identity/version/method/timestep policy, and accounted conserved quantities. It validates inputs fail-closed, returns near-boundary status explicitly, and checks transfer records against exact model-version provenance and accounted quantities. This is one implemented Gate 0 contract, not closure of Gate 0.

**Implementation progress — 2026-12-14 (exchange):** the conservation ledger now supports staged exact-once transactions. A successful commit appends a whole transfer batch only after duplicate checks and backing-store capacity reservations succeed; duplicate staging poisons the transaction, and dropping or failing a transaction leaves ledger contents and event IDs unchanged. This is an in-memory ledger transaction only, not a durable ACID transaction or rollback of physical solver state; callers must defer physical-state mutation until commit succeeds.

**Implementation progress — 2026-12-14 (transfer uncertainty):** transfer records now carry separate, evidence-backed measurement, parameter, model-form, and numerical uncertainty channels. Scalar standard uncertainties and vector componentwise marginal uncertainties retain the transfer's SI units; vector channels inherit the transfer frame. Documented intervals are validated for shape, ordering, and containment of the nominal transfer value. Unknown and not-applicable channels are explicit. The API does not combine channels, infer independence, encode cross-component covariance, or turn numerical conservation residuals into physical transfers.

**Implementation progress — 2026-12-14 (conservation residuals):** the Rust core now includes signed, frame-aware conservation residual records, caller-declared scalar/vector absolute tolerances, explicit within/exceeds-tolerance status, and an exact-once in-memory diagnostic log. Residuals are calculated as observed change minus net accounted physical change and remain reportable when out of tolerance. They are distinct from physical transfer records and do not mutate simulation state. On `57ab6d4d5f35e06105e044d92aa9d4537c500d58`, formatting, workspace tests, Clippy with warnings denied, CLI smoke tests, release CLI build, and artifact upload passed. The complete NUBASE2026 source audit, AME2026 reaction-table audit, AME2026 covariance-archive inspection, and global covariance eigenvalue-spectrum audit passed. The NIST long comparison did **not** pass: at reduced density `0.900`, reported pressure was `2.2617386479` versus the reference `2.544`, outside the unchanged screening tolerance. The benchmark step uses `continue-on-error: true`, so its GitHub step conclusion appears successful while its process outcome failed; the final guard correctly failed Rust Core workflow `49186173238`. The covariance spectrum had one negative eigenvalue `-2.21796175e-5 nu²`, within the computed floating-point tolerance `4.84897473 nu²`, and zero materially negative eigenvalues. Gate 0 remains open; solver integration, broader numerical error budgets, and independent VVUQ are still required.

**Open work:** transfer-level covariance and cross-correlations remain unrepresented, and interval semantics still depend on each source's documented method. The remaining foundations still need one consistent specification, reconciled equations/terminology, broader benchmark suites, numerical error budgets, cross-domain coupling, calibration, and independent validation. Gate 0 remains open. Do not claim a universal solver or a single fidelity abstraction.

### Gate 1 — Fundamental physical laws and matter

Complete a coherent, scale-aware account of:
- classical mechanics, Newtonian gravity, conservation laws, and the limits where relativistic gravity is required;
- electromagnetism, Maxwell's equations, electromagnetic waves, fields, induction, and plasma coupling;
- thermodynamics, statistical mechanics, kinetic theory, equations of state, and nonequilibrium transport;
- quantum mechanics and the quantum basis of atoms, bonding, spectra, and reaction energetics;
- nuclear physics, radioactive decay, fusion, nucleosynthesis, and particle interactions;
- material response: elasticity, plasticity, fracture, phase transitions, viscosity, diffusion, and constitutive behavior.

**Existing support:** multiple domain studies cover selected portions. Quantum-biology research is not a substitute for a general quantum-mechanics foundation; planetary radiation and nuclear studies are not a complete nuclear/particle-physics foundation; and advanced physics is a selected extension rather than a complete account of all fundamental laws.

**Open work:** produce an integrated law-and-regime map. For every equation, state assumptions, units, characteristic scales, validity range, and the downstream services that consume it. Distinguish Newtonian approximations from general relativity, classical continuum models from microscopic models, and established physics from unresolved regimes such as quantum gravity.

### Gate 2 — Cosmology and cosmic structure

Establish the initial conditions and large-scale history needed to form galaxies and stellar systems:
- expansion history and observationally constrained cosmological parameters;
- radiation, matter, recombination, and the cosmic microwave background;
- primordial density perturbations and linear perturbation evolution;
- dark-matter structure formation and the limits of collisionless approximations;
- baryonic gas accretion, cooling, heating, reionization, and feedback;
- galaxy assembly, chemical enrichment, and environmental variation.

**Existing support:** previous research conversations and papers include Planck 2018 parameters, CLASS, CAMB, galaxy-formation review material, dark-matter N-body methods, and multiphase circumgalactic gas.

**Open work:** consolidate a dedicated research document with a clear timeline, equations, assumptions, numerical methods, observable constraints, uncertainty, and a defined transition from cosmological structure to star-forming gas. Do not imply that the identity of dark matter or the origin of matter-antimatter asymmetry is solved.

### Gate 3 — Stellar formation, structure, evolution, and feedback

Complete the bridge from galactic gas to the stellar radiation and chemical environment of planetary systems:
- molecular-cloud thermodynamics, turbulence, gravity, magnetic fields, and fragmentation;
- prestellar cores, collapse, first hydrostatic cores, protostars, disks, accretion, and outflows;
- stellar structure and energy transport, nuclear reaction networks, and evolutionary tracks;
- mass-dependent stellar outcomes, lifetimes, winds, flares, radiation, supernovae, compact remnants, and feedback;
- stellar nucleosynthesis and the transport/recycling of newly produced elements;
- uncertainty in the initial mass function and environment-dependent star formation.

**Existing support:** research conversations cover molecular-cloud collapse, MHD, magnetic braking, protostellar disks, and IMF hypotheses. Planetary radiative-transfer and radiation documents describe downstream stellar forcing.

**Open work:** consolidate a complete stellar lifecycle model and its coupling to cosmological gas and protoplanetary disks. A star must not be represented by a spectral label alone: its time-dependent luminosity, spectrum, mass loss, activity, chemical yields, and evolutionary history provide the boundary conditions for its planets.

### Gate 4 — Protoplanetary disks and planetary-system emergence

Existing focused research now covers disk gas, dust aerodynamics, drag regimes, grain growth and fragmentation, radial drift, settling, pressure traps, streaming instability, planetesimals, pebble accretion, migration, resonances, volatile transport, and disk dispersal.

**Open work:** close the coupling to Gate 3 stellar evolution and Gate 1/0 numerical foundations; compare competing planetesimal pathways; quantify uncertainty; define benchmark cases; and specify conservative transfers from gas/dust populations to gravitationally consequential bodies. Do not guarantee streaming instability, pebble accretion, a particular planet count, or a Solar-System-like architecture.

### Gate 5 — Planet formation and early planetary evolution

Existing research covers accretion, collisions, giant impacts, differentiation, magma oceans, volatile partitioning, impact erosion, and early thermal evolution.

**Open work:** integrate orbital dynamics, collision outcomes, material equations of state, impact hydrodynamics, mass/angular-momentum/energy accounting, geochemical partitioning, and atmospheric retention/loss. The output must be a history-dependent planetary body, not a selected template.

### Gate 6 — Planetary interior, surface, atmosphere, climate, and fluids

Existing research is extensive: geodynamics, mantle convection, tectonic regimes, magnetic dynamos, mineral physics, geochemistry, reactive transport, atmosphere, weather, hydrology, cryosphere, oceans, sediment, impacts, and geophysical sensing.

**Open work:** cross-document consistency and complete coupled reservoir budgets. In particular, prove how interior heat, volatile release, atmospheric escape, radiation, climate, hydrology, surface processes, and geochemical cycling exchange mass and energy over geological time. Do not assume Earth-like plate tectonics, oceans, a magnetic field, or climate stability.

### Gate 7 — Prebiotic chemistry and the origin of life

Existing research is extensive and should be preserved. It includes connected geochemical reactors, mineral interfaces, reaction continuity, metabolism-first and RNA-world scenarios, molecular heredity, protocell selection, membranes, ion gradients, bioenergetics, electron transport, and genetic-code emergence.

**Open work:** integrate these into competing, falsifiable environmental pathways with explicit feedstock provenance, reaction kinetics, degradation, transport, concentration, compartments, energy coupling, inheritance, and population-level selection. No currently documented pathway should be described as a proven continuous route from abiotic chemistry to life. Do not introduce a life probability, guaranteed transition, fixed creature roster, or modern cellular machinery as an initial condition.

### Gate 8 — Biological evolution and ecosystems

Existing research covers cellular organization, physiology, metabolism, development, morphogenesis, genetics, sensory systems, behavior, disease, symbiosis, food webs, biogeochemical cycles, deep-time evolution, and ecosystem transitions.

**Open work:** audit the documents as a connected system. Ensure that organism traits emerge from inherited variation, development, resource/energy constraints, ecological interaction, and environmental history. Preserve extinction, stasis, specialization, simplification, convergent evolution, and alternative evolutionary outcomes. A complexity ladder is not a valid universal model.

## 4. Cross-cutting engineering work does not replace scientific completion

The Rust engine and Godot project must remain separate from claims about scientific completeness.

The current Rust core provides foundational primitives, deterministic random streams, coordinate-aware vector types, SI wrappers, fixed-step time, and a minimal runtime. It does not yet implement the domain solvers described above. The existing Godot playable slice contains useful procedural terrain and regional ecology, but its authored and reduced gameplay systems are not a complete physical universe simulator.

The following contracts apply to every future subsystem:
1. Authoritative state owner, units, frame, time scale, and validity range.
2. Inputs, outputs, initial/boundary conditions, and coupling cadence.
3. Stocks, fluxes, sources, sinks, and conservation tolerances.
4. Numerical method, stability limits, convergence and benchmark plan.
5. Fidelity tiers, information loss, uncertainty, and promotion/demotion rules.
6. Deterministic state, random-stream ownership, persistence, and schema migration.
7. CPU, memory, storage, bandwidth, and update budgets measured independently.
8. Explicit evidence status: observed, experimentally demonstrated, inferred, model-dependent, hypothesized, unresolved, or speculative.

## 5. Definition of done: research stages cannot be closed by writing a document

Each gate has distinct completion states. Do not collapse them into one checkmark.

- **Inventoried:** relevant sources and existing documents have been identified.
- **Researched:** mechanisms, equations, evidence, competing models, and open questions have been studied.
- **Cross-reviewed:** claims and assumptions have been checked against primary sources and adjacent domains.
- **Integrated:** upstream/downstream state, coupling, and conservation contracts are coherent.
- **Specified:** numerical methods, data contracts, fidelity, uncertainty, and performance budgets are defined.
- **Prototyped:** a small isolated implementation reproduces selected benchmark cases.
- **Validated:** benchmark results, convergence, conservation, and observational/experimental comparisons meet declared tolerances.
- **Implemented:** the validated subsystem is integrated into Seedrift with regression coverage and measured runtime budgets.

A document can reach the researched state without making its subsystem implementation-ready. A prototype can pass a unit test while still failing scientific validation. A visually convincing result is not a validation criterion.

A gate may be revisited when a downstream dependency reveals a missing assumption, but new topics must be tied to that dependency and must not be used to bypass an unfinished earlier gate.

## 6. Immediate work order

1. Freeze expansion into additional origin-of-life subtopics; preserve and integrate the work already completed.
2. Complete Gate 0 by reconciling the existing physical simulation, statistical mechanics, thermodynamics, fluid dynamics, numerical methods, determinism, and VVUQ research into one foundations specification.
3. Complete Gate 1 as an integrated map of fundamental laws, matter, interactions, regimes, and approximations.
4. Consolidate the existing cosmology research into a durable document and finish the missing cosmology-to-galaxy-to-star formation chain.
5. Complete the stellar lifecycle and its feedback into disk initial conditions.
6. Revisit the existing protoplanetary disk and planet-formation studies to close their upstream and downstream contracts.
7. Continue through planetary evolution, prebiotic chemistry, and biology only when their dependencies are integrated.

**Next research milestone:** Gate 0 — integrated scientific modeling and numerical foundations. The next deliverable must close and cross-reference the existing foundations rather than introduce another disconnected subject.

## 7. Repository and verification state at review time

- PR #97: open, draft, unmerged.
- Base: `main`.
- Head branch: `feature/biome-ground-cover-instancing`.
- Head SHA at review: `910b469dad6a4e78f327ef505a84c7b8536daf32`.
- The PR metadata reported mergeable at the time of this review; this is not a merge approval and does not replace current checks or review gates.
- This ledger is documentation only. No runtime solver, scientific benchmark, or game behavior was changed or validated by adding it.


## 8. Statistical-mechanics research artifact status reconciliation (2026-12-14)

The earlier artifact-integrity note above this section's history is superseded: the statistical-mechanics synthesis is present in the current `main` tree at `docs/SEEDRIFT_STATISTICAL_MECHANICS_NON_EQUILIBRIUM_THERMODYNAMICS_AND_MULTISCALE_PHYSICS_RESEARCH_2026-12-13.md`. Its most recent source-file history entry is commit `ef57f88986335aede4a059e6db84cc81c7a70238` (`docs: complete statistical mechanics foundations synthesis`); the current file blob is `f70bdc1eaf9171198180e84d71ae372c1574ff0e`.

The document covers the microscopic, kinetic/statistical, and continuum hierarchy; equilibrium and nonequilibrium thermodynamics; Knudsen and related regime indicators; fluctuations; conservation laws; constitutive closure; representation transitions; and benchmark requirements. Its own status is research synthesis and implementation specification, not an implemented solver or physical validation result. The previous instruction to recover or reconstruct an absent file is therefore no longer applicable. Gate 0 remains open pending cross-domain reconciliation, specified implementation contracts, prototypes, benchmark verification, and independent validation.


## 9. Gate 0 cross-domain mechanics and field-accounting increment (2026-12-13)

Added `docs/SEEDRIFT_HAMILTONIAN_MECHANICS_NOETHER_SYMMETRIES_FIELD_MOMENTUM_AND_CONSERVATION_CONTRACTS_RESEARCH_2026-12-13.md` after reviewing the existing physical simulation/collision, advanced physics, planetary gravity, planetary electromagnetism/MHD, fluid dynamics/MHD, coupled THMC, and statistical-mechanics documents.

### Integrated findings

- Hamiltonian mechanics supplies canonical phase-space evolution; symplectic methods are useful for suitable long-term conservative systems, but are not universal integrators and do not guarantee exact stepwise energy conservation.
- Noether's theorem relates continuous action symmetries to conserved currents/quantities under the theorem's assumptions and boundary conditions. Subsystem conservation can fail when external forcing, boundary flux, or time-dependent parameters are present.
- Newtonian gravity requires one explicit potential-energy ownership convention; do not double-count pair potential and a second field-energy estimate.
- Electromagnetic fields exchange energy and momentum with matter. Poynting flux and \(\mathbf J\cdot\mathbf E\) work must be coupled to matter energy; Lorentz force must be paired with field momentum/stress accounting.
- Continuum mechanics requires local mass, linear momentum, angular momentum, and energy balances. Angular momentum and reference-frame conventions cannot be inferred from linear momentum alone.
- Cross-domain transfers need a typed source/destination record, quantity/unit, frame, time interval, carrier, provenance, uncertainty, and numerical residual. Closed internal transfers must be applied once and balance; external boundary fluxes must be explicit.

### Gate 0 status after this increment

| Dependency | Research/specification status | Remaining closure work |
|---|---|---|
| Statistical/kinetic/continuum hierarchy | Researched | Cross-review closures and regime boundaries against each domain |
| Hamiltonian mechanics and symmetry/conservation connection | Researched | Benchmark specification and implementation-independent error contracts |
| Gravity and electromagnetic field exchange | Researched | Reconcile exact conventions with the existing domain solvers before implementation |
| Continuum momentum/angular momentum/energy accounting | Researched | Complete constitutive and discrete numerical contracts |
| Cross-domain transfer semantics | Specified at research level | Define API/data types, exactly-once semantics, and persistence/retry behavior |
| Numerical stability, convergence, and residual tolerances | Incomplete | Unified error-budget and timestep policy |
| Deterministic/stochastic semantics | Incomplete | Event ordering, random stream ownership, replay/platform scope |
| Constitutive model/data provenance | Incomplete | Versioned model registry, validity ranges, calibration and uncertainty |
| Integrated VVUQ | Incomplete | Analytical/experimental benchmark matrix and acceptance thresholds |

**Decision:** Gate 0 remains open. The next work must reconcile numerical error budgets, deterministic/stochastic semantics, constitutive-model provenance, and VVUQ with the new exchange contract. Do not proceed to a new independent domain topic or declare a universal solver.

This is a research and architecture update only. No runtime physics solver, conservation API, or scientific benchmark was implemented or validated by this commit.


## 10. Gate 0 numerical error, stability and convergence increment (2026-12-13)

Added \`docs/SEEDRIFT_NUMERICAL_ERROR_BUDGETS_STABILITY_CONVERGENCE_AND_MULTIPHYSICS_SOLVER_CONTROL_RESEARCH_2026-12-13.md\` after reviewing the existing simulation architecture/fidelity budgets, geophysical uncertainty/reproducibility research, statistical-mechanics hierarchy, and mechanics/conservation contract.

### Integrated findings

- Numerical error is multidimensional: spatial, temporal, nonlinear/linear solve, coupling/splitting, stochastic sampling, roundoff, conservation residual, and admissibility errors must be separated from model-form and input uncertainty.
- Local truncation error is not global error; adaptive local error control does not replace independent temporal refinement and validation.
- Absolute and relative tolerances must be dimensional and variable-specific; tolerances must be related to physical quantities of interest.
- Stability and accuracy are distinct. CFL bounds are method/system-specific and do not establish accuracy. Implicit stability does not permit arbitrary inaccurate timesteps.
- Stiff chemistry/thermal/diffusion systems may require implicit, IMEX, stabilized, or exponential methods selected from the actual equations and regime.
- Spatial convergence needs systematic mesh/particle refinement and monitored quantities of interest. Richardson extrapolation/GCI requires an asymptotic refinement regime and is not valid for every discontinuous/chaotic output.
- Conservation, positivity, entropy admissibility, and accuracy are separate numerical properties. Arbitrary clipping must not conceal invalid states or conservation loss.
- Multiphysics coupling introduces lag/splitting/subcycling error; exchange epochs, interpolation, flux residuals, and iteration convergence must be recorded.
- Chaotic systems need declared reproducibility scope: bitwise, numerical, statistical, or scientific. Long-term exact trajectory equality is not always a meaningful validation criterion.
- Scheduler work limits cannot silently discard physical elapsed time. Failed steps must rollback before retry; state transfers and stochastic draws must not duplicate.

### Gate 0 status

| Dependency | Status | Remaining work |
|---|---|---|
| Statistical/kinetic/continuum hierarchy | Researched | Cross-review model closures and validity boundaries |
| Hamiltonian mechanics and conservation connection | Researched | Prototype/benchmark numerical behavior |
| Cross-domain exchange semantics | Specified at research level | Data/API design and exactly-once persistence |
| Numerical error taxonomy and solver control | Researched/specification | Implement selected benchmark prototypes and acceptance thresholds |
| Deterministic/stochastic semantics | Incomplete | Event ordering, RNG ownership, retry semantics, platform scope |
| Constitutive model/data provenance | Incomplete | Versioned registry, validity ranges, calibration, uncertainty |
| Integrated VVUQ benchmark matrix | Incomplete | Cross-domain acceptance criteria and experimental/observational comparisons |

**Decision:** Gate 0 remains open. The next work must define deterministic and stochastic execution semantics and connect them to transaction rollback, adaptive stepping, event ordering, random-stream ownership, save/restore, and platform reproducibility. Then reconcile constitutive model provenance and integrated VVUQ. Do not jump to another independent scientific domain.

This is research and specification only. No runtime solver, deterministic event engine, benchmark implementation, or scientific validation was added by this commit.


## 11. Gate 0 deterministic/stochastic execution and reproducible replay increment (2026-12-13)

Added \`docs/SEEDRIFT_DETERMINISTIC_STOCHASTIC_EXECUTION_EVENT_ORDERING_RANDOM_STREAMS_AND_REPRODUCIBLE_REPLAY_RESEARCH_2026-12-13.md\` after reviewing the current Rust core and the existing simulation, uncertainty, event-sourcing, and numerical-control research.

### Existing implementation baseline verified

- \`engine/crates/seedrift-core/src/random.rs\`: SplitMix64 algorithm v1; explicit mutable state save/restore; deterministic \`for_entity(WorldId, EntityId, stream_id)\`; reference-vector, restore, identity separation, range and floating sample tests.
- \`engine/crates/seedrift-core/src/identity.rs\`: stable ordered 128-bit world/entity/frame IDs.
- \`engine/crates/seedrift-core/src/runtime.rs\`: fixed-step tick coordinator.
- \`engine/crates/seedrift-core/src/time.rs\`: bounded catch-up while retaining unprocessed simulation debt.
- No general event queue, counter-based RNG, transaction rollback, stochastic reaction solver, or PDES implementation was established by this source review.

### Integrated findings

- Separate physical stochasticity from Monte Carlo/numerical randomness, procedural variation, and randomized tie-breaking.
- Keep RNG v1 behavior and saved-state compatibility; do not silently change existing world generation or stream semantics.
- Mutable streams remain sensitive to call order within their owner. Counter-based generators such as Philox/Threefry are candidates for stable addressable parallel draws, but require canonical domain-separated key/counter encoding and statistical validation.
- Random addresses must use world/scenario/domain/entity/process/event/draw/replication identities, never worker/thread/queue order or wall-clock time.
- Stable event identity and physical causality are different. Simultaneous non-commuting events require joint physical resolution, a justified model priority, or explicitly modeled probabilistic ordering; arbitrary scheduler tie-breaks can bias outcomes.
- Conservative PDES is the safer first prototype. Optimistic Time Warp requires complete state/event history, rollback, output cancellation, and rollback-safe randomness.
- SSA, tau-leaping, and SDEs have different stochastic semantics. Rejected/reduced steps require method-specific random coupling; Brownian bridges are relevant to suitable SDE path refinement, not a universal stochastic retry rule.
- Checkpoints need pending events, model/RNG versions, random addressing policy, solver/adaptive state, coupling epochs, and a consistent transaction boundary.
- Define R0–R4 scopes: reconstructable configuration, deterministic replay, numerical reproducibility, statistical reproducibility, scientific reproducibility. Do not promise cross-platform bitwise identity without a supported platform matrix and evidence.

### Gate 0 status

| Dependency | Status | Remaining work |
|---|---|---|
| Statistical/kinetic/continuum hierarchy | Researched | Cross-domain closure review |
| Mechanics and conservation contracts | Researched/specification | Prototype and benchmarks |
| Numerical error/stability/convergence | Researched/specification | Prototype and acceptance thresholds |
| Deterministic/stochastic semantics | Researched/specification | RNG selection, event engine, checkpoint/replay prototypes |
| Constitutive model/data provenance | Incomplete | Versioned registry, validity ranges, calibration and uncertainty |
| Integrated VVUQ benchmark matrix | Incomplete | Cross-domain acceptance criteria and observation/experiment comparisons |
| Event-specific stochastic path coupling | Incomplete | SSA/tau-leap/SDE method-specific validation |

**Decision:** Gate 0 remains open. The next dependency is constitutive-model and material-property provenance: how every equation closure, material property, reaction rate, EOS, opacity, transport coefficient, and biological/chemical parameter is identified, calibrated, versioned, bounded by validity conditions, and connected to uncertainty. Then integrate those contracts into a single VVUQ acceptance matrix. No new scientific domain should be started before these foundational contracts are reconciled.

This increment is research/specification only. It does not implement a counter-based RNG, event engine, rollback, PDES, stochastic solver, checkpoint system, or reproducibility test suite.


## 12. Integrated VVUQ acceptance and correlated-uncertainty increment (2026-12-13)

Added `docs/SEEDRIFT_GATE0_INTEGRATED_VVUQ_PHYSICAL_MODEL_ACCEPTANCE_FRAMEWORK_2026-12-13.md`. It consolidates conceptual/mathematical assessment, code and solution verification, validation, uncertainty propagation, sensitivity, conservation/admissibility, coupled-model transitions, stochastic reproducibility, extrapolation restrictions, and run provenance into one acceptance matrix. It includes quantitative contracts for dimensional analysis, balance residuals, algebraic residuals, observed convergence order, covariance propagation, and multivariate validation comparisons. It also defines domain-specific acceptance profiles rather than imposing one universal tolerance.

Primary references were checked against the active NASA-STD-7009B standard and its 2026 implementation handbook, ASME's current VVUQ standards portfolio and V&V 20 scope, and NIST TN 1297 uncertainty propagation guidance. The framework explicitly distinguishes code verification, solution verification, validation, and fitness for use.

### Rust core increment

Updated `engine/crates/seedrift-core/src/provenance.rs` with an immutable `CorrelatedUncertainty` value:
- binds covariance rows/columns to unique parameter identities and declared SI units;
- validates non-empty and matching dimensions, non-empty identities/units, finite matrix values, and finite non-negative relative tolerance;
- checks covariance symmetry within the declared relative tolerance;
- checks positive semidefiniteness using a symmetric Jacobi eigenvalue iteration;
- exposes read-only parameter identities, unit declarations, and matrix accessors;
- does not perform unit conversion or covariance propagation.

Regression tests cover a valid correlated matrix, duplicate identities, shape errors, asymmetry, negative variance, and a symmetric but non-positive-semidefinite matrix. The scalar `Uncertainty` enum remains a per-parameter uncertainty representation; cross-parameter covariance is separate.

### Gate 0 status update

| Dependency | Status | Remaining work |
|---|---|---|
| Statistical/kinetic/continuum hierarchy | Researched | Cross-domain closure review and benchmark |
| Mechanics and conservation contracts | Researched/specification | Executable prototypes and acceptance thresholds |
| Numerical error/stability/convergence | Researched/specification | Method-family benchmarks and measured error budgets |
| Deterministic/stochastic semantics | Researched/specification | Event engine, stochastic solvers, checkpoint/replay prototypes |
| Constitutive model/data provenance | Research + initial Rust contracts | Versioned model registry, typed units, calibration and validity predicates |
| Correlated parameter uncertainty | Initial Rust representation | Propagation, provenance linkage, larger-matrix numerical tests |
| Integrated VVUQ acceptance matrix | Specified | Implement executable evidence tracking and domain-specific benchmark suite |
| Event-specific stochastic path coupling | Incomplete | SSA/tau-leap/SDE method-specific validation |

**Decision:** Gate 0 remains open. The covariance type is a validated data contract, not a complete UQ system. The integrated VVUQ matrix is specified, not yet enforced by a benchmark harness. Next, verify the Rust covariance implementation under CI, then add a minimal benchmark harness and a typed immutable model/run manifest. Do not begin universe generation or claim Gate 0 completion.



### Verification result for the Rust covariance increment

The Rust Core workflow for commit `c96bf7f89704c373107146458bf7d55978fe12ed` completed successfully:
- `cargo fmt --all -- --check`: passed.
- Workspace tests: passed (40 tests, 0 failures).
- `cargo clippy --workspace --all-targets -- -D warnings`: passed.

The preceding CI attempts exposed formatting and two Clippy `needless_range_loop` warnings; both were corrected in subsequent direct commits to `main`. The successful run verifies formatting, compilation/tests, and linting for the covariance contract. It does not validate the covariance algorithm against an independent numerical library, establish the accuracy of a full uncertainty-propagation pipeline, or close Gate 0.


## 8. Follow-up foundation research — 2026-12-13

Two additional upstream studies have now been committed directly to `main`:

- `SEEDRIFT_QUANTUM_MECHANICS_FIELD_THEORY_EFFECTIVE_THEORIES_AND_METAPHYSICS_BOUNDARY_RESEARCH_2026-12-13.md` consolidates quantum mechanics, quantum field theory, EFT validity, open quantum systems, quantum-cosmology proposals, and a strict separation between empirical physics and metaphysical argument.
- `SEEDRIFT_NUCLEAR_PHYSICS_REACTION_NETWORKS_STELLAR_BURNING_AND_BIG_BANG_NUCLEOSYNTHESIS_RESEARCH_2026-12-13.md` consolidates nuclear binding and reaction Q-values, thermally averaged rates, stiff reaction networks, BBN, stellar burning, radioactive decay, data provenance and verification requirements.

The nuclear study uses the Particle Data Group's 2025 BBN review and NIST CODATA 2022 constants. The Q-value example is explicitly a unit-conversion demonstration, not a fabricated measured reaction. BBN's overall agreement for several light-element abundances and the unresolved lithium problem are kept distinct.

### Updated dependency status

| Dependency | Status | Remaining work |
|---|---|---|
| Quantum mechanics and QFT foundations | Research synthesis committed | Independent source audit; benchmarked quantum solver |
| EFT and regime validity | Research synthesis committed | Typed regime metadata and model matching |
| Metaphysics boundary | Research distinction committed | Separate argument/evidence register; no empirical status inflation |
| Nuclear reaction physics | Research synthesis committed | Versioned nuclide data, rate library, stoichiometric kernel |
| BBN | Research synthesis committed | Validated cosmological background, weak rates, stiff network, PDG benchmark |
| Stellar nucleosynthesis | Research synthesis committed | Stellar structure/transport coupling and yield benchmarks |
| Gate 0 | Open | Executable benchmark harness, model/run manifest, domain acceptance evidence |

These documents expand the research foundation; they do not close Gate 1, Gate 2 or Gate 0. The website's research build indexes Markdown files from `docs/` automatically. The PDG 2025 BBN review has also been added to the curated primary-literature section.

**Next dependency:** complete analytic radioactive-decay and decay-chain benchmarks, then implement mass-data provenance and reaction-rate contracts before any BBN or stellar network.


## 9. Cosmology and nuclear-kernel implementation update — 2026-12-13

A dedicated Gate 2 study has now been added:

- `SEEDRIFT_COSMOLOGICAL_EXPANSION_PRIMORDIAL_PERTURBATIONS_AND_STRUCTURE_FORMATION_RESEARCH_2026-12-13.md` covers the FLRW background, primordial perturbations, CMB/recombination, BAO, linear growth, dark-matter structure, baryonic gas assembly, reionization, validation observables, and the solver hierarchy.
- The source synthesis distinguishes Planck 2018 base-ΛCDM constraints from DESI Year 1 and DESI DR2 results. It requires exact dataset/likelihood combinations and posterior provenance; it does not promote dataset-dependent evolving-dark-energy preferences into settled physics.
- CLASS and CAMB are designated as independent reference implementations for future solver validation, not as proof that Seed Rift already has a native cosmology solver.

The first nuclear bookkeeping kernel is also committed in Rust:

- `engine/crates/seedrift-core/src/nuclear.rs` defines integer nuclide identity, positive reaction multiplicities, and exact baryon-number/electric-charge checks for strong/electromagnetic nuclear reactions.
- Weak reactions are intentionally excluded until explicit lepton species and lepton-number accounting exist.
- No evaluated nuclear masses, Q-value engine, reaction-rate database, decay solver, or BBN implementation is claimed.

### Updated dependency status

| Dependency | Status | Remaining work |
|---|---|---|
| Cosmological expansion and structure-formation research | Dedicated synthesis committed | Independent source audit; posterior/likelihood pinning; executable FLRW and reference-comparison harness |
| Nuclear nuclide identity and reaction conservation | Initial Rust contract committed | Rust CI pass; analytic decay/chain benchmarks; overflow and edge-case tests |
| Nuclear masses and Q-values | Research only | Mass convention, evaluated data provenance, uncertainty, dimensional implementation |
| Cosmological perturbation solver | Research only | CLASS/CAMB reference grid and validated native implementation decision |
| Gate 2 | Research consolidation advanced | Validated background → perturbation → nonlinear gravity → baryonic gas chain |

The new cosmology document is indexed automatically by the research-library build from `docs/`. No universe-generation stage is authorized by these increments; the upstream scientific gates remain open.


## 10. Radioactive decay foundation — 2026-12-13

A dedicated decay research synthesis is committed:

- `SEEDRIFT_RADIOACTIVE_DECAY_BATEMAN_CHAINS_AND_EVALUATED_NUCLEAR_DATA_RESEARCH_2026-12-13.md` derives the exponential decay law, the statistical interpretation, two-member Bateman chain equations, branch accounting, decay-product conservation requirements, and ENSDF/IAEA/NNDC data provenance.
- It distinguishes expected-population evolution from stochastic individual decay events and requires separate validation for deterministic and stochastic engines.
- It records that half-life alone is not a full decay scheme and that ground/isomeric states, multiple branches, radiation data, and missing uncertainties must remain explicit.

The Rust nuclear kernel now also includes `RadioactiveDecay`:

- finite, strictly positive half-life validation in seconds;
- expected remaining and decayed fractions under a constant decay rate;
- expected remaining population, explicitly an ensemble mean;
- `exp_m1` evaluation for stable small-time decayed fractions;
- tests for zero time, one and multiple half-lives, small-time behavior, large-time underflow, invalid values, linear population scaling, monotonicity, and semigroup consistency.

This does **not** yet implement stochastic decay-event sampling, Bateman chains, branching, radiation energy deposition, evaluated nuclear-data ingestion, or uncertainty propagation.

| Dependency | Status | Remaining work |
|---|---|---|
| Single-state analytic radioactive decay | Initial deterministic expectation kernel committed | CI pass; independent numerical/reference audit |
| Two-member Bateman chain | Analytic Rust implementation committed | CI pass; independent equal/near-equal-rate reference audit; explicit multi-branch networks |
| Evaluated decay data | Source/provenance research committed | Pin ENSDF/IAEA snapshot; import schema; preserve branches and isomer states |
| Decay uncertainty | Requirements specified | Propagate half-life/branch uncertainty and represent limits/missing values |
| Nuclear reaction network | Research + identity/conservation kernel | Rate laws, mass data, weak reactions/leptons, stiff solver and benchmarks |


The nuclear kernel has advanced to the analytic two-member Bateman chain:

- `two_member_decay_chain` evolves parent and daughter expected populations for constant decay constants and a declared branch fraction.
- It uses the analytic equal-rate limit and `expm1`-based forms on either side of the equal-rate case to avoid a naive near-equal denominator cancellation.
- Tests cover equal rates, unequal rates, near-equal continuity, zero branching, stable nuclides, and invalid inputs.
- This two-member function represents only one daughter branch. It does not account for all other daughter channels, emitted leptons/radiation, or energy deposition; it is not yet a general decay-network solver.


## 13. Multi-branch radioactive decay network research — 2026-12-13

Added `docs/SEEDRIFT_MULTIBRANCH_RADIOACTIVE_DECAY_NETWORKS_WEAK_PROCESS_ACCOUNTING_AND_NUMERICAL_ACCEPTANCE_RESEARCH_2026-12-13.md`.

This study extends the decay foundation from a single parent/daughter pair toward evaluated nuclear transformation networks. It specifies:

- nuclear-state identity that distinguishes ground states and metastable isomers;
- branch records as transitions to complete product sets, including emitted particles and radiation;
- explicit completeness status for partial decay schemes, without silently renormalizing missing branches;
- constant-rate expected-population network equations and their matrix sign convention;
- weak-process charge, baryon, and lepton accounting with explicit particle/antiparticle identities;
- separation of deterministic ensemble expectations from stochastic individual decay histories;
- exact-oracle, triangular-network, competing-branch, stiff-network, positivity, conservation, and refinement acceptance tests;
- pinned ENSDF/IAEA/NNDC and mass-evaluation provenance, atomic-versus-nuclear mass conventions, Q-value uncertainty, and correlated input uncertainty.

**Implementation status:** research/specification only. No multi-branch network data model, weak-particle accounting implementation, general network matrix solver, evaluated-data importer, or Q-value engine has been added. The existing analytic decay kernels remain narrow verification components.

### Verification status

- The previous Rust Core run for `aef3c4f` failed at formatting checks; this is why the decay implementation must not be described as passing.
- Formatting corrections were committed directly to `main` in `a8ac952` and `ec092df`.
- For `ec092df`, Rendered Visual Review completed successfully. Rust Core and Build and Release were still pending at the last workflow poll; no passing result is claimed.
- The subsequent research-document commit `34e7fac` is documentation-only and does not establish a code verification result.

**Next work:** obtain a completed Rust Core result for the corrected source, then independently verify the Bateman implementation's limiting behavior and add the smallest complete branch/product representation before attempting a general solver.


## 14. Nuclear decay CI correction — 2026-12-13

The first corrected-source CI run (`ec092df`) confirmed that formatting passed and all 67 workspace tests passed, but Clippy rejected one unnecessary `i32` cast in the integer-half-life test. The issue was fixed in `engine/crates/seedrift-core/src/nuclear.rs` by making the loop index explicitly `i32` and removing the redundant cast.

Commit: `920494d55b231c97ca3054b8a1ec20474cf462c4` — `Fix decay test Clippy cast`.

**Rust Core workflow run 113 passed** for this commit. This verifies:
- `cargo fmt --all -- --check`;
- `cargo test --workspace` (67 tests passed, 0 failed);
- `cargo clippy --workspace --all-targets -- -D warnings`.

The earlier run 112 must remain recorded as failed; it was not a successful verification. The new run 113 is the successful verification for the corrected source. Build and Release and Rendered Visual Review were still running at the time of this ledger update; their results are not inferred from Rust Core.

This closes the immediate formatting/lint/test blocker for the single-state and two-member analytic decay kernels. It does not constitute independent scientific validation against an external reference implementation, nor does it implement a multi-branch network.


## 15. Multi-branch decay product conservation implementation — 2026-12-13

The Rust core now has a typed, branch-level product conservation validator in `engine/crates/seedrift-core/src/decay_scheme.rs`.

Implemented contract:

- Nuclear-state products contribute integer (A=Z+N) and nuclear charge (Z).
- Neutrons/protons and antinucleons have signed baryon-number contributions; charged baryons also contribute signed electric charge.
- Electrons/positrons contribute signed electric charge and electron-flavor lepton number.
- Electron neutrinos/antineutrinos contribute signed electron-flavor lepton number.
- Photons contribute zero to these additive totals.
- Each branch can be checked against one parent state for baryon number, electric charge, and electron-flavor lepton number using exact integer arithmetic.
- The public API names the lepton quantity `electron_flavor_lepton_number` and the corresponding error `ElectronFlavorLeptonNumberNotConserved`, making its scope explicit.

**Scientific boundary:** this is local decay-vertex flavor bookkeeping. It does not model neutrino flavor oscillation, neutrino mass eigenstates, Majorana neutrinos, muon/tau flavors, or general lepton-number-violating processes. Electron capture is not accepted by the final-products-only validator because its captured electron belongs on the initial side and requires explicit atomic/ionic-state treatment. The validator is not a complete physical admissibility test: angular momentum, parity, energy thresholds/Q values, excitation energies, and atomic effects remain outside it.

Added acceptance tests cover beta-minus and beta-plus product sets, isomer-to-ground gamma transition, neutron emission, and independent baryon, electric-charge, and electron-flavor-lepton-number violations.

**Verified source commit:** `9808619b6124f880d0762446685268bf649ccf67` — `Format electron-flavor conservation code`.

**Rust Core workflow run 125 passed**:
- `cargo fmt --all -- --check`;
- `cargo test --workspace`: 82 passed, 0 failed;
- `cargo clippy --workspace --all-targets -- -D warnings`.

The first implementation/rename attempts exposed formatting-only CI failures; they were corrected before this passing run. The failed runs are not counted as successful verification.

| Dependency | Status | Remaining work |
|---|---|---|
| Nuclear-state identity and explicit decay products | Implemented; Rust Core verified | Attach source provenance and excitation-energy metadata |
| Branch probability/completeness validation | Implemented; Rust Core verified | Import pinned evaluated schemes and compare source rounding/uncertainties |
| Branch-level baryon/charge/electron-flavor accounting | Implemented; Rust Core verified | Add explicit incoming participants for electron capture; broaden particle/flavor model carefully |
| Constant-rate multi-branch network | Generator/operator implemented; Rust Core CI passed (89 tests) | Add exact finite-time oracles, positivity/accounting checks, and stiffness/refinement benchmarks before a time integrator |
| Evaluated masses and Q values | Research only | Versioned mass tables, convention-safe Q engine, uncertainty propagation |
| Stiff decay/reaction network solver | Not implemented | Select method only after exact-oracle and refinement benchmark suite |

No general decay-network solver, evaluated-data importer, Q-value engine, or nucleosynthesis simulator is claimed.


## 16. Constant-rate radioactive decay network operator — 2026-12-13

Implemented `engine/crates/seedrift-core/src/decay_network.rs` and exported its public types from `lib.rs`.

The operator constructs the constant-rate expected-population matrix with the explicit convention `A[daughter_row][parent_column]` for \(d\mathbf N/dt=A\mathbf N\). It requires a scheme for every unstable tracked state, rejects schemes on stable states, validates each branch against the currently supported local conservation contract, and maps all nuclear-state products to tracked nodes. Incomplete branch schemes preserve the omitted probability as an untracked sink; known branches are never silently renormalized.

Added tests cover a one-step decay derivative, competing branches to distinct ground/isomer states, incomplete-scheme sink accounting, missing/invalid schemes, invalid population vectors, and untracked daughter rejection.

**Verification:** Rust Core workflow run `49094420631` passed on source commit `280808c89498e8e87d3259bd660103cbb29daf4f`: formatting check passed, workspace tests passed (89 passed, 0 failed), and Clippy passed with warnings denied.

**Implementation boundary:** this is a matrix/operator assembly and derivative evaluation API, not a time integrator. Finite-time propagation, stiff solver selection, positivity under integration, exact-oracle comparisons, refinement, and independent reference-solver validation remain open. Electron capture and other processes outside the present local product vocabulary remain unsupported.

| Dependency | Status | Remaining work |
|---|---|---|
| Constant-rate multi-branch network operator | Implemented; CI verification pending | Run Rust Core workflow; add exact propagation oracles and validated stiff integration only after benchmark design |


## 17. AME2026/NUBASE2026 mass-data and Q-value research — 2026-12-13

Added `docs/ISOVYRA_AME2026_NUBASE2026_MASS_PROVENANCE_Q_VALUES_AND_UNCERTAINTY_RESEARCH_2026-12-13.md`.

Research findings:
- Official ANL/AMDC pages list AME2026 data files (`mass_1.mas26`, rounded masses, reaction-energy tables, and covariance data) and NUBASE2026 (`nubase.mas26`).
- AME2026 Part I/II and NUBASE2026 journal pages currently list an online publication date of 2026-12-15, which is later than this review date. The official data listing is therefore preserved as an early-release/announced snapshot dated 2026-12-13; the publication metadata must be refreshed after the stated date.
- The research establishes neutral-atomic versus bare-nuclear mass conventions; beta-minus, beta-plus, electron-capture, alpha, neutron-separation and proton-separation Q-value formulas; isomer excitation treatment; and covariance-aware uncertainty propagation.
- The research specification explicitly rejects silent zero-covariance assumptions and unrestricted generic mass sums with incompatible electron bookkeeping.

**Historical implementation status at the time of this section:** the mass-record and formula-specific Q-value APIs had not yet been implemented. This status was superseded by sections 18 and 25 below. The AME/NUBASE source importer and full covariance archive parser remain unimplemented.


## 18. Neutral-atomic beta-decay Q-value kernels — 2026-12-13

Implemented `engine/crates/seedrift-core/src/mass.rs` and exported its API.

The first mass-energy laboratory API now provides:
- provenance-bearing mass records with explicit `NeutralAtom`, `BareNucleus`, and `FreeParticle` convention tags;
- evaluation and data-status labels, including extrapolated estimates;
- neutral-atomic beta-minus, beta-plus, and electron-capture Q-value calculations;
- the mandatory beta-plus `2 m_e c^2` correction;
- transition (Z,A) validation and rejection of incompatible mass conventions;
- optional parent/daughter covariance propagation;
- no uncertainty output when covariance or either mass uncertainty is missing, rather than silently assuming independent inputs.

**Verification:** Rust Core workflow run `49094987149` passed on source commit `a9a85fc79eb8469940f9a70410c9c701096edb00`: formatting passed, 96 workspace tests passed, and Clippy passed with warnings denied.

**Historical remaining list:** alpha/separation Q-value kernels were subsequently added and verified in section 25. Fixed-width source import, full covariance archive parsing, atomic-to-nuclear conversion, CODATA constant uncertainty propagation, and external evaluated-data comparison remain open.


## 19. AME2026 fixed-width atomic-mass parser — 2026-12-13

Implemented `engine/crates/seedrift-core/src/ame2026.rs` and exported `parse_ame2026_mass_table`.

The parser is explicitly tied to the AME2026 file layout. It reconstructs neutral atomic mass from the integer-u and fractional-micro-u fields, converts uncertainty from micro-u, validates (Z,N,A), preserves source line number and element symbol, and marks `#` estimates as extrapolated. It does not parse NUBASE2026 or the covariance ZIP and does not import the full data table into the repository.

**Verification:** Rust Core workflow run `49095355593` passed on source commit `d0ed0b6027ba480eaf499d18b05d8478ed528198`: formatting passed, 99 tests passed, and Clippy passed with warnings denied.

**Historical next step:** the versioned NUBASE raw-state parser was subsequently implemented and expanded in sections 20, 22, 23, and 24. Full-table audit and source-pinned importer work remain open.


## 20. NUBASE2026 evaluated-state metadata parser — 2026-12-13

Implemented `engine/crates/seedrift-core/src/nubase2026.rs` and extended `NuclearStateId` with an evaluated raw-code identity variant.

The parser preserves A/Z/state index and symbol, explicit m/n isomer identity, ambiguous evaluated state codes, mass excess and excitation fields in keV, estimate markers, half-life text/unit/uncertainty, spin/parity, ENSDF year, isomer-order flags, raw decay data, and source line number. It does not infer decay probabilities, convert half-life units, or construct branch schemes from the raw decay field.

**Verification:** Rust Core workflow run `49095665253` passed on source commit `10af0ee72892e496ab432586b8da48503db4aaeb`: formatting passed, 103 tests passed, and Clippy passed with warnings denied.

**Historical remaining list:** half-life normalization and conservative decay-field grammar were subsequently implemented in sections 22–24. Full-table audit, authoritative direct-versus-inferred provenance, and evidence-backed decay-mode-to-product mapping remain open.


## 21. Legacy Godot prototype visual review — 2026-12-13

The visual-review workflow completed successfully and captured startup, planetary-wrap, and movement frames at 1280×720 under the ISOVYRA project name.

**Capture pass is not visual acceptance.** The screenshots still expose a game-oriented HUD (task/objective, locked loadout, rank, biome and charted-progress indicators, specimen card) with crowded top-edge controls. This is not accepted as the scientific interface and does not validate a physical planet, biosphere, or universe simulation. Findings and the required scientific-inspector direction are recorded in `docs/ISOVYRA_LEGACY_GODOT_PROTOTYPE_VISUAL_REVIEW_2026-12-13.md`.

The latest visual-review run (`49096197967`) no longer reports ObjectDB leaks after the runner removes/frees the main scene and waits two frames. The compatibility renderer still cannot set V-Sync; this is an environment warning, not a capture failure.

The scientific website and Rust core remain the primary research workbench. The Godot prototype must not be presented as the validated simulation.


## 22. NUBASE2026 half-life and decay-field metadata — 2026-12-13

### Half-life normalization

Implemented in `engine/crates/seedrift-core/src/nubase2026.rs` and exported through the Rust core API. The parser distinguishes stable, finite, and unparsed half-lives; normalizes supported units to SI seconds; preserves original text/unit/uncertainty; and retains estimated (`#`) and approximate (`~`) flags. Supported units cover the subsecond yoctosecond/zeptosecond/attosecond through ordinary time units and SI-scaled years. Limit notation is not coerced into an exact value. A non-scalar uncertainty annotation does not erase an otherwise valid central half-life.

**Verification:** Rust Core run `49096864137`, source commit `e78e14190192882c2aa2283690cf347301dedebb`: formatting passed, 110 workspace tests passed, and Clippy passed with warnings denied.

### Decay-mode and abundance metadata

A conservative semicolon-token parser now retains each raw datum, mode label, intensity syntax, and optional bracket annotation. It distinguishes `IS` isotopic abundance from decay modes and recognizes exact, approximate, less-than, greater-than, unknown, and unspecified intensity forms. Trailing uncertainty digits remain raw text; they are not converted to absolute uncertainty by guesswork.

**Verification:** the NUBASE decay-metadata parser is now included in a passing Rust Core workflow. The final source commit for this increment is `0ace570520c688c65db3e108ca7b381cc1c4c3d8`; workflow run `49097797094` passed formatting, all 117 workspace tests, and Clippy with warnings denied. The cancelled and failed intermediate runs are not counted as passing verification.

### Scientific boundary

The NUBASE ASCII header warns that some final branch intensities are inferred as the remainder to 100%. The ASCII rows do not provide a reliable per-token inferred-vs-direct flag. Therefore this parser does not claim every numeric intensity is a direct measurement, does not infer omitted modes, does not renormalize partial branch sets, and does not construct daughter-product inventories or `DecayBranchScheme` transitions. Those steps require explicit provenance and evaluated transition-product semantics.


## 23. NUBASE2026 source-row integration verification — 2026-12-13

Added source-row integration tests using verbatim records from the official NUBASE2026 ASCII table, rather than relying only on isolated parser helper inputs. The fixtures exercise:
- a yoctosecond resonance record;
- a (^{40}mathrm{K}) gigayear record with isotopic abundance and multiple decay branches;
- a (^{128}mathrm{Te}) yottayear record;
- a multi-branch (^{14}mathrm{Be}) record with a less-than intensity limit.

The first integration-test attempt exposed a test-fixture separator mistake (literal backslash-n instead of newline), not a parser defect. The fixture was corrected and the complete suite then passed.

**Verified source commit:** `0ace570520c688c65db3e108ca7b381cc1c4c3d8`.

**Rust Core workflow run 49097797094 passed:**
- `cargo fmt --all -- --check`;
- `cargo test --workspace`: 117 passed, 0 failed;
- `cargo clippy --workspace --all-targets -- -D warnings`.

**Authoritative source semantics:** the official NUBASE2026 ASCII header documents the fixed-width columns, supported state-symbol classes, time units, and the fact that some final branch intensities are inferred by remainder subtraction in the ASCII file. The implementation preserves raw evaluated data and does not invent a per-branch direct/inferred flag that the ASCII representation does not carry. Cite the original evaluation paper, F. G. Kondev et al., *The NUBASE2026 Evaluation of Fundamental Nuclear Physics Properties*, Chinese Physics C 50 (2026) 120001, DOI 10.1088/1674-1137/aebced, when using the data.

**Remaining:** audit all 6,197 source rows for unhandled decay-field grammar; obtain structured provenance for direct versus inferred intensities; add transition/product mapping and branch-completeness validation against evaluated schemes; then implement a source-pinned data importer. No complete NUBASE importer or general decay-network solver is claimed.


## 24. NUBASE2026 decay-field grammar expansion — 2026-12-13

Reviewed the official NUBASE2026 ASCII header and representative source rows for approximate intensities, unknown branches, upper/lower limits, scientific notation, asymmetric uncertainty annotations, state-specific bracket annotations, isotopic abundances, and multi-branch records.

Added regression tests in `engine/crates/seedrift-core/src/nubase2026.rs` for:
- `B+~100`, `B+p=?`, `p~0`, and `SF ?`;
- `e+<5.7e-6` scientific-notation limit;
- `B+3p=0.029 +38-19` raw asymmetric uncertainty;
- `B-=100[gs=0,m=100]` state-specific annotation.

Updated the AME/NUBASE research document with the observed grammar, source citations, and the distinction between ASCII remainder-derived branch intensities and direct measurements.

**Source commit:** `b5d4fcb14e7100af7381fb50e2a003b51f7044a1` (tests); `c9cb7239d30af9c4383182df1b94133b60d3d7a9` (research documentation).

**Verification:** Rust Core run `49098251924` passed on final source commit `e3e1bb1cd85b92d6ecc7a8ca899f0c56181122c3`: `cargo fmt --all -- --check` passed; `cargo test --workspace` passed **120 tests, 0 failed**; and `cargo clippy --workspace --all-targets -- -D warnings` passed. This run includes the grammar tests introduced in `b5d4fcb14e7100af7381fb50e2a003b51f7044a1` and the subsequent formatting-only corrections.

**Remaining:** perform a reproducible complete-row audit against the exact official source bytes, record a SHA-256-pinned source manifest, then map evaluated modes to product/state inventories. The current online source inspection confirms the header and representative notation but does not yet constitute a full programmatic audit of every data row.


## 25. Alpha-decay and nucleon-separation mass kernels — 2026-12-13

Added formula-specific Rust kernels in `engine/crates/seedrift-core/src/mass.rs` and exported them from the crate:
- `alpha_decay_q_value`: neutral parent, daughter, and helium-4 atomic masses;
- `neutron_separation_energy`: neutral parent/daughter masses plus a free-neutron mass;
- `proton_separation_energy`: neutral parent/residual masses plus a neutral hydrogen-1 atom;
- explicit ground-state and (Z,A) transition validation;
- three-input covariance propagation using all three pairwise covariance terms, rejecting invalid covariance matrices and leaving uncertainty unavailable when any required input is missing.

The regression suite covers nonzero alpha-decay and neutron/proton separation formula oracles, a negative neutron-separation result that remains signed, particle identity, mass conventions, nonzero three-input covariance cross terms, incomplete uncertainty, and rejection of a non-positive-semidefinite covariance matrix. These are controlled formula tests, not yet comparisons against evaluated AME2026 nuclide values.

**Verification:** Rust Core workflow run `49102186172` passed on source commit `789d61e74a7df5995825271013a2fe958dccc169`: `cargo fmt --all -- --check` passed; `cargo test --workspace` passed **127 tests, 0 failed**; and `cargo clippy --workspace --all-targets -- -D warnings` passed.

**Remaining:** benchmark alpha/Q and separation energies against pinned AME2026 evaluated reaction-energy data; pin source files and covariance data with hashes and retrieval metadata; improve numerical conditioning and boundary tests for covariance validation; add explicit nonzero and negative-result test oracles; and separately model excitation corrections, atomic rearrangement/recoil, and CODATA conversion-constant uncertainty. No complete AME/NUBASE importer, covariance archive parser, or general nuclear network solver is claimed.


## 26. NUBASE2026 ASCII branch-intensity provenance clarification — 2026-12-13

Rechecked the published NUBASE2026 evaluation paper against the flat-file header. Section 2.7 explains that the ASCII distribution can normalize primary branches to 100% for nuclides whose printed-table entries include unobserved (`?`) or not-directly-measured (`=?`) branches. Section 2.5 also states that branching percentages are expressed per 100 decays of the parent nuclide, not relative to the primary decay branch; reported partial branch probabilities are converted to absolute parent-decay intensities where possible.

This is broader than the ASCII header's explicit note about some final branch intensities being inferred as a remainder to 100%. Consequently:
- A numeric intensity in the ASCII file alone does not prove direct experimental measurement.
- Preserve the exact raw token, row, state identity, and source version.
- Do not infer direct-versus-normalized provenance from the numeric value or silently renormalize a partial branch set.
- Do not interpret daughter-product inventories from a decay-mode label alone.
- Treat the published paper and its printed tables/comments as the authority when resolving ambiguous branch provenance.

**Primary source:** F.G. Kondev et al., *The NUBASE2026 Evaluation of Fundamental Nuclear Physics Properties*, Chinese Physics C 50 (2026) 120001, DOI 10.1088/1674-1137/aebced, Sections 2.5 and 2.7.

**Remaining:** the parser preserves raw branch tokens but does not carry a complete direct/normalized/inferred provenance classification. A complete source-row audit and a structured provenance source are still required before branch intensities can drive a validated decay-network import. No such audit or importer is claimed here.


## 27. Reproducible NUBASE2026 whole-file audit utility — 2026-12-13

Added `engine/crates/seedrift-core/src/bin/nubase-audit.rs`, a dependency-free CLI that invokes the same production `parse_nubase2026_table` parser used by the library. It reports:
- source byte length, physical lines, and comment/header lines;
- parsed evaluated-state records;
- decay-mode versus isotopic-abundance datum totals;
- exact, approximate, unknown, unspecified, less-than, greater-than, and unparsed intensity classes;
- frequency of each raw mode label;
- total unparsed intensity tokens and up to 20 source-line-numbered examples.

It fails closed if the parsed record count differs from the expected 6,151 or any intensity token remains unparsed. Usage, source retrieval, checksum, and the complete audit result are documented in the AME/NUBASE research note.

**Status:** complete-source audit passed in Rust Core workflow run `49103561680`; 128 tests passed, formatting passed, and Clippy passed with warnings denied. The exact source SHA-256 and all syntax-class totals are pinned in `engine/data/nuclear/nubase2026-audit-manifest.json`. The Argonne endpoint returned HTTP 403 to the CI runner, so the workflow successfully fell back to the official AMDC/IAEA mirror. The raw source is not committed.

**Remaining:** audit future source revisions as separate versions; do not overwrite this manifest or silently change the source digest.


## 28. NUBASE2026 complete-source audit and marked-intensity handling — 2026-12-13

The official AMDC/IAEA mirror was downloaded byte-for-byte in CI and parsed through the production Rust parser. The full source has 6,197 physical lines, 46 comment/header lines, 6,151 evaluated records, and 802,741 bytes. SHA-256: `59844e2a4b4f4e54e467912fb76ad6d589b4866b5e4aad537b12ecdea8305c4b`.

The complete audit counted 9,203 decay-mode tokens and 289 isotopic-abundance tokens (9,492 intensity tokens total):
- exact 6,910; approximate 508; greater-than 18; less-than 85;
- unknown 1,960; unspecified 2;
- numeric with preserved trailing marker 9;
- unparsed 0.

The initial full audit exposed nine numeric intensities with a trailing `#` marker. The parser now uses `NubaseDecayIntensity::NumericWithMarker` to retain the numeric value, any leading qualifier, raw marker, and raw uncertainty without assigning an unsupported semantic meaning to `#`. The two unspecified and 1,960 unknown intensity entries remain explicit states, never silently mapped to zero.

The audit command is fail-closed on record-count drift and unparsed intensity syntax. The machine-readable pin is `engine/data/nuclear/nubase2026-audit-manifest.json`. The source file itself remains external and is not copied into the repository.

**Verification:** Rust Core run `49103561680` passed on code commit `20a9e7941d35f0a4d39f78d01af7def29fed5d40`: 128 tests passed, 0 failed; formatting passed; Clippy passed with warnings denied; and the complete-source audit passed.

**Remaining:** compare branch-intensity markers and ambiguous/asymmetric uncertainty conventions against the printed evaluation before assigning semantics; map decay modes to product inventories only with authoritative evidence; preserve unknown/unspecified branch sets without renormalization. This audit is parser-coverage evidence, not a validated nuclear decay-network importer.


## 29. AME2026 reaction/separation-energy table parser — 2026-12-13

Added `engine/crates/seedrift-core/src/ame_reactions2026.rs` with a version-specific parser for the official `rct1.mas26` and `rct2.mas26` fixed-width tables. It follows the documented `a1,i3,1x,a3,i3,1x,6(f12.4,f10.4)` layout and preserves the difference between evaluated values, `#`-marked extrapolated estimates, and `*` unavailable entries. It also preserves raw value/uncertainty text and does not turn missing uncertainties into zero.

Added regression fixtures using published values:
- deuterium (S_n=S_p=2224.57\,\mathrm{keV});
- helium-4 (S_n=20577.62\,\mathrm{keV}), (S_p=19813.87\,\mathrm{keV});
- helium-4 alpha reference (Q_\alpha=0.0\,\mathrm{keV}).

Added `ame-reaction-audit` CLI and CI step to download the two official AMDC tables, compute SHA-256, and report record/value status totals. Research note documents source formats, marker semantics, references, and the boundary between parser fixtures and full mass-derived validation.

**Status:** Rust Core verification and complete-source reaction-table audit passed in workflow run `49105516615`; 139 tests passed, formatting passed, and Clippy passed with warnings denied. Both full tables were downloaded and parsed. Exact source hashes and status totals are pinned in `engine/data/nuclear/ame2026-reaction-audit-manifest.json`. Selected mass-derived alpha, neutron-separation, and proton-separation benchmarks passed against published table values; covariance remains a separate acceptance task.

**Next:** fix any CI/parser failures; capture exact source hashes and full-table parser statistics; then implement a benchmark runner that derives selected (Q_\alpha), (S_n), and (S_p) values from `mass.mas26` and compares them with the corresponding `rct1/rct2` entries while keeping estimated and unavailable data separate.


## 30. Complete AME2026 reaction-table audit and source pin — 2026-12-13

Official AMDC `rct1.mas26` and `rct2.mas26` files were downloaded byte-for-byte in Rust Core CI, hashed, and parsed through the production Rust parser. The parser was changed from brittle fixed-offset slicing to ordered token parsing after full-source runs exposed that trimmed source rows did not align with assumed byte offsets. It preserves explicit unavailable `*`, estimated `#`, trailing unspecified fields, and unclassified `-` markers without coercion.

Audit results:
- `rct1`: 446,030 bytes; SHA-256 `90d8aef2ea23a16c3816212976b67c3492d83bcea79f9d8a074e6f5fb12a3461`; 3,760 lines; 3,527 rows; 21,162 slots; 14,048 evaluated; 5,348 estimated; 1,766 unavailable; 0 unspecified; 0 other markers; 0 numeric values missing uncertainty.
- `rct2`: 447,817 bytes; SHA-256 `2a03bb7795d98a1dc209a01ed0a0e79bccc67fa5e9fbeef3dc78d2748a4a49ac`; 3,760 lines; 3,527 rows; 21,162 slots; 14,121 evaluated; 5,443 estimated; 1,598 unavailable; 0 unspecified; 0 other markers; 0 numeric values missing uncertainty.

Machine-readable manifest: `engine/data/nuclear/ame2026-reaction-audit-manifest.json`.

**Verification:** Rust Core run `49105516615` on code commit `75ffc6e535a727282ddbf658437ca08b50867d04`: formatting passed, 139 tests passed, Clippy passed, NUBASE full audit passed, and both AME reaction-table full audits passed. CI audit pipelines now use `pipefail`.

Selected mass-derived regressions also passed:
- (Q_\alpha(^{8}\mathrm{Be})) vs `rct1` 91.84 keV;
- (S_n(^{4}\mathrm{He})) vs `rct2` 20,577.62 keV;
- (S_p(^{4}\mathrm{He})) vs `rct2` 19,813.87 keV.
All central-value differences are below 0.01 keV. These are three benchmarks, not a complete mass-table recalculation.

**Additional covariance benchmark:** added a regression test for (^{3}H\rightarrow{}^{3}He) using AME2026 Part II Table B covariance matrix 2. It reproduces (Q_{\beta^-}=18.59207\,\mathrm{keV}) and a mass-derived standard uncertainty of approximately (0.00001654\,\mathrm{keV}), consistent with the published (18.59207(2)\,\mathrm{keV}). This validates the sign and units of the covariance cross-term for this selected benchmark only.

**Remaining:** parse and pin the complete official `covariance.mas26` archive; validate additional covariance matrix blocks and uncertainty calculations; expand reaction benchmark coverage across all six columns and additional nuclides. A complete reaction-network solver remains unimplemented.


## 31. AME2026 full covariance archive — 2026-12-13

Added a typed covariance-line parser and streaming whole-file auditor for the official AME2026 `covariance.mas26` member. The parser decodes the documented `AAA ZZZ i` state code and special pion codes, preserves signed covariance values in `nu^2), and validates finite values, non-negative diagonal variances, lower-triangle orientation, and record grammar. The CLI uses a buffered reader and does not materialize the 62 MB matrix in memory.

The archive contains 1,112,291 physical lines and 1,112,286 records for 1,491 unique codes. The complete lower-triangle expectation is (1491\times1492/2=1,112,286), matching the source exactly. There are 1,491 diagonal variances, zero missing diagonals, 91,520 negative off-diagonal covariance values, and zero special-particle entries. Negative off-diagonal values are valid signed covariance values and are retained. All 1,110,795 off-diagonal entries also satisfy the necessary pairwise Cauchy-Schwarz bound (|C_{ij}|\le\sqrt{C_{ii}C_{jj}}); violations: 0. Maximum absolute pairwise correlation is 0.9999995981634979.

Pinned archive SHA-256: `be0368c4bcd813916e2c1bb586feb9e285507dabe169a55203d252ea2f723f04`.
Pinned extracted source SHA-256: `445210bd7ee925160a4167276de00af3aea59a383d8634ec5a203458055a43c0`.
Manifest: `engine/data/nuclear/ame2026-covariance-audit-manifest.json`.

**Verification:** Rust Core workflow `49106465246` passed on code commit `416120f42fcec16b1454a7dca1a1fa2e1257595b`: 145 tests passed, formatting passed, Clippy passed, NUBASE audit passed, both AME reaction table audits passed, and the covariance archive audit passed. This run also includes the end-to-end (^{3}H\rightarrow{}^{3}He) benchmark using parsed covariance entries and the explicit \(\nu^2\rightarrow u^2\) conversion.

**Additional exact covariance benchmark:** `Ame2026CovarianceEntry::covariance_u2()` now converts the parsed source unit ν² to u². The tritium-to-helium-3 beta-Q test parses the exact `covariance.mas26` diagonal and cross-covariance records, derives the standard uncertainties from the diagonal variances, and reproduces the published Q value and uncertainty. This connects source parsing, unit conversion, and the covariance-aware Q kernel in one regression test.

**Verification update:** Rust Core run `49106647188` passed with 145 tests, formatting, Clippy, NUBASE audit, both AME reaction-table audits, and the full covariance audit including all pairwise bounds. The source pin now records the pairwise-bound result and maximum absolute correlation.

**Global covariance spectrum result — 2026-12-14:** Rust Core workflow 49188001327 completed the full 1491-by-1491 global eigenvalue audit. The minimum eigenvalue was -2.2179617517e-5 nu^2; the computed floating-point tolerance was 4.8489747271 nu^2. One eigenvalue was negative but within tolerance, and zero eigenvalues were materially negative (PSD_RESULT=PASS_WITH_NUMERICAL_TOLERANCE). This validates the rounded archived covariance matrix to the stated numerical tolerance; it does not recover pre-rounding source covariance or remove the need for selected covariance-block and propagation benchmarks. **Remaining:** compare more covariance blocks with the published Part II tables and validate uncertainty propagation over additional multi-mass reactions.

**Global spectrum recheck — Rust Core workflow 49192969989 (2026-12-14):** the complete 1,491-by-1,491 spectrum audit passed. Minimum eigenvalue \(-2.2179617517136606\times10^{-5}\,\nu^2\); maximum eigenvalue \(1.4646439151010992\times10^{11}\,\nu^2\); round-off tolerance \(4.848974727113518\,\nu^2\); one negative eigenvalue total; 30 eigenvalues within the round-off tolerance band; zero materially negative eigenvalues. Result: PSD_RESULT=PASS_WITH_NUMERICAL_TOLERANCE. The Rust Core job still failed its final guard because the independent NIST pressure gate failed.



## 32. NIST LJ estimator audit and deterministic kernel fixture — 2026-12-14

The pairwise O(N^2) pressure path agrees with the cached neighbor-list pressure at all 150 paired block-boundary snapshots in Rust Core workflow 49188001327 (max block-vs-snapshot estimator delta = 0.000e0). At rho*=0.900, the production-block pressure mean remains 2.2617386479 (SD 0.0372) versus the NIST 2.544 target. The independent block-end snapshot mean is 2.24431 (SD 0.14664); this is a distinct sampling estimator and is not substituted for the within-block time average.

The deterministic NIST/FEASST cuboid configuration 4 fixture checks:
- 30-particle configuration in an 8^3 periodic cell, cutoff 3;
- pair energy -16.790321304625856;
- cached and direct pair virial against the NIST published -46.249 value;
- finite-difference confirmation W_pair = -dU/d(ln L);
- total analytic long-range energy correction -0.5451660014945704.

This is static kernel validation, not a high-density NVE pressure acceptance. The NIST benchmark remains a separate failed gate pending estimator/protocol adjudication.

**Latest complete Rust Core comparison — workflow 49192969989 on d39e5a9bc59a8b8da4b7bb6ea20970a006a11ad7:**

| \(\rho^*\) | \(T^*\) (block SD) | \(U^*\) (block SD) | \(p^*\) (block SD) | NIST \(p^*\) |
|---:|---:|---:|---:|---:|
| 0.776 | 0.8500 (0.0040) | -5.5114 (0.0059) | 0.0017 (0.0343) | 0.030 |
| 0.840 | 0.8497 (0.0042) | -5.9143 (0.0061) | 0.8761 (0.0330) | 0.910 |
| 0.900 | 0.8521 (0.0048) | -6.2324 (0.0070) | 2.2617386479 (0.0372) | 2.544 |

At \(\rho^*=0.900\), the pressure residual is \(-0.2822613521\), exceeding the unchanged 0.20 screening tolerance. The production comparison test process exited 101; GitHub's step conclusion is successful only because continue-on-error defers the decision to the final guard, which failed as intended.

The direct O(N²) pairwise snapshot pressure means were -0.00101 (SD 0.12347), 0.86494 (SD 0.13337), and 2.24431 (SD 0.14664) at the three respective densities. The maximum cached-versus-direct estimator difference was 0.000e0 for all 150 paired snapshots per density. The block-end snapshot statistic is not a substitute for the time-averaged pressure.

Additional \(\rho^*=0.900\) diagnostics: finite-time end-to-end MSD/(6t)=0.02716 (between-seed SD 0.00118; not a converged diffusion coefficient); local \(q_6=0.38021\) (snapshot SD 0.00306); mean coordination 11.804 (snapshot SD 0.056). The run also emitted 150-snapshot RDF statistics with 0.05-\(\sigma\) bins; these are structural diagnostics, not a stand-alone liquid/crystal classification.

Formatting, all workspace tests, Clippy with warnings denied, scientific CLI smoke tests, release CLI build, and artifact upload passed. The complete NUBASE2026, AME2026 reaction-table, and covariance archive audits passed. The 1,491-by-1,491 covariance spectrum audit passed with minimum eigenvalue \(-2.2179617517136606\times10^{-5}\,\nu^2\), maximum eigenvalue \(1.4646439151010992\times10^{11}\,\nu^2\), round-off tolerance \(4.848974727113518\,\nu^2\), one negative eigenvalue, 30 eigenvalues within the round-off tolerance band, and zero materially negative eigenvalues. The final Rust Core workflow conclusion is **failure** only because the NIST pressure guard correctly caught the out-of-tolerance result.




## 33. Solver-level conservation diagnostic integration — 2026-12-14

The conservation residual API now carries a typed quantity context and a physical time interval in SI seconds. Angular momentum requires an explicit typed origin; the first supported convention is center of mass. The exact-once diagnostic log supports atomic batch recording with duplicate detection within the batch and against prior records.

The isolated Newtonian two-body Velocity-Verlet step now exposes start/end elapsed seconds and a solver adapter that derives three signed residuals from its endpoint invariants: whole-pair mechanical energy \(K_1+K_2+U_{12}\), total linear momentum in the shared inertial Cartesian frame, and orbital angular momentum about the center of mass. Because this particular kernel is an isolated pair with no external forces, physical sources/sinks, or boundary flux, the adapter explicitly declares zero accounted physical change. The caller must supply independent joule, momentum, and angular-momentum tolerances. The three-record group is recorded atomically by the diagnostic ledger.

This adapter is limited to the isolated Newtonian two-body solver; it does not generalize the conservation assumption to N-body, external-potential, dissipative, relativistic, or coupled multiphysics systems. It does not mutate solver state or define a universal timestep acceptance policy. Rust Core workflow 49192969989 on d39e5a9bc59a8b8da4b7bb6ea20970a006a11ad7 passed formatting, all workspace tests, Clippy with warnings denied, CLI smoke tests, release CLI build, and artifact upload. The NIST pressure gate still failed at rho*=0.900 and the final guard correctly failed the overall workflow; NUBASE2026, AME2026 reaction tables, covariance archive, and global PSD audit passed. The NIST Lennard-Jones pressure screening discrepancy remains an independent open benchmark issue.


## 34. Structured solver-attempt outcomes and immutable attempt metadata — 2026-12-14

Added engine/crates/seedrift-core/src/solver_attempt.rs as the next solver-control contract after the isolated two-body conservation integration. Each record binds a stable run ID and attempt ID, a unique per-run attempt index, versioned physical-model manifest identity, captured solver identity, caller-owned input state revision, physical time interval, and a typed outcome.

Accepted and accepted-degraded outcomes require a strictly newer output state revision. Degraded acceptance requires a named fidelity declaration and reason. Rejected outcomes carry typed failure categories—timestep, linear/nonlinear convergence, admissibility, conservation, model-regime validity, missing/expired input, resource exhaustion, and unresolved uncertainty—and have no output state revision. Failures retain stable codes, explanations, and evidence locators.

The in-memory append-only attempt ledger rejects duplicate attempt IDs and duplicate (run ID, attempt index) pairs, and validates/reserves a batch before appending. Different retry indexes can record retries over the same physical interval and same input-state revision after a rejection.

This contract records decisions; it does not execute a solver, mutate state, commit transfers, roll back a failed step, schedule retries, enforce deterministic replay, or prove that a degraded fidelity declaration is validated. It captures a model manifest and solver identity but does not replace the caller's required PhysicalModelManifest::validate_inputs check. A transactional propose/evaluate/validate/accept-or-reject layer remains the next implementation dependency.

**Verification:** CI pending on the implementation commit. Gate 0 remains open; no universal solver or timestep acceptance policy is implied.


## 35. Constant-rate decay-network population propagation — 2026-12-14

Added `engine/crates/seedrift-core/src/decay_integrator.rs` and the public `DecayNetwork::integrate` API. The propagator applies uniformization to the existing constant-rate generator, with column-vector convention \(dN/dt=AN\). It subdivides the interval so \(q\Delta t\leq1\), uses a non-negative transition operator, and truncates the Poisson series using a geometric tail bound based on the induced matrix 1-norm. A global truncation bound accounts for amplification across later substeps.

The method does not assume tracked population conservation: incomplete schemes can remain untracked sinks, and branches with multiple tracked products can increase the tracked-state population sum. It returns expected populations, elapsed time, substep count, maximum terms used, and an absolute 1-norm bound for series truncation. A deterministic parent/daughter exponential-decay comparison is included.

**Limitations:** constant rates only; expected populations rather than stochastic events; no time-varying/environment-coupled rates, general reaction kinetics, transport, energy deposition, or uncertainty propagation. The reported bound is not a full floating-point forward-error or model-uncertainty bound. Integration is not yet coupled to solver-attempt transactions or conservation/transfer ledgers.

**Verification:** Rust Core workflow 49282029113 was running at the time of this record; implementation validation remains pending. Do not mark the propagator complete until the workflow confirms formatting, workspace tests, Clippy, and the relevant build checks. Gate 0 remains open.


**Validation update — 2026-12-14:** The initial CI attempt for the new propagator failed formatting; the next attempt passed formatting but exposed an overly strict daughter-population assertion. That assertion now checks the analytic solution against the solver's reported truncation bound, with a small floating-point allowance. On Rust Core run `49282373177`, formatting, all workspace tests, Clippy with warnings denied, scientific CLI smoke tests, release CLI build, artifact staging, and artifact upload have passed. The long NIST comparison benchmark is still running, so the complete Rust Core workflow and downstream NUBASE2026/AME2026/covariance audits remain pending. The independent NIST pressure gate remains a separate known failure in the preceding completed run `49280269061`; no pressure tolerance or reference has been changed.
