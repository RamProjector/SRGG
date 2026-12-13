# Seedrift Research: Fluid Dynamics, Heat Transfer, Turbulence, Multiphase Flow, and MHD

**Date:** 2026-12-13  
**Status:** Research and architecture guidance; no runtime fluid solver is claimed.

## Executive summary

Fluid dynamics provides the equations for the motion of gases, liquids, plasmas, and other continua. Coupled with heat transfer, radiation, magnetic fields, and multiphase physics, it is essential to Seedrift's cosmic gas, star formation, protoplanetary disks, planetary interiors, atmospheres, oceans, and hydrothermal environments.

The central conclusion is that Seedrift needs a common conservation-oriented interface but multiple domain-specific solvers. Compressible gas dynamics, low-Mach liquid flow, magnetized plasma, porous-media flow, mantle convection, and multiphase reactive transport are not interchangeable applications of one universal model.

A visually detailed flow does not imply that the physical flow is resolved. Scientific, numerical, and visual resolution must remain separate.

## 1. Conservation-law foundation

For a continuum fluid, mass conservation is:

```math
\frac{\partial\rho}{\partial t}+\nabla\cdot(\rho\mathbf u)=0.
```

A conservative momentum equation can be written:

```math
\frac{\partial(\rho\mathbf u)}{\partial t}
+\nabla\cdot(\rho\mathbf u\otimes\mathbf u)
=-\nabla p+\nabla\cdot\boldsymbol\tau+\rho\mathbf g+\mathbf f.
```

Here rho is density, u velocity, p pressure, tau the viscous stress tensor, g gravitational acceleration, and f other body-force density, such as electromagnetic force in an appropriate fluid model.

Total-energy conservation must include kinetic and internal energy, pressure work, viscous work and dissipation, heat flux, radiation exchange, chemical source terms, phase-change energy, and external sources as appropriate.

These equations do not close themselves. A solvable model also needs:
- An equation of state.
- A constitutive model for stress and heat flux.
- Boundary and initial conditions.
- Material properties and their dependence on temperature, pressure, and composition.
- Additional equations for species, radiation, magnetic fields, or phase fractions when required.

NASA's fluid-dynamics reference emphasizes that Navier–Stokes is a coupled system and that computational fluid dynamics solves practical approximations using numerical methods. The inviscid Euler approximation omits viscous stresses and therefore cannot resolve viscous boundary layers.  
Sources: https://www1.grc.nasa.gov/beginners-guide-to-aeronautics/navier-strokes-equation/ ; https://ntrs.nasa.gov/api/citations/20190018057/downloads/20190018057.pdf

## 2. Fluid regimes and dimensionless analysis

Model selection should follow the dominant physical effects, not just the name of the environment.

Useful dimensionless numbers include:

```math
Re=\frac{\rho U L}{\mu},\qquad
Ma=\frac{U}{c_s},\qquad
Pr=\frac{\nu}{\alpha},\qquad
Pe=\frac{UL}{D}.
```

- Reynolds number compares inertial and viscous effects.
- Mach number compares flow speed with sound speed.
- Prandtl number compares momentum and thermal diffusivities.
- Peclet number compares advection and diffusion for a transported scalar.

For buoyancy-driven convection, a common Rayleigh number is:

```math
Ra=\frac{g\alpha_T\Delta T L^3}{\nu\kappa}.
```

Nusselt number compares total heat transfer with conduction-only transfer for a specified geometry and reference state.

These ratios guide regime selection but do not replace solving the governing equations. Their characteristic scales and local material properties must be chosen deliberately.

Important regimes:
- Compressible versus low-Mach or incompressible approximations.
- Inviscid versus viscous flow.
- Laminar versus transitional or turbulent flow.
- Continuum versus rarefied/kinetic regimes.
- Newtonian versus non-Newtonian rheology.
- Single-phase versus multiphase flow.
- Hydrodynamic versus magnetized or plasma behavior.

## 3. Turbulence and unresolved scales

Turbulence contains interacting structures over a broad range of spatial and temporal scales. Energy is transferred across scales and ultimately dissipated by viscosity or other physical dissipation mechanisms.

Three principal approaches answer different questions:

### Direct numerical simulation (DNS)
Resolves all dynamically relevant scales for the modeled domain. It is valuable for fundamental studies and benchmarks, but cost grows rapidly with Reynolds number and domain size.

### Large-eddy simulation (LES)
Resolves larger turbulent structures and models the effects of smaller unresolved scales. It can preserve transient coherent structures better than an averaged approach, but depends on subgrid closures and adequate resolution.

### Reynolds-averaged Navier–Stokes (RANS)
Models averaged flow behavior and represents turbulence through closure models. It can be much less expensive but may hide intermittent events and transient structures relevant to mixing or chemistry.

No approach is universally best. Model fidelity must match the scientific question. A coarse flow that looks turbulent is not evidence that turbulence has been physically resolved.

Kim and Leonard (2024) review the history and development of DNS and LES. Federrath and Offner (2026) review current computational challenges in turbulent star formation, including numerical viscosity and resistivity, MHD constraints, gravity, stellar feedback, radiation methods, and cosmic-ray transport.

Sources:
- https://doi.org/10.1146/annurev-fluid-120821-025116
- https://link.springer.com/article/10.1007/s41115-026-00032-8

## 4. Heat transfer and radiation coupling

Heat is transported by:
1. Conduction through microscopic interactions.
2. Convection through bulk material motion.
3. Radiation through electromagnetic fields.

A simplified conduction equation for a stationary homogeneous material is:

```math
\rho c_p\frac{\partial T}{\partial t}
=\nabla\cdot(k\nabla T)+Q.
```

Moving fluids require advection and the appropriate compressional, viscous, chemical, radiative, and phase-change terms. Thermal conductivity, heat capacity, opacity, and other properties can depend on state and composition.

Domain implications:
- Stars: radiative and convective energy transport in different regimes.
- Protoplanetary disks: gas dynamics, opacity, irradiation, cooling, and heating are coupled.
- Planetary interiors: conduction and convection transport primordial, radiogenic, core, and tidal heat.
- Atmospheres: radiation, circulation, convection, condensation, and latent heat interact.
- Oceans and hydrothermal systems: advection, conduction, phase exchange, and chemical transport are coupled.

Wünsch (2024) reviews radiation-transport methods used in star-formation simulations, including algorithm choices and frequency-dependent treatment. Radiation is not a decorative post-process where it significantly changes gas temperature, pressure, fragmentation, or feedback.

Source: https://doi.org/10.3389/fspas.2024.1346812

## 5. Magnetohydrodynamics and non-ideal effects

For many stellar, interstellar, and disk environments, fluid motion is coupled to magnetic fields. In ideal MHD, the induction equation is:

```math
\frac{\partial\mathbf B}{\partial t}
=\nabla\times(\mathbf u\times\mathbf B),
\qquad \nabla\cdot\mathbf B=0.
```

Magnetic fields contribute pressure and tension and can transport angular momentum and energy. The divergence constraint is a numerical as well as physical requirement.

Ideal MHD assumes sufficient coupling between the conducting fluid and magnetic field. Weakly ionized environments may require non-ideal effects:
- Ohmic resistivity.
- Hall effect.
- Ambipolar diffusion.
- Separate ion, electron, and neutral-fluid behavior where a single-fluid approximation fails.

Kuffmeier (2024) reviews the move from isolated spherical collapse models toward multiscale star/disk formation models that incorporate the surrounding molecular-cloud environment. Federrath and Offner (2026) discuss the conditions and numerical challenges of ideal and non-ideal MHD in star formation.

Sources:
- https://doi.org/10.3389/fspas.2024.1403075
- https://link.springer.com/article/10.1007/s41115-026-00032-8

## 6. Multiphase and porous-media flow

Many Seedrift environments contain multiple phases:
- Gas, liquid, and ice in atmospheres and planetary surfaces.
- Gas and liquid in porous rock.
- Melt, crystals, and gas bubbles in magma.
- Dust particles embedded in protoplanetary gas.
- Suspended mineral grains in oceans and hydrothermal systems.

A multiphase model may need phase volume fractions or saturations, phase-specific velocities, pressure, temperature, interfaces, surface tension, capillary pressure, drag, heat exchange, mass transfer, and phase-change terms.

Porous-media flow additionally depends on pore topology, permeability, tortuosity, fluid saturation, and connectivity. Pore-scale behavior can influence effective transport at larger scales. Reactive transport can change the pore geometry itself through dissolution and precipitation, creating feedback between flow and geology.

A 2024 review of partially saturated porous media finds solute transport highly sensitive to phase distribution and velocity. A 2026 review of pore-scale multiphase reactive transport discusses coupling between fluid-fluid flow, mass transfer, and fluid-mineral reactions.

Sources:
- https://doi.org/10.1016/j.earscirev.2024.104870
- https://doi.org/10.1016/j.jgsce.2025.205784
- https://doi.org/10.1016/j.ces.2024.120127

## 7. Numerical methods

Finite-volume methods are a strong candidate for many conservative fluid and transport equations. For a conserved quantity U:

```math
\frac{d}{dt}\int_V U\,dV
=-\oint_{\partial V}\mathbf F\cdot\mathbf n\,dA
+\int_V S\,dV.
```

Flux leaving one control volume should enter its neighbor through the shared face. This makes conservation contracts natural to test and enforce.

Other methods have distinct roles:
- Finite volume: conservative compressible flow, shocks, and transport.
- Finite element: complex geometries and suitable continuum/solid problems.
- Spectral methods: high accuracy for sufficiently smooth, structured problems.
- Smoothed particle hydrodynamics: Lagrangian particle representation and large deformation/free-surface applications.
- Particle-in-cell: kinetic plasma and charged-particle dynamics.
- Lattice Boltzmann: selected mesoscopic flow regimes; compressible applications need careful thermodynamic and stability treatment.
- Discrete element methods: granular contacts and particle mechanics.

Numerical failure modes include negative density or pressure, nonphysical temperatures, negative species inventories, excessive numerical diffusion, conservation drift, unstable shocks, and violation of magnetic divergence constraints.

Positivity-preserving finite-volume research (Zhou and Wang, 2026) addresses density and pressure admissibility in implicit high-order compressible-flow methods. A 2025 conservative finite-volume Euler study addresses unstructured-grid discretization and positivity-preserving flux construction.

Sources:
- https://doi.org/10.1016/j.jcp.2026.115014
- https://doi.org/10.1016/j.jcp.2025.114246
- https://doi.org/10.1016/j.compfluid.2024.106510
- https://doi.org/10.1080/19942060.2026.2647567

## 8. Seedrift subsystem implications

| Domain | Required physical coupling |
|---|---|
| Interstellar gas and star formation | Compressible turbulence, gravity, cooling/heating, MHD, radiation, feedback |
| Protoplanetary disks | Rotating gas dynamics, dust-gas drag, turbulence, radiation, magnetic transport, collisions |
| Stellar interiors | Equation of state, energy generation, radiation, convection, plasma physics |
| Planetary mantles | Temperature-dependent rheology, buoyancy, phase changes, internal heating |
| Atmospheres | Compressible/low-Mach flow as appropriate, radiation, chemistry, condensation, latent heat |
| Oceans | Buoyancy, stratification, circulation, salinity/composition, heat and species transport |
| Hydrothermal systems | Porous flow, heat, phase exchange, water-rock reactions, mineral precipitation |
| Prebiotic reactors | Advection/diffusion, finite inventories, interfaces, reaction kinetics, stochastic compartments |

A shared interface can standardize state variables, units, conservation accounting, flux exchange, timestep negotiation, and validation metadata. It must not erase the differences between domain equations and closures.

## 9. Proposed Seedrift fluid architecture

Each fluid subsystem should declare:
1. State variables and units.
2. Equation of state and constitutive laws.
3. Mass, momentum, energy, charge, and species conservation contracts.
4. Boundary and initial conditions.
5. Gravity, radiation, electromagnetic, chemical, and phase coupling.
6. Numerical method and stability constraints.
7. Resolution and unresolved-scale closure.
8. Validity range and known failure modes.
9. Validation evidence and uncertainty.
10. CPU, memory, storage, and throughput budget.

Keep three forms of resolution distinct:
- Scientific resolution: physical scales and structures represented.
- Numerical resolution: mesh, particles, and time discretization.
- Visual resolution: detail displayed by the renderer.

The renderer must not silently promote visually generated detail into authoritative simulated state.

## 10. Verification and validation plan

### Conservation and admissibility
- Uniform flow preservation.
- Mass, momentum, and total-energy balance.
- Positive density and pressure.
- Nonnegative species inventories.
- Magnetic divergence control.
- Correct boundary flux accounting.

### Canonical flow benchmarks
- Couette and Poiseuille flow under their assumptions.
- Shock-tube problems for compressible flow.
- Isentropic vortex/advection tests.
- Buoyant convection benchmarks.
- Heat conduction with analytical solutions.
- Advection-diffusion tests.
- Multiphase interface and capillary benchmarks where applicable.

### Turbulence and MHD
- Decaying homogeneous isotropic turbulence.
- Resolution and spectrum convergence.
- MHD wave propagation and magnetic divergence tests.
- Resistive decay and magnetic-energy accounting.
- Comparison against published benchmark cases.

### Coupled environments
- Radiative heating/cooling in a controlled test.
- Convection with known boundary conditions.
- Reactive transport with closed elemental balances.
- Porous-media flow against analytical or experimental benchmarks.
- Timestep, mesh, and solver convergence studies.

Verification establishes that the numerical equations are implemented correctly. Validation establishes whether they represent the target physical system adequately. Neither is replaced by visual inspection or unit tests alone.

## 11. Recommended implementation order

1. Add dimensionally explicit fluid state and conserved-variable definitions to the Rust core.
2. Implement a small one-dimensional finite-volume conservation testbed, isolated from the main world simulation.
3. Verify mass, momentum, and energy flux accounting.
4. Add an equation-of-state interface and positivity/admissibility checks.
5. Add compressible Euler benchmarks before viscous Navier–Stokes.
6. Add heat conduction and advection-diffusion as independently verified modules.
7. Add viscous stress and convection.
8. Add turbulence closures only with explicit model metadata and validation.
9. Add MHD with divergence control and non-ideal terms as separately validated stages.
10. Add multiphase and porous reactive transport after the single-phase foundations are stable.

This is a proposed implementation order, not a claim that these features already exist in Seedrift's runtime.

## 12. Conclusions and unresolved challenges

Fluid dynamics supplies the machinery for moving matter and energy, but no single fluid model spans every Seedrift environment. The project needs a family of solvers linked through conservation contracts, explicit coupling, and verified interfaces.

The most difficult unresolved engineering issues include turbulence closure, large dynamic ranges, radiation coupling, multiphase interfaces, non-ideal plasma effects, rheology of planetary materials, and computational cost. These should be introduced progressively and validated independently.

No runtime fluid dynamics, turbulence, heat-transfer, MHD, or multiphase solver is claimed by this research document.
