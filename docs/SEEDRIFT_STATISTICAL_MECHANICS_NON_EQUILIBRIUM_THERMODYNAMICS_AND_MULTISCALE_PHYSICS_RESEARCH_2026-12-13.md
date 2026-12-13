# Seedrift Research: Statistical Mechanics, Non-Equilibrium Thermodynamics, and Multiscale Physics

**Date:** 2026-12-13  
**Status:** Research and architecture guidance; no runtime implementation is claimed.

## Executive summary

Statistical mechanics connects microscopic particle behavior to macroscopic thermodynamic properties. Non-equilibrium thermodynamics describes systems with persistent flows of matter and energy. Together, they provide a foundation for modeling stars, disks, planetary interiors, atmospheres, oceans, geochemical reactors, and candidate prebiotic environments.

The central engineering conclusion is that Seedrift should use a hierarchy of physically compatible descriptions rather than simulate every particle everywhere or force every domain into one solver. Molecular/quantum calculations can inform material properties and reaction parameters; kinetic and statistical descriptions connect microscopic interactions to transport; continuum solvers handle large-scale fields; reduced models handle scales that cannot be resolved directly.

Every change of representation must declare what information is retained, what is averaged away, what conservation laws apply, the validity range, and the uncertainty introduced. Entropy production is not a life-generation mechanism. Non-equilibrium energy flow can sustain chemical organization, but does not by itself establish heredity, reproduction, or evolution.

## 1. Scope and evidence categories

This document distinguishes:
- **Established framework:** statistical mechanics, equilibrium thermodynamics, conservation laws, kinetic theory, and continuum transport in their stated domains.
- **Conditional approximation:** local equilibrium, linear irreversible thermodynamics, ideal-mixture assumptions, dilute-gas kinetics, deterministic chemical kinetics, and continuum closures.
- **Model-dependent:** turbulence closures, subgrid transport, nucleation parameterizations, coarse-grained constitutive laws, and reduced astrophysical or geophysical models.
- **Open research:** detailed behavior far from equilibrium, closure for complex multiscale systems, and the precise physical routes by which non-equilibrium geochemical systems might become evolvable.

## 2. Microscopic states, ensembles, and macroscopic quantities

A microscopic state specifies the degrees of freedom needed to describe a system. In classical mechanics this may include particle positions and momenta; in quantum mechanics the state is represented by a quantum state or density operator. Statistical mechanics describes probability distributions over possible states.

For a canonical ensemble in thermal contact with a reservoir at temperature T:

```math
P_i = \frac{e^{-\beta E_i}}{Z}, \qquad
\beta = \frac{1}{k_B T}, \qquad
Z = \sum_i e^{-\beta E_i}.
```

The partition function normalizes the distribution and connects microscopic energy levels to equilibrium thermodynamic quantities. The Helmholtz free energy is:

```math
F = -k_B T \ln Z.
```

For example, the mean energy follows from the derivative of ln Z with respect to beta. Fluctuations can also be related to thermodynamic response properties such as heat capacity.

Ensembles represent different constraints:
- Microcanonical: isolated system with fixed energy, volume, and particle number.
- Canonical: fixed temperature, volume, and particle number; energy can exchange with a reservoir.
- Grand canonical: fixed temperature, volume, and chemical potential; particle number can exchange with a reservoir.

The ensemble is a modeling choice tied to physical boundary conditions, not a label to attach indiscriminately. The canonical distribution is not a general description of driven stellar plasma, turbulent disks, open chemical reactors, or rapidly evolving planetary environments.

Classical Maxwell-Boltzmann statistics are suitable in their classical regime. Fermions require Fermi-Dirac statistics and bosons require Bose-Einstein statistics when quantum degeneracy matters. These distinctions are relevant to dense stellar matter and quantum materials, even though most ordinary planetary-scale bulk processes can use effective classical descriptions.

## 3. Entropy and thermodynamic potentials

For a discrete probability distribution, Gibbs entropy is:

```math
S = -k_B \sum_i P_i \ln P_i.
```

Entropy is not adequately described as merely "disorder." It is a state function with statistical foundations and a role in energy balances and spontaneous change under specified constraints.

Thermodynamic potentials depend on constraints:
- Internal energy U is natural for isolated systems.
- Helmholtz free energy F = U - TS is useful at fixed temperature and volume.
- Enthalpy H = U + pV is useful in many constant-pressure settings.
- Gibbs free energy G = H - TS is useful at fixed temperature and pressure.

A negative reaction free-energy change indicates thermodynamic driving in the specified direction under the modeled conditions; it does not guarantee a fast reaction. Activation barriers, catalysts, transport limitations, competing reactions, and finite feedstock determine whether the process occurs on a relevant timescale.

Seedrift must separate thermodynamic favorability from kinetic accessibility.

## 4. Equilibrium and non-equilibrium systems

Equilibrium is a state with no net macroscopic thermodynamic driving flows under the relevant constraints. Many astrophysical, geological, atmospheric, and biological systems are open and persist far from equilibrium.

Examples include:
- Stars transporting energy generated in their interiors.
- Protoplanetary disks exchanging angular momentum, heat, and material.
- Atmospheres driven by stellar irradiation and internal heat.
- Mantles transporting heat by conduction and convection.
- Hydrothermal systems coupling fluid circulation to water-rock chemistry.
- Cells maintaining internal organization through energy and matter exchange.

A non-equilibrium steady state is not equilibrium. Macroscopic variables may remain approximately constant while matter, energy, and chemical reaction fluxes continue.

For a system near equilibrium, fluxes may be approximated as linear functions of thermodynamic forces:

```math
J_i = \sum_j L_{ij} X_j.
```

Onsager reciprocal relations apply under specific microscopic reversibility and near-equilibrium assumptions. They are not a universal closure for arbitrary far-from-equilibrium dynamics. Nonlinear constitutive relations, memory effects, additional state variables, or explicit kinetic models may be needed outside their regime.

## 5. Transport processes

Transport connects local physics to spatially evolving fields. Common constitutive examples include:

```math
\mathbf{q} = -k \nabla T
\qquad\text{(Fourier heat conduction)}
```

```math
\mathbf{J}_s = -D_s \nabla c_s
\qquad\text{(Fickian diffusion, simplified)}
```

```math
\boldsymbol{\tau} \sim \eta\,\nabla\mathbf{u}
\qquad\text{(Newtonian viscous stress, schematic)}
```

These laws are useful constitutive approximations, not universal microscopic laws. Diffusion should more generally respond to chemical-potential gradients in non-ideal mixtures. Thermal conductivity, diffusivity, and viscosity can depend on temperature, pressure, composition, phase, and microstructure.

Transport in Seedrift must distinguish:
- Molecular diffusion.
- Advection by bulk flow.
- Turbulent or unresolved mixing.
- Conduction and radiation.
- Charged-particle and electromagnetic transport where relevant.
- Phase transfer, precipitation, dissolution, and surface exchange.

A single diffusion coefficient should not silently stand in for every transport process.

## 6. Kinetic theory and the continuum bridge

The Boltzmann equation evolves a particle distribution in position, velocity/momentum, and time. Under suitable assumptions for dilute gases, it connects free streaming and collisions to hydrodynamic behavior. Its H-theorem provides a formal account of relaxation in the modeled kinetic framework. Transport coefficients can be derived from collision properties.

The conceptual hierarchy is:

1. Microscopic mechanics or quantum dynamics.
2. Statistical distributions and kinetic theory.
3. Continuum fields and constitutive laws.
4. Effective models for astronomical, planetary, and chemical systems.

This hierarchy is not an automatic exact equivalence. It depends on scale separation, collision assumptions, local equilibrium, boundary conditions, and closure.

Important limits:
- Dilute-gas kinetic theory is not automatically valid for dense liquids or solids.
- Continuum hydrodynamics can fail when characteristic lengths approach the mean free path.
- Local thermodynamic equilibrium can fail in rarefied, strongly driven, or rapidly changing systems.
- Averaging can discard correlations, fluctuations, rare events, and memory.
- Closure assumptions can fail when unresolved turbulence, chemistry, or phase structure strongly influences resolved variables.

The closure problem is therefore a major architectural concern: density and average velocity alone may not be sufficient to predict stress, heat flux, turbulence, chemical mixing, or other unresolved effects.

## 7. Chemical reaction networks and local detailed balance

A chemical model must connect reaction rates to thermodynamic driving forces. For a reaction r, the reaction affinity is commonly written:

```math
A_r = -\Delta_r G.
```

For a thermodynamically consistent locally detailed-balanced description:

```math
A_r = RT\ln\left(\frac{J_r^+}{J_r^-}\right),
```

where J+ and J- are forward and reverse reaction fluxes under the model's definitions and assumptions.

A Seedrift reaction network must represent:
- Stoichiometry and species inventories.
- Forward and reverse kinetics where applicable.
- Temperature, pressure, activity, and composition dependence.
- Chemical potentials or an equivalent thermodynamic model.
- External reservoirs, chemostats, inflows, and outflows.
- Energy exchange and dissipation.
- Elemental and charge conservation.

Closed reaction networks must respect the relevant conservation laws. Open networks may maintain non-equilibrium steady states through externally imposed chemical reservoirs and energy inputs. Stable concentrations do not imply zero reaction flux.

Catalysts alter reaction rates and pathways; they do not change the equilibrium constant of a reaction under unchanged thermodynamic conditions. Mineral surfaces also have finite site inventories and can be blocked, altered, dissolved, or passivated.

For Seedrift's prebiotic reactor graph, the chemistry and transport terms should be coupled without conflating thermodynamic favorability, kinetic rate, and environmental continuity.

## 8. Stochasticity and finite populations

Deterministic reaction-rate equations can be appropriate for large populations where relative fluctuations are negligible. Small compartments and low-copy-number chemistry may require discrete stochastic models.

Candidate methods:
- Chemical master equation for discrete reaction-state probabilities.
- Gillespie direct method for well-mixed systems with manageable event rates.
- Tau-leaping where many events occur in an interval and approximation conditions are satisfied.
- Langevin or Fokker-Planck approximations for appropriate continuous stochastic limits.

The solver choice should depend on molecule counts, reaction rates, mixing assumptions, spatial scale, and the scientific question. A stochastic method is not automatically more accurate if its reaction model is poorly grounded.

For candidate protocells, stochasticity may influence whether a compartment retains a rare catalyst, loses a replicator, divides with an unequal molecular inventory, or experiences a reaction sequence absent from its neighbors. These outcomes must remain coupled to finite matter and energy budgets.

## 9. Phase transitions, nucleation, and metastability

Phase transitions can change material properties discontinuously or through sharp crossovers. Relevant Seedrift examples include condensation, freezing, mineral crystallization, magma solidification, dust sticking, and phase separation in mixtures.

Key phenomena:
- Nucleation: formation of a stable-enough new-phase cluster across a free-energy barrier.
- Metastability: persistence in a locally stable state despite a lower-free-energy alternative.
- Spinodal decomposition: growth of fluctuations in an unstable mixture without the same nucleation barrier.
- Hysteresis: dependence of observed state on the path by which conditions changed.

A model that tracks only mean temperature and composition may miss nucleation history, interfaces, metastable persistence, or phase fractions. Surface chemistry must account for evolving surface area, active-site density, passivation, and phase change.

## 10. Entropy production and the origin-of-life boundary

Entropy production is central to irreversible processes, but it is not a life criterion and does not imply that a system will become more complex.

Non-equilibrium energy flow can maintain chemical gradients and drive reaction networks. Yet a dissipative structure is not automatically a living system. A candidate transition toward life additionally requires persistent organization, coupled chemistry, boundary behavior, heredity, reproduction, variation, and differential success across generations.

Seedrift must not implement:
- A universal entropy-to-complexity rule.
- A probability roll that converts high energy flow into life.
- A habitability score that guarantees organisms.
- A generic self-organization flag that creates biological entities.

Instead, the engine should model specific mechanisms and allow outcomes—including no life, transient chemistry, failed compartments, extinction, or evolving populations—to emerge from the represented dynamics.

## 11. Multiscale and coarse-grained modeling

Full microscopic simulation is infeasible across the universe-scale and geological timescales Seedrift targets. Coarse-graining is necessary, but it must preserve the quantities relevant to the next level.

Potential representations include:
- Individual particles or molecules.
- Statistical particle/size distributions.
- Continuum fields.
- Reaction-network inventories.
- Surface-site and phase inventories.
- Reduced subgrid models.
- Historical or equilibrium initial-state models.

Representation changes should preserve, as applicable:
- Mass and elemental composition.
- Momentum and angular momentum.
- Energy and entropy accounting.
- Charge.
- Species inventories and phase fractions.
- Relevant distributions and correlations.
- Uncertainty and provenance.

Averages should not erase consequential rare events or hidden variables without an error estimate. Every reduced model needs a declared validity range, calibration evidence, uncertainty, and a path to higher-fidelity comparison.

## 12. Seedrift architecture requirements

Each physical subsystem should declare:
1. State variables, dimensions, units, and coordinate frame.
2. Governing equations and constitutive relations.
3. Conservation contracts for mass, momentum, energy, charge, and composition.
4. Boundary conditions and external reservoirs.
5. Numerical solver, stability limits, and timestep policy.
6. Approximation assumptions and validity range.
7. Calibration data, validation benchmarks, and uncertainty.
8. Provenance for parameters and model versions.
9. Representation transitions and information lost during coarse-graining.
10. CPU, memory, storage, and throughput budgets.

The engine should not use one universal solver. Examples:
- Symplectic or suitable high-order methods for orbital dynamics.
- Conservative finite-volume methods for fluid conservation.
- Kinetic solvers where continuum assumptions fail.
- Stiff ODE solvers for chemical networks.
- Stochastic event simulation for low-copy-number compartments.
- Reduced thermodynamic models for large populations and long timescales.

Coupled subsystems need explicit exchange contracts. A solver must not create mass, energy, or chemical species because a neighboring subsystem requests a convenient state.

## 13. Verification, validation, and uncertainty plan

Recommended benchmark ladder:

### Statistical mechanics
- Two-level system with known partition function.
- Classical harmonic oscillator.
- Ideal gas equation of state.
- Equipartition in its valid regime.
- Energy fluctuation and heat-capacity consistency.

### Transport and kinetic theory
- One-dimensional diffusion with analytical solution.
- Heat conduction in a simple slab.
- Couette/Poiseuille flow where assumptions apply.
- Kinetic-to-hydrodynamic comparison in a suitable dilute-gas benchmark.
- Grid and timestep refinement.

### Chemical thermodynamics
- Single reversible reaction approaching equilibrium.
- Detailed-balance consistency.
- Closed-network elemental and charge conservation.
- Open driven network with measured reservoir fluxes.
- Energy and entropy accounting.
- Nonnegative species inventories.

### Stochastic chemistry
- Birth-death process with known distribution.
- Gillespie ensemble statistics.
- Deterministic limit as populations increase.
- Reproducible random streams and convergence of ensemble estimates.

### Phase transitions
- Known equilibrium phase boundary.
- Nucleation benchmark with stated assumptions.
- Phase-fraction and latent-heat conservation.
- Hysteresis and metastability tests where supported.

Verification asks whether the equations are implemented correctly. Validation asks whether they represent the target physical system adequately. Uncertainty quantification asks how uncertain parameters, initial conditions, and model assumptions affect predictions. Passing unit tests alone does not establish physical validity.

## 14. Recommended implementation order

1. Add a thermodynamic state/units layer and conservation-accounting primitives to the Rust core.
2. Build isolated benchmark modules for ideal-gas thermodynamics, partition-function examples, heat conduction, and diffusion.
3. Add material properties and equations of state with explicit domains of validity.
4. Add conservative transport and phase-change interfaces.
5. Add thermodynamically consistent reaction-network primitives.
6. Add deterministic/stochastic solver selection for chemistry.
7. Integrate with planetary, atmospheric, and geochemical systems only after standalone verification and validation.
8. Add provenance, uncertainty, and representation-transition audits before scaling fidelity.

This is a research-derived implementation sequence, not a claim that these features already exist in the repository.

## 15. Research sources

1. Onsager, L. (1931), "Reciprocal Relations in Irreversible Processes. I." Physical Review 37, 405. https://doi.org/10.1103/PhysRev.37.405
2. Esposito, M. and collaborators (2016), "Nonequilibrium Thermodynamics of Chemical Reaction Networks: Wisdom from Stochastic Thermodynamics." Physical Review X 6, 041064. https://doi.org/10.1103/PhysRevX.6.041064
3. Schmiedl, T. & Seifert, U. (2007), "Stochastic thermodynamics of chemical reaction networks." Journal of Chemical Physics 126, 044101. https://doi.org/10.1063/1.2428297
4. Seifert, U. (2025), "Chemical Reaction Networks," in Stochastic Thermodynamics. Cambridge University Press. https://doi.org/10.1017/9781009024358.014
5. Penocchio, E., Avanzini, F. & Esposito, M. (2022), "Information thermodynamics for deterministic chemical reaction networks." Journal of Chemical Physics 157, 034110. https://doi.org/10.1063/5.0094849
6. Soto, R. (2016), "The Boltzmann equation for dilute gases," in Kinetic Theory and Transport Phenomena. Oxford University Press. https://doi.org/10.1093/acprof:oso/9780198716051.003.0004
7. Bodineau, T., Gallagher, I., Saint-Raymond, L. & Simonella, S. (2022), "Dynamics of dilute gases: a statistical approach." International Congress of Mathematicians. https://doi.org/10.4171/ICM2022/130
8. Swendsen, R. H. (2020), An Introduction to Statistical Mechanics and Thermodynamics, 2nd ed. Oxford University Press. https://doi.org/10.1093/oso/9780198853237.001.0001
9. Landau, D. P. & Binder, K., A Guide to Monte Carlo Simulations in Statistical Physics, 4th ed. Cambridge University Press.
10. "Identification and quantification of irreversibility in stochastic systems" (2026), Physical Chemistry Chemical Physics. https://pubs.rsc.org/en/content/articlehtml/2026/cp/d5cp04712a
11. "Thermodynamic Space of Chemical Reaction Networks" (2026), Physical Review X. https://journals.aps.org/prx/abstract/10.1103/g875-ldn5

## 16. Conclusion

Statistical mechanics and non-equilibrium thermodynamics are foundational to Seedrift because they connect microscopic interactions to macroscopic matter and energy flows. They do not remove the need for domain-specific physics, nor do they justify unbounded microscopic simulation. The correct design is a validated hierarchy of models with explicit conservation, closure assumptions, uncertainty, and scale-transition contracts.

No new runtime statistical-mechanics, transport, phase-transition, or abiogenesis implementation is claimed by this research document.
