# Seedrift Research: Hamiltonian Mechanics, Noether Symmetries, Field Momentum, and Cross-System Conservation Contracts

**Date:** 2026-12-13  
**Repository:** `RamProjector/SRGG`  
**Target:** Existing draft PR #97, branch `feature/biome-ground-cover-instancing`  
**Status:** Source-backed research synthesis and architecture specification; no new runtime physics solver is claimed.  
**Gate:** Gate 0 — integrated scientific modeling and numerical foundations; supports Gate 1 — fundamental physical laws.

## Executive finding

Seedrift already has separate research on particle/collision mechanics, planetary gravity, electromagnetism, fluid dynamics and MHD, thermodynamics, statistical mechanics, radiation, and coupled thermo-hydro-mechanical-chemical processes. The missing connection is a common physical accounting model that explains how those domains exchange conserved quantities without double-counting or silently creating and destroying them.

The synthesis has four conclusions:

1. **Hamiltonian mechanics** gives a precise state-evolution framework for conservative finite-dimensional systems and exposes the symplectic structure that long-term orbital and molecular-dynamics integrators seek to preserve.
2. **Noether's theorem** connects continuous symmetries of the action (or an appropriate Hamiltonian formulation) to conserved quantities. Time translation, spatial translation, and spatial rotation connect to energy, linear momentum, and angular momentum respectively, subject to the system's assumptions and boundary conditions.
3. **Field and continuum systems require local balance laws.** Momentum and energy can cross a subsystem boundary through stress, advective flux, radiation, electromagnetic fields, and other carriers. A subsystem's energy need not be constant even when the complete closed system is.
4. **Every Seedrift subsystem needs a typed exchange contract.** The contract must identify the authoritative stock, transfer, receiving subsystem, units, frame, time interval, physical carrier, source/sink, uncertainty, and numerical residual.

This is not a proposal for one universal solver. It is a shared accounting layer above domain-specific equations and numerical methods.

## 1. Review of the existing Seedrift research

The following existing files were reviewed on the current PR branch:

- `SEEDRIFT_PHYSICAL_SIMULATION_AND_COLLISION_RESEARCH_2026-12-01.md`
- `SEEDRIFT_ADVANCED_PHYSICS_RESEARCH_2026-12-01.md`
- `SEEDRIFT_PLANETARY_GRAVITY_GEOPOTENTIAL_INTERIOR_MASS_DISTRIBUTION_AND_GRAVITATIONAL_ENVIRONMENTS_RESEARCH_2026-12-02.md`
- `SEEDRIFT_PLANETARY_ELECTROMAGNETISM_MAGNETOHYDRODYNAMICS_PLASMA_PHYSICS_AND_ELECTRODYNAMIC_COUPLING_RESEARCH_2026-12-02.md`
- `SEEDRIFT_FLUID_DYNAMICS_HEAT_TRANSFER_TURBULENCE_MULTIPHASE_FLOW_AND_MHD_RESEARCH_2026-12-13.md`
- `SEEDRIFT_COUPLED_THMC_PHYSICS_RESEARCH_2026-12-01.md`
- `SEEDRIFT_STATISTICAL_MECHANICS_NON_EQUILIBRIUM_THERMODYNAMICS_AND_MULTISCALE_PHYSICS_RESEARCH_2026-12-13.md`
- `SEEDRIFT_SCIENTIFIC_RESEARCH_DEPENDENCY_AND_COMPLETION_LEDGER_2026-12-13.md`

### What is already present

- Collision research distinguishes momentum transfer, restitution, impact-energy loss, and explicit energy sinks.
- Gravity research treats gravity as a field service derived from authoritative mass and calls for explicit frame/sign/units and mass ownership.
- Electromagnetic research includes Maxwell equations, charge continuity, Lorentz force, and the distinction between MHD, kinetic plasma, and full-field regimes.
- Fluid research already uses conservative mass and momentum equations, and requires total-energy accounting, constitutive closures, and boundary conditions.
- THMC research couples pressure, stress, deformation, porosity, flow, heat, and reactive transport.
- Statistical-mechanics research distinguishes microscopic, kinetic/statistical, and continuum descriptions and requires conservation-aware representation changes.
- Advanced-physics research recognizes dissipation, irreversible processes, phase changes, radiation deposition, and numerical admissibility.

### What remains inconsistent or underspecified

1. The documents use conservation language but do not yet define one common transfer record or transaction lifecycle.
2. Some models discuss energy loss without always identifying its receiving reservoir (heat, deformation, radiation, sound, chemical change, or external sink).
3. Field-mediated exchanges need explicit equal-and-opposite bookkeeping. For example, Lorentz work changes matter energy while the electromagnetic field energy changes correspondingly.
4. Gravity is correctly proposed as a field service, but the architecture must prevent gravitational potential energy from being counted both as pair potential and as an independently stored field energy.
5. Angular momentum needs explicit treatment at subsystem interfaces, especially where off-centre forces, contact torques, radiation, or rotating frames matter.
6. Numerical conservation must be separated from physical conservation: a physically open system may legitimately gain or lose a quantity through a boundary, while a closed numerical test should expose solver drift.
7. The research documents do not yet establish a shared policy for changing reference frames or for comparing canonical and mechanical momentum in electromagnetic systems.

These are integration gaps, not evidence that the existing domain studies are wrong.

## 2. Hamiltonian mechanics and phase-space evolution

For a finite-dimensional conservative system, define generalized coordinates (q_i), canonical momenta (p_i), and Hamiltonian (H(q,p,t)). Hamilton's equations are

[
\dot q_i=\frac{\partial H}{\partial p_i},\qquad
\dot p_i=-\frac{\partial H}{\partial q_i}.
]

For a particle with ordinary kinetic energy and a time-independent potential,

[
H(\mathbf q,\mathbf p)=\frac{\mathbf p^2}{2m}+V(\mathbf q).
]

The Hamiltonian is the total energy for the usual time-independent conservative mechanical system. That identification is not universal: in constrained, explicitly time-dependent, field-coupled, or non-inertial formulations, the meaning of the Hamiltonian must be derived from the model.

### 2.1 Phase space and symplectic structure

The state is a point in phase space, not position alone. Hamiltonian evolution preserves the symplectic structure. This is the mathematical basis for symplectic integrators and their value in long-term conservative orbital calculations.

A symplectic integrator does **not** mean that every numerical trajectory has exactly constant energy at every step. For suitable smooth, separable, nearly conservative problems, it typically produces bounded, structured energy error over long integrations rather than the systematic drift that can occur with generic methods. It is not automatically appropriate for dissipative impacts, drag, strong adaptive stepping, discontinuous forces, or arbitrary coupled PDEs.

### 2.2 Time-dependent systems

If (H) depends explicitly on time,

[
\frac{dH}{dt}=\frac{\partial H}{\partial t}.
]

The subsystem's energy changes because the model contains explicit time-dependent forcing or parameter work. The missing or added energy must be attributed to the source of that forcing if the larger closed system is modeled. Examples include a body moving in a prescribed external potential, a fluid forced by a time-varying boundary, or matter interacting with a separately evolved radiation field.

### 2.3 Canonical versus mechanical momentum

In electromagnetic systems, canonical momentum and mechanical momentum are not generally identical. For a particle of charge (q) in electromagnetic potentials (phi) and (mathbf A), the canonical momentum includes the vector-potential contribution, while mechanical momentum is (mmathbf v). Seedrift must name which momentum is stored and which is exchanged at a subsystem boundary. Do not silently substitute one for the other.

## 3. Noether's theorem: symmetry determines what can be conserved

Noether's theorem connects continuous symmetries of the action to conserved currents, with boundary conditions and the precise transformation law included in the argument.

For common isolated systems:

| Symmetry | Associated conserved quantity |
|---|---|
| Time translation | Energy |
| Spatial translation | Linear momentum |
| Spatial rotation | Angular momentum |
| Global phase symmetry of a suitable complex field | Conserved charge/current |

The table is a guide, not a magic rule detached from model assumptions. A boundary, external field, time-dependent parameter, or imposed coordinate frame can break a symmetry for the subsystem. Gauge symmetries also require care: they are associated with constraints and identities, not simply an additional independently measurable conserved scalar.

### 3.1 Practical implication for Seedrift

Before declaring a quantity conserved, specify:

- the complete system boundary;
- the symmetry or balance law being used;
- the coordinate/reference frame;
- whether external forcing or boundary flux is present;
- the physical quantity (canonical or mechanical momentum, matter or field energy);
- whether the claim is exact, approximate, or only expected within a numerical tolerance.

Conservation is therefore a property of a defined physical model and its boundary conditions, not a generic property of an individual game object.

## 4. Newtonian gravity: pair interactions and energy ownership

For point masses (m_i) at positions (mathbf r_i), Newtonian pair potential energy is

[
U_g=-\sum_{i<j}\frac{Gm_im_j}{|\mathbf r_i-\mathbf r_j|}.
]

The pairwise forces are equal and opposite and lie along the separation vector. For an isolated system, this structure yields conservation of total linear momentum and angular momentum. If the potential is time-independent and the system is closed, total mechanical energy is conserved.

### 4.1 Avoid double-counting

Choose one authoritative energy representation for each gravity model:

- **Pair-potential representation:** store or compute the pairwise potential once, with each pair counted once.
- **Field representation:** account for gravitational field energy only where the selected field formulation defines it consistently.
- **External prescribed potential:** record work done by the external source as a boundary/source term; do not pretend the modeled bodies form a closed system.

Do not add a full pair-potential term and an independently estimated field-energy term for the same interaction.

### 4.2 Gravity is not always a central-force shortcut

A monopole approximation is useful far from a nearly spherical body. Higher harmonics, local mass anomalies, tidal gradients, extended-body torques, and N-body interactions require richer models. The gravity service should provide potential, acceleration, and (where needed) gradients, but domain systems remain owners of their masses and material inventories.

For coupled gravity and fluid simulation, gravitational work changes kinetic and potential energy. A hydrostatic pressure field is not an independent energy source. A moving mass distribution can exchange energy and angular momentum with an orbit, spin state, or tide; each modeled recipient must be represented once.

## 5. Electromagnetic fields: energy and momentum are exchanged, not discarded

The Lorentz force density on charged matter is

[
\mathbf f_{EM}=\rho_e\mathbf E+\mathbf J\times\mathbf B.
]

The rate of mechanical work delivered to matter per unit volume is

[
P_{matter}=\mathbf J\cdot\mathbf E.
]

In vacuum SI form, Poynting's theorem is

[
\frac{\partial u_{EM}}{\partial t}
+\nabla\cdot\mathbf S
=-\mathbf J\cdot\mathbf E,
]

where

[
u_{EM}=\frac12\left(\epsilon_0 E^2+\frac{B^2}{\mu_0}\right),
\qquad
\mathbf S=\frac{1}{\mu_0}\mathbf E\times\mathbf B.
]

This says that field energy changes through energy flux across the boundary and work exchanged with charges. If matter gains energy through (\mathbf J\cdot\mathbf E), the field loses the corresponding amount locally, subject to the flux through the region boundary and the selected material/field formulation.

Magnetic force (q\mathbf v\times\mathbf B) is perpendicular to particle velocity and does no direct work on that particle, although it changes momentum and trajectory. Electric fields can do work.

### 5.1 Momentum transfer

Electromagnetic fields carry momentum and exert stress. The Lorentz force on matter must be balanced by the change in field momentum and momentum flux through the boundary. In vacuum, field momentum density is (\epsilon_0\mathbf E\times\mathbf B); the associated stress convention must be used consistently.

This matters for Seedrift's plasma, aurora, atmospheric electricity, induction, and MHD models. A reduced MHD model may combine field and fluid momentum in a particular way; do not add the same Lorentz force to both the fluid and a separate particle system.

### 5.2 Material media

In matter, polarization, magnetization, constitutive response, and the chosen macroscopic electromagnetic formulation complicate the partition of momentum between fields and material. Seedrift should not hard-code a universal field-momentum convention for every medium. A solver contract must name its formulation and use it consistently for force, work, stress, and boundary flux.

## 6. Continuum mechanics: local balance laws

A continuum control volume changes because material crosses its boundary, forces act on it, and energy is transported or converted internally.

A representative mass balance is

[
\frac{\partial\rho}{\partial t}
+\nabla\cdot(\rho\mathbf u)=s_m,
]

where (s_m) is an explicitly defined mass source/sink. For ordinary single-component fluid flow without mass creation, (s_m=0).

A conservative linear-momentum balance is

[
\frac{\partial(\rho\mathbf u)}{\partial t}
+\nabla\cdot(\rho\mathbf u\otimes\mathbf u)
=\nabla\cdot\boldsymbol\sigma
+\rho\mathbf b+\mathbf f,
]

where (\boldsymbol\sigma) is the Cauchy stress under the selected sign convention, (\mathbf b) is body force per unit mass, and (\mathbf f) represents any additional force density not already included in stress or body force.

The stress tensor represents contact forces transmitted across internal surfaces. Its divergence is a force density. Viscous stress redistributes momentum and converts organized mechanical energy into internal energy; it does not destroy total energy.

### 6.1 Angular momentum

Linear momentum balance alone is not the complete mechanical accounting rule. Angular momentum also depends on moments of forces and boundary tractions. In a classical Cauchy continuum with no body couples or intrinsic spin, angular-momentum balance implies a symmetric Cauchy stress tensor. Micropolar, couple-stress, or spin-bearing media require additional state and balance laws.

For Seedrift this distinction matters for granular matter, rotating bodies, magnetized media, articulated structures, and collisions with off-centre contact. A solver that tracks only net linear impulse can still produce an incorrect rotational outcome.

### 6.2 Total energy

A continuum total-energy equation must account for:

- kinetic energy;
- internal/thermal energy;
- pressure work and stress work;
- heat conduction;
- viscous dissipation;
- chemical energy and reaction enthalpy/free-energy conventions;
- phase-change latent heat;
- radiation energy exchange;
- electromagnetic work and flux;
- gravitational work and potential-energy convention;
- boundary work and advective energy flux.

A model may evolve total energy directly or evolve internal and kinetic components with carefully balanced exchange terms. Either way, conversion terms must cancel internally when summed over the complete closed model.

## 7. Cross-domain exchange contracts

Seedrift should introduce a common conceptual transfer record, independent of any one solver implementation.

| Field | Required meaning |
|---|---|
| Transfer ID | Stable unique identity for one physical exchange |
| Source and destination | Authoritative subsystem/reservoir IDs; external boundary if applicable |
| Quantity kind | Mass/species, linear momentum, angular momentum, energy, charge, radiation, or another typed stock |
| Amount and unit | Signed or directed amount with dimensional unit |
| Frame | Coordinate/reference frame for vector and angular quantities |
| Interval/time | Physical time interval and application epoch |
| Carrier/mechanism | Advection, stress, collision, radiation, field work, reaction, phase change, etc. |
| Provenance | Event/model/version and causal source |
| Uncertainty | Measurement, parameter, model, and numerical uncertainty as separate fields |
| Residual | Difference between source debit and destination credit, plus allowed tolerance |

### 7.1 Transaction invariants

For a closed internal transfer:

1. The source debit and destination credit must be equal and opposite in the same conserved quantity and compatible frame.
2. A transfer must be applied exactly once, even when regions stream, actors sleep/wake, or fidelity changes.
3. Conversion between forms (for example kinetic to thermal energy) must debit one stock and credit another.
4. Any non-conserved quantity must name the physical source, sink, or boundary flux.
5. A numerical correction must be recorded as a numerical operation, not disguised as physical production.
6. A representation change must preserve the moments/invariants required by the destination model and record what information was discarded.

For a closed control volume, the generic accounting statement is

[
\Delta Q=Q_{in}-Q_{out}+Q_{sources}-Q_{sinks}+R_{num},
]

where (R_{num}) is the measured numerical residual. For a quantity that is exactly conserved and has no physical sources/sinks, the physical terms cancel and the remaining change should be within the declared numerical tolerance. Do not set the residual to zero by silently overwriting state.

### 7.2 Exchanges that must be explicit

| Event | Required accounting |
|---|---|
| Inelastic collision | Equal/opposite impulse; kinetic-energy loss transferred to deformation, heat, sound, fracture, or a declared unresolved reservoir |
| Friction/contact | Mechanical work converted to internal energy; do not remove energy without a sink |
| Chemical reaction | Elemental species and charge balance; chemical energy/free-energy change coupled to heat/work and finite reactant inventories |
| Phase change | Mass/species transfer between phases plus latent heat and pressure/volume work where relevant |
| Radiation emission/absorption | Radiation energy and momentum balanced with material energy, recoil, and boundary flux |
| Electromagnetic work | Matter (\mathbf J\cdot\mathbf E) paired with field-energy change and Poynting flux |
| Gravity/orbit/tide | Mass ownership, force/torque, orbital/spin/thermal energy exchange, and one non-duplicated potential-energy convention |
| Erosion/sediment transport | Equal material debit/credit across source and receiving regions, including dissolved/suspended/bed stores |
| Streaming/fidelity transition | Conserved inventory and moments transferred once; uncertainty and lost subgrid information retained |

## 8. Reference frames and coordinate transformations

Conserved quantities must be interpreted in a declared frame.

- Linear momentum depends on the inertial frame.
- Angular momentum depends on the chosen origin as well as the frame.
- Energy can transform between frames; rotating frames introduce centrifugal and Coriolis terms and may use an effective potential.
- Canonical momentum depends on the chosen generalized coordinates and electromagnetic potentials; mechanical momentum remains (m\mathbf v).
- A vector transfer between coordinate frames requires the correct rotation/transform; translating a frame changes positions and angular-momentum origin but not a free vector's components under pure translation.

Seedrift's coordinate-frame IDs are a useful foundation, but frame identity alone is not enough. The contract must also define whether a frame is inertial, translating, rotating, accelerating, or locally approximated as inertial, and specify the origin and time dependence.

## 9. Numerical methods follow the physical structure

No integrator is best for every Seedrift domain.

| Problem structure | Candidate method | Key guardrail |
|---|---|---|
| Long-term conservative orbital dynamics | Symplectic splitting / Wisdom–Holman where assumptions fit | Close encounters, collisions, strong perturbations, and non-conservative forces need different treatment |
| Close gravitational encounters | Adaptive or regularized high-accuracy N-body integration | Track energy/angular-momentum error and encounter resolution |
| Rigid-body contacts | Impulse/contact solver with explicit restitution/friction accounting | Separate constraint error from physical dissipation |
| Compressible fluids and shocks | Conservative finite volume | Positivity, entropy behavior, shock capturing, convergence |
| Diffusion/conduction | Conservative finite volume or finite element | Stability, flux consistency, material discontinuities |
| Electromagnetic fields | Compatible Maxwell discretization / constrained transport / appropriate field solver | Charge continuity, divergence constraints, energy and momentum exchange |
| MHD | Domain-appropriate conservative MHD method | Magnetic divergence control, energy consistency, regime validity |
| Stiff chemical kinetics | Implicit/stiff ODE methods | Species positivity, elemental/charge conservation, rate-law validation |
| Low-copy stochastic chemistry | Gillespie or justified tau-leaping | Correct propensity, finite reactants, reproducible random streams |
| Coupled multiphysics | Partitioned or monolithic coupling, chosen by stiffness and feedback strength | Interface conservation, timestep stability, coupling iteration error |

Symplecticity is a structural property, not a synonym for accurate. A method can be symplectic and still be inaccurate with an excessively large timestep or a wrong force model. Conversely, dissipative systems should not be forced into a conservative integrator merely to preserve an invariant that the physics does not conserve.

## 10. Verification and validation ladder

Gate 0 needs benchmarkable contracts, not only prose. Proposed test ladder:

### Mechanics
- Free particle: constant mechanical momentum and linear motion.
- Harmonic oscillator: analytical period, phase-space orbit, and bounded long-term energy error.
- Two-body Kepler orbit: energy/angular-momentum behavior and periapsis/period accuracy.
- Isolated N-body system: total linear momentum, angular momentum, and energy convergence.
- Explicitly time-dependent potential: measured energy change matches (\partial H/\partial t) work.

### Continuum
- Uniform translation: no spurious momentum change.
- Static equilibrium: no unforced drift.
- Shock tube: correct shock/contact structure with conservative fluxes and admissible states.
- Couette/Poiseuille flow: analytical velocity and dissipation checks.
- Closed heat conduction: energy conserved while temperature gradients decay.
- Two-region exchange: source loss equals destination gain.

### Electromagnetism and coupled fields
- Vacuum electromagnetic wave: propagation speed and energy flux.
- Poynting balance in a bounded domain: field-energy change, boundary flux, and (\mathbf J\cdot\mathbf E) work close within tolerance.
- Charged-particle motion in uniform magnetic field: correct gyration and no magnetic-only kinetic-energy drift.
- Charged-particle electric acceleration: particle work matches field energy exchange in a coupled closed test.
- MHD wave/Alfvén benchmark: regime-appropriate wave speed and energy exchange.

### Interface and system integration
- Particle-to-continuum transfer preserves mass, momentum, and energy to declared tolerance.
- Collision-to-thermal conversion closes the energy ledger.
- Radiation absorption/emission closes energy and momentum ledgers.
- Gravity/orbit/tide coupling does not double-count potential energy.
- Stream-out/stream-in and fidelity promotion/demotion preserve required inventories and moments.
- Repeated deterministic runs produce identical event ordering and state under the declared reproducibility scope.

Validation then compares selected models against analytical solutions, laboratory experiments, observational constraints, or trusted reference solvers. Verification alone does not prove that a physical model describes nature adequately.

## 11. Seedrift architecture proposal

Introduce a **Conservation and Exchange Contract** as a small shared engine-level vocabulary, not as a central solver that owns all physical state.

Each domain remains authoritative for its state:
- gravity service derives fields from mass owned by matter/planetary subsystems;
- fluid solvers own their conserved cell averages and constitutive state;
- electromagnetic solvers own their field variables and charge/current constraints;
- chemistry owns species inventories and reaction progress;
- radiation owns radiation groups/particles and their energy/momentum;
- rigid-body/contact systems own body state and contact impulses;
- thermal systems own internal-energy/temperature state with explicit equation-of-state links.

A coordinator schedules coupled updates and checks exchange records, but does not invent physical state or overwrite domain-owned stocks. Coupling can be partitioned or monolithic; the choice depends on stiffness, feedback strength, and stability.

### Suggested staged Rust work (not implemented)

1. Define strongly typed quantity dimensions and frame-aware vector/moment types beyond the current SI wrappers.
2. Define a transfer/event identity and signed source/destination ledger API.
3. Add closed-system accounting tests with no physical solver dependency.
4. Add a two-body Newtonian benchmark using the existing Vec3d and coordinate types.
5. Add a conservative collision-energy accounting test.
6. Add a two-reservoir heat/mass exchange toy model to prove exactly-once transfer semantics.
7. Only then add domain-specific solvers, each with analytical and empirical validation.

The first prototype should be deliberately small. It must demonstrate that one transfer cannot be duplicated across fixed-step retries, region streaming, or state restoration. This is a foundational software correctness property, not merely a physics detail.

## 12. Evidence status and limitations

**Established mathematical/physical foundations:** Hamilton's equations for the specified canonical system; Noether symmetry-current relation under its hypotheses; Newtonian momentum/energy balances for isolated systems; Maxwell equations and Poynting balance; continuum mass/momentum/energy balance laws.

**Model-dependent:** the chosen Hamiltonian, constitutive relations, continuum closure, field/matter momentum partition in material media, gravity approximation, numerical integrator, and coupling strategy.

**Unresolved or outside this synthesis:** quantum gravity; the microscopic nature of dark matter; universal descriptions of strongly driven nonequilibrium matter; all-scale plasma/continuum coupling; a universal equation of state; and exact numerical reproducibility across arbitrary hardware/compiler/platform combinations.

This document does not claim a universal conservation framework has been implemented or scientifically validated in Seedrift. It defines the contracts and benchmarks needed to make future implementations auditable.

## References

1. Strickland, M. (2019), *Classical Field Theory*, Chapter 1, **Relativistic Quantum Field Theory, Volume 1**. IOP Publishing. Introduces Lagrangian/Hamiltonian field theory, Maxwell equations, Noether theorem, and field energy-momentum/angular-momentum tensors. https://doi.org/10.1088/2053-2571/ab30ccch1
2. *Applications of Noether conservation theorem to Hamiltonian systems* (2016), **Annals of Physics**, 372, 260–282. Discusses Noether conservation in Hamiltonian systems and the importance of canonical transformations and boundary conditions. https://doi.org/10.1016/j.aop.2016.05.016
3. *On the Definition of Energy for a Continuum, Its Conservation Laws, and the Energy-Momentum Tensor* (2016), review article. https://doi.org/10.1155/2016/9679460
4. *Particle–Continuum Coupling and its Scaling Regimes: Theory and Applications* (2019). Discusses conservation-form finite-volume variables and matching mass, momentum, and energy fluxes across particle/continuum interfaces. https://doi.org/10.1002/adts.201900232
5. *Should N-body integrators be symplectic everywhere in phase space?* (2019), **Monthly Notices of the Royal Astronomical Society**, 486, 5231. https://academic.oup.com/mnras/article/486/4/5231/5432378
6. *Symplectic integrators: T + V revisited and round-off reduced* (2019), **Monthly Notices of the Royal Astronomical Society**, 483, 5574. https://academic.oup.com/mnras/article/483/4/5574/5253615
7. *whfast: a fast and unbiased implementation of a symplectic Wisdom–Holman integrator for long-term gravitational simulations* (2015), **Monthly Notices of the Royal Astronomical Society**, 452, 376. https://academic.oup.com/mnras/article/452/1/376/1748797
8. University of Virginia, *Poynting's Theorem*, lecture notes. Explains field-energy flux, (\mathbf J\cdot\mathbf E) work, and field/matter momentum exchange. https://galileoandeinstein.phys.virginia.edu/Elec_Mag/2022_Lectures/EM_41_Poynting.html
9. Harvard University, *Continuum Mechanics Fundamentals*, lecture text. Derives local mass, linear momentum, and angular-momentum balances from control-volume statements. https://scholar.harvard.edu/files/jiaweiyang/files/continuummechanicsfundamentals.pdf
10. Purdue University, J. A. Kong, *Electromagnetic Wave Theory*, section on force, power, energy, and momentum conservation. https://engineering.purdue.edu/CEMT/J.A.Kong.Electromagnetic.Wave.Theory.pdf

---
**Research conclusion:** Seedrift should share physical accounting and transfer semantics, not force every domain into one governing equation or numerical solver. The next Gate 0 step is to reconcile this contract with numerical error, deterministic/stochastic semantics, constitutive-model provenance, and VVUQ before closing the foundations gate.
