# Seedrift Research: Planetary Computational Fluid Dynamics, Turbulence, Multiphase Flow and Multiscale Transport

**Date:** 2026-12-02  
**Scope:** Comprehensive scientific research and architecture guidance only  
**Target:** Planetary atmosphere, ocean, cryosphere, interior, hydrology, geology, ecology and biological fluid systems  
**Engine context:** Godot 4.3, Compatibility renderer

## Executive synthesis

Fluid motion is a unifying process across planetary systems, but planetary fluids are not one homogeneous simulation problem. Thin atmospheres, dense supercritical atmospheres, liquid oceans, cryogenic hydrocarbons, silicate melts, metallic cores, hydrothermal fluids, groundwater, magma, brines, granular suspensions and biological fluids obey related conservation principles while occupying very different constitutive, thermodynamic, geometric and numerical regimes.

Seedrift should not implement one global Navier–Stokes solver and expect it to represent every fluid domain. It should use a **hierarchy of physically appropriate models**, connected through typed boundary exchanges and explicit conservation ledgers:

- Global atmospheric and ocean circulation: rotating, stratified, compressible or approximately incompressible geophysical fluid models, with reduced-order closures for routine simulation.
- Regional weather and coastal flows: nonhydrostatic or shallow-water models where the relevant scale and regime justify them.
- Rivers, groundwater and porous rock: shallow-water, Saint-Venant, Darcy, Richards, Brinkman or pore-scale models selected by saturation, permeability, Reynolds number and scale.
- Magma, lava and hydrothermal systems: temperature-, composition- and phase-dependent rheology, buoyancy, crystallization, gas exsolution and reactive transport.
- Ice–ocean systems: phase change, brine rejection, melt/freeze boundary fluxes, basal circulation and high-pressure ice where relevant.
- Sediment, ash, bubbles, droplets and biological particles: Eulerian, Lagrangian, Eulerian–Lagrangian or population-balance approaches according to concentration and interaction strength.
- Planetary interiors: rotating convection, compositional buoyancy, magnetohydrodynamics and phase-dependent material properties, generally as slow offline or reduced-order models.

The common foundation is conservation of mass, momentum, energy and species, plus appropriate equations of state and constitutive laws. Turbulence, unresolved mixing, interfacial dynamics and reactive feedback must be represented as model choices with stated validity domains—not hidden tuning constants.

For Seedrift's current runtime, the appropriate path is not high-fidelity CFD per frame. It is deterministic, bounded, region-scale transport and reduced-order flow response, with scientific high-resolution solvers reserved for offline research tiers. The existing atmosphere controller is a simplified regional gas and weather approximation, not a Navier–Stokes or global circulation model. This research proposes future architecture; it does not claim implementation.

## 1. Scope and physical regimes

This domain spans:
- Gas dynamics in planetary atmospheres and exospheres.
- Rotating stratified atmospheric and ocean circulation.
- Turbulence, waves, convection, boundary layers and jets.
- Compressible, incompressible, low-Mach and anelastic approximations.
- Multiphase gas–liquid, liquid–solid, melt–crystal and fluid–particle systems.
- Porous-media flow, fracture flow, groundwater and reactive transport.
- Magma chambers, conduits, lava flows and hydrothermal circulation.
- Ice shells, subsurface oceans, cryovolcanism and high-pressure ice.
- Sediment, dust, ash, aerosols, droplets, bubbles and granular-fluid mixtures.
- Biological fluid environments, biofilms, tissues, vascular-like transport and motility.
- Numerical discretization, solver stability, coupling, verification, scaling and resource tiers.

The relevant fluid regime depends on characteristic length, velocity, density, viscosity, compressibility, rotation, buoyancy, surface tension, phase fraction, permeability, roughness and forcing frequency. A single visual appearance does not identify the governing regime.

## 2. Governing conservation laws

For a continuum fluid, the basic structure includes mass conservation:

`\partial_t \rho + \nabla \cdot (\rho \mathbf{u}) = S_m`

Momentum conservation:

`\partial_t(\rho\mathbf{u}) + \nabla\cdot(\rho\mathbf{u}\otimes\mathbf{u}) = -\nabla p + \nabla\cdot\boldsymbol{\tau} + \rho\mathbf{g} + \mathbf{f} + \mathbf{S}_p`

and total energy conservation, with fluxes, work, heat conduction, radiation and source terms represented consistently.

Species conservation for constituent i:

`\partial_t(\rho Y_i)+\nabla\cdot(\rho\mathbf{u}Y_i)= -\nabla\cdot\mathbf{J}_i + \dot{\omega}_i + S_i`

where density is rho, velocity u, pressure p, stress tau, gravity g, external force f, species mass fraction Y, diffusive flux J, chemical production rate omega and explicit sources S.

These equations are a common starting point, not a universal discretization. Compressibility, phase change, chemical reactions, porous drag, non-Newtonian rheology, electromagnetic forces and rotating frames alter closures and source terms. Ensure that all source/sink terms have physical units and are included once.

## 3. Constitutive laws and equations of state

The conservation equations require constitutive relationships:
- Equation of state: density as a function of pressure, temperature, composition and phase.
- Viscosity: Newtonian, temperature-dependent, shear-thinning, shear-thickening, viscoplastic or yield-stress behavior.
- Thermal conductivity and heat capacity.
- Compressibility and bulk modulus.
- Diffusivity and multicomponent transport.
- Permeability and porosity for porous media.
- Surface tension, contact angle and interfacial forces.
- Elastic/plastic/viscous response of the solid matrix.
- Phase equilibrium and metastability.

Planetary materials span broad ranges of pressure and temperature. Earth-standard water properties or ideal-gas assumptions cannot be applied universally to methane lakes, ammonia-water mixtures, supercritical CO2, silicate melt, metallic hydrogen or high-pressure ice. Model data must declare its thermodynamic range and extrapolation behavior.

## 4. Dimensionless regime diagnostics

Dimensionless numbers help identify dominant forces and choose models:
- Reynolds number: inertial/viscous balance.
- Mach number: compressibility significance.
- Froude number: inertia/gravity-wave balance.
- Rossby number: inertia/rotation balance.
- Ekman number: viscous/rotation balance.
- Rayleigh number: buoyancy-driven convection relative to diffusion.
- Prandtl number: momentum/thermal diffusivity ratio.
- Péclet number: advection/diffusion ratio.
- Richardson number: stratification versus shear.
- Weber and Bond numbers: inertia/gravity versus surface tension.
- Capillary number: viscous versus surface tension.
- Damköhler number: reaction versus transport timescale.
- Deborah/Weissenberg numbers: material relaxation versus deformation timescale.
- Darcy number: permeability relative to characteristic length squared.

Regime selection should use local or representative values and document assumptions. A planetary atmosphere may span low-Mach circulation, high-Mach shocks, rarefied upper layers and strongly stratified boundary layers in different regions. One solver configuration may not cover all.

## 5. Compressible, incompressible, low-Mach and anelastic formulations

Compressible Navier–Stokes resolves acoustic waves and density changes, but explicit time stepping is often constrained by fast sound speeds. Incompressible flow imposes a divergence constraint and solves pressure as a constraint variable, appropriate when density variations are negligible for the flow dynamics. Low-Mach formulations filter acoustics while retaining thermodynamic density variations. Anelastic formulations filter sound waves while retaining background stratification and buoyancy, useful for some deep atmospheric or stellar convection regimes.

Choose based on the target phenomena. Do not use incompressibility where strong density change, shock waves or phase compressibility matter. Do not pay for acoustic waves when the simulation only needs slow circulation. Hydrostatic balance is useful for large-scale stratified atmospheres when vertical acceleration is small; nonhydrostatic treatment is required for convection, deep storms, gravity waves and small-scale vertical motion.

## 6. Rotating planetary fluid dynamics

In a rotating reference frame, momentum includes Coriolis and centrifugal terms. Rotation organizes large-scale flow into jets, vortices, waves and columnar convection. The Rossby number indicates the relative importance of rotation, but local regime and stratification also matter.

Planetary circulation can exhibit:
- Geostrophic balance between pressure gradient and Coriolis acceleration.
- Gradient-wind balance where curvature is important.
- Thermal-wind shear from horizontal temperature gradients.
- Ekman boundary layers and frictional pumping.
- Rossby waves, equatorial waves and planetary waveguides.
- Baroclinic and barotropic instabilities.
- Jet formation, zonal bands and vortex persistence.

The rotation rate, radius, gravity, atmospheric depth and heating pattern vary between bodies. Avoid transplanting Earth's circulation pattern as a universal template.

## 7. Stratification, convection and buoyancy

Density stratification may be stable, unstable or conditionally unstable. Buoyancy-driven convection transports heat, composition and momentum. It appears in atmospheres, oceans, magma chambers, hydrothermal systems and planetary interiors.

Rayleigh–Bénard convection is a canonical idealization, but planetary convection is affected by rotation, compressibility, variable properties, phase changes, internal heating, chemical gradients and complex boundaries. Convection onset and morphology depend on boundary conditions and dimensionless parameters.

Model vertical mixing separately from resolved advection. Convective adjustment or bulk mixing may be adequate for reduced-order runtime simulation; plume-resolving CFD is a separate fidelity tier.

## 8. Turbulence and cascade physics

Turbulence is a nonlinear, multiscale state with interacting eddies and cascades of energy and scalar variance. The Kolmogorov picture is useful for many high-Reynolds-number isotropic flows but is not universal in rotating, stratified, magnetized, compressible, multiphase or porous regimes.

Important mechanisms include:
- Energy transfer across scales.
- Vortex stretching and vorticity dynamics.
- Intermittency and coherent structures.
- Anisotropic cascades under rotation and stratification.
- Buoyancy suppression or enhancement.
- Wave–turbulence interactions.
- Turbulent scalar mixing and entrainment.
- Dissipation and subgrid transfer.

A coarse grid does not resolve small eddies. The missing effect must be parameterized or acknowledged. Artificially increasing diffusion to stabilize a solver may erase physically important fronts and plumes.

## 9. Turbulence modeling hierarchy

**Direct Numerical Simulation (DNS):** resolves all dynamically relevant turbulent scales. It is extremely expensive and best for research benchmarks and small domains.

**Large-Eddy Simulation (LES):** resolves large eddies and models subgrid stresses and scalar fluxes. It offers a useful middle ground for selected regional atmospheric, oceanic or volcanic problems.

**Reynolds-Averaged Navier–Stokes (RANS):** models averaged turbulent effects, often with closure equations. It is useful for engineering-like steady or mean-flow problems but can obscure transient coherent structures.

**Implicit LES:** relies partly on numerical dissipation to represent unresolved scales. Its effective closure is tied to the scheme and requires careful verification.

**Reduced-order/parameterized models:** represent bulk transport, mixing or response at much lower cost, appropriate for runtime planetary simulation if calibrated and bounded.

No turbulence model is universally best. Document closure, calibration, grid dependence, wall treatment, buoyancy/rotation corrections and validity range.

## 10. Boundary layers and surface exchange

Atmospheric and oceanic boundary layers govern momentum, heat, moisture, gases and particles exchanged with the surface. Roughness, stability, vegetation, ice, waves, terrain and surface temperature affect drag and turbulent fluxes.

Represent:
- Momentum drag and friction velocity.
- Sensible and latent heat flux.
- Evaporation, sublimation and condensation.
- Gas exchange and deposition.
- Dust/sea-spray/ash emission.
- Surface roughness and canopy displacement.
- Stable boundary-layer intermittency and nocturnal decoupling.

Bulk aerodynamic formulas are efficient but require consistent stability functions and roughness lengths. Surface exchange coefficients should not be arbitrary independent multipliers if they are intended to represent the same physical transfer.

## 11. Atmospheric circulation and planetary climate models

Global atmospheric models solve mass, momentum, thermodynamic energy, moisture and tracer transport on a rotating sphere. Their components include dynamical core, radiation, cloud microphysics, convection, boundary layer, surface exchange, chemistry and aerosols.

Hydrostatic primitive-equation models can represent large-scale circulation efficiently. Nonhydrostatic models resolve deep convection and smaller-scale vertical motion at greater cost. Spectral, finite-volume, finite-difference and finite-element approaches have different conservation, grid and scalability properties.

Planetary-specific processes include CO2 condensation/sublimation, dust lifting, methane clouds, sulfur aerosols, photochemistry, atmospheric escape, tidal forcing and strong day/night contrasts. NASA's planetary modeling program emphasizes comparative GCM studies and coupling of atmospheres with surfaces and solar forcing; this supports body-specific physics rather than one Earth-like preset. [NASA Planet Modeling](https://www.nasa.gov/core-capability-1-planet-modeling/).

## 12. Atmospheric waves, storms and extreme flows

Atmospheres support acoustic, gravity, inertio-gravity, Rossby, Kelvin and thermal tides. Storms may involve deep convection, latent heating, condensation, rotation, shear and surface exchange. Dust storms and volcanic plumes involve particle loading, radiative feedback and size-dependent settling.

A storm should be a coupled state, not just a visual weather label. It may alter wind stress, precipitation, erosion, aerosol concentration, visibility, surface heat flux and biological stress. Reduced-order event models can capture these effects without resolving each turbulent eddy.

## 13. Ocean circulation, tides and stratified fluid layers

Planetary oceans exhibit wind-driven, thermohaline, tidal, wave-driven and buoyancy-driven circulation. Density depends on temperature, salinity/composition and pressure. Stratification supports internal waves and overturning; topography steers currents and generates mixing.

Relevant processes include:
- Geostrophic and ageostrophic circulation.
- Boundary currents, eddies and fronts.
- Internal tides and internal-wave breaking.
- Tidal mixing and dissipation.
- Sea-ice/ocean momentum and heat exchange.
- Brine rejection and salt transport.
- Coastal and shelf dynamics.
- Ocean-atmosphere gas and heat exchange.

Unstructured grids can represent complex coastlines and multiscale topography, while structured grids are efficient for regular global domains. A 2025 coupled ocean–tide–sea-ice model illustrates the integration of circulation, tides and ice on an unstructured grid; its architecture is informative, not a ready-made Seedrift solver. [Wang et al., 2025](https://doi.org/10.1016/j.envsoft.2025.106456).

## 14. Shallow-water and free-surface flow

The shallow-water equations vertically integrate momentum and mass when horizontal length scales greatly exceed fluid depth and vertical acceleration is small. They are useful for rivers, floods, tsunamis, storm surges, lakes, lava-like depth-averaged analogues and some ocean processes.

They can represent hydraulic jumps, bores, wetting/drying and long gravity waves, but not full vertical velocity profiles, stratification or detailed turbulence. Use well-balanced schemes to preserve lake-at-rest states and positivity-preserving treatment for water depth. Wetting/drying requires careful numerical fluxes to prevent negative depths and mass leakage.

## 15. Rivers, floods, estuaries and surface hydrology

River flow transitions between hillslope runoff, shallow overland flow, channelized flow, floodplain inundation, groundwater exchange and coastal outflow. Saint-Venant equations provide a depth-averaged channel framework; 2D shallow-water models represent floodplain flow; network routing approximations are efficient for global hydrology.

Sediment transport depends on bed shear, grain size, cohesion, settling, entrainment and supply. Floods alter channel geometry and connectivity. Estuaries add density stratification, tides, salinity gradients and sediment flocculation.

For Seedrift, a regional hydrological network model can handle routine simulation, with local shallow-water solvers reserved for high-impact floods, channels or player-scale interactions.

## 16. Porous-media flow: Darcy, Richards and Brinkman

Darcy's law approximates slow flow through a porous matrix:

`\mathbf{q} = -\frac{\mathbf{K}}{\mu}(\nabla p - \rho\mathbf{g})`

where K is permeability, mu viscosity and q Darcy flux. It is a bulk closure, not a pore-scale velocity field.

Richards' equation models variably saturated water flow using pressure head and moisture-dependent hydraulic conductivity. Brinkman formulations add viscous shear effects and can bridge porous-medium and free-flow regions. Forchheimer corrections account for inertial nonlinearities at higher velocities or appropriate pore geometries.

Use permeability tensors for anisotropic fractures/strata. Porosity and permeability evolve with compaction, dissolution, precipitation, biofilm growth, fracture opening and clogging. Recent porous-media reviews emphasize pore topology and multiscale effects, while transition studies show that inertial effects can invalidate a simple linear Darcy relation in some regimes. [Cai et al., 2024](https://doi.org/10.1016/j.jgsce.2024.205441); [Arbabi & Sahimi, 2024](https://doi.org/10.1007/s11242-024-02070-3).

## 17. Fracture flow and hydro-mechanical coupling

Fractures can dominate permeability even when matrix porosity is low. Flow depends on aperture, roughness, contact, stress, mineral filling and connectivity. Cubic-law approximations may be useful for idealized parallel plates but can fail in rough, contacting, tortuous fractures.

Fluid pressure changes effective stress and can open or close fractures; deformation changes permeability and flow. Coupled poromechanics therefore links momentum balance of the solid, fluid pressure and mass conservation. Hydrofracturing and fault-valve behavior require event thresholds and mechanical feedback.

Seedrift should preserve fracture network state, aperture and fluid occupancy separately from visual crack meshes. Flow paths should update only when the physical fracture representation changes.

## 18. Multiphase flow and phase interfaces

Multiphase flow includes gas–liquid, liquid–liquid, liquid–solid, melt–crystal, fluid–particle and vapor–liquid systems. Interfaces move, deform, break, merge and exchange heat/mass. Relevant approaches include:
- Volume of Fluid (VOF) for interface capturing.
- Level-set methods for interface geometry and curvature.
- Phase-field/diffuse-interface methods.
- Front tracking for explicit interface evolution.
- Eulerian–Eulerian multi-fluid models.
- Eulerian–Lagrangian particle tracking.
- Population-balance models for size distributions.

A 2025 review compares these method families and highlights persistent challenges in interfacial dynamics and multiscale interactions. [Garcia-Villalba et al., 2025](https://doi.org/10.1016/j.ijmultiphaseflow.2025.105285).

## 19. Bubble, droplet and particle populations

When individual bubbles/droplets are too numerous to track, population-balance methods evolve size distributions through breakage, coalescence, nucleation, growth and dissolution. For dilute particles, Lagrangian parcels can track representative trajectories; for dense suspensions, two-way momentum coupling or Eulerian granular closures may be required.

Turbulence affects collision, breakage, coalescence and segregation. Particle inertia, density contrast, shape, drag law, settling and preferential concentration matter. Do not represent a broad particle-size distribution with one mean diameter if settling, optical effects or chemistry depend strongly on size.

## 20. Magma, lava and volcanic multiphase flow

Magma is a multiphase mixture of silicate melt, crystals, exsolved volatiles and sometimes entrained fragments. Viscosity depends strongly on temperature, composition, crystal fraction, dissolved water and strain rate. Volatile exsolution changes density, compressibility and buoyancy; crystallization changes rheology and latent heat.

Volcanic conduits involve decompression, bubble nucleation/growth, gas escape, fragmentation, conduit-wall interaction and pressure feedback. Lava flows involve cooling, crust formation, non-Newtonian rheology, topography and solidification. Pyroclastic density currents are hot particle-laden gravity currents with complex turbulence and thermal hazards.

Seedrift should use event and reduced-order models for eruption onset, effusion, gas flux and hazard footprint at runtime. High-fidelity conduit and multiphase plume CFD belongs in offline tiers.

## 21. Hydrothermal circulation and water–rock reaction

Hydrothermal systems couple buoyancy-driven flow, heat transport, permeability, phase separation, mineral precipitation/dissolution and chemical reaction. Fluid properties vary with temperature, pressure and salinity; near-critical behavior can change transport substantially.

Reactive transport modifies the medium: dissolution can increase porosity/permeability, while precipitation and biofilm/mineral growth can clog pathways. Micro-continuum methods connect pore-scale interfaces to continuum behavior and have been extended to multiphase flow, reactive transport and poromechanics. [Micro-continuum review, 2024](https://doi.org/10.1029/2023WR035908).

Ocean-world gravity changes buoyancy-driven circulation and heat transport. A 2024 study explicitly simulated hydrothermal circulation under gravity values relevant to Earth, Europa and Enceladus, finding competing effects of reduced buoyancy and reduced secondary convection. [AGU, 2024](https://doi.org/10.1029/2023JE008202).

## 22. Ice, brine and ocean-world fluid dynamics

Ice shells and subsurface oceans couple heat, salt, pressure, phase change and mechanical stress. Basal melting/freezing changes water mass and salinity; brine rejection alters density and convection. Ice-ocean boundary layers may be turbulent and chemically reactive. High-pressure ice can separate liquid water from silicate rock.

Important processes:
- Basal melt and freeze flux.
- Brine drainage and channelization.
- Salt rejection and compositional convection.
- Plume entrainment and buoyant ascent.
- Tidal heating and dissipation.
- Ice-shell deformation and fracture-assisted transport.
- Hydrothermal circulation at the seafloor.
- Cryovolcanic extrusion and freezing.

Do not assume a direct ocean-rock interface on every ocean world. The interior phase diagram and pressure profile determine whether high-pressure ice layers intervene.

## 23. Planetary interior convection and magnetohydrodynamics

Mantle and core fluids operate over immense timescales and often extreme dimensionless regimes. Mantle convection is usually treated as creeping or strongly viscous flow with temperature-dependent rheology, phase transitions, compositional buoyancy and plastic yielding. Liquid metallic cores require rotating convection and potentially magnetohydrodynamics (MHD), coupling velocity and magnetic induction.

The magnetic induction equation links flow and magnetic field; Lorentz forces feed back on momentum. Dynamo simulation is numerically demanding and sensitive to diffusivities, boundary conditions and rotation. For Seedrift, interior convection and dynamos should be slow, coarse-grained or offline processes, not per-frame fluid grids.

## 24. Reactive transport and fluid chemistry

Species transport combines advection, molecular diffusion, mechanical dispersion, reaction, sorption, precipitation and phase partitioning. Reaction rates can be limited by kinetics, equilibrium or transport. Stiff chemistry may require implicit integration or operator splitting with error control.

Reactive flow creates feedback:
1. Flow transports reactants.
2. Reactions alter composition and mineral phases.
3. Porosity/permeability and surface area change.
4. Flow redistributes.
5. New reaction fronts develop.

A learning-based multiscale model has demonstrated a route to approximate lower-scale reactive-flow behavior in larger-scale calculations, but surrogate use requires domain and uncertainty controls. [AGU, 2024](https://doi.org/10.1029/2023WR036303).

## 25. Biological fluid environments

Biological systems involve fluids across scales: cytoplasm, membranes, extracellular matrix, xylem/phloem, blood-like transport, mucus, biofilms, microbial mats and aquatic locomotion. These systems may be low-Reynolds-number, non-Newtonian, active and strongly coupled to chemistry and mechanics.

Biofilms alter local flow and transport; flow alters nutrient delivery, shear stress, detachment and signaling. Motile microorganisms create active stresses and collective flows. Plant hydraulic systems couple water potential, xylem cavitation and transpiration. Seedrift should use domain-specific reduced models and reserve cell-resolved fluid dynamics for research scenarios.

## 26. Sediment, dust, ash and granular-fluid coupling

Particles transported by air or water interact with turbulence, gravity, electrostatics, cohesion, moisture and surface roughness. Aeolian saltation can drive dust emission; volcanic ash can alter plume buoyancy and atmospheric radiation; river sediment changes channel morphology; turbidity currents move dense sediment suspensions downslope.

Dense granular-fluid mixtures require two-way coupling and concentration-dependent rheology. A dilute passive tracer approximation fails near jamming, hindered settling or high particle loading. Preserve particle-size distributions and solid mass budgets.

## 27. Numerical discretization families

Common numerical approaches:
- Finite volume: conservative flux form, robust for shocks and complex conservation laws.
- Finite difference: efficient on structured grids, but geometry and conservation require care.
- Finite element: flexible geometry and variational formulations.
- Discontinuous Galerkin: local conservation, high-order accuracy and flexible meshes, with cost/limiter complexity.
- Spectral/spectral element: high accuracy for smooth fields and suitable geometries.
- Lattice Boltzmann: mesoscopic approach useful for some complex geometries and multiphase formulations.
- Particle methods (SPH, MPS): mesh-free Lagrangian representations, with sampling consistency and boundary challenges.
- DEM/CFD coupling: resolves particle contacts and fluid interactions at high cost.

Method choice depends on conservation, geometry, shocks, interfaces, stiffness, mesh quality, scalability and required outputs.

## 28. Pressure–velocity coupling and solver stability

In incompressible solvers, pressure enforces divergence-free velocity. Projection methods solve a pressure Poisson equation after a tentative velocity update. SIMPLE/PISO/PIMPLE families couple pressure and velocity iteratively in finite-volume settings. Compressible solvers may use density-based or pressure-based formulations.

Stability depends on CFL constraints, mesh quality, time integration, pressure solver convergence, boundary conditions and material contrasts. Implicit methods can relax stability constraints but require nonlinear/linear solves. A solver that remains numerically stable may still be inaccurate or overly diffusive.

## 29. Advection, diffusion and numerical mixing

Advection schemes trade accuracy, monotonicity and numerical diffusion. First-order upwind is robust but diffusive; higher-order schemes need limiters or bounded reconstruction to avoid oscillations. Diffusion operators must preserve positivity and correct fluxes across material interfaces.

Numerical diffusion can mimic physical mixing and conceal unresolved turbulence. Keep physical diffusivity distinct from numerical dissipation in diagnostics. Test transport of sharp fronts, rotating vortices, stratified layers and passive scalars.

## 30. Moving boundaries, free surfaces and topology change

Free surfaces, moving ice fronts, lava fronts, shorelines, fracture networks and phase boundaries change topology. Interface capturing methods avoid explicit mesh tracking but require mass conservation and curvature treatment. Interface tracking can be accurate but is difficult when interfaces merge or break.

For Seedrift runtime, represent many moving fronts with event-driven level sets, signed-distance fields, cellular fronts or conservative regional occupancy rather than fully resolved CFD. High-resolution interface solvers are appropriate for bounded offline experiments.

## 31. Coupled heat, mass and momentum transport

Convection, conduction, radiation, latent heat, chemical enthalpy and viscous dissipation can all affect fluid energy. Phase change adds latent heat and mass transfer. In porous media, solid and fluid may have different temperatures (local thermal non-equilibrium) and require two energy equations.

Avoid double-counting energy between domains. A melt fraction increase consumes latent heat; freezing releases it. Evaporation transfers mass and energy to vapor. Frictional dissipation converts mechanical energy to heat. Every coupled exchange should have a sign convention and ledger.

## 32. Multiscale modeling and homogenization

Pore-scale, fracture-scale, regional and planetary models cannot all be resolved simultaneously. Upscaling derives effective properties from smaller-scale structure; homogenization assumes scale separation and representative behavior. These assumptions can fail near percolation thresholds, strongly connected fractures, fronts or critical transitions.

Approaches include:
- Representative elementary volume.
- Effective permeability and dispersion tensors.
- Pore-network models.
- Subgrid closure and tabulated response functions.
- Adaptive mesh refinement.
- Domain decomposition and nested grids.
- Reduced-order models and emulators.
- Hybrid micro-continuum methods.

A coarse parameter should preserve the behavior relevant to the target question, not every microscopic detail. Carry uncertainty and validity ranges from upscaled models.

## 33. Adaptive resolution and computational mesh design

Refine where gradients, interfaces, vorticity, reaction fronts, shocks or decision-relevant features demand it. Coarsen smooth regions. Refinement criteria should include physical indicators and numerical error estimates, not visual complexity alone.

Conservative remapping is required when transferring mass, momentum, energy and species between mesh levels. Grid refinement should not create or destroy fluid. Adaptive meshes introduce load balancing, interpolation and reproducibility concerns.

Rendering LOD and simulation resolution are separate. A visually detailed water surface may be driven by a coarse flow state; a hidden subsurface fracture may require high scientific resolution despite no visible geometry.

## 34. Boundary and initial conditions

Boundary conditions are physical assumptions:
- No-slip, free-slip or partial-slip walls.
- Inflow/outflow and pressure outlets.
- Periodic boundaries.
- Open radiative/wave boundaries.
- Free-surface stress and kinematic conditions.
- Impermeable or permeable interfaces.
- Thermal flux, fixed temperature or conjugate heat transfer.
- Species flux, reaction or partition boundary conditions.

Poorly chosen boundaries can dominate the solution. Domain truncation must not reflect waves or constrain circulation artificially. Initial conditions should satisfy constraints and avoid introducing unphysical transients unless spin-up is intended.

## 35. Coupling fluid solvers to solid mechanics

Fluid pressure and shear stress load solid boundaries; deformation changes flow geometry and permeability. Examples include ice-shell deformation, poroelastic crust, riverbed erosion, lava cooling crust, biological tissue and fracture opening.

Partitioned coupling can be explicit, implicit or strongly iterative. Strong coupling may be required when feedback is rapid; loose coupling can suffice when timescales separate. Monitor interface residuals and energy/mass conservation. Added-mass effects can destabilize partitioned schemes for some fluid–structure regimes.

## 36. Data assimilation and fluid observations

Fluid models can assimilate satellite winds, cloud tracking, radar altimetry, ocean temperature/salinity, current measurements, seismic/acoustic observations, hydrothermal chemistry and in situ probes. Observation operators must match measured quantities and support. Assimilation should preserve the separation between physical truth, observations and estimates established in the preceding Seedrift data-assimilation research.

For turbulent systems, uncertainty and subgrid variability matter. Do not force a single deterministic flow field from sparse observations. Ensemble or probabilistic state estimates may be more honest.

## 37. Verification, validation and uncertainty quantification

Verification asks whether equations are solved correctly; validation asks whether the model represents the target physical system adequately. Neither is replaced by visual plausibility.

Useful benchmark families include:
- Manufactured solutions.
- Taylor–Green vortex.
- Lid-driven cavity.
- Couette/Poiseuille flow.
- Rayleigh–Bénard convection.
- Rotating shallow-water waves.
- Lock-exchange and density currents.
- Dam-break and wetting/drying.
- Droplet/bubble rise and deformation.
- Porous-medium pressure diffusion.
- Reactive transport fronts.
- Melt/freeze Stefan problems.
- Hydrothermal convection benchmarks.

Track grid/time convergence, conservation residuals, solver tolerances, sensitivity and parameter uncertainty. Compare against laboratory experiments, analytic solutions and planetary observations within stated uncertainty.

## 38. Planetary diversity and comparative regimes

**Earth:** dense atmosphere, liquid oceans, cryosphere, active hydrology, mantle convection, metallic core and diverse biological fluids.

**Mars:** thin CO2 atmosphere, dust loading, seasonal CO2 frost, subsurface ice and possible transient brines; low atmospheric density changes boundary-layer and particle regimes.

**Venus:** dense supercritical CO2 atmosphere, sulfuric-acid cloud chemistry, extreme thermal structure and slow retrograde rotation; terrestrial ocean assumptions do not apply.

**Mercury:** tenuous exosphere, extreme thermal gradients and metallic core; surface-atmosphere fluid dynamics is limited.

**Moon:** near-vacuum exosphere, volatile transport and regolith particle motion; no Earth-like weather.

**Titan:** dense nitrogen atmosphere, methane/ethane hydrological cycle, hydrocarbon lakes and organic aerosols; cryogenic liquid properties matter.

**Europa and Enceladus:** subsurface oceans, ice-shell exchange, tidal heating, possible hydrothermal circulation and plume transport; pressure and ice phase structure constrain pathways.

**Ganymede and Callisto:** ocean layers and high-pressure ice possibilities; magnetic induction and interior transport are coupled.

**Io:** silicate volcanism, intense tidal heating, sulfur compounds and volcanic plumes.

**Jupiter and Saturn:** deep hydrogen-rich atmospheres, zonal jets, vortices and high-pressure fluid phases; giant-planet circulation differs strongly from terrestrial atmospheres.

**Uranus and Neptune:** hydrogen/helium/methane envelopes, internal heat differences and ice-giant interior mixtures; uncertain material equations of state.

**Small bodies:** localized sublimation jets, granular regolith motion, low gravity, rarefied gas and ballistic transport dominate rather than continuum global fluid circulation.

## 39. Seedrift runtime fit and architectural implications

Current Seedrift context includes a deterministic regional atmosphere approximation, weather state cycling, gas transport, simplified reactions, clouds/hydrology and local emitters. These are useful reduced models. They are not full Navier–Stokes, GCM, CFD or chemistry solvers.

Recommended boundary:
- Keep current regional atmosphere as a bounded runtime approximation.
- Make transport coefficients, source fluxes, region cadence and validity regime explicit.
- Separate visual wind/cloud effects from conserved gas/water state.
- Keep hydrological runoff and atmospheric precipitation exchange explicit.
- Use a reduced-order flow field for gameplay-scale wind/current response.
- Use localized high-fidelity solvers only in offline research or bounded scenario experiments.
- Do not add heavyweight global fluid grids to per-frame gameplay.

The regional solver should expose typed fluxes and uncertainty/quality metadata where practical. Existing deterministic scheduling and bounded region state are valuable foundations; preserve those limits.

## 40. Proposed Seedrift logical services

1. FluidRegimeClassifier — dimensionless diagnostics and validity selection.
2. FluidMaterialPropertyRegistry — equations of state and constitutive data.
3. FluidDomainRegistry — domain geometry, boundaries and ownership.
4. AtmosphericDynamicsService — planetary and regional atmosphere models.
5. OceanCirculationService — ocean currents, stratification and tides.
6. ShallowWaterFlowService — rivers, floods, coasts and free-surface transport.
7. PorousFlowService — groundwater and matrix transport.
8. FractureFlowService — discrete fracture networks and coupled permeability.
9. MultiphaseInterfaceService — interfaces and phase fractions.
10. ParticlePopulationService — droplets, bubbles, dust, ash and sediment.
11. TurbulenceClosureRegistry — DNS/LES/RANS/reduced closure metadata.
12. ThermalFluidCouplingService — heat, latent heat and conjugate transport.
13. ReactiveTransportService — species, kinetics and mineral reaction.
14. MagmaDynamicsService — conduit, melt, crystals and gas exsolution.
15. HydrothermalCirculationService — water-rock heat and chemistry.
16. IceOceanExchangeService — melting, freezing, brine and ocean exchange.
17. PlanetaryInteriorConvectionService — mantle/core slow dynamics.
18. BiofluidTransportService — biological fluids and active matter.
19. SedimentTransportService — erosion, settling and deposition.
20. FluidSolidInteractionService — poromechanics and moving boundaries.
21. FluidCouplingGraph — typed inter-domain fluxes and feedback.
22. AdaptiveResolutionManager — physical refinement and conservative remapping.
23. FluidSolverScheduler — deterministic multi-rate job execution.
24. FluidConservationLedger — mass, momentum, energy and species accounting.
25. FluidObservationOperatorRegistry — sensor-to-model observation mapping.
26. FluidUncertaintyService — closure and parameter uncertainty.
27. FluidArchiveService — model, mesh, run and provenance records.
28. FluidBenchmarkRegistry — analytic, experimental and planetary benchmark cases.
29. ReducedOrderFlowService — runtime response models and bounded flow fields.
30. SolverResourceGovernor — budgets, queues, cancellation and memory limits.

These are logical boundaries, not a recommendation to create thirty autoloads. Group related capabilities into a small number of managers, resources and data contracts.

## 41. Data contracts

**Fluid domain:** domain_id, body_id, scenario_id, geometry/support, coordinate frame, dimension, regime, fluid/material IDs, reference epoch, boundary conditions, solver family, fidelity tier, validity domain and provenance.

**Fluid state:** domain_id, epoch, density, pressure, velocity, temperature, phase fractions, composition, turbulence/closure state, uncertainty reference, units, grid/mesh version and state provenance.

**Flux transfer:** source_domain, target_domain, variable, units, interval, spatial support, sign convention, transfer amount/rate, uncertainty, conservation_group and provenance.

**Material properties:** material_id, composition, equation_of_state, viscosity_model, density_model, thermal properties, diffusivities, phase diagram, pressure/temperature range and source references.

**Solver run:** run_id, domain_id, solver/version, discretization, mesh, time integration, timestep controls, boundary conditions, closure, parameters, seed, environment, convergence, conservation residuals, resource use, outputs and warnings.

**Interface state:** interface_id, phases, geometry, curvature, surface tension, mass/heat transfer, contact angle, phase-change law, topology version and uncertainty.

**Particle population:** species/material, size distribution, number/mass concentration, density, shape, drag/settling law, breakage/coalescence parameters and provenance.

Contracts must declare units, coordinate/time references, missingness, numerical precision and model validity. Fluxes need consistent sign conventions and interval semantics.

## 42. Conservation and coupling safeguards

1. Conserve mass across every domain interface.
2. Track momentum exchange when two-way coupling matters.
3. Conserve total energy including latent and chemical terms.
4. Track each chemical species independently where reactions transform composition.
5. Distinguish physical source/sink terms from numerical corrections.
6. Do not double-count precipitation, runoff, infiltration or evaporation.
7. Do not double-count latent heat during melting/freezing.
8. Preserve equal/opposite inter-domain fluxes.
9. Record unresolved closure terms and residuals.
10. Use body-specific equations of state and phase diagrams.
11. Declare the validity domain of every constitutive law.
12. Do not apply incompressibility to strongly compressible regimes.
13. Do not use hydrostatic assumptions where vertical acceleration matters.
14. Do not treat numerical diffusion as physical turbulence.
15. Record turbulence closure and calibration.
16. Avoid using one turbulence model across incompatible regimes.
17. Monitor CFL and solver convergence.
18. Preserve positivity of density, pressure, water depth and species concentration.
19. Use bounded advection for sharp fronts.
20. Verify well-balanced resting states for gravity-driven shallow water.
21. Preserve phase mass during interface reconstruction.
22. Avoid artificial interface tension and spurious currents.
23. Resolve or parameterize bubble/droplet size distributions.
24. Use Darcy flow only within its applicable low-inertia regime.
25. Represent anisotropic permeability and fracture connectivity.
26. Couple pore pressure and solid stress when deformation matters.
27. Track reactive changes to porosity/permeability.
28. Preserve ice/brine salt and water budgets.
29. Include planetary gravity and rotation in appropriate equations.
30. Do not transplant Earth parameters to other planetary bodies without justification.
31. Separate visual flow from physical conserved fields.
32. Keep rendering LOD separate from numerical resolution.
33. Bound runtime region count, solver iterations and queue depth.
34. Keep expensive CFD out of per-frame gameplay.
35. Preserve solver version, mesh and input provenance.
36. Distinguish verification from validation.
37. Do not claim validated fidelity from a visually plausible result.
38. Propagate parameter and closure uncertainty.
39. Preserve unresolved subgrid variability where it affects thresholds.
40. Do not let ML surrogates extrapolate silently.
41. Keep scenario experiments separate from authoritative world state.
42. Ensure adaptive remapping preserves conserved quantities.
43. Document boundary conditions and domain truncation effects.
44. Avoid hidden source terms or untracked mass injection.
45. Preserve particle solid mass through deposition and resuspension.
46. Keep chemical energy and reaction enthalpy consistent.
47. Do not claim the current Seedrift atmosphere is a full CFD/GCM implementation.
48. Treat reduced-order flow as an approximation with explicit scope.

## 43. Integrated scenarios

1. Planet-wide jet stream response to changed rotation and thermal forcing.
2. Mars dust lifting, saltation, atmospheric loading and radiative feedback.
3. Venus-like dense atmosphere with non-Earth equation of state and circulation.
4. Titan methane rainfall, channel flow, lake storage and evaporation.
5. Europa ice-shell basal melt, brine rejection and ocean circulation.
6. Enceladus hydrothermal circulation under low gravity and tidal heating.
7. Magma conduit decompression, volatile exsolution and fragmentation.
8. Lava flow cooling, crust formation and topographic diversion.
9. Hydrothermal mineral precipitation reduces fracture permeability and reroutes flow.
10. Groundwater infiltration transitions between unsaturated Richards and saturated Darcy regimes.
11. Floodplain inundation with wetting/drying and sediment transport.
12. Turbidity current entrains sediment and changes density and momentum.
13. Volcanic ash particle-size spectrum changes settling and plume behavior.
14. Bubble population breaks and coalesces in a hydrothermal plume.
15. Rotating convection changes core heat transport and dynamo forcing.
16. Ice-ocean interface transports salt and heat under tidal cycles.
17. Biofilm growth changes porous flow and nutrient delivery.
18. Plant hydraulic stress changes transpiration and boundary-layer humidity.
19. Fracture aperture evolves under pore pressure and changes flow.
20. Reactive dissolution creates a high-permeability channel.
21. Adaptive mesh refinement follows a moving thermal/chemical front while conserving mass.
22. A reduced-order regional wind model drives dust exposure without global CFD.
23. A delayed observation updates a fluid estimate but not authoritative state.
24. An out-of-range learned closure is rejected and falls back to a declared physical approximation.

## 44. Resource tiers and implementation order

**Tier 0 — Existing runtime approximations:** deterministic regional transport, source emitters, bounded hydrology and reduced flow response.

**Tier 1 — Improved reduced-order physics:** regime diagnostics, body-specific properties, explicit fluxes, shallow-water network routing and better boundary-layer exchange.

**Tier 2 — Regional numerical solvers:** selected finite-volume shallow-water, porous-flow or low-Mach domains, with bounded meshes and asynchronous scheduling.

**Tier 3 — Research CFD:** LES, multiphase interface methods, reactive transport, magma/hydrothermal and ice-ocean coupled models.

**Tier 4 — Planetary high-performance computing:** global GCM/ocean, rotating convection, MHD, adaptive high-resolution multiphase and ensemble research.

Recommended dependency order:
1. Define fluid domain and material contracts.
2. Establish units, equations of state and validity metadata.
3. Add regime diagnostics and explicit source/flux accounting.
4. Separate physical fields from rendering effects.
5. Implement one reduced-order transport demonstrator.
6. Add conservation ledgers and deterministic scheduling.
7. Add one shallow-water or porous-flow solver in a bounded domain.
8. Add heat/species coupling and uncertainty.
9. Add phase interfaces and particle populations.
10. Add fracture/solid coupling.
11. Add regional turbulence closure where evidence justifies it.
12. Add offline high-fidelity CFD and planetary comparative models.
13. Add data assimilation and archive lineage for fluid observations.
14. Add adaptive resolution and cross-domain coupled experiments.

## 45. Future evaluation plan (not performed)

When implementation is authorized, evaluate:
- Manufactured-solution and canonical benchmark accuracy.
- Mass, momentum, energy and species conservation.
- Grid and timestep convergence.
- Positivity and boundedness.
- Rotating/stratified wave dispersion.
- Turbulence closure sensitivity and grid dependence.
- Phase-interface mass conservation and spurious currents.
- Darcy-to-nonlinear regime transitions.
- Reactive transport and porosity feedback.
- Ice/brine and hydrothermal energy budgets.
- Particle breakage/coalescence and settling.
- Adaptive remapping conservation.
- Runtime determinism, resource ceilings and cancellation.
- Cross-domain flux consistency.
- Uncertainty calibration and out-of-domain detection.

This is a proposed evaluation plan only. No tests, audits, benchmarks or runtime validations are claimed.

## 46. Open research questions

- Which reduced-order atmospheric and hydrological processes deliver the greatest gameplay/scientific value?
- Which planetary bodies warrant dedicated fluid-property libraries first?
- What is the minimum useful regional shallow-water solver?
- How should turbulence uncertainty be represented in deterministic regional simulation?
- Which processes require explicit phase interfaces rather than bulk phase fractions?
- How can fracture networks and porous matrices exchange flow efficiently?
- Which hydrothermal and ocean-world processes can be reduced without losing habitability-relevant behavior?
- How should reactive transport modify persistent geology without unbounded complexity?
- What is the best partition between Godot runtime and offline scientific computation?
- Which fluid benchmark suite should become Seedrift's first reproducible numerical reference?
- How should fluid observations be assimilated without confusing estimates and physical state?
- Which ML surrogates can preserve conservation and signal extrapolation?

## 47. Selected scientific references

1. Garcia-Villalba, M., Colonius, T., Desjardins, O., Lucas, D., Mani, A., Marchisio, D., Matar, O. K., Picano, F., & Zaleski, S. (2025). **Numerical methods for multiphase flows.** *International Journal of Multiphase Flow*, 191, 105285. https://doi.org/10.1016/j.ijmultiphaseflow.2025.105285
2. Le Bars, M., & Lemasquerier, D. (2026). **Laboratory Experiments in Geophysical and Astrophysical Fluid Dynamics.** *Annual Review of Fluid Mechanics*, 58, 301–329. https://doi.org/10.1146/annurev-fluid-112723-053838
3. Cai, J., Qin, X., Xia, X., Jiao, X., Chen, H., Wang, H., & Xia, Y. (2024). **Numerical modeling of multiphase flow in porous media considering micro- and nanoscale effects: A comprehensive review.** *Gas Science and Engineering*, 131, 205441. https://doi.org/10.1016/j.jgsce.2024.205441
4. Arbabi, S., & Sahimi, M. (2024). **The Transition from Darcy to Nonlinear Flow in Heterogeneous Porous Media: I—Single-Phase Flow.** *Transport in Porous Media*, 151, 795–812. https://doi.org/10.1007/s11242-024-02070-3
5. **Micro-Continuum Modeling: An Hybrid-Scale Approach for Solving Coupled Processes in Porous Media.** (2024). *Water Resources Research*, 60(2). https://doi.org/10.1029/2023WR035908
6. **Sustaining Hydrothermal Circulation With Gravity Relevant to Ocean Worlds.** (2024). *Journal of Geophysical Research: Planets*. https://doi.org/10.1029/2023JE008202
7. Wang, C., Yu, H., Qi, X., Sun, Y., Liang, L., & Ding, Y. (2025). **A global ocean circulation-tide-sea ice model using unstructured grid: Development, validation, and applications.** *Environmental Modelling & Software*, 189, 106456. https://doi.org/10.1016/j.envsoft.2025.106456
8. **A Learning-Based Multiscale Model for Reactive Flow in Porous Media.** (2024). *Water Resources Research*. https://doi.org/10.1029/2023WR036303
9. **Reactive Flows in Porous Media: Challenges in Theoretical and Numerical Methods.** *Annual Review of Chemical and Biomolecular Engineering*, 12, 543–571. https://doi.org/10.1146/annurev-chembioeng-092920-102703
10. NASA Ames Research Center. **Core Capability 1 – Planet Modeling.** https://www.nasa.gov/core-capability-1-planet-modeling/

## Final recommendation

Seedrift should adopt a **multi-model, multi-resolution fluid architecture**. Use reduced-order regional transport for routine deterministic gameplay, physically selected solvers for bounded high-value domains, and offline high-fidelity CFD for research. Connect domains through explicit mass, momentum, energy and species fluxes. Make equations of state, turbulence closures, phase models and validity domains explicit. Preserve uncertainty and provenance, and never confuse a visually convincing flow with a scientifically validated one.

**Research-only status:** This document contains scientific research and proposed architecture. It does not claim the described solvers or services have been implemented. No runtime code was changed and no tests, audits, benchmarks or validations were performed.
