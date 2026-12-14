# Seed Rift: Multi-Branch Radioactive Decay Networks, Weak-Process Accounting, and Numerical Acceptance Research

**Date:** 2026-12-13  
**Status:** Research and implementation specification; general network solver not yet implemented  
**Scope:** Extend the existing single-state decay and two-member Bateman prototypes into a physically auditable nuclear transformation network.

## 1. Purpose and boundary

The current Rust core contains (a) a constant-half-life expected-population model and (b) an analytic parent-to-one-daughter Bateman solution. Those are useful verification kernels, but neither represents a complete evaluated decay scheme. Real nuclides can have multiple competing decay modes, multiple daughter levels, isomeric states, delayed particle emission, and uncertain branching fractions.

This document defines the next scientifically defensible increment. It does not claim to provide a complete nuclear-data library, a validated general decay solver, or a full nuclear reaction network. It also does not infer missing branches or treat absent data as zero.

## 2. State identity must be more precise than (Z, N)

A nuclide key containing only proton number Z and neutron number N cannot distinguish a ground state from a metastable nuclear isomer. The network state identity therefore needs at least:

- proton number Z and neutron number N;
- a nuclear level/state identifier or explicit ground-state marker;
- excitation energy when evaluated and available;
- an evaluation/source identity and version;
- an explicit unknown/unresolved state representation where the evaluated scheme is incomplete.

Do not use a floating-point excitation energy as the sole identity key. It is a measured/evaluated attribute with uncertainty, not a stable identity token. Preserve source record identifiers so an isomer or level can be traced back to the adopted evaluation.

Atomic charge state and electronic configuration can matter for some decay modes, particularly electron capture and internal conversion. A first nuclear-state network may declare an atomic-environment assumption, but must not silently imply that neutral-atom tabulations apply unchanged to every plasma or highly ionized environment.

## 3. Branches are transitions, not just daughter labels

Represent each decay branch as a directed transition from one parent state to a complete set of products. A branch record should distinguish:

- decay mode and transition classification;
- daughter nuclear state(s);
- emitted particles and radiation where known;
- evaluated branching probability and its uncertainty;
- Q value and its mass convention;
- source record, evaluation version, and any adopted/derived status;
- validity assumptions, including atomic environment where relevant.

A single parent may have several mutually exclusive branches. For a complete evaluated scheme, the adopted branch probabilities should sum to one within the evaluation's stated rounding and uncertainty conventions. A partial scheme must instead carry an explicit completeness status and an unaccounted probability/sink; it must not silently renormalize the listed branches to one.

Branch fractions are conditional probabilities for a parent decay, not independent reaction rates. If the total decay constant is lambda and branch i has probability b_i, then the partial transition rate is lambda_i = b_i lambda, subject to the convention used by the source. Do not multiply by a second branching fraction if an imported partial rate already includes it.

## 4. Continuous expected-population network

For a fixed set of nuclear states and constant transition rates, let N_j(t) be the expected population of state j. For transition j -> i with partial rate lambda_(j->i), the linear system is

    dN_i/dt = sum_j lambda_(j->i) N_j - N_i sum_k lambda_(i->k)

or, in vector form,

    dN/dt = A N.

Off-diagonal entries of A are non-negative production rates; each diagonal entry is the negative sum of all represented outgoing rates, including explicitly represented sinks. The matrix is a continuous-time Markov generator under the column-vector convention above.

For a closed set of tracked states with every decay product represented as a tracked state, total expected population is conserved by transitions that preserve one tracked nucleus per event. If a decay emits multiple tracked nuclei, changes the number of tracked nuclear objects, or sends products outside the represented network, conservation of the simple sum of N is not expected. Instead, validate the appropriate baryon, charge, and particle inventories across the full product set.

For a network that records only selected nuclides, a disappearing parent is not automatically a physical loss. The model must identify whether it decays to an untracked daughter, a sink, a stable product outside the selected domain, or an unresolved branch.

## 5. Weak decays require complete particle accounting

The existing nuclide-only reaction contract correctly rejects weak reactions from its strong/electromagnetic conservation scope. A future weak-process representation must include explicit particle species and quantum-number bookkeeping.

Examples of the required accounting include:

- beta-minus: neutron -> proton + electron + electron antineutrino at the nucleon level;
- beta-plus: proton -> neutron + positron + electron neutrino;
- electron capture: proton + bound electron -> neutron + electron neutrino;
- alpha decay: parent nucleus -> daughter nucleus + helium-4 nucleus;
- gamma de-excitation: excited nuclear state -> lower nuclear state + photon.

These are schematic transformations, not substitutes for nuclear-state-specific evaluated decay schemes. For weak transitions, check electric charge, baryon number, and the appropriate lepton-number bookkeeping, while representing neutrino flavor and particle/antiparticle identity explicitly. Atomic electrons, positrons, neutrinos, photons, and nuclear states must not be collapsed into one generic “emission” type.

For alpha decay, the daughter and alpha particle together carry the parent baryon number and charge. For beta processes, the nuclear proton number changes while emitted leptons complete electric-charge accounting. A check performed on (Z,N) alone will therefore report an apparent violation and is not a valid complete weak-process test.

## 6. Stochastic events versus deterministic expectations

The ODE network evolves ensemble expectations. It does not produce individual decay histories. If individual events are later required, use a continuous-time stochastic event process with a declared random-stream contract.

For a parent population n_j and partial rate lambda_(j->i), the event propensity is n_j lambda_(j->i) for a single-parent transition. The waiting-time distribution and branch selection must be consistent with the total hazard. A stochastic realization should be reproducible from a recorded algorithm version, seed, stream partitioning, event ordering policy, and checkpoint state.

Do not mix an expected-population ODE with sampled individual events without a clearly defined hybrid coupling method. Such coupling can double-count or omit decay events.

## 7. Numerical methods and acceptance tests

A general network can become stiff when it combines very short-lived intermediates with long-lived parents. The implementation should not begin with an unqualified explicit integrator.

Minimum method ladder:

1. Exact scalar exponential decay as a unit test oracle.
2. Exact two-member Bateman chain as a second oracle, including equal and nearly equal rates.
3. Small triangular networks with analytically known solutions.
4. Competing branches from one parent, with exact expected branch yields.
5. Cyclic or coupled networks only when physically justified; do not invent cycles in radioactive decay data.
6. Stiff synthetic networks with rate ratios spanning multiple orders of magnitude.
7. Evaluated benchmark schemes with pinned data snapshots and independently calculated reference values.

Acceptance criteria should include:

- convergence under time-step/tolerance refinement;
- non-negative populations within a documented numerical tolerance;
- correct initial conditions and zero-time identity;
- agreement with exact scalar and Bateman solutions;
- conservation of the appropriate tracked inventories, accounting for explicit sinks and emitted products;
- correct branch-yield ratios for competing branches;
- finite behavior for very small and very large rates/times;
- stable handling of repeated or nearly repeated decay constants;
- explicit reporting of solver failure rather than silently clipping large errors;
- reproducibility of deterministic runs.

Positivity clipping is not a substitute for a positivity-preserving method or a quantified error bound. Any tiny negative round-off repair must be bounded, recorded, and shown not to change conserved inventories materially.

## 8. Evaluated data ingestion and provenance

Candidate sources include ENSDF, the IAEA Nuclear Data Services LiveChart, NNDC NuDat, and evaluated atomic/nuclear mass datasets such as AME/NUBASE. These sources overlap but are not interchangeable. Pin the evaluation version, retrieval date, record identifier, units, and mass convention.

A robust importer must:

- preserve source values and uncertainties separately from normalized internal values;
- distinguish unknown, not applicable, unreported, and zero;
- retain metastable-state labels and level identifiers;
- preserve multiple decay modes and all reported branches;
- record whether a branching fraction is measured, evaluated, adopted, inferred, or derived;
- retain source precision and rounding;
- reject malformed records rather than inventing defaults;
- generate an immutable import manifest and content hash.

No production simulation should silently fetch mutable live data at runtime. Build-time or explicit update-time imports should produce pinned, reviewable data artifacts.

## 9. Q values and mass conventions

For a reaction, Q is the initial rest energy minus the final rest energy, with emitted particles included and a consistent mass convention. Atomic masses may be used for some beta-decay calculations only when electron accounting and the convention are handled correctly. Nuclear masses, neutral-atom masses, ionic masses, and excited-state masses must not be mixed casually.

The future mass-data type should carry:

- mass value and uncertainty;
- atomic versus nuclear mass convention;
- neutral-atom or ionic state assumptions where applicable;
- excitation energy/state linkage;
- source/evaluation/version;
- unit and conversion provenance.

A Q-value function must return both the central value and propagated uncertainty, and must reject incompatible conventions unless a justified conversion is applied. The exact conversion constant and its uncertainty should be versioned from an authoritative constants release.

## 10. Uncertainty and correlated inputs

Branch probabilities, half-lives, masses, and Q values can be correlated or share evaluation systematics. Treating every input uncertainty as independent can understate or overstate output uncertainty.

The current Seed Rift covariance type validates matrix structure and positive semidefiniteness but does not propagate uncertainty. A decay-network uncertainty layer must define parameter identities, covariance ordering, units, source linkage, and a propagation strategy. Possible approaches include linearized sensitivity propagation for sufficiently smooth regimes and reproducible Monte Carlo for nonlinear or non-Gaussian cases. The chosen method and sampling algorithm must be recorded.

Do not assign zero uncertainty to a value merely because the source omitted an uncertainty.

## 11. Implementation sequence

1. Introduce an explicit nuclear-state identity that distinguishes ground and isomeric states.
2. Introduce typed emitted-particle identities and product stoichiometry.
3. Add a decay-branch record with source provenance and completeness status.
4. Validate branch probability sets without silently renormalizing incomplete data.
5. Add weak-process quantum-number accounting in a separate, explicit validation path.
6. Build a small constant-rate network matrix representation and test its sign/column convention.
7. Add a solver only after the exact-oracle and synthetic-network benchmark suite exists.
8. Add pinned evaluated-data ingestion and mass/Q-value contracts.
9. Add uncertainty propagation and data-quality diagnostics.
10. Only then connect nuclear networks to stellar evolution, nucleosynthesis, and larger-scale astrophysical histories.

## 12. Explicit non-claims

This work does not yet provide a general decay-network solver, an evaluated nuclear data importer, a validated nuclear mass table, a Q-value engine, a stellar evolution model, or a complete nucleosynthesis simulator. It does not establish the origin of the universe or a mechanism for creation from absolute nothingness. The current single-state and two-member analytic kernels remain limited verification components.

## References and data resources

- National Nuclear Data Center, Evaluated Nuclear Structure Data File (ENSDF): https://www.nndc.bnl.gov/ensdfarchivals/
- International Atomic Energy Agency, ENSDF: https://nucleus.iaea.org/Pages/evaluated-nuclear-structure-data-file.aspx
- NNDC NuDat 3 guide: https://www.nndc.bnl.gov/nudat3/guide/
- IAEA Nuclear Data Services, LiveChart: https://nds.iaea.org/relnsd/vcharthtml/VChartHTML.html
- IAEA LiveChart API notebook: https://iaea-nds.github.io/lc_api_notebook/
- NNDC ENDF/B-VII.1 decay sublibrary: https://www.nndc.bnl.gov/endf-b7.1/decay.html
- Atomic Mass Evaluation / AME and NUBASE evaluated nuclear properties: https://www-nds.iaea.org/amdc/
- NIST, CODATA recommended values of the fundamental physical constants: https://physics.nist.gov/cuu/Constants/index.html


## 13. Implemented conservation contract and its boundary

The Rust core now provides a first executable branch-level conservation check in `engine/crates/seedrift-core/src/decay_scheme.rs`:

- Nuclear-state products contribute integer baryon number (A=Z+N) and nuclear electric charge (Z).
- Neutrons/protons and their antiparticles contribute signed baryon number; protons and antiprotons also contribute signed electric charge.
- Electrons/positrons contribute charge and signed electron-flavor lepton number.
- Electron neutrinos and antineutrinos contribute signed electron-flavor lepton number.
- Photons contribute zero to these three additive totals.
- Every branch can be checked against one parent state. The check rejects baryon-number, electric-charge, or electron-flavor-lepton-number mismatches using exact integer arithmetic.

The electron-flavor quantity is deliberately named as a **local decay-vertex bookkeeping contract**, not a universal exact conservation law through neutrino propagation. Neutrino flavor oscillations mean flavor labels do not remain fixed during propagation. This implementation does not model neutrino mixing, mass eigenstates, Majorana neutrinos, or possible total-lepton-number-violating processes. The Particle Data Group's 2025 *Tests of Conservation Laws* review summarizes experimental tests of lepton, baryon, flavor, and electric-charge conservation; these are empirical constraints and model-dependent statements, not permission to assume every proposed quantum number is an exact symmetry in every extension of the Standard Model.

Electron capture is not validated by this final-products-only method: the captured bound electron must be represented on the initial side of the transition, with atomic/ionic state bookkeeping made explicit. Muon- and tau-flavor leptons are also outside the current product vocabulary. These omissions are intentional and must be represented as unsupported, not silently treated as zero.

### Executable acceptance coverage

Tests now exercise beta-minus and beta-plus product accounting, an isomer-to-ground gamma transition, neutron emission, and independent rejection cases for baryon number, electric charge, and electron-flavor lepton number. The Rust Core workflow passed formatting, all 82 workspace tests, and Clippy with warnings denied for the verified source revision.

This remains a **branch validator**, not a complete nuclear reaction/decay network. It does not yet enforce angular momentum, parity, energy/Q-value thresholds, nuclear-state excitation energies, atomic electron shells, or neutrino propagation. The next solver work must not treat these three additive checks as a complete physical admissibility test.

## 14. Updated references

- A. Pich and M. Ramsey-Musolf, Particle Data Group, *Tests of Conservation Laws*, Review of Particle Physics 2025, revised October 2025: https://pdgweb.lbl.gov/2025/reviews/rpp2025-rev-conservation-laws.pdf


## 15. Implemented constant-rate network operator — 2026-12-13

The Rust core now includes `engine/crates/seedrift-core/src/decay_network.rs`, which assembles the linear expected-population operator for a constant-rate decay network.

For a column population vector \(\mathbf{N}\), the module defines

\[
\frac{d\mathbf{N}}{dt}=A\mathbf{N},
\]

with the explicit convention that **rows are daughter states and columns are parent states**. For parent state \(i\) with total decay constant \(\lambda_i\), branch \(b\) with probability \(p_{ib}\), and product multiplicity \(m_{jib}\) for daughter state \(j\),

\[
A_{ji} = \lambda_i\sum_b p_{ib}m_{jib}\quad (j\ne i),
\qquad
A_{ii} \mathrel{-}= \lambda_i.
\]

The implementation stores a row-major matrix in s\(^{-1}\), while retaining the stated mathematical row/column convention. Each unstable state must have exactly one branch scheme; stable states must not have a decay scheme. Branches are checked with the current exact local baryon-number, electric-charge, and electron-flavor bookkeeping before their daughter-state contributions are assembled.

### Incomplete evaluations

An incomplete scheme's unaccounted probability is not renormalized into known branches. The parent still loses population at its full total decay rate, while only known branches contribute daughter production. The difference is an explicitly untracked sink in this reduced network. It is not evidence that physical baryon number or energy disappears; it means the omitted product channel is not represented in this state vector.

### Executable coverage added

The new module tests:
- a one-step parent-to-stable-daughter derivative against the expected rate;
- competing branches into distinct ground/isomer states;
- explicit unaccounted probability as an untracked sink;
- rejection of a scheme on a stable node;
- rejection of an unstable node without a scheme;
- population-vector shape and non-finite/negative population errors;
- rejection of daughter states absent from the network.

### Scope and remaining work

This is a **network generator/operator**, not yet a time integrator. It does not claim numerical propagation, stiffness handling, positivity preservation over finite steps, or validated long-time solutions. A stiff solver must be selected only after exact small-network oracles, positivity and admissibility tests, conservation/accounting tests, and time-step or tolerance refinement benchmarks are in place.

The current branch-conservation vocabulary also limits accepted branch types. Electron capture needs explicit incoming electron and atomic/ionic-state treatment; neutrino oscillation, excitation-energy/Q-value thresholds, angular momentum, parity, and evaluated-data provenance remain outside this operator. Spontaneous-fission and other multi-nuclear-product branches can be represented only to the extent that every nuclear product is present as a tracked network state and the branch passes the current validator; this is not yet a complete fission-energy or particle-transport model.

**Verification:** Rust Core workflow run `49094420631` passed on source commit `280808c89498e8e87d3259bd660103cbb29daf4f`: `cargo fmt --all -- --check`, `cargo test --workspace` (89 passed, 0 failed), and `cargo clippy --workspace --all-targets -- -D warnings`.

**No general time integrator, evaluated nuclear-data importer, Q-value engine, or nucleosynthesis simulator is claimed.**


## 16. Constant-rate expected-population propagation added — 2026-12-14

A constant-rate population propagator has now been added in `engine/crates/seedrift-core/src/decay_integrator.rs`. It uses uniformization of the existing generator:

\[
P=I+\frac{A}{q},\qquad
\mathbf N(t+\Delta t)=e^{-q\Delta t}
\sum_{k=0}^{\infty}\frac{(q\Delta t)^k}{k!}P^k\mathbf N(t),
\]

where \(q\) is the largest total decay constant. Intervals are subdivided so each local uniformization parameter is no greater than one. A geometric upper bound on the remaining non-negative series tail controls truncation, and the reported global 1-norm error bound accounts for amplification over later substeps.

A deterministic one-parent/one-daughter beta-minus fixture compares propagated populations with the analytic exponential solution and checks the daughter error against the reported truncation bound. The first validation attempt exposed an overly strict assertion relative to the declared solver tolerance; the assertion was corrected to verify the returned error bound rather than demand unjustified extra precision.

**Current validation:** Rust Core run `49282373177` has passed formatting, all workspace tests, Clippy with warnings denied, scientific CLI smoke tests, release CLI build, and artifact staging/upload. The NIST reference benchmark and subsequent nuclear-data/covariance audits are still running; the overall workflow has not yet reached its final gate.

This narrows the earlier “no time integrator” statement: a constant-rate expected-population propagator now exists. It is not a general stiff reaction-network solver. Time-dependent/environment-coupled rates, stochastic event sampling, general reaction kinetics, transport, energy deposition, neutrino transport, uncertainty propagation, evaluated-data import into complete network schemes, and integration with solver transactions/conservation ledgers remain unfinished. The earlier scope limitations on branch validation and nuclear-state physics still apply.
