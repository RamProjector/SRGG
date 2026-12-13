# Seedrift Research: Deterministic and Stochastic Execution, Event Ordering, Random Streams, and Reproducible Replay

**Date:** 2026-12-13  
**Target:** Existing draft PR #97, \`feature/biome-ground-cover-instancing\`  
**Gate:** Gate 0 — scientific modeling and numerical foundations  
**Status:** Source-backed research synthesis and architecture specification. No event engine, new RNG, stochastic solver, or checkpoint implementation is added by this document.

## Executive result

Seedrift needs reproducibility that survives changes in task scheduling, processor count, spatial partitioning, adaptive stepping, failed-step retries, save/load, and parallel execution.

The central design conclusion is:

> **Random outcomes and event causality must be addressed by stable simulation identities, not by incidental execution order.**

A global mutable random stream is unsuitable as the sole source of randomness for a parallel multiscale world. If one worker consumes an extra random value, every later consumer may receive a different value. Counter-based random number generation (CBRNG), stable event identities, canonical event ordering, transaction-safe retries, and explicit reproducibility levels provide a more robust foundation.

This is not a claim that all physical trajectories can remain bitwise identical across all hardware. Floating-point arithmetic, adaptive numerical decisions, chaotic dynamics, different solver versions, and stochastic model approximations can legitimately prevent that. Seedrift must define the scope of reproducibility for each result.

## 1. Cross-review of current Seedrift research and code

This document connects:
- \`SEEDRIFT_INTEGRATED_REAL_WORLD_SIMULATION_ARCHITECTURE_FIDELITY_AND_ENGINEERING_BUDGETS_RESEARCH_2026-12-02.md\`
- \`SEEDRIFT_PLANETARY_GEOPHYSICAL_DATA_ASSIMILATION_COUPLED_DIGITAL_TWINS_UNCERTAINTY_AND_REPRODUCIBLE_MULTIPHYSICS_RESEARCH_2026-12-02.md\`
- \`SEEDRIFT_NUMERICAL_ERROR_BUDGETS_STABILITY_CONVERGENCE_AND_MULTIPHYSICS_SOLVER_CONTROL_RESEARCH_2026-12-13.md\`
- \`SEEDRIFT_HAMILTONIAN_MECHANICS_NOETHER_SYMMETRIES_FIELD_MOMENTUM_AND_CONSERVATION_CONTRACTS_RESEARCH_2026-12-13.md\`

### 1.1 Existing Rust core observations

The current source review found:

- \`engine/crates/seedrift-core/src/random.rs\` implements SplitMix64, identifies \`RNG_ALGORITHM_VERSION = 1\`, exposes save/restore of the mutable stream state, and derives streams from \`WorldId\`, \`EntityId\`, and caller-provided \`stream_id\`.
- \`engine/crates/seedrift-core/src/identity.rs\` provides stable 128-bit \`WorldId\`, \`EntityId\`, and \`CoordinateFrameId\` types with ordering and hashing.
- \`engine/crates/seedrift-core/src/runtime.rs\` coordinates fixed-step ticks and exposes tick indices.
- \`engine/crates/seedrift-core/src/time.rs\` retains unprocessed simulation debt when catch-up work is bounded.
- The current Rust workspace remains a foundational core; no general event queue, rollback system, stochastic chemistry engine, parallel discrete-event scheduler, or complete checkpoint protocol is established by these inspected modules.

These are real foundations, but their guarantees must not be overstated.

### 1.2 What the existing RNG already guarantees

The version-1 generator has several useful properties:
- deterministic output for a given seed and sequence of calls;
- explicit internal-state persistence and restoration;
- deterministic derivation from world/entity/stream identity;
- no dependence on a global mutable RNG singleton;
- a versioned algorithm contract and reference-vector test.

### 1.3 What it does not yet guarantee

A mutable per-entity stream still depends on the order and number of calls made by that entity. If an additional branch consumes one draw, later draws shift. If the simulation's entity partition or event decomposition changes, the sequence of calls may change. Separate entity streams reduce cross-entity interference but do not solve event-level consumption drift within an entity.

The current API also does not yet specify:
- a stable identity for every stochastic process or reaction channel;
- event lineage and draw ordinals;
- schedule-independent random access;
- random semantics for rejected or subdivided timesteps;
- reproducibility across different worker counts and partition layouts;
- checkpoint contents for pending events and adaptive solver state;
- the distinction between stochastic physical variation and Monte Carlo sampling used only to estimate uncertainty.

**Compatibility rule:** do not replace or silently reinterpret RNG algorithm version 1. Existing saved worlds and generated content may depend on it. Introduce any new RNG family as a separately versioned algorithm and select it through an explicit world/model version policy.

## 2. Four different kinds of randomness

Seedrift must not collapse every random draw into one undifferentiated stream.

### 2.1 Physical stochasticity

Some models are intrinsically probabilistic at the chosen resolution:
- molecular reaction events in low-copy systems;
- radioactive decay;
- photon emission/absorption sampling in Monte Carlo radiation transport;
- particle collision or scattering models;
- nucleation and rare-event transitions;
- population birth/death or mutation events when represented stochastically.

These random outcomes are part of the modeled physical history at that resolution.

### 2.2 Numerical stochasticity

Some algorithms use randomness to approximate a deterministic or probabilistic mathematical quantity:
- Monte Carlo integration;
- particle filters;
- ensemble methods;
- stochastic variance-reduction estimators;
- randomized numerical algorithms.

Changing these draws changes the estimate or its uncertainty, not necessarily the underlying modeled physical world.

### 2.3 Scenario and procedural variation

Seed-derived world initialization, procedural geometry, sampled initial conditions, and scenario perturbations create reproducible alternatives. They must have separate namespaces from runtime physical events so a new visual prop or unrelated initialization draw cannot alter chemistry or orbital outcomes.

### 2.4 Randomized tie-breaking

A physical model may explicitly declare that simultaneous events are exchangeable and that their order should be sampled. That is different from using a random tie-break merely because the event engine lacks a deterministic ordering rule.

Random tie-breaking must be:
- enabled by the physical model, not by a generic scheduler default;
- keyed by the simultaneous event set and scenario;
- tested for the intended distribution and absence of unintended bias;
- recorded in event provenance.

## 3. Stateful streams versus counter-based random generation

### 3.1 Stateful generators

A conventional stateful generator evolves as

\[
s_{n+1}=T(s_n), \qquad r_n=G(s_{n+1}).
\]

The next value depends on how many earlier values were consumed. This is straightforward and useful for local deterministic sequences, but it couples results to call order.

The current SplitMix64 implementation is a valid compact versioned baseline for deterministic generation. It should remain available for compatibility and for uses where a stable sequential stream is an acceptable contract.

### 3.2 Counter-based generators

A counter-based generator computes a value from a key and counter:

\[
r=F_K(C).
\]

A value can be addressed directly without advancing a shared mutable state. The same key/counter pair returns the same bits; distinct counter addresses can be computed in any order or on different workers.

Salmon, Moraes, Dror and Shaw introduced Random123 families including Philox and Threefry for parallel CPU/GPU/HPC workloads. Their design is intended for independent keyed transformations of counters and vectorized generation. L'Ecuyer and colleagues review counter-based, recurrence-based, and splittable generator families and discuss their tradeoffs and pitfalls.

Potential benefits for Seedrift:
- schedule-independent random access;
- no shared mutable RNG state for each draw;
- deterministic partitioning across workers;
- direct association of a random value with a process/event identity;
- easy replay of an individual draw when its key and counter are known;
- no need to checkpoint a mutable stream position for every logical entity if the addressing scheme is fully reconstructible.

A CBRNG is not automatically statistically independent simply because its counters differ. Key/counter mapping, domain separation, generator construction, stream overlap, and statistical testing remain essential.

### 3.3 Proposed RNG address schema

Define a canonical, versioned random address containing fields such as:

- world/scenario identity;
- master seed or root key;
- RNG family and algorithm version;
- domain namespace (procedural initialization, chemistry, radiation, ecology, Monte Carlo, etc.);
- stable spatial region or entity identity;
- physical process/reaction/channel identity;
- causal event identity or event-lineage identity;
- draw purpose and draw ordinal;
- ensemble/replication identity;
- optional substep/attempt identity when the mathematical algorithm requires it.

Conceptually:

\[
R = \operatorname{CBRNG}
(K_{world,scenario,algorithm},
 C_{domain,entity,process,event,purpose,draw,replication}).
\]

The exact bit layout, hashing, key derivation, and collision analysis must be specified before implementation. Do not combine fields with a naive XOR and assume the tuple is collision-free. Use a canonical encoding and domain-separated derivation with explicit widths and versioning.

**Never use as semantic random-address fields:**
- OS thread ID;
- worker index;
- processor number;
- GPU block/lane ID;
- current task queue position;
- wall-clock time;
- iteration order of an unordered map;
- transient memory address;
- spatial partition number if repartitioning is intended to preserve results.

Those values describe execution, not the simulated physical process.

### 3.4 Stream ownership and namespaces

A stable entity may own several independent stochastic processes. Give them separate domain/process identifiers. For example, an organism's mutation process must not consume the same stream as its movement noise; a chemical compartment's reaction channel must not perturb a radiation sampling stream.

The hierarchy should be:

1. world/scenario root;
2. domain namespace;
3. stable region/entity;
4. physical process or reaction channel;
5. event/replication lineage;
6. draw purpose and ordinal.

Use a separate namespace for Monte Carlo replications. For scenario comparison, common random numbers may intentionally align corresponding stochastic inputs across alternatives, but that alignment must be an explicit experiment design rather than accidental seed reuse.

## 4. Stable event identity and causal lineage

Every authoritative event needs an identity that is independent of which worker processes it.

A proposed event record includes:
- globally unique or deterministically derived \`event_id\`;
- \`parent_event_id\` or causal source set;
- target world/region/entity IDs;
- physical event time and time representation;
- event model/type/version;
- causal phase or domain-defined priority;
- event payload and units;
- state precondition/version;
- stochastic address(s) used by the event;
- input state/checkpoint lineage;
- resulting state hash or output reference;
- conservation and numerical residual references;
- provenance and uncertainty metadata.

### 4.1 Deriving child event identities

When an event creates multiple child events, derive child IDs from the parent ID, child-generation rule/version, and stable child ordinal or semantic child key. Do not use task execution order or thread IDs.

If an event is re-evaluated after rollback, the same logical child should retain its identity when its causal inputs and model semantics are unchanged. If the model changes the event structure, the new event identity must record that versioned change.

### 4.2 Stable identity is not the same as causal ordering

An ID identifies an event. It does not prove which event physically happens first. Causality is determined by the model's time/interaction rules. Event IDs can provide deterministic tie-breaks only after the physical semantics of simultaneity have been considered.

## 5. Event ordering and simultaneous physical events

A deterministic event engine requires a total processing order for events that can affect shared state. But a total order must not invent physical precedence where the equations describe a simultaneous interaction.

### 5.1 Canonical ordering proposal

For events that are causally ordered, use a canonical comparison such as:

1. physical simulation time;
2. model-defined causal phase/priority, only where the domain justifies it;
3. stable target identity;
4. stable event identity.

The exact ordering key must be versioned and deterministic. If physical time is represented by floating-point values, define canonical comparison, NaN rejection, signed-zero handling, and tolerance/event-localization semantics. Prefer integer tick or rational/fixed-point representations where the model's temporal resolution permits them; do not quantize continuous physical time without an explicit error bound.

### 5.2 Non-commuting simultaneous events

Suppose two events share a timestamp and target but their state updates do not commute:

\[
E_A(E_B(S)) \ne E_B(E_A(S)).
\]

Examples can include competing collisions, simultaneous chemical transitions sharing limited reactants, or coupled threshold crossings.

Do not silently let thread arrival order choose the result. Choose among:
- a joint simultaneous-event solve;
- a domain-specific collision/contact or reaction resolution rule;
- a physically justified priority;
- a model-defined probabilistic ordering, only if the underlying model calls for it.

For independent events whose state effects commute, deterministic ordering can be imposed for reproducible serialization without changing the physical result.

### 5.3 Bias risk

McGlohon and Carothers study deterministic total ordering for simultaneous events in parallel discrete-event simulation. Their work highlights that tie-breaking can restore determinism but that a fixed arbitrary tie-break can bias outcomes when otherwise incomparable events have non-commuting effects. Randomized tie-breaking can explore alternate orderings, but only with a defined probability model and rollback-safe randomization.

**Seedrift rule:** deterministic ordering is an execution contract; physical simultaneity is a model question. Do not confuse the two.

## 6. Parallel discrete-event simulation and causality

Parallel discrete-event simulation (PDES) divides a simulation into logical processes (LPs) that exchange timestamped events. Its core challenge is preserving causal order while allowing work to execute concurrently.

### 6.1 Conservative synchronization

A logical process advances only when it can establish that no earlier causally relevant event can arrive. This avoids rollback but can wait at synchronization boundaries. Lookahead and communication topology influence efficiency.

For Seedrift's first event-engine prototype, conservative scheduling is the safer default because it makes causal correctness and rollback semantics easier to reason about.

### 6.2 Optimistic synchronization / Time Warp

An LP may execute ahead speculatively. If a late event arrives with an earlier timestamp, the LP restores a prior state, cancels incorrect outputs, and re-executes in causal order. This requires:
- state history/checkpoints;
- input/output event histories;
- cancellation/anti-message semantics;
- rollback-safe RNG addressing;
- deterministic replay of side effects;
- garbage collection based on a safe global virtual time.

Optimistic execution can expose more parallelism but adds substantial complexity and memory pressure. Do not adopt it solely because it sounds faster.

### 6.3 Partitioning independence

A region's physical identity must not change when its work is moved to another CPU/GPU worker or when the partition layout changes. Event and random identities must be derived from the simulated world, not the execution partition.

A change in partition may still change floating-point reduction order or numerical solver behavior. The reproducibility target must say whether bitwise equality, tolerance-bounded equality, or statistical agreement is expected.

## 7. Stochastic chemical and physical processes

### 7.1 Chemical master equation and SSA

For a well-stirred reaction system with discrete molecule counts, the chemical master equation describes probability evolution under a specified Markov jump-process model. The stochastic simulation algorithm (SSA) samples event times and reaction identities from propensity functions.

Higham's review explains the relationship between discrete stochastic chemical models, SSA, tau-leaping, chemical Langevin approximations, and deterministic rate equations. Gillespie's review covers exact SSA and approximate accelerated strategies.

The word *exact* is relative to the chosen chemical master equation and its assumptions. It does not mean the chemistry model perfectly describes nature, nor does a well-stirred SSA automatically apply to spatially heterogeneous mineral pores or membranes.

### 7.2 Tau-leaping

Tau-leaping advances over a finite interval while approximating reaction counts, commonly using Poisson random variables based on propensities held or approximated over the leap. It can be much faster than event-by-event SSA but introduces approximation error and must control leap conditions, non-negativity, stiffness, and changing propensities.

A leap must have a stable identity containing the compartment, reaction-network version, start epoch, leap interval/attempt lineage, and reaction-channel identity. Rejected leaps must not partially consume species or commit outputs.

### 7.3 Spatial and low-copy processes

For spatial chemistry, local diffusion, transport, surface adsorption, and reaction events need separate stable identities. A single well-mixed compartment RNG stream is not enough to represent a spatially heterogeneous reactor network.

Low-copy, rare, or strongly correlated processes may require SSA, spatial stochastic methods, kinetic Monte Carlo, or another justified model. High-copy deterministic ODEs are a different approximation regime, not just a faster random seed.

### 7.4 Stochastic differential equations

For an SDE such as

\[
dX_t=a(X_t,t)\,dt+b(X_t,t)\,dW_t,
\]

random increments are associated with intervals of the underlying stochastic process. If adaptive refinement subdivides an interval, drawing unrelated new increments can change the sampled path in a way that confounds numerical refinement.

Where pathwise coupling is mathematically appropriate, Brownian-tree/bridge constructions can make child increments consistent with a parent increment. This is not a universal solution for every jump process or stochastic algorithm. SSA, Poisson tau-leaping, and Brownian-driven SDEs have different conditional-increment structures and need method-specific treatment.

## 8. Retry, rollback, and adaptive-step semantics

The previous numerical-control research requires a rejected step to leave no partial authoritative mutation and no duplicated transfer. This section makes the random-event part explicit.

### 8.1 Transactional simulation attempt

Each attempt follows:

1. Capture the accepted state/checkpoint and solver history required for rollback.
2. Assign an attempt identity derived from the stable step/event lineage and attempt number.
3. Evaluate deterministic and stochastic proposals using their explicit addresses.
4. Validate numerical error, stability, admissibility, conservation, event ordering, and coupling.
5. If accepted, atomically commit state and emitted events.
6. If rejected, discard tentative state and outputs, record the rejection reason, and retry from the accepted state.

No external subsystem may observe uncommitted tentative transfers.

### 8.2 RNG consumption on rejection

A retry must not depend on how many random values a previous failed attempt happened to consume. Counter-based addressing makes each tentative draw replayable and prevents a failed branch from shifting unrelated later draws.

However, a smaller retry interval can represent a genuinely different stochastic approximation. Do not blindly reuse all old draws when the probability distribution has changed. Use a method-specific construction:
- exact event-time sampling for SSA;
- conditional Poisson splitting/bridging when valid for tau-leaping;
- Brownian bridge/tree for suitable SDE refinements;
- a distinct attempt namespace where no path-preserving coupling is mathematically justified.

The intended stochastic coupling across retries must be documented and tested. Same inputs, same algorithm version, same accepted/rejected attempt sequence must replay exactly within the declared reproducibility scope.

### 8.3 Exactly-once effects

Event commits should be idempotent by stable event ID and transaction generation. A replayed event must not apply a resource transfer, reaction, collision impulse, or persistent record twice.

## 9. Checkpoint, save/restore, and deterministic replay

A save file that stores only the visible world state and master seed is insufficient to reproduce a live simulation at an arbitrary point.

### 9.1 Checkpoint contents

A checkpoint should include or reference:
- world/scenario ID and parent lineage;
- model/generator versions and configuration;
- accepted physical simulation epoch/time;
- stable entity/region IDs and authoritative state;
- pending event queue with canonical event IDs and ordering keys;
- event-log offset or snapshot lineage;
- mutable RNG states for legacy/stateful streams;
- CBRNG family/version, root key derivation version, namespace and address schema;
- stochastic solver state and any process-specific latent state;
- adaptive solver history/controller state needed to resume equivalent stepping;
- coupling epochs, pending exchange windows, and interface data;
- numerical tolerances and solver versions;
- deterministic ordering policy version;
- floating-point/runtime compatibility metadata;
- checksums and canonical state hash.

If optimistic PDES is used, also preserve the rollback history, uncommitted outputs, anti-message/cancellation state, and global virtual-time/safe-time metadata required by the chosen protocol.

### 9.2 Consistent checkpoint boundary

Do not checkpoint halfway through a coupled transaction or while one subsystem has committed a transfer that another has not received. Use a coordinated barrier/consistent-cut protocol or a transaction boundary at which all causal messages and exchanges are accounted for.

### 9.3 Snapshot plus append-only event history

The geophysical reproducibility research already recommends periodic snapshots plus immutable event lineage rather than storing unbounded histories or rewriting raw history. A replay should start from a validated checkpoint and apply subsequent committed events in canonical order.

A new scenario branch should record its parent snapshot, divergence epoch, interventions, model versions, and new random namespace. Do not merge incompatible histories by averaging their state.

### 9.4 Canonical state hashing

At agreed checkpoint boundaries, serialize authoritative state canonically:
- stable sort by IDs;
- stable field order and schema version;
- explicit units/frames;
- normalized representation for permitted equivalent values;
- deterministic encoding for floating-point bit patterns;
- include model, RNG, and event-queue metadata.

Hashing detects divergence; it does not prove physical accuracy or scientific validity. On mismatch, report the first divergent subsystem/entity/event and relevant provenance rather than only a final checksum.

## 10. Reproducibility levels

Seedrift should attach a reproducibility contract to each simulation result.

| Level | Meaning | Typical guarantee |
|---|---|---|
| R0 — repeatable configuration | Same declared inputs and versions are identifiable | Run can be reconstructed, but output equality is not promised |
| R1 — deterministic replay | Same execution environment, versions, state, and event history reproduce the same result | Bitwise or exact event/state equality within that specified environment |
| R2 — numerical reproducibility | Different supported execution layouts produce results within declared numerical tolerances | QoIs and invariant residuals remain within bounds |
| R3 — statistical reproducibility | Independent or parallel ensembles agree within specified statistical uncertainty | Distributional/ensemble agreement |
| R4 — scientific reproducibility | Inputs, methods, data, software, assumptions, uncertainty, and provenance are sufficient for independent audit/reconstruction | Results can be scientifically scrutinized even when exact trajectories differ |

These are not a single ladder of quality in every context. R3 is often more meaningful than bitwise R1 for chaotic or stochastic systems. R4 requires scientific documentation and validation, not merely deterministic code.

Do not advertise cross-platform bitwise determinism unless it has been tested on the supported compiler, runtime, hardware, and numerical-method matrix.

## 11. Floating-point reductions and chaotic dynamics

Floating-point addition is not associative:

\[
(a+b)+c \ne a+(b+c)
\]

in finite precision. Parallel reductions may sum values in different orders depending on thread scheduling and partitioning. This can alter a numerical state and, in chaotic systems, eventually produce large trajectory divergence.

Options include:
- canonical reduction trees;
- deterministic pairwise summation;
- compensated summation for suitable cases;
- exact or correctly rounded accumulators where warranted;
- fixed precision and compiler settings for strict replay;
- tolerance/statistical comparison for cross-platform runs.

A deterministic reduction can be more expensive or constrain parallelism. Use strict modes for reproducibility-critical benchmarks, checkpoints, or scientific runs; use faster reductions only under a declared numerical-reproducibility contract.

Do not compare long chaotic trajectories by exact endpoint equality alone. Compare appropriate conserved quantities, spectra, distributions, ensemble statistics, Lyapunov-sensitive windows, and QoIs under a declared tolerance.

## 12. Proposed Seedrift execution architecture

A future architecture can separate the following responsibilities:

1. **WorldIdentityService** — stable world, scenario, region, entity, and branch identities.
2. **RandomAddressService** — canonical RNG address construction and versioned key derivation.
3. **RandomEngineRegistry** — versioned stateful and counter-based generator implementations.
4. **EventIdentityService** — stable event IDs, causal parentage, and child derivation.
5. **EventQueue** — canonical event ordering and simultaneous-event grouping.
6. **CausalityCoordinator** — conservative synchronization first; optimistic rollback only when justified.
7. **StepTransactionManager** — tentative state, validation, commit/rollback, exactly-once effects.
8. **StochasticProcessAdapters** — method-specific SSA, tau-leaping, SDE, Monte Carlo, and population samplers.
9. **CheckpointCoordinator** — consistent snapshots and pending event state.
10. **ReplayVerifier** — canonical state hashes, divergence diagnostics, and replay manifests.
11. **ProvenanceRegistry** — code/model/RNG/solver/data/environment metadata.
12. **ReproducibilityPolicy** — R0–R4 contract and test matrix per subsystem.

These are conceptual responsibilities, not a recommendation to create twelve services/classes immediately. Keep the first implementation small and cohesive in the Rust core.

## 13. Verification and validation programme

### A. RNG algorithm verification
- Published known-answer vectors for each implemented RNG.
- Stable output for a canonical address set.
- Different domain namespaces produce distinct addressed sequences.
- No output changes when requests are permuted or parallelized.
- Address encoding has explicit field-width, overflow, and collision tests.
- Statistical test batteries for generator output and selected cross-stream combinations.
- TestU01/BigCrush or a justified equivalent where applicable; passing statistical tests is not proof of every stream mapping is independent.

### B. Schedule-independence tests
Run the same simulation while varying:
- entity iteration order;
- event insertion order;
- worker count;
- task chunk size;
- CPU thread scheduling;
- spatial partitioning;
- serial versus parallel execution.

Compare RNG values by semantic address, event histories, canonical state hashes, and the declared R-level. A changed worker count must not change a physical random address.

### C. Event-order tests
- Equal timestamps with commuting events.
- Equal timestamps with non-commuting events.
- Simultaneous collision/contact events.
- Multiple events emitted by the same parent.
- Events arriving late from another logical process.
- Deterministic tie-break replay.
- Randomized tie-break distribution and bias tests where physically justified.
- NaN, infinities, signed zero, and timestamp edge cases.

### D. Retry/rollback tests
- Rejected attempt leaves accepted state unchanged.
- Retrying with identical configuration replays the same tentative draws.
- Changing the timestep follows the method's declared conditional-increment policy.
- No duplicate mass, momentum, energy, charge, or species transfer.
- Child event IDs remain stable under replay of unchanged causal inputs.
- Optimistic rollback cancels tentative outputs and restores RNG/event semantics.

### E. Stochastic model verification
- SSA reproduces known birth-death and reaction-network distributions under its assumptions.
- Tau-leaping convergence against SSA as leap size is reduced.
- Poisson/binomial sampler tests, non-negativity and propensity validation.
- SDE weak/strong convergence where applicable, including Brownian path consistency under timestep refinement.
- Monte Carlo standard error and confidence-interval coverage.
- Ensemble stream independence diagnostics and replication reproducibility.

### F. Checkpoint/replay tests
- Save/restore reproduces the next accepted events.
- Checkpoint during a safe transaction boundary restores pending queue order.
- Corrupt/incompatible RNG or model versions fail explicitly.
- Scenario fork retains parent lineage but gets the specified new random namespace.
- Event log plus snapshot reconstructs the same canonical state.
- Cross-platform R2/R3 tests compare declared QoIs, not only hashes.

## 14. Implementation sequence for the Rust core (not implemented)

1. Document RNG v1 compatibility guarantees and add explicit tests that existing saved state/seed behavior remains unchanged.
2. Define a canonical typed \`RandomAddress\` and versioned domain namespace without changing the current generator.
3. Add a counter-based generator behind a separate algorithm version, selected only after known-answer and statistical tests.
4. Define stable \`EventId\`, causal parentage, event phase, and canonical event ordering policy.
5. Add a small deterministic event queue with tests for simultaneous and non-commuting events.
6. Add a step transaction abstraction with tentative state, validation, commit/rollback, and exactly-once event IDs.
7. Add deterministic replay for a tiny two-body or reaction toy system before any broad parallel scheduling.
8. Add checkpoint schema containing pending events, RNG metadata, solver state, and canonical hashes.
9. Prototype conservative logical-process synchronization; benchmark before considering optimistic rollback.
10. Add one stochastic benchmark (birth-death or small chemical SSA), then a separate tau-leap approximation and ensemble test.
11. Add serial/parallel schedule-permutation tests and supported-platform reproducibility declarations.

Do not add a dependency solely because a library is popular. Evaluate implementation quality, licensing, portability, Rust support, test vectors, statistical evidence, maintenance, and the project's compatibility requirements first.

## 15. Gate 0 integration and unresolved decisions

This research closes the **conceptual deterministic/stochastic execution and reproducible replay specification** at research level. It does not close Gate 0 or claim an implementation.

Still open:
- constitutive model registry, material-property provenance, validity ranges, and calibration;
- integrated VVUQ acceptance matrix across physics domains;
- model-specific event simultaneity and stochastic path-coupling rules;
- selected RNG algorithm decision and statistical validation;
- checkpoint schema and version-migration design;
- prototype event engine, retry transaction, replay and stochastic benchmarks;
- platform-specific R1/R2/R3 guarantees.

Important design decisions to resolve before implementation:
1. Which world state is authoritative versus derived/cache/analysis state?
2. What is the canonical simulation-time representation for event keys across adaptive continuous solvers?
3. Which simultaneous events require joint physical resolution rather than stable serialization order?
4. Which stochastic processes are physical jump processes, SDEs, Monte Carlo estimators, or procedural choices?
5. Which processes need pathwise coupling across timestep refinement?
6. Which runs require R1 strict replay, and which use R2/R3?
7. What checkpoint boundary is safe across coupled domains?

## References

1. Salmon, J. K., Moraes, M. A., Dror, R. O., and Shaw, D. E. (2011), “Parallel Random Numbers: As Easy as 1, 2, 3,” SC '11. DOI: https://doi.org/10.1145/2063384.2063405. Introduces counter-based RNG families including Philox and Threefry for parallel computation. https://random123.com/
2. L'Ecuyer, P., Nadeau-Chamard, O., Chen, Y.-F., and Lebar, J. (2021), “Multiple streams with recurrence-based, counter-based, and splittable random number generators,” GERAD G-2021-38. Compares stream families, independence requirements, and pitfalls. https://www.gerad.ca/en/papers/G-2021-38
3. L'Ecuyer, P., Munger, D., Oreshkin, B., and Simard, R. (2017), “Random numbers for parallel computers: Requirements and methods, with emphasis on GPUs,” *Mathematics and Computers in Simulation* 135. DOI: https://doi.org/10.1016/j.matcom.2016.05.005
4. L'Ecuyer, P., Simard, R., Chen, E. J., and Kelton, W. D. (2002), “An Object-Oriented Random-Number Package with Many Long Streams and Substreams,” *Operations Research* 50(6). DOI: https://doi.org/10.1287/opre.50.6.1073.358
5. Higham, D. J. (2008), “Modeling and Simulating Chemical Reactions,” *SIAM Review*. DOI: https://doi.org/10.1137/060666457. Describes the hierarchy from discrete stochastic reaction models and SSA through tau-leaping/chemical Langevin to deterministic rate equations. https://epubs.siam.org/doi/full/10.1137/060666457
6. Gillespie, D. T. (2007), “Stochastic simulation of chemical kinetics,” *Annual Review of Physical Chemistry* 58:35–55. DOI: https://doi.org/10.1146/annurev.physchem.58.032806.104637
7. Kurve, A., Kotobi, K., and Kesidis, G. (2013), “An agent-based framework for performance modeling of an optimistic parallel discrete event simulator,” *Complex Adaptive Systems Modeling* 1:12. Discusses logical processes, event synchronization, conservative and optimistic execution. https://doi.org/10.1186/2194-3206-1-12
8. Jafer, S., Liu, Q., and Wainer, G. (2013), “Synchronization methods in parallel and distributed discrete-event simulation,” *Simulation Modelling Practice and Theory* 30:54–73. DOI: https://doi.org/10.1016/j.simpat.2012.08.003
9. McGlohon, N. and Carothers, C. D. (2021), “Unbiased Deterministic Total Ordering of Parallel Simulations with Simultaneous Events.” Studies simultaneous-event ordering, deterministic tie-breaks, and bias concerns. https://nmcglo.com/public-files/papers/2021_arxiv_ordering.pdf
10. Collange, C., Defour, D., Graillat, S., and Iakymchuk, R. (2015), “Numerical reproducibility for the parallel reduction on multi- and many-core architectures,” *Parallel Computing* 49:83–97. DOI: https://doi.org/10.1016/j.parco.2015.09.001
11. L'Ecuyer, P. (2015), “Random Number Generation with Multiple Streams for Sequential and Parallel Computing,” Winter Simulation Conference. Reviews stream management and statistical testing. https://informs-sim.org/wsc15papers/003.pdf
12. Seedrift's existing reproducibility and geophysical uncertainty research, plus the current versioned SplitMix64 implementation in \`engine/crates/seedrift-core/src/random.rs\`.

---
**Research conclusion:** A reproducible Seedrift universe needs stable physical identities, event lineage, canonical causality, addressable random draws, transaction-safe retry/rollback, and versioned checkpoint/replay. Parallel execution must not define physical randomness. Exact bitwise replay is a scoped guarantee; chaotic and stochastic systems also need numerical and statistical reproducibility contracts.
