# Seedrift Statistical Mechanics, Nonequilibrium Thermodynamics, and Multiscale Physics Research

**Research date:** 2026-12-13  
**Research gate:** Gate 0 — scientific modeling and numerical foundations  
**Status:** Research synthesis and implementation specification; not an implemented solver  
**Purpose:** Establish the physical and mathematical bridge from microscopic particle dynamics to statistical, kinetic, and continuum simulation, including the assumptions and information that must be preserved when changing representation.

## 1. Executive finding

Seedrift cannot simulate every constituent of a universe explicitly, but it also cannot replace microscopic physics with continuum fields everywhere and assume that the result remains valid. The correct approach is a hierarchy of physical descriptions whose applicability is determined by scale separation, collision/relaxation behavior, local equilibrium, relevant observables, and the accuracy required by the phenomenon.

Three descriptions must be distinguished:

1. **Microscopic dynamics:** individual degrees of freedom and their interactions. Classical molecular dynamics or quantum methods may be appropriate for selected small systems and material-property calculations.
2. **Kinetic/statistical dynamics:** probability distributions over position, momentum/velocity, species, internal states, or other microscopic variables. Examples include the Boltzmann equation, kinetic plasma models, and stochastic population descriptions.
3. **Continuum dynamics:** coarse fields such as mass density, momentum density, energy density, temperature, pressure, composition, and electromagnetic fields. Hydrodynamic and continuum equations apply when their closure assumptions are adequate.

These are not interchangeable visual or gameplay quality levels. They are distinct models with different state variables, equations, closure assumptions, costs, and validity domains. Kinetic theory provides a route from microscopic statistical behavior to hydrodynamic equations in appropriate limits; it does not prove that continuum assumptions hold in every region or at every time.

**Key design conclusion:** Seedrift needs a model-selection and representation-transition policy based on physical regime indicators and error budgets. Every representation change must preserve the moments and invariants relevant to the receiving model, record information that is discarded, and quantify unresolved fluctuations or uncertainty.

## 2. Microscopic state, macrostates, and statistical ensembles

A microscopic state specifies the degrees of freedom of a system at a chosen description level. For a classical system of N particles, a phase-space point may be represented by positions and momenta:
`(q_1, ..., q_N, p_1, ..., p_N)`.
A macrostate instead describes selected aggregate properties such as energy, volume, particle number, density, temperature, pressure, or composition.

A macrostate does not uniquely identify a microstate. Many microscopic configurations can correspond to the same macroscopic measurements. Statistical mechanics assigns probabilities to microscopic states under specified constraints and uses those probabilities to predict macroscopic observables and fluctuations.

### 2.1 Microcanonical ensemble

For an isolated system with fixed energy E, volume V, and particle number N, the microcanonical description assigns probability over accessible states consistent with the conserved constraints. In the classical equilibrium formulation, entropy is related to the accessible phase-space volume or density of states. The exact convention depends on the density-of-states definition and phase-space normalization.

This ensemble is the natural conceptual reference for isolated equilibrium systems, not a universal description of open planetary environments.

### 2.2 Canonical ensemble

For a system in thermal contact with a reservoir at temperature T, with fixed N and V, the canonical probability of microstate i is:
[
p_i = rac{e^{-eta E_i}}{Z}, qquad eta = rac{1}{k_B T}
]
where
[
Z(N,V,T)=sum_i e^{-eta E_i}
]
is the partition function (or the corresponding phase-space integral for classical continuous states).

The Helmholtz free energy is:
[
F=-k_B Tln Z
]
and equilibrium mean observables can be obtained from derivatives of the appropriate thermodynamic potential. This makes the partition function a compact bridge between microscopic energy levels and equilibrium thermodynamics.

### 2.3 Grand-canonical ensemble

When a system exchanges both energy and particles with reservoirs, particle number fluctuates. The grand-canonical weight includes chemical potential:
[
p_{i,N}=rac{e^{-eta(E_{i,N}-mu N)}}{Xi}
]
where `Xi` is the grand partition function. This is relevant to open subsystems exchanging matter with an environment, although actual planetary and chemical systems may require multiple species, reactions, spatial transport, and nonequilibrium treatment beyond a single equilibrium ensemble.

### 2.4 Important limits

- An ensemble is a probability model conditioned on constraints; it is not a literal claim that a system is physically duplicated many times.
- Equilibrium ensemble predictions do not by themselves describe transient evolution, reaction pathways, transport, or the time required to equilibrate.
- Equivalence of ensembles is a useful thermodynamic-limit result under suitable conditions, not a universal identity for small, finite, long-range-interacting, or strongly constrained systems.
- Temperature is not a universal state variable for every arbitrary microscopic distribution. Its use requires an appropriate thermodynamic or kinetic definition.
- A single mean value can hide important fluctuations, rare events, phase coexistence, spatial correlations, or non-Gaussian behavior.

**Seedrift requirement:** Store the definition and constraints of a statistical state explicitly. Never store a temperature or pressure value without its model context, composition, phase, averaging scale, and validity range.

## 3. From microscopic mechanics to kinetic equations

For a classical many-particle system, the microscopic dynamics can be represented through Hamiltonian mechanics and Liouville evolution of a phase-space probability density. The exact many-body distribution is generally too expensive to evolve directly for large N.

Reduced descriptions are obtained by focusing on lower-order distributions and deriving or approximating their evolution. This produces a hierarchy of coupled distribution equations; closing that hierarchy requires assumptions or models about correlations and interactions.

For a dilute classical gas, the Boltzmann equation describes the evolution of a one-particle distribution function `f(x,v,t)`:
[
rac{partial f}{partial t}
+mathbf vcdot
abla_{mathbf x}f
+mathbf acdot
abla_{mathbf v}f
= C[f]
]
where `a` is acceleration and `C[f]` is the collision operator. The standard dilute-gas collision operator is built around binary collisions and assumptions such as molecular chaos. It is not a universal kinetic equation for dense liquids, strongly correlated matter, granular media, quantum fluids, or all plasmas without appropriate extensions.

Moments of the distribution function give macroscopic quantities such as number density, momentum density, and kinetic energy density. Collision invariants constrain the collision operator so that appropriate moments conserve particle number, momentum, and energy for the modeled collision process.

The Boltzmann H-theorem establishes monotonic behavior of the kinetic entropy functional under the equation's assumptions and provides a kinetic account of approach toward equilibrium. It must not be misused as a claim that every subsystem in a driven, open, chemically reacting universe monotonically increases its own entropy in isolation.

### 3.1 Hydrodynamic limit

When collisions establish local equilibrium on timescales short compared with macroscopic evolution, and microscopic lengths are small compared with the characteristic flow length, kinetic theory can yield fluid equations. The Chapman–Enskog procedure is a systematic route for deriving hydrodynamic approximations as an expansion in a small Knudsen number.

The zeroth-order approximation yields ideal-fluid behavior under the relevant assumptions. First-order corrections yield Navier–Stokes-type viscous stress and heat conduction, with transport coefficients connected to the kinetic model. Higher-order corrections are not automatically more reliable in every regime; their asymptotic validity and stability must be assessed.

**Seedrift requirement:** The fluid solver must not be selected solely because the simulated object is visually called a gas, atmosphere, ocean, plasma, or cloud. Select a model from the actual physical regime, scale separation, collision/relaxation behavior, and required observables.

## 4. The regime indicator: Knudsen number and related scales

The Knudsen number compares a characteristic microscopic mean free path `lambda` with a macroscopic length scale `L`:
[
Kn=rac{lambda}{L}
]

It indicates whether local continuum assumptions are plausible. It is a regime indicator, not a universal one-number certificate of model validity. The relevant length scale can vary spatially and temporally; boundary layers, shocks, rarefied regions, interfaces, and expanding flows may have different local regimes.

A common engineering classification for dilute-gas flows uses approximate ranges:
- `Kn < 0.01`: continuum/no-slip Navier–Stokes often works well.
- `0.01 < Kn < 0.1`: slip-flow effects and modified boundary conditions may matter.
- `0.1 < Kn < 10`: transition regime; conventional continuum closure becomes unreliable and kinetic methods may be required.
- `Kn > 10`: free-molecular behavior becomes important.

These boundaries are conventional guides, not universal phase transitions. Geometry, collision model, gas composition, gradients, wall interactions, and the observable of interest matter. In some applications, continuum assumptions can show breakdown at lower Kn values.

Other dimensionless groups also matter:
- Reynolds number: inertial versus viscous effects.
- Mach number: flow speed relative to sound speed and compressibility.
- Peclet number: advective versus diffusive transport.
- Prandtl number: momentum versus thermal diffusivity.
- Damköhler number: reaction timescale versus transport/flow timescale.
- Froude number: inertia versus gravity in free-surface flows.
- Rossby number: inertia versus rotational effects.
- Plasma beta and relevant collisionality parameters for magnetized plasma regimes.

These numbers answer different questions. No single dimensionless number selects every physical model.

**Seedrift requirement:** Regime selection should be local and process-specific. A planetary atmosphere may be continuum in its dense lower layers while becoming rarefied at high altitude; a stellar plasma requires a different kinetic/MHD assessment; a molecular reactor may need explicit stochastic chemistry even when the surrounding solvent is represented as a continuum.

## 5. Equilibrium, local equilibrium, and strong nonequilibrium

Global equilibrium means the macroscopic state has no persistent net gradients or fluxes under the chosen constraints. Many natural systems are not globally equilibrated: stars radiate, planets cool, atmospheres circulate, oceans mix, chemical reactors consume gradients, and ecosystems exchange matter and energy.

Local-equilibrium thermodynamics assumes that small enough fluid elements relax rapidly enough internally to be assigned equilibrium-like thermodynamic properties, even while those properties vary over space and time. This permits local equations of state and entropy relations to be used in continuum transport models.

That assumption fails or requires extension when gradients are too steep, changes are too rapid, distributions are strongly anisotropic or non-Maxwellian, relaxation times are not short, or the chosen averaging volume is not representative.

Near equilibrium, linear irreversible thermodynamics relates fluxes to thermodynamic forces:
[
J_i=sum_j L_{ij}X_j
]
where `J_i` are fluxes, `X_j` are conjugate driving forces, and `L_ij` are phenomenological coefficients. Under the appropriate microscopic reversibility and variable-parity assumptions, Onsager reciprocal relations constrain these coefficients.

This linear relation is not a universal constitutive law far from equilibrium. Strongly driven systems can require nonlinear constitutive relations, kinetic equations, explicit reaction networks, memory terms, stochastic models, or additional state variables.

### 5.1 Entropy balance and production

For a local continuum description, an entropy balance can be written schematically:
[
rac{partial s}{partial t}+
ablacdotmathbf J_s
=sigma_s
]
where `s` is entropy density, `J_s` entropy flux, and `sigma_s` local entropy production. In classical irreversible thermodynamics, admissible dissipative processes produce nonnegative entropy under the theory's assumptions.

For open systems, entropy can flow across boundaries. A local subsystem can become more ordered while exporting entropy and consuming free energy. Therefore Seedrift must distinguish:
- stored energy from energy flux;
- total energy from available free energy/exergy;
- entropy stored in a subsystem from entropy transported across its boundary;
- reversible energy transfer from irreversible dissipation;
- internal production from imported/exported entropy.

Do not infer life, complexity, or self-organization from entropy production alone.

## 6. Fluctuations, noise, and finite populations

A continuum model typically evolves average fields. But microscopic systems fluctuate around those averages. Fluctuations may be negligible for a large bulk reservoir and decisive in a small chemical compartment, a nucleation event, a rare reaction, a small population, or a near-critical system.

The fluctuation–dissipation theorem relates equilibrium fluctuations to linear response/dissipation under defined assumptions. It is a powerful bridge between measured fluctuations and macroscopic response, but it is not a universal noise generator for arbitrary far-from-equilibrium systems. Extensions and violations must be treated carefully.

Seedrift should choose between:
- deterministic continuum fields when fluctuations are negligible for the requested observable;
- stochastic continuum/fluctuating hydrodynamics when field-level thermal fluctuations matter and the model is justified;
- kinetic distributions when non-equilibrium velocity or internal-state distributions matter;
- particle or molecular methods for selected microscopic events;
- stochastic reaction/population models when discrete counts and extinction or rare-event behavior matter.

Do not add arbitrary random noise to make a simulation look natural. A stochastic term requires a physical interpretation, scale, distribution, covariance, calibration, and conservation/accounting behavior.

## 7. From statistical theory to continuum conservation laws

The macroscopic continuum state is commonly built from conserved densities:
- mass or species number;
- momentum;
- total energy;
- charge, where electromagnetism requires it;
- elemental inventories for reacting mixtures;
- additional conserved or approximately conserved quantities appropriate to the subsystem.

A generic local balance law is:
[
rac{partial U}{partial t}+
ablacdot F(U,
abla U)
=S(U,
abla U)
]
where `U` is a vector of conserved state densities, `F` is flux, and `S` represents physical sources and sinks.

The integral form over a control volume `V` is:
[
rac{d}{dt}int_V U,dV
=-int_{partial V}Fcdot n,dA+int_V S,dV
]

This integral form is the basis for local finite-volume conservation. Shared interfaces must use equal-and-opposite numerical fluxes so that internal exchange cancels in the global ledger.

Finite-volume discretization is especially suitable for many conservation-law problems because each cell update is a balance of boundary fluxes and sources. However, local conservation alone does not guarantee accuracy, stability, positivity, correct shock behavior, or convergence to the physically relevant solution. The numerical flux, reconstruction, limiter, mesh geometry, time integration, boundary conditions, and admissibility constraints all matter.

### 7.1 Admissibility and thermodynamic consistency

A numerical state must remain physically admissible:
- density and species concentrations cannot become negative;
- absolute temperature must remain positive in models that use it;
- pressure and internal energy must be compatible with the equation of state;
- composition fractions must obey their normalization and elemental constraints;
- phase fractions and volume fractions must remain within valid bounds;
- chemical and charge balances must remain consistent;
- numerical dissipation must not be mistaken for physical dissipation.

A solver may conserve total mass while producing negative cell concentrations. It may conserve energy while producing an inadmissible equation-of-state state. Both conservation and admissibility need explicit tests.

## 8. Equations of state and constitutive closure

Conservation laws alone are not a closed physical model. They need constitutive relations:
- equation of state linking thermodynamic variables;
- viscosity and thermal conductivity;
- diffusion coefficients and chemical activities;
- phase-equilibrium or phase-kinetic relations;
- radiative opacity/emissivity;
- elastic, plastic, fracture, and rheological laws;
- electromagnetic conductivity and transport relations;
- reaction kinetics and species-dependent source terms.

A constitutive model has a validity range in temperature, pressure, density, composition, phase, strain rate, frequency, and other relevant variables. Extrapolating beyond its calibrated range must be explicit and uncertainty-aware.

Thermophysical property data can contain experimental and model inconsistencies. Data validation should test physical trends, cross-property thermodynamic consistency, valid ranges, and deviations between measurements and model-derived values. A model's precision in output digits does not imply equivalent accuracy in its inputs.

**Seedrift requirement:** Every equation-of-state or material-property record must carry provenance, units, composition, validity bounds, uncertainty, and interpolation/extrapolation policy.

## 9. Representation transitions and hybrid simulation

A multi-fidelity world simulator needs to transition between microscopic, kinetic, continuum, and statistical-population representations. These transitions are not merely changes in mesh resolution.

A transition must identify:
1. the source representation and its assumptions;
2. the target representation and its closure;
3. the physical region and time interval;
4. the moments/invariants required by the target;
5. unresolved fluctuations and correlations;
6. the approximation error and uncertainty introduced;
7. the reversibility or irreversibility of the transition;
8. the provenance needed to reconstruct what was discarded.

Examples:
- Molecular simulations may provide calibrated equations of state, diffusivities, reaction rates, or surface parameters for larger-scale models.
- Kinetic gas models may provide density, momentum, energy, and stress/heat-flux information to a continuum solver when a hydrodynamic regime is recovered.
- Continuum fields may provide local boundary conditions to a particle or molecular submodel around a critical interface.
- Individual chemical molecules may be replaced by stochastic count or concentration fields only when discrete molecular identity is no longer relevant to the observable.
- Individual stars or planetesimals may be replaced by statistical populations only if the required mass, momentum, angular momentum, composition, orbital distribution, and uncertainty are preserved.

The transition may be one-way if information is discarded. If later simulation requires that information, it must be retained in a compact statistical/provenance representation or recomputed from a higher-fidelity model.

## 10. Seedrift model-selection architecture

Proposed domain-independent contracts:

### 10.1 Model descriptor

Each physical model declares:
- model identifier and version;
- state-variable schema and units;
- governing equations and constitutive closure;
- initial and boundary conditions;
- assumptions and physical regime;
- validity ranges and known breakdown criteria;
- conservation laws and admissibility constraints;
- solver, timestep restrictions, and stability requirements;
- calibration/validation evidence;
- uncertainty and parameter provenance;
- supported observables and error tolerances.

### 10.2 Regime assessor

The regime assessor evaluates relevant dimensionless numbers, relaxation times, gradients, collision rates, characteristic lengths, and requested observables. It recommends a model only within declared applicability bounds. If no supported model is valid, the system must report an unsupported regime rather than silently applying a familiar solver.

### 10.3 Coupling and ledger layer

Subsystems exchange integrated fluxes and explicit state updates. A shared ledger tracks:
- mass and elemental species;
- momentum and angular momentum;
- total energy and energy forms;
- charge and electric current where relevant;
- entropy flux and production where the model supports them;
- uncertainty and numerical residuals.

Coupled solvers must avoid double-counting sources, sinks, work, radiation, or reaction enthalpy. Operator splitting is an approximation: its order, stability, splitting error, and conservation behavior must be measured.

### 10.4 Fidelity is not one scalar

Seedrift should not have a single universal quality number that chooses all models. At least four axes are distinct:
- physical representation fidelity;
- spatial/temporal numerical resolution;
- stochastic/statistical resolution;
- visual rendering detail.

A region may use a high-resolution visual mesh while its climate remains reduced-order. A small chemical compartment may require stochastic molecule counts despite being visually tiny. A rarefied atmospheric boundary may require kinetic treatment even when a neighboring region uses continuum fluid dynamics.

## 11. Verification and validation plan

A Gate 0 implementation-ready specification needs a layered benchmark suite.

### Statistical-mechanics benchmarks
- ideal-gas partition function and equation-of-state limits;
- canonical energy and fluctuation relations for systems with known solutions;
- ensemble sampling and probability normalization;
- thermodynamic derivative consistency;
- finite-size behavior where ensemble equivalence is not assumed.

### Kinetic-to-fluid benchmarks
- collision invariants and conservation under the kinetic collision operator;
- Maxwellian equilibrium recovery for supported collision models;
- homogeneous relaxation and transport-coefficient tests;
- comparison of kinetic and hydrodynamic solutions as Kn decreases;
- rarefied and slip-flow benchmark cases;
- correct failure or regime warning when continuum assumptions break down.

### Continuum and numerical benchmarks
- exact or manufactured solutions for advection, diffusion, Euler, and Navier–Stokes subsets;
- shock-tube and contact-discontinuity tests where appropriate;
- hydrostatic equilibrium and well-balanced gravity cases;
- closed-box conservation and boundary-flux accounting;
- positivity/admissibility under difficult states;
- grid and timestep refinement with observed convergence order;
- entropy inequality checks for schemes whose mathematical formulation requires them;
- equation-of-state and transport-property comparison against reference data.

### Coupled-system benchmarks
- energy transfer between thermal, mechanical, chemical, and radiative reservoirs;
- reaction/transport coupling with elemental and charge conservation;
- multi-rate coupling and operator-splitting refinement;
- representation-transition tests with invariant and uncertainty accounting;
- reproducibility tests across repeated runs and supported platforms.

Passing unit tests alone does not establish physical validity. Verification checks that the equations are solved correctly; validation checks whether the model represents the intended real phenomenon adequately for the stated purpose. Uncertainty quantification bounds what the model can support.

## 12. Consequences for the Rust engine

The existing Rust core provides useful foundations such as typed SI quantities, coordinate-aware vectors, identities, deterministic random streams, time handling, and a fixed-step runtime. It does not yet implement the statistical-mechanical, kinetic, thermodynamic, or continuum solvers described here.

Do not add a generic all-purpose physics solver to the core. Keep the core responsible for stable primitives and contracts; domain crates should own their equations, state, numerical methods, and benchmarks.

Potential future boundaries (names are provisional, not an instruction to create all crates immediately):
- physical quantities and units;
- model metadata and validity descriptors;
- conservation ledgers and flux interfaces;
- statistical ensemble and sampling utilities;
- kinetic distribution and collision models;
- thermodynamic state and equation-of-state interfaces;
- continuum conservation-law infrastructure;
- solver diagnostics, uncertainty and benchmark harnesses.

Before creating these modules, inspect the actual workspace and existing APIs to avoid duplicate abstractions. Do not add third-party runtime dependencies merely because a paper or reference solver uses them.

## 13. What this research does not establish

- It does not identify one universal microscopic-to-macroscopic closure.
- It does not make Navier–Stokes valid for all gases, plasmas, dense fluids, or interfaces.
- It does not prove that local thermodynamic equilibrium holds everywhere.
- It does not make linear irreversible thermodynamics valid far from equilibrium.
- It does not establish that entropy production predicts biological complexity or the origin of life.
- It does not validate a particular Seedrift runtime implementation.
- It does not demonstrate that current performance targets are achievable; those require measured prototypes and hardware-specific profiling.

## 14. Research conclusions and next Gate 0 work

The microscopic-to-macroscopic bridge is now specified at the research level. The main missing foundations are not additional disconnected topics, but cross-domain closure and verification:

1. Reconcile mechanics, fields, statistical mechanics, thermodynamics, kinetic theory, and continuum conservation in a common physical-regime map.
2. Define model contracts and conservation ledgers consistently across existing domain documents.
3. Establish equations-of-state and constitutive-data provenance and validity policy.
4. Specify deterministic and stochastic simulation semantics, including random-stream ownership and reproducibility limits.
5. Define numerical error, convergence, stability, admissibility, and uncertainty reporting as common engine-level contracts.
6. Map these contracts to the existing Rust core without prematurely implementing every domain solver.

**Gate status:** This document closes one major research gap in Gate 0: the statistical/kinetic/continuum transition. Gate 0 remains open until the wider foundations are reconciled, cross-reviewed, specified, prototyped, and validated as separate milestones.

## 15. References

1. Rodrigo Soto, *Kinetic Theory and Transport Phenomena*, Chapter 4, “The Boltzmann equation for dilute gases” (2016), Oxford University Press. https://doi.org/10.1093/acprof:oso/9780198716051.003.0004
2. Sauro Succi, *The Lattice Boltzmann Equation: For Complex States of Flowing Matter*, Chapter 5, “From Kinetic Theory to Navier–Stokes Hydrodynamics” (2018), Oxford University Press. https://doi.org/10.1093/oso/9780199592357.003.0005
3. Rudolf Haussmann, “The way from microscopic many-particle theory to macroscopic hydrodynamics,” *Journal of Physics: Condensed Matter* 28 (2016), 113001. https://doi.org/10.1088/0953-8984/28/11/113001
4. Henning Struchtrup, “Entropy and the Second Law of Thermodynamics—The Nonequilibrium Perspective,” *Entropy* 22 (2020), 793. https://doi.org/10.3390/e22070793
5. “The Mesoscopic Dynamics of Thermodynamic Systems” (2005), *The Journal of Physical Chemistry B*. https://doi.org/10.1021/jp052904i
6. Robert Eymard, Thierry Gallouët, Raphaèle Herbin, “Finite volume methods,” *Handbook of Numerical Analysis*, Vol. 7 (2000), pp. 713–1018. https://doi.org/10.1016/S1570-8659(00)07005-8
7. B. Cockburn, F. Coquel, P. G. LeFloch, “Convergence of the Finite Volume Method for Multidimensional Conservation Laws,” *SIAM Journal on Numerical Analysis*. https://doi.org/10.1137/0732032
8. Vladimir Diky, “Validation of thermophysical data for scientific and engineering applications,” *The Journal of Chemical Thermodynamics* (2019). https://doi.org/10.1016/j.jct.2019.01.029
9. “Particle–Continuum Coupling and its Scaling Regimes: Theory and Applications” (2019). https://doi.org/10.1002/adts.201900232
10. “Challenges in Modeling Gas-Phase Flow in Microchannels: From Slip to Transition” (2006). https://doi.org/10.1080/01457630500522271
11. G. W. Ford, “The fluctuation–dissipation theorem,” *Contemporary Physics* 58 (2017), pp. 244–252. https://doi.org/10.1080/00107514.2017.1298289

## 16. Verification record

- Research synthesis authored: 2026-12-13.
- Repository source review: existing physical simulation, advanced physics, nonequilibrium thermodynamics, integrated simulation architecture, and fluid dynamics/MHD documents.
- No Rust runtime solver changed by this research document.
- No physical benchmark was executed by this document's creation.
- Research status must not be represented as implementation, validation, or performance proof.
